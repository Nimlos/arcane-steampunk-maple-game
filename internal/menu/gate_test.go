package menu

import (
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
)

func TestUpRequiresReleaseAfterMenuOrReconnect(t *testing.T) {
	r := NewRouter(New(Fixture()))
	up := sim.Command{Up: true}
	tick := func(c sim.Command, buttons Buttons, connected, play, travel bool) {
		t.Helper()
		got, ok := r.Route(c, buttons, connected)
		if ok != play || got.Up != travel {
			t.Fatalf("play=%v up=%v, want %v %v", ok, got.Up, play, travel)
		}
	}
	tick(up, Buttons{Toggle: true}, true, false, false)
	tick(up, Buttons{}, true, false, false)
	tick(up, Buttons{Toggle: true}, true, false, false)
	tick(up, Buttons{}, true, true, false)
	tick(sim.Command{}, Buttons{}, true, true, false)
	tick(up, Buttons{}, true, true, true)
	tick(up, Buttons{}, false, false, false)
	tick(up, Buttons{}, true, false, false)
	tick(sim.Command{}, Buttons{}, true, true, false)
	tick(up, Buttons{}, true, true, true)
}

func TestMenuHeldTriggerNeverShortensChord(t *testing.T) {
	for _, zl := range []bool{false, true} {
		for _, face := range []sim.Face{sim.FaceTop, sim.FaceLeft, sim.FaceRight} {
			slot := sim.ChordSlot(zl, !zl, face)
			t.Run(sim.ChordName(slot), func(t *testing.T) {
				w, m := liveWorld(t)
				reachLevel1(w)
				openLiveSkills(t, m)
				learnFromTab(t, m, 1, true)
				bindFromTab(t, m, 1, slot, true)
				g := NewGate(m)
				// Close holding the opposite trigger, then add the bound one.
				if _, play := g.Route(sim.Command{ZL: !zl, ZR: zl}, Buttons{Toggle: true}); play || m.Open {
					t.Fatal("Skills did not consume its closing tick")
				}
				step := func(c sim.Command) {
					t.Helper()
					got, play := g.Route(c, Buttons{})
					if !play {
						t.Fatal("world still paused")
					}
					w.Step(got)
				}
				step(sim.Command{ZL: true, ZR: true})
				step(sim.Command{ZL: true, ZR: true, Face: face})
				if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
					t.Fatal("a two-trigger press fired the single-trigger skill")
				}
				chord := sim.Command{ZL: zl, ZR: !zl, Face: face}
				step(chord)
				step(chord)
				if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
					t.Fatal("releasing the hidden trigger fired the held face")
				}
				step(sim.Command{ZL: zl, ZR: !zl})
				step(chord)
				if !w.Player.Swing.Active || w.Player.Swing.Skill != sim.Sweep || w.Player.MP != w.Body.MaxMP-w.SkillBody(sim.Sweep).MPCost {
					t.Fatal("a fresh press did not fire the bound skill once")
				}
			})
		}
	}
}

func TestMenuResumeRequiresModifiersBeforeChord(t *testing.T) {
	for slot := range sim.ChordSlots {
		t.Run(sim.ChordName(slot), func(t *testing.T) {
			s, m := routeSkills(t, expedition.NewOrchard)
			w, r := s.World, NewRouter(m)
			if err := w.Bind(sim.Sweep, slot); err != nil {
				t.Fatal(err)
			}
			mods := sim.Command{ZL: slot/3 != 1, ZR: slot/3 != 0}
			press := mods
			press.Face = sim.FaceTop + sim.Face(slot%3)
			step := func(c sim.Command, toggle bool) {
				if got, play := r.Route(c, Buttons{Toggle: toggle}, true); play {
					s.Step(got)
				}
			}
			// While the world is paused, release the triggers it last saw.
			step(mods, false)
			step(mods, true)
			step(sim.Command{}, false)
			step(sim.Command{}, true)
			// Re-pressing them together with a face is not a chord, even
			// if the triggers match the last tick before opening the menu.
			for range 3 {
				step(press, false)
				if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
					t.Fatal("a simultaneous press on resume fired the skill")
				}
			}
			step(mods, false)
			step(press, false)
			if !w.Player.Swing.Active || w.Player.Swing.Skill != sim.Sweep || w.Player.MP != w.Body.MaxMP-w.SkillBody(sim.Sweep).MPCost {
				t.Fatal("a fresh face press with stable modifiers did not cast once")
			}
		})
	}
}

func TestMenuResumePassesFreshActionsAndTriggers(t *testing.T) {
	g := NewGate(New(Fixture()))
	g.Route(sim.Command{}, Buttons{Toggle: true})
	g.Route(sim.Command{}, Buttons{})
	g.Route(sim.Command{}, Buttons{Toggle: true})
	// Walking, a keyboard attack and setting up a trigger are independent.
	first := sim.Command{Move: 1, Attack: true, ZR: true}
	if got, play := g.Route(first, Buttons{}); !play || got != first {
		t.Fatalf("first tick after closing lost fresh actions: %+v", got)
	}
	next := sim.Command{ZR: true, Face: sim.FaceTop}
	if got, play := g.Route(next, Buttons{}); !play || got != next {
		t.Fatalf("second tick lost a deliberate chord: %+v", got)
	}
}
