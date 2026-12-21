package main

import (
	"testing"
	"time"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

var padT0 = time.Unix(2000, 0)

// padRig feeds raw reports to a real Receiver and routes each tick's sample
// through applyPad and the menu gate, as Update does.
type padRig struct {
	t       *testing.T
	rx      *licpad.Receiver
	gen     uintptr
	ms      int
	simple  bool
	gate    *menu.Gate
	focused bool
	guard   chord.Guard
}

func newPadRig(t *testing.T, simple bool) *padRig {
	r := &padRig{t: t, rx: licpad.NewReceiver(nil), simple: simple, gate: menu.NewGate(menu.New(menu.Fixture())), focused: true}
	r.gen = r.rx.Reset("connected")
	r.send(2048, 2048, 0)
	r.tick() // arms on the neutral report
	return r
}

func (r *padRig) send(x, y int, buttons uint32) {
	var b []byte
	if r.simple {
		b = make([]byte, 12)
		b[0], b[3] = 0x3f, 8
		// Simple layout: bit 2 is left face, bit 3 is top, bits 0 and 1 are
		// bottom and right.
		b[1] = byte(buttons&licpad.ButtonBottom>>2) | byte(buttons&licpad.ButtonRight>>2) |
			byte(buttons&licpad.ButtonLeftFace<<2) | byte(buttons&licpad.ButtonTop<<2)
		if buttons&licpad.ButtonZL != 0 {
			b[1] |= 0x40
		}
		if buttons&licpad.ButtonZR != 0 {
			b[1] |= 0x80
		}
		if buttons&licpad.ButtonMinus != 0 {
			b[2] |= 1 << 0
		}
		px, py := uint16(x<<4), ^uint16(y<<4)
		b[4], b[5], b[6], b[7] = byte(px), byte(px>>8), byte(py), byte(py>>8)
	} else {
		b = make([]byte, 49)
		b[0] = 0x30
		b[3], b[4], b[5] = byte(buttons), byte(buttons>>8), byte(buttons>>16)
		b[6], b[7], b[8] = byte(x), byte(x>>8)&15|byte(y&15)<<4, byte(y>>4)
	}
	r.rx.Report(r.gen, uint32(b[0]), b, padT0.Add(time.Duration(r.ms)*time.Millisecond))
}

// tick samples the receiver 16 ms later and returns the routed command.
func (r *padRig) tick() (sim.Command, bool) {
	r.ms += 16
	s, status := r.rx.Tick(padT0.Add(time.Duration(r.ms)*time.Millisecond), r.focused)
	var c sim.Command
	var b menu.Buttons
	if licpad.Ready(status) {
		var raw chord.Raw
		applyPad(s, &c, &b, &raw, r.gate.Menu.SettingsActive())
		chordInto(&c, r.guard.Step(raw))
	}
	return r.gate.Route(c, b)
}

func (r *padRig) hold(buttons uint32) (sim.Command, bool) {
	r.send(2048, 2048, buttons)
	return r.tick()
}

func TestPadLeftFaceAttacksAndTopSkillsInBothReports(t *testing.T) {
	for _, simple := range []bool{false, true} {
		for _, tc := range []struct {
			name          string
			mask          uint32
			attack, skill bool
		}{{"left face", licpad.ButtonLeftFace, true, false}, {"top face", licpad.ButtonTop, false, true}} {
			r := newPadRig(t, simple)
			// A press shorter than a tick still shows once.
			r.send(2048, 2048, tc.mask)
			r.send(2048, 2048, 0)
			c, play := r.tick()
			if !play || c.Attack != tc.attack || c.Skill != tc.skill {
				t.Fatalf("simple=%t %s short press: %+v", simple, tc.name, c)
			}
			if c, _ := r.tick(); c.Attack || c.Skill {
				t.Fatalf("simple=%t %s short press repeated: %+v", simple, tc.name, c)
			}
			// Held input stays down, then release clears it.
			for i := 0; i < 4; i++ {
				if c, _ := r.hold(tc.mask); c.Attack != tc.attack || c.Skill != tc.skill {
					t.Fatalf("simple=%t %s held tick %d: %+v", simple, tc.name, i, c)
				}
			}
			if c, _ := r.hold(0); c.Attack || c.Skill {
				t.Fatalf("simple=%t %s release: %+v", simple, tc.name, c)
			}
		}
	}
}

func TestPadCombatKeepsJumpMoveAndKeyboard(t *testing.T) {
	c := sim.Command{Move: -1, Attack: true}
	var b menu.Buttons
	s := licpad.Sample{X: 4000, Y: 2048, Buttons: licpad.ButtonBottom | licpad.ButtonTop}
	padApply(s, &c, &b, false)
	if c.Move != -1 || !c.Jump || !c.Attack || !c.Skill {
		t.Fatalf("keyboard attack, move or pad jump lost: %+v", c)
	}
	var c2 sim.Command
	padApply(licpad.Sample{X: 4000, Y: 2048, Buttons: licpad.ButtonBottom | licpad.ButtonLeftFace}, &c2, &b, false)
	if c2.Move != 1 || !c2.Jump || !c2.Attack || c2.Skill {
		t.Fatalf("pad move, jump and attack: %+v", c2)
	}
	var c3 sim.Command
	padApply(licpad.Sample{X: 2048, Y: 2048}, &c3, &b, false)
	if c3 != (sim.Command{}) {
		t.Fatalf("neutral pad produced %+v", c3)
	}
}

func TestPadMenuAndSettingsPressesNeverAttack(t *testing.T) {
	r := newPadRig(t, false)
	r.hold(licpad.ButtonMinus)
	r.hold(0)
	if !r.gate.Menu.Open {
		t.Fatal("menu did not open")
	}
	for _, m := range []uint32{licpad.ButtonLeftFace, 0, licpad.ButtonTop, 0} {
		if c, play := r.hold(m); play || c != (sim.Command{}) {
			t.Fatalf("menu press %x reached gameplay: %+v play=%t", m, c, play)
		}
	}
	// Settings: X is Undo and Y is Defaults there.
	r.hold(licpad.ButtonL)
	r.hold(0)
	if !r.gate.Menu.SettingsActive() {
		t.Fatal("Settings did not open")
	}
	for _, m := range []uint32{licpad.ButtonLeftFace, 0, licpad.ButtonTop, 0} {
		if c, play := r.hold(m); play || c != (sim.Command{}) {
			t.Fatalf("Settings press %x reached gameplay: %+v play=%t", m, c, play)
		}
	}
}

func TestPadAttackHeldWhileClosingMenuWaitsForRelease(t *testing.T) {
	for _, mask := range []uint32{licpad.ButtonLeftFace, licpad.ButtonTop} {
		r := newPadRig(t, false)
		r.hold(licpad.ButtonMinus)
		r.hold(0)
		// Hold the attack control and close the menu with the cancel button.
		for i := 0; i < 8 && r.gate.Menu.Open; i++ {
			r.hold(mask | licpad.ButtonRight)
			r.hold(mask)
		}
		if r.gate.Menu.Open {
			t.Fatal("menu did not close")
		}
		for i := 0; i < 3; i++ {
			if c, play := r.hold(mask); !play || c.Attack || c.Skill {
				t.Fatalf("mask %x acted right after closing: %+v play=%t", mask, c, play)
			}
		}
		r.hold(0)
		c, _ := r.hold(mask)
		if !c.Attack && !c.Skill {
			t.Fatalf("mask %x did not act after release and a fresh press", mask)
		}
	}
}

func TestPadNeutralReleaseReconnectAndFocusLoss(t *testing.T) {
	r := newPadRig(t, false)
	// Focus loss drops input, and a held control cannot act on return.
	r.focused = false
	if c, _ := r.hold(licpad.ButtonLeftFace); c.Attack {
		t.Fatal("unfocused press attacked")
	}
	r.focused = true
	if c, _ := r.hold(licpad.ButtonLeftFace); c.Attack {
		t.Fatal("control held through focus loss attacked before release")
	}
	if c, _ := r.hold(0); c.Attack {
		t.Fatal("neutral tick attacked")
	}
	if c, _ := r.hold(licpad.ButtonLeftFace); !c.Attack {
		t.Fatal("fresh press after neutral did not attack")
	}
	// Reconnect with the control still down waits for a neutral report.
	r.gen = r.rx.Reset("reconnected")
	r.send(2048, 2048, licpad.ButtonTop)
	if c, _ := r.tick(); c.Skill {
		t.Fatal("skill held across reconnect acted")
	}
	if c, _ := r.hold(licpad.ButtonTop); c.Skill {
		t.Fatal("skill held across reconnect acted on a later tick")
	}
	r.hold(0)
	if c, _ := r.hold(licpad.ButtonTop); !c.Skill {
		t.Fatal("skill after neutral release did not act")
	}
}

func TestPadStandardControllerOwnsInputWithoutDuplicates(t *testing.T) {
	var o licpad.Ownership
	o.Focused = true
	o.Observe(licpad.Name, licpad.GUID, true)
	if o.BlockReason() == "" {
		t.Fatal("a standard mapping must block the native reader")
	}
	// A blocked tick returns no sample, so the native pad adds nothing to a
	// command the standard reader already filled.
	r := newPadRig(t, false)
	r.send(2048, 2048, licpad.ButtonLeftFace)
	s, status := r.rx.Tick(padT0.Add(time.Second), o.BlockReason() == "")
	if licpad.Ready(status) || s.Buttons != 0 {
		t.Fatalf("blocked tick supplied %+v %q", s, status)
	}
	// When the native pad is ready, an attack already set stays one attack.
	c := sim.Command{Attack: true}
	var b menu.Buttons
	padApply(licpad.Sample{X: 2048, Y: 2048, Buttons: licpad.ButtonLeftFace}, &c, &b, false)
	if !c.Attack {
		t.Fatal("attack lost")
	}
	if got := (licpad.Ownership{Focused: true, Listed: 1, Exact: 1}).BlockReason(); got != "" {
		t.Fatalf("unmapped exact pad should be native: %q", got)
	}
}

func combatWorld(t *testing.T, skill sim.Skill, mp int) *sim.World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tu, m)
	for range 5 {
		w.Step(sim.Command{})
	}
	w.Progress.Skill = skill
	w.Player.MP = mp
	return w
}

