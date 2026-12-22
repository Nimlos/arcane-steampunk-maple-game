package menu

import (
	"encoding/json"
	"os"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

// Replay the controller capture through the real menu gate. The top button is
// gamepad:Y on a standard pad and is labelled X in the trigger combinations.
func TestCaelbridgeSkillsReplay(t *testing.T) {
	raw, err := os.ReadFile("../expedition/testdata/skills.json")
	if err != nil {
		t.Fatal(err)
	}
	script, err := replay.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	// The simulation replay handles chords. Give the same button events to
	// the menu so actions such as Assign never reach the world behind it.
	var capture struct {
		Steps []struct {
			Press, Release, Snapshot string
			Advance                  int
		}
	}
	if err := json.Unmarshal(raw, &capture); err != nil {
		t.Fatal(err)
	}
	s, m := routeSkills(t, expedition.NewReedbank)
	r := NewRouter(m)
	held := map[string]bool{}
	tick := 0
	if len(script.Snapshots) != 23 {
		t.Fatalf("got %d of 23 replay checkpoints", len(script.Snapshots))
	}
	visit := func(name string) {
		t.Helper()
		w := s.World
		g, p := w.Progress, w.Player
		bound := g.Skill == sim.Sweep && w.ChordSkillSlot() == 3 && m.Skills.SlotOf(palmID) == 3
		switch name {
		case "first", "second", "third":
			if g.XP != map[string]int{"first": 10, "second": 20, "third": 30}[name] {
				t.Fatalf("%s kill: %d XP", name, g.XP)
			}
		case "first-point", "point-kept":
			if m.Modal != nil || !m.SkillsActive() || m.Skills.Points != 1 || g.SkillPoints != 1 || g.Skill != sim.NoSkill {
				t.Fatalf("%s: expected one unspent point, got %+v", name, g)
			}
		case "cancel-focused":
			if d := m.Modal; d == nil || d.Kind != ModalSpend || d.Skill != heavyID || d.Selected != 0 {
				t.Fatalf("expected Cancel on Heavy Strike: %+v", d)
			}
		case "learned":
			if m.Skills.Learned != palmID || g.Skill != sim.Sweep || g.SkillPoints != 0 || w.ChordSkillSlot() != -1 {
				t.Fatalf("expected unbound Palm Wave: %+v", g)
			}
		case "bind":
			if d := m.Modal; d == nil || d.Kind != ModalBind || d.Selected != 3 || w.ChordSkillSlot() != -1 {
				t.Fatalf("expected a pending ZR + X assignment: %+v", d)
			}
		case "bound":
			if m.Modal != nil || !bound {
				t.Fatalf("could not assign ZR + X: %+v", g)
			}
		case "pier", "pier-skills", "pier-held":
			if s.Map.ID != "landing" || m.SkillsActive() != (name == "pier-skills") || !bound || p.Swing.Active || p.MP != 80 {
				t.Fatalf("%s: %s %+v at %d MP", name, s.Map.ID, g, p.MP)
			}
		case "hud", "held-on-arrival":
			f := hud.BuildAt(w, s.CameraX(), 0)
			if m.Open || s.Map.ID != "reedbank" || f.Skill == nil || f.Skill.Button != "ZR+X" ||
				g.Skill != sim.Sweep || g.SkillPoints != 0 || p.MP != 80 || p.Swing.Active {
				t.Fatalf("%s: %s %+v, %d MP, prompt %+v", name, s.Map.ID, g, p.MP, f.Skill)
			}
		case "cast", "locked", "resume":
			if !p.Swing.Active || p.Swing.Skill != sim.Sweep || p.MP != 74 {
				t.Fatalf("%s: swing %+v at %d MP", name, p.Swing, p.MP)
			}
			if name == "locked" && (!m.SkillsActive() || m.Modal != nil || w.BindLocked() == nil) {
				t.Fatal("binding dialog was available mid-swing")
			}
		case "danger":
			if s.Map.ID != "reedbank" || p.HP >= w.Body.MaxHP || !bound {
				t.Fatalf("expected damage on Reedbank with the binding intact: %s, %d HP, %+v", s.Map.ID, p.HP, g)
			}
		case "defeat", "post-defeat", "plaza-profile":
			if s.Map.ID != "plaza" || !bound || m.SkillsActive() != (name == "post-defeat") || m.CharacterActive() != (name == "plaza-profile") {
				t.Fatalf("%s: expected the same binding in Founders’ Plaza, got %s %+v", name, s.Map.ID, g)
			}
		case "reset":
			if m.Open || s.Map.ID != "reedbank" || g != (sim.Progress{}) {
				t.Fatalf("failed to restart: %s %+v", s.Map.ID, g)
			}
		case "post-reset":
			if s.Map.ID != "reedbank" || !m.SkillsActive() || m.Skills.Learned != "" || g != (sim.Progress{}) || m.Quests != s.Quests {
				t.Fatalf("stale run after restart: %s %+v", s.Map.ID, g)
			}
		default:
			t.Fatalf("unrecognised checkpoint %q", name)
		}
	}
	for _, event := range capture.Steps {
		switch {
		case event.Press != "":
			held[norm(event.Press)] = true
		case event.Release != "":
			delete(held, norm(event.Release))
		case event.Snapshot != "":
			visit(event.Snapshot)
		default:
			for range event.Advance {
				if c, play := r.Route(script.Commands[tick], menuButtons(held, 0, 0), true); play {
					s.Step(c)
					if m.Quests != s.Quests {
						m.UseLiveJournal(s.Quests)
					}
				}
				tick++
			}
		}
	}
}
