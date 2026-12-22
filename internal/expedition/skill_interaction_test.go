package expedition

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func TestSkillTakesPriorityOverInspection(t *testing.T) {
	mod := sim.Command{ZL: true}
	chord := sim.Command{ZL: true, Face: sim.FaceTop}
	slot := sim.ChordSlot(true, false, sim.FaceTop)
	for _, tc := range []struct {
		name       string
		before, on sim.Command
		bind, cast bool
	}{
		{"skill button", sim.Command{}, sim.Command{Skill: true}, false, true},
		{"bound chord", mod, chord, true, true},
		{"plain Up", sim.Command{}, sim.Command{}, true, false},
		{"unbound chord", mod, chord, false, false},
		{"other face", mod, sim.Command{ZL: true, Face: sim.FaceLeft}, true, false},
		{"modifier pressed with face", sim.Command{}, chord, true, false},
		{"held face", chord, chord, true, false},
	} {
		for _, id := range []string{OrchardContractID, SluiceContractID} {
			t.Run(id+"/"+tc.name, func(t *testing.T) {
				var s *Session
				if id == OrchardContractID {
					s = landingTrip(t)
					s.enter("orchard", 518, sim.Command{})
				} else {
					s = currentTrip(t)
					s.enter("sluice", 464, sim.Command{})
					s.World.Player.Y = 160 * sim.Unit
				}
				if err := s.Quests.Accept(id); err != nil {
					t.Fatal(err)
				}
				w := s.World
				w.Progress = sim.Progress{Level: 1, Skill: sim.Sweep}
				if tc.bind {
					if err := w.Bind(sim.Sweep, slot); err != nil {
						t.Fatal(err)
					}
				}
				s.Step(tc.before)
				c := tc.on
				c.Up = true
				s.Step(c)
				if tc.cast {
					cost := w.SkillBody(sim.Sweep).MPCost
					if s.Dialogue != nil || s.Quests.Progress(id) != 0 || !w.Player.Swing.Active ||
						w.Player.Swing.Skill != sim.Sweep || w.Player.MP != w.Body.MaxMP-cost {
						t.Fatalf("expected one skill use and no inspection, got %+v and %v", w.Player, s.Dialogue)
					}
					s.Step(sim.Command{Up: true})
					if s.Dialogue != nil || s.Quests.Progress(id) != 0 {
						t.Fatal("held Up inspected after the skill press")
					}
					s.Step(sim.Command{})
					s.Step(sim.Command{Up: true})
				} else if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
					t.Fatal("unexpected skill use")
				}
				if s.Dialogue == nil || s.Quests.Progress(id) != 1 {
					t.Fatal("missed a fresh Up inspection")
				}
			})
		}
	}
}
