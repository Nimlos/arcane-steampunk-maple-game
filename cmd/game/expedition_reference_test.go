package main

import (
	"fmt"
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestExpeditionReferencePages(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	a, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	check := func(s *expedition.Session) {
		t.Helper()
		for _, tab := range []int{1, 2, 5, 6, 7} {
			for _, pad := range []bool{false, true} {
				p := expeditionReference(s, &menu.Menu{Tab: tab}, pad)
				if tag, ok := a.Tag(p.pose); !ok || tag.First+p.frame > tag.Last {
					t.Errorf("unknown illustration %+v", p)
				}
				for _, row := range p.rows {
					for _, line := range referenceLines(row.detail) {
						if !fonts.Fits(engineMetrics{}, line, 14, 364) {
							t.Errorf("text too wide: %s", line)
						}
					}
					if !fonts.Fits(engineMetrics{}, row.title, 16, 374) || len(referenceLines(row.detail)) > 2 {
						t.Errorf("%s text too long for two lines: %+v", p.title, row)
					}
				}
			}
		}
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	check(s)
	local := localReference(s)
	if !strings.Contains(local.rows[0].title, "Conductor") || local.rows[1].detail != "Unvisited" || local.rows[2].detail != "Unvisited" {
		t.Fatalf("station contacts %+v", local)
	}
	s.Visited["reedbank"] = true
	s.Visited["plaza"] = true
	s.Visited["landing"] = true
	if strings.Contains(fieldReference(s).rows[0].title, "Vein") {
		t.Fatal("visit alone revealed vein")
	}
	check(s)
	s.Vein = true
	if !strings.Contains(fieldReference(s).rows[0].title, "Vein") {
		t.Fatal("vein not recorded")
	}
	earned := sim.Progress{Level: 1, XP: s.World.Progression.Level1XP, SkillPoints: 1}
	s.World.Progress = earned
	if !strings.Contains(combatReference(s.World, true).rows[1].detail, "Start") {
		t.Fatal("missing choice prompt")
	}
	check(s)
	for _, skill := range sim.Skills {
		s.World.Progress = earned
		if err := s.World.Learn(skill); err != nil {
			t.Fatal(err)
		}
		if !strings.Contains(combatReference(s.World, false).rows[1].title, skill.String()) {
			t.Fatal("missing skill")
		}
		check(s)
	}
	s, err = expedition.NewCurrent(tu)
	if err != nil {
		t.Fatal(err)
	}
	s.Visited["station"] = true
	s.Visited["plaza"] = true
	check(s)
	j, id := s.Quests, expedition.SluiceContractID
	if err := j.Accept(id); err != nil {
		t.Fatal(err)
	}
	for i := range 2 {
		if err := j.Check(id, i); err != nil {
			t.Fatal(err)
		}
		check(s)
	}
	if strings.Contains(expeditionReference(s, &menu.Menu{Tab: 1}, false).rows[2].detail, expedition.PickersNote) {
		t.Fatal("letter arrived before filing")
	}
	if err := j.Report(id); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(expeditionReference(s, &menu.Menu{Tab: 1}, false).rows[2].detail, expedition.PickersNote) || !strings.Contains(localReference(s).rows[0].detail, "flasks") {
		t.Fatal("missing letter or conductor news")
	}
	check(s)
}

func TestExpeditionCombatInfo(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	tu.Player.MaxMP = 120
	tu.Skills.HeavyStrike.Damage, tu.Skills.HeavyStrike.MPCost = 27, 16
	tu.Skills.Sweep.Damage, tu.Skills.Sweep.MPCost = 13, 11
	for _, skill := range sim.Skills {
		s, err := expedition.NewReedbank(tu)
		if err != nil {
			t.Fatal(err)
		}
		w := s.World
		w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: 1}
		if err := w.Learn(skill); err != nil {
			t.Fatal(err)
		}
		body := w.SkillBody(skill)
		row := combatReference(w, false).rows[1]
		if !strings.HasSuffix(row.title, " L") ||
			!strings.Contains(row.detail, fmt.Sprintf("%d damage", body.Damage)) ||
			!strings.Contains(row.detail, fmt.Sprintf("%d MP", body.MPCost)) {
			t.Errorf("%s reference doesn't match the learned skill: %+v", skill, row)
		}
		check := func(button, status string) {
			t.Helper()
			f := hud.BuildAt(w, s.CameraX(), 0)
			vitals := expeditionVitals(f)
			if !strings.Contains(vitals, fmt.Sprintf("MP %d/120", w.Player.MP)) || !fonts.Fits(engineMetrics{}, vitals, 13, 168) {
				t.Errorf("missing mana or oversized label: %q", vitals)
			}
			if f.Skill == nil || !strings.HasSuffix(combatReference(w, true).rows[1].title, " "+button) {
				t.Fatalf("missing %s on %s", skill, button)
			}
			hint := expeditionSkillHint(skill, f.Skill)
			if !strings.HasPrefix(hint, skill.String()) || !strings.Contains(hint, button) ||
				!strings.HasSuffix(hint, status) || !fonts.Fits(engineMetrics{}, hint, 13, 228) {
				t.Errorf("want %s on %s with %s in the strip, got %q", skill, button, status, hint)
			}
		}
		check("Y", "READY")
		if err := w.Bind(skill, sim.ChordSlot(true, true, sim.FaceLeft)); err != nil {
			t.Fatal(err)
		}
		s.Step(sim.Command{Skill: true})
		check("ZL+ZR+Y", "WAIT")
		for range body.MissRecovery {
			s.Step(sim.Command{})
		}
		w.Player.MP, w.Player.ManaTicks = body.MPCost-1, 0
		check("ZL+ZR+Y", fmt.Sprintf("NEED %d MP", body.MPCost))
		w.Player.ManaTicks = w.Body.MPRecoveryTicks - 1
		check("ZL+ZR+Y", "READY")
	}
}

func TestExpeditionVitalsKeepBothCurrentValues(t *testing.T) {
	frame := hud.Frame{HPText: hud.HPText(54321, 100000), MPText: hud.MPText(12345, 100000)}
	got := expeditionVitals(frame)
	if !strings.Contains(got, "54321") || !strings.Contains(got, "12345") || !fonts.Fits(engineMetrics{}, got, 13, 168) {
		t.Errorf("health and mana must fit before the first divider: %q", got)
	}
}
