// Package vanguard runs the Reedbank Vanguard trial in the expedition
// and the standalone Drop the Keel playtest.
package vanguard

import (
	"slices"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
)

// Options controls device access and whether the pause guide has a way back
// to the expedition. All sounds come from the game or the Vanguard generators.
type Options struct {
	Look              *appearance.Look
	Audio, Standalone bool
}

// Preferences come from the current expedition each time the kit is borrowed.
// Both volume gains already include the master slider.
type Preferences struct {
	Pad            bool
	Music, Effects float64
	SelfEffects    int
}

// Game reuses its art and voices between visits. Each visit has its own hunt.
type Game struct {
	*trial.Trial
	images
	standalone, active, native                  bool
	heldPad                                     uint32
	fx                                          effects
	sound                                       *mixer
	pads                                        []ebiten.GamepadID
	chords                                      chord.Guard
	face                                        [chord.Faces]bool
	pad, paused, ready, watch, neutral, focused bool
	quiet, noScore                              bool
	clock, detail, finish                       int
	buttons                                     sim.VanguardInput
}

type buttons struct {
	sim.VanguardInput
	pause, start, retry, watch, changeKit, delay, mute, music, effects bool
	selectMode, lost, exit                                             bool
	mode                                                               trial.Mode
}

func (g *Game) read(pad *licpad.Sample) buttons {
	edge := inpututil.IsKeyJustPressed
	held := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || edge(k) }
	if len(inpututil.AppendJustPressedKeys(nil)) > 0 {
		g.pad = false
	}
	var b buttons
	if held(ebiten.KeyArrowLeft) || held(ebiten.KeyA) {
		b.Move--
	}
	if held(ebiten.KeyArrowRight) || held(ebiten.KeyD) {
		b.Move++
	}
	b.Down = held(ebiten.KeyArrowDown) || held(ebiten.KeyS)
	b.Attack, b.Jump, b.Guard = held(ebiten.KeyJ), held(ebiten.KeySpace), held(ebiten.KeyG)
	// Send only the fresh skill press so releasing a second held key
	// cannot retrigger the first.
	for i, k := range [...]ebiten.Key{ebiten.KeyL, ebiten.KeyK, ebiten.KeyI, ebiten.KeyU} {
		if edge(k) {
			b.Skill = sim.VanguardMove(i + 1)
			break
		}
	}
	for i, k := range [...]ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3, ebiten.KeyDigit4, ebiten.KeyDigit5} {
		if edge(k) {
			b.mode, b.selectMode = trial.Mode(i), true
		}
	}
	b.exit = edge(ebiten.KeyEscape)
	b.pause = edge(ebiten.KeyTab) || b.exit || edge(ebiten.KeyP)
	b.start, b.retry, b.watch = edge(ebiten.KeyEnter), edge(ebiten.KeyR), edge(ebiten.KeyE)
	b.changeKit, b.delay = edge(ebiten.KeyF), edge(ebiten.KeyC)
	b.mute, b.music, b.effects = edge(ebiten.KeyM), edge(ebiten.KeyB), edge(ebiten.KeyV)
	ids := ebiten.AppendGamepadIDs(nil)
	for _, id := range g.pads {
		if !slices.Contains(ids, id) {
			b.lost = true
		}
	}
	g.pads = ids
	var raw chord.Raw
	for _, id := range ids {
		press := func(key ebiten.StandardGamepadButton) bool {
			hit := inpututil.IsStandardGamepadButtonJustPressed(id, key)
			if hit {
				g.pad = true
			}
			return hit
		}
		down := func(key ebiten.StandardGamepadButton) bool {
			return press(key) || ebiten.IsStandardGamepadButtonPressed(id, key)
		}
		x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal)
		if down(ebiten.StandardGamepadButtonLeftLeft) || x < -.35 {
			b.Move, g.pad = -1, true
		}
		if down(ebiten.StandardGamepadButtonLeftRight) || x > .35 {
			b.Move, g.pad = 1, true
		}
		b.Down = b.Down || down(ebiten.StandardGamepadButtonLeftBottom) || ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical) > .55
		b.Jump = b.Jump || down(ebiten.StandardGamepadButtonRightBottom)
		b.Guard = b.Guard || down(ebiten.StandardGamepadButtonFrontTopRight)
		b.changeKit = b.changeKit || press(ebiten.StandardGamepadButtonLeftTop)
		b.watch = b.watch || press(ebiten.StandardGamepadButtonRightStick)
		b.delay = b.delay || press(ebiten.StandardGamepadButtonLeftStick)
		if press(ebiten.StandardGamepadButtonFrontTopLeft) {
			b.mode, b.selectMode = (g.Mode+1)%trial.Modes, true
		}
		if press(ebiten.StandardGamepadButtonCenterRight) {
			b.start, b.retry = g.ready, !g.ready
		}
		b.pause = b.pause || press(ebiten.StandardGamepadButtonCenterLeft)
		b.exit = b.exit || press(ebiten.StandardGamepadButtonRightRight)
		raw.Face[chord.Right] = raw.Face[chord.Right] || down(ebiten.StandardGamepadButtonRightRight)
		raw.Face[chord.Top] = raw.Face[chord.Top] || down(ebiten.StandardGamepadButtonRightTop)
		raw.Face[chord.Left] = raw.Face[chord.Left] || down(ebiten.StandardGamepadButtonRightLeft)
		raw.ZL = raw.ZL || down(ebiten.StandardGamepadButtonFrontBottomLeft)
	}
	g.readNative(&b, &raw, pad)
	g.padActions(&b, raw)
	return b
}