// padCommand routes one held mask through applyPad.
func padCommand(mask uint32) sim.Command {
	var c sim.Command
	var b menu.Buttons
	padApply(licpad.Sample{X: 2048, Y: 2048, Buttons: mask}, &c, &b, false)
	return c
}

func TestPadBasicAttackWorksAtZeroMP(t *testing.T) {
	w := combatWorld(t, sim.NoSkill, 0)
	w.Step(padCommand(licpad.ButtonLeftFace))
	if !w.Player.Swing.Active || w.Player.Swing.Skill != sim.NoSkill || w.Player.MP != 0 {
		t.Fatalf("basic attack at 0 MP: swing %+v MP %d", w.Player.Swing, w.Player.MP)
	}
	w = combatWorld(t, sim.HeavyStrike, 0)
	w.Step(padCommand(licpad.ButtonLeftFace))
	if !w.Player.Swing.Active || w.Player.Swing.Skill != sim.NoSkill || w.Player.MP != 0 {
		t.Fatalf("basic attack with a learned skill at 0 MP: swing %+v MP %d", w.Player.Swing, w.Player.MP)
	}
}

func TestPadSkillChargesOncePerAcceptedSwing(t *testing.T) {
	for _, sk := range sim.Skills {
		w := combatWorld(t, sk, 0)
		cost := w.SkillBody(sk).MPCost
		w.Player.MP = w.Body.MaxMP
		for i := 0; i < 4; i++ {
			w.Step(padCommand(licpad.ButtonTop))
		}
		if !w.Player.Swing.Active || w.Player.Swing.Skill != sk || w.Player.MP != w.Body.MaxMP-cost {
			t.Fatalf("%v: swing %+v MP %d, want one charge of %d", sk, w.Player.Swing, w.Player.MP, cost)
		}
	}
}

func TestPadRejectsUnlearnedAndUnaffordableSkill(t *testing.T) {
	w := combatWorld(t, sim.NoSkill, 0)
	w.Player.MP = w.Body.MaxMP
	w.Step(padCommand(licpad.ButtonTop))
	if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
		t.Fatalf("unlearned skill: swing %+v MP %d", w.Player.Swing, w.Player.MP)
	}
	for _, sk := range sim.Skills {
		w := combatWorld(t, sk, 0)
		w.Player.MP = w.SkillBody(sk).MPCost - 1
		before := w.Player.MP
		w.Step(padCommand(licpad.ButtonTop))
		if w.Player.Swing.Active || w.Player.MP != before {
			t.Fatalf("%v unaffordable: swing %+v MP %d", sk, w.Player.Swing, w.Player.MP)
		}
	}
}

// padApply routes one sample through applyPad and a fresh chord guard.
func padApply(s licpad.Sample, c *sim.Command, b *menu.Buttons, inSettings bool) {
	var raw chord.Raw
	var g chord.Guard
	applyPad(s, c, b, &raw, inSettings)
	chordInto(c, g.Step(raw))
}
