package main

import (
	"testing"
	"time"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/sim"
)

// The nine chords as pad masks: top face is X, left Y and right A on the
// bindings screen.
func chordMask(slot int) (mods, face uint32) {
	switch slot / 3 {
	case 0:
		mods = licpad.ButtonZL
	case 1:
		mods = licpad.ButtonZR
	default:
		mods = licpad.ButtonZL | licpad.ButtonZR
	}
	return mods, [...]uint32{licpad.ButtonTop, licpad.ButtonLeftFace, licpad.ButtonRight}[slot%3]
}

// chordRun holds a chord on the rig the way a player does, modifiers first,
// and steps w with each routed tick. It returns the MP the world spent.
func chordRun(r *padRig, w *sim.World, mods, face uint32, hold int) {
	step := func(mask uint32) {
		c, play := r.hold(mask)
		if play {
			w.Step(c)
		}
	}
	step(mods)
	for range hold {
		step(mods | face)
	}
	step(0)
}

func TestEveryChordOnBothNativeReportsUsesOnlyTheBoundSkillOnce(t *testing.T) {
	for _, simple := range []bool{false, true} {
		for _, sk := range sim.Skills {
			for bound := range sim.ChordSlots {
				for press := range sim.ChordSlots {
					r := newPadRig(t, simple)
					w := combatWorld(t, sk, 0)
					w.Player.MP = w.Body.MaxMP
					if err := w.Bind(sk, bound); err != nil {
						t.Fatal(err)
					}
					mods, face := chordMask(press)
					chordRun(r, w, mods, face, 5)
					cost := w.SkillBody(sk).MPCost
					used := w.Player.Swing.Active && w.Player.Swing.Skill == sk
					if used != (press == bound) {
						t.Fatalf("simple=%t %v bound %d press %d: used %t swing %+v", simple, sk, bound, press, used, w.Player.Swing)
					}
					if press == bound && w.Player.MP != w.Body.MaxMP-cost {
						t.Fatalf("simple=%t slot %d: MP %d, want one charge of %d", simple, bound, w.Player.MP, cost)
					}
					if press != bound && (w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP || !w.Player.Grounded) {
						t.Fatalf("simple=%t bound %d press %d: swing %+v MP %d grounded %t, want no attack, MP spend or jump",
							simple, bound, press, w.Player.Swing, w.Player.MP, w.Player.Grounded)
					}
				}
			}
		}
	}
}

func TestChordFacesNeverReachOrdinaryActions(t *testing.T) {
	for _, simple := range []bool{false, true} {
		for slot := range sim.ChordSlots {
			r := newPadRig(t, simple)
			mods, face := chordMask(slot)
			r.hold(mods)
			for i := range 3 {
				c, _ := r.hold(mods | face)
				if c.Attack || c.Skill || c.Cancel || c.Jump || c.Confirm {
					t.Fatalf("simple=%t slot %d tick %d: %+v", simple, slot, i, c)
				}
				if want := sim.ChordSlot(c.ZL, c.ZR, c.Face); want != slot {
					t.Fatalf("simple=%t slot %d tick %d: chord %d from %+v", simple, slot, i, want, c)
				}
			}
			// Letting go of the modifiers with the face down does nothing.
			if c, _ := r.hold(face); c.Attack || c.Skill || c.Cancel {
				t.Fatalf("simple=%t slot %d modifier release: %+v", simple, slot, c)
			}
		}
	}
}

func TestUnmodifiedActionsAndKeyboardLStayOnBothReports(t *testing.T) {
	for _, simple := range []bool{false, true} {
		r := newPadRig(t, simple)
		if c, _ := r.hold(licpad.ButtonLeftFace); !c.Attack || c.Face != sim.FaceNone || c.ZL || c.ZR {
			t.Errorf("simple=%t left face: %+v", simple, c)
		}
		r.hold(0)
		if c, _ := r.hold(licpad.ButtonTop); !c.Skill {
			t.Errorf("simple=%t top face: %+v", simple, c)
		}
		r.hold(0)
		if c, _ := r.hold(licpad.ButtonBottom | licpad.ButtonZL); !c.Jump {
			t.Errorf("simple=%t jump with a modifier: %+v", simple, c)
		}
	}
	c := sim.Command{Skill: true}
	chordInto(&c, chord.Out{ZL: true, Chord: 1})
	if !c.Skill {
		t.Error("keyboard L lost to a chord")
	}
}