// The native reader yields held and latched controls. Apply the same edges
// and chord guard as for standard controllers. Its stick is positive up.
func (g *Game) readNative(b *buttons, raw *chord.Raw, pad *licpad.Sample) {
	if pad == nil {
		b.lost = b.lost || g.native
		g.heldPad, g.native = 0, false
		return
	}
	held, fresh := pad.Buttons, pad.Buttons&^g.heldPad
	g.heldPad, g.native = held, true
	g.pad = g.pad || fresh != 0
	x, y := pad.Axis()
	switch {
	case held&licpad.ButtonWest != 0 || x < -.35:
		b.Move, g.pad = -1, true
	case held&licpad.ButtonEast != 0 || x > .35:
		b.Move, g.pad = 1, true
	}
	b.Down = b.Down || held&licpad.ButtonDown != 0 || y < -.55
	b.Jump = b.Jump || held&licpad.ButtonBottom != 0
	b.Guard = b.Guard || held&licpad.ButtonR != 0
	b.changeKit = b.changeKit || fresh&licpad.ButtonUp != 0
	b.watch = b.watch || fresh&licpad.ButtonRightStick != 0
	b.delay = b.delay || fresh&licpad.ButtonLeftStick != 0
	if fresh&licpad.ButtonL != 0 {
		b.mode, b.selectMode = (g.Mode+1)%trial.Modes, true
	}
	if fresh&licpad.ButtonPlus != 0 {
		b.start, b.retry = g.ready, !g.ready
	}
	b.pause = b.pause || fresh&licpad.ButtonMinus != 0
	b.exit = b.exit || fresh&licpad.ButtonRight != 0
	raw.Face[chord.Right] = raw.Face[chord.Right] || held&licpad.ButtonRight != 0
	raw.Face[chord.Top] = raw.Face[chord.Top] || held&licpad.ButtonTop != 0
	raw.Face[chord.Left] = raw.Face[chord.Left] || held&licpad.ButtonLeftFace != 0
	raw.ZL = raw.ZL || held&licpad.ButtonZL != 0
}

// Keep the free attack repeatable. Skills are single presses even when
// another face is released first or the modifier changes under the thumb.
func (g *Game) padActions(b *buttons, raw chord.Raw) {
	out := g.chords.Step(raw)
	b.Attack = b.Attack || out.Plain[chord.Left]
	switch {
	case !g.face[chord.Top] && out.Plain[chord.Top]:
		b.Skill = sim.KeelCut
	case !g.face[chord.Right] && out.Plain[chord.Right]:
		b.Skill = sim.LiftStep
	case !g.face[chord.Right] && out.ZL && out.Chord == chord.Right+1:
		b.Skill = sim.Breakwater
	case !g.face[chord.Top] && out.ZL && out.Chord == chord.Top+1:
		b.Skill = sim.Deadweight
	}
	g.face = raw.Face
}

func (g *Game) reset(m trial.Mode, watch bool) {
	g.Reset(m)
	g.fx = effects{}
	g.buttons = sim.VanguardInput{}
	g.ready, g.watch, g.neutral, g.finish = !watch, watch, true, 0
	g.sound.pause()
}

