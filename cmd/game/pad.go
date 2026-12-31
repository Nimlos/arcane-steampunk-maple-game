package main

import (
	"fmt"
	"os"
	"time"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

// padDebugEnv, set to 1, prints focus, discovery, raw report changes, source
// selection and routed actions to standard error. It is off in normal play.
const padDebugEnv = "ARCANE_PAD_DEBUG"

// padInput feeds the Bluetooth Lic Pro Controller into the same per-tick
// command and menu buttons as the keyboard and standard gamepads. A nil
// *padInput does nothing, as on every platform without a native reader.
type padInput struct {
	rx      *licpad.Receiver
	log     licpad.Logf
	own     licpad.Ownership
	started bool
	status  string
	current licpad.Sample
	last    routeTrace
}

type routeTrace struct {
	move           int
	jump, menuOpen bool
	buttons        uint32
}

// newPadInput starts the native reader, or returns nil without one.
func newPadInput() *padInput {
	var log licpad.Logf
	if os.Getenv(padDebugEnv) == "1" {
		log = func(format string, args ...any) { fmt.Fprintf(os.Stderr, "PAD "+format+"\n", args...) }
	}
	rx := licpad.Start(log)
	if rx == nil {
		return nil
	}
	return &padInput{rx: rx, log: log}
}

func (p *padInput) logf(format string, args ...any) {
	if p.log != nil {
		p.log(format, args...)
	}
}

// ownership summarizes the engine's gamepad list and the window focus.
func ownership(ids []ebiten.GamepadID, focused bool) licpad.Ownership {
	o := licpad.Ownership{Focused: focused}
	for _, id := range ids {
		o.Observe(ebiten.GamepadName(id), ebiten.GamepadSDLID(id), ebiten.IsStandardGamepadLayoutAvailable(id))
	}
	return o
}

// tick samples the pad once and adds its actions to c and b, before the menu
// gate sees them. It never forces window focus.
func (p *padInput) tick(ids []ebiten.GamepadID, c *sim.Command, b *menu.Buttons, raw *chord.Raw, inSettings bool) {
	if s := p.sample(ids); s != nil {
		applyPad(*s, c, b, raw, inSettings)
	}
}

// sample keeps native pad ownership and reconnect handling the same
// while the job trial has its own button layout.
func (p *padInput) sample(ids []ebiten.GamepadID) *licpad.Sample {
	if p == nil {
		return nil
	}
	o := ownership(ids, ebiten.IsFocused())
	if !p.started || o != p.own {
		p.logf("FOCUS focused=%t enginePads=%d exact=%d standardMapped=%t", o.Focused, o.Listed, o.Exact, o.Mapped)
		p.own, p.started = o, true
	}
	reason := o.BlockReason()
	s, status := p.rx.Tick(time.Now(), reason == "")
	if reason != "" {
		status = reason
	}
	p.current = s
	if status != p.status {
		p.logf("STATE %s", status)
		p.status = status
	}
	if !licpad.Ready(status) {
		return nil
	}
	return &p.current
}

// routed logs one line per change after the menu gate has run.
func (p *padInput) routed(c sim.Command, open bool) {
	if p == nil || p.log == nil {
		return
	}
	next := routeTrace{c.Move, c.Jump, open, p.current.Buttons}
	if next != p.last {
		p.last = next
		p.logf("ROUTE x=%d y=%d buttons=%06x menu=%t move=%d jump=%t", p.current.X, p.current.Y, p.current.Buttons, open, c.Move, c.Jump)
	}
}

// applyPad routes native controls through the same gate as standard pads.
func applyPad(s licpad.Sample, c *sim.Command, b *menu.Buttons, raw *chord.Raw, inSettings bool) {
	x, y := s.Axis()
	move := 0
	if x >= stickDeadZone {
		move = 1
	} else if x <= -stickDeadZone {
		move = -1
	}
	if c.Move == 0 {
		c.Move = move
	}
	bottom := s.Buttons&licpad.ButtonBottom != 0
	right := s.Buttons&licpad.ButtonRight != 0
	minus := s.Buttons&licpad.ButtonMinus != 0
	c.Jump = c.Jump || bottom
	// Left face swings, top face uses the learned skill and right cancels:
	// the same positions as a standard pad, through the chord guard, which
	// keeps them off while ZL or ZR is in play. The menu gate hides what is
	// held while a menu is open until it is released after it closes.
	raw.Face[chord.Left] = raw.Face[chord.Left] || s.Buttons&licpad.ButtonLeftFace != 0
	raw.Face[chord.Top] = raw.Face[chord.Top] || s.Buttons&licpad.ButtonTop != 0
	raw.Face[chord.Right] = raw.Face[chord.Right] || right
	raw.ZL = raw.ZL || s.Buttons&licpad.ButtonZL != 0
	raw.ZR = raw.ZR || s.Buttons&licpad.ButtonZR != 0
	c.Confirm = c.Confirm || bottom
	if inSettings {
		b.SettingsInput.StickX, b.SettingsInput.StickY = x, -y
	} else {
		b.Left = b.Left || move < 0
		b.Right = b.Right || move > 0
		b.Up = b.Up || y >= stickDeadZone
		b.Down = b.Down || y <= -stickDeadZone
	}
	held := func(mask uint32) bool { return s.Buttons&mask != 0 }
	c.Up = c.Up || held(licpad.ButtonUp) || y >= stickDeadZone
	c.Menu = c.Menu || held(licpad.ButtonPlus)
	c.Restart = c.Restart || held(licpad.ButtonPlus)
	if c.Move == 0 && held(licpad.ButtonWest) != held(licpad.ButtonEast) {
		c.Move = 1
		if held(licpad.ButtonWest) {
			c.Move = -1
		}
	}
	b.PrevTab = b.PrevTab || held(licpad.ButtonL)
	b.NextTab = b.NextTab || held(licpad.ButtonR)
	b.Up = b.Up || held(licpad.ButtonUp)
	b.Down = b.Down || held(licpad.ButtonDown)
	b.Left = b.Left || held(licpad.ButtonWest)
	b.Right = b.Right || held(licpad.ButtonEast)
	if held(licpad.ButtonLeftFace) {
		b.SettingsInput.Held |= settings.X
	}
	if held(licpad.ButtonTop) {
		b.SettingsInput.Held |= settings.Y
	}
	b.ZL = b.ZL || held(licpad.ButtonZL)
	if held(licpad.ButtonZR) {
		b.SettingsInput.Held |= settings.ZR
	}
	if held(licpad.ButtonPlus) {
		b.SettingsInput.Held |= settings.Close
	}
	if s.Buttons != 0 || move != 0 || y >= stickDeadZone || y <= -stickDeadZone {
		b.Device = settings.Controller
	}
	b.Toggle = b.Toggle || minus
	b.Confirm = b.Confirm || bottom
	b.Cancel = b.Cancel || right
}