func TestChordNeedsAFreshPressAfterModifierChangeMenuExitFocusLossAndReconnect(t *testing.T) {
	for _, simple := range []bool{false, true} {
		zl, x := chordMask(0)
		both, _ := chordMask(6)
		fresh := func(r *padRig, why string) {
			t.Helper()
			r.hold(0)
			r.hold(zl)
			if c, _ := r.hold(zl | x); sim.ChordSlot(c.ZL, c.ZR, c.Face) != 0 {
				t.Fatalf("simple=%t %s: no chord on a fresh press: %+v", simple, why, c)
			}
		}
		silent := func(c sim.Command, why string) {
			t.Helper()
			if c.Face != sim.FaceNone || c.Attack || c.Skill || c.Cancel {
				t.Fatalf("simple=%t %s: %+v", simple, why, c)
			}
		}

		// A modifier added or removed under a held face.
		r := newPadRig(t, simple)
		r.hold(zl)
		r.hold(zl | x)
		c, _ := r.hold(both | x)
		silent(c, "second modifier")
		c, _ = r.hold(x)
		silent(c, "modifiers released")
		fresh(r, "after a modifier change")

		// A face held across menu exit.
		r = newPadRig(t, simple)
		r.hold(zl)
		r.hold(zl | x)
		r.hold(zl | x | licpad.ButtonMinus) // opens the menu
		r.hold(zl | x)
		r.hold(zl | x | licpad.ButtonMinus) // closes it
		for range 3 {
			c, _ = r.hold(zl | x)
			silent(c, "held across menu exit")
		}
		fresh(r, "after the menu")

		// Focus lost and back with the chord still down.
		r = newPadRig(t, simple)
		r.hold(zl)
		r.focused = false
		r.hold(zl | x)
		r.focused = true
		for range 3 {
			c, _ = r.hold(zl | x)
			silent(c, "held across focus loss")
		}
		fresh(r, "after focus returned")

		// A reconnect: a new stream with the chord held shows nothing.
		r = newPadRig(t, simple)
		r.hold(zl)
		r.hold(zl | x)
		r.gen = r.rx.Reset("reconnected")
		for range 3 {
			c, _ = r.hold(zl | x)
			silent(c, "held across reconnect")
		}
		r.hold(0)
		r.hold(0)
		fresh(r, "after the reconnect")
	}
}

func TestStandardOwnershipKeepsNativeChordsOut(t *testing.T) {
	// A mapped standard pad owns the controller: the native reader is held
	// back, so only the standard path's chord reaches the world.
	o := licpad.Ownership{Focused: true, Listed: 1, Exact: 1, Mapped: true}
	if o.BlockReason() == "" {
		t.Fatal("a standard mapping must block the native reader")
	}
	r := newPadRig(t, false)
	mods, face := chordMask(2)
	r.send(2048, 2048, mods|face)
	s, status := r.rx.Tick(padT0.Add(time.Second), o.BlockReason() == "")
	if licpad.Ready(status) || s.Buttons != 0 {
		t.Fatalf("blocked tick supplied %+v %q", s, status)
	}
	// The standard path's raw buttons reach the world through the same guard.
	var g chord.Guard
	var c sim.Command
	g.Step(chord.Raw{ZL: true})
	chordInto(&c, g.Step(chord.Raw{ZL: true, Face: [chord.Faces]bool{chord.Right: true}}))
	if sim.ChordSlot(c.ZL, c.ZR, c.Face) != 2 || c.Cancel {
		t.Fatalf("standard chord: %+v", c)
	}
}