func (g *Game) Active() bool { return g != nil && g.active }

// Suspend freezes the drill while the browser help owns the controls.
func (g *Game) Suspend() {
	g.neutral, g.paused = true, true
	g.sound.pause()
}

func (g *Game) Update() error { return g.UpdateWithPad(nil) }

// UpdateWithPad also reads the expedition's native controller when present.
func (g *Game) UpdateWithPad(pad *licpad.Sample) error {
	b := g.read(pad)
	focus := ebiten.IsFocused()
	g.focused = g.focused || focus
	b.lost = b.lost || g.focused && !focus
	g.update(b)
	return nil
}

func (g *Game) update(b buttons) {
	if b.lost {
		g.Suspend()
		return
	}
	if !g.standalone && g.paused && b.exit {
		g.sound.pause()
		g.active = false
		return
	}
	if b.mute {
		g.quiet = !g.quiet
	}
	if b.music {
		g.noScore = !g.noScore
	}
	if b.effects {
		g.detail = (g.detail + 1) % 3
	}
	if b.pause {
		g.paused = !g.paused
		g.neutral = true
	}
	if b.selectMode || b.retry || b.watch || b.changeKit || (b.delay && g.Mode == trial.Flank) {
		mode := g.Mode
		if b.selectMode {
			mode = b.mode
		}
		if b.changeKit {
			g.Kit.Opening = !g.Kit.Opening
		}
		if b.delay && mode == trial.Flank {
			g.Late = !g.Late
		}
		g.paused = false
		g.reset(mode, b.watch)
		return
	}
	if g.paused {
		g.sound.pause()
		return
	}
	g.clock++
	if g.neutral {
		if b.VanguardInput == (sim.VanguardInput{}) {
			g.neutral = false
		}
		b.VanguardInput = sim.VanguardInput{}
	}
	if g.ready && !b.start && b.VanguardInput == (sim.VanguardInput{}) {
		g.sound.background(g.quiet, g.noScore || g.Tick == 0)
		return
	}
	g.ready = false
	g.sound.background(g.quiet, g.noScore)
	in := b.VanguardInput
	if g.watch {
		if g.Tick >= g.DemoTicks() {
			g.finish++
			if g.finish >= 90 {
				g.reset(g.Mode, false)
			}
			return
		}
		in = g.Demo()
	}
	g.buttons = in
	last := g.World
	wasGrounded := last.Player.Grounded
	x := last.Player.X
	g.Step(in)
	if last != g.World {
		g.fx = effects{}
		g.neutral = true
		g.sound.stopFX()
		if !g.quiet && g.sound != nil {
			g.sound.running = true
			g.sound.damage.play(1)
		}
		if g.Mode != trial.Hunt {
			g.ready = true
		}
		return
	}
	g.animate(x)
	if !g.quiet {
		g.sound.play(g.Trial, wasGrounded)
	}
}

func (*Game) Layout(int, int) (int, int) { return view.Width, view.Height }

// New loads the presentation once. Call Start before the first visit.
func New(options Options) (*Game, error) {
	r, err := trial.New()
	if err != nil {
		return nil, err
	}
	g := &Game{Trial: r, standalone: options.Standalone}
	if options.Look != nil {
		look := *options.Look
		g.look = &look
	}
	if err := g.load(); err != nil {
		return nil, err
	}
	if options.Audio {
		if g.sound, err = newMixer(); err != nil {
			return nil, err
		}
	}
	return g, nil
}

// Start lends a fresh full kit. Do not let a held menu action begin the drill.
func (g *Game) Start(p Preferences) {
	g.active, g.paused, g.focused, g.pad = true, false, false, p.Pad
	g.native, g.heldPad, g.pads = false, 0, nil
	g.chords, g.face = chord.Guard{}, [chord.Faces]bool{}
	g.Kit.Opening, g.Late, g.clock = false, false, 0
	g.reset(trial.Catch, false)
	g.neutral = !g.standalone
	g.detail = 0
	if p.SelfEffects == 0 {
		g.detail = 2
	} else if p.SelfEffects < 100 {
		g.detail = 1
	}
	g.quiet, g.noScore = false, false
	if g.sound != nil {
		g.sound.start(p.Music, p.Effects)
	}
}
