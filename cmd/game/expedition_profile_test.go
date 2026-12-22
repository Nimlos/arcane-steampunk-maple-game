package main

import (
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestProfileDiscoveryAndSkill(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for count, start := range []func(tuning.Tuning) (*expedition.Session, error){expedition.New, expedition.NewLanding, expedition.NewCurrent} {
		s, err := start(tu)
		if err != nil {
			t.Fatal(err)
		}
		jobs, n := profileJobs(s.Quests)
		if n != count || len(jobs) != count+1 || jobs[count].status != "Available" {
			t.Fatalf("leaked or missing job at start %d: %+v", count, jobs)
		}
		for _, j := range jobs {
			if !fonts.Fits(engineMetrics{}, j.title, 15, 210) {
				t.Fatal(j.title)
			}
		}
	}
	s, err := expedition.NewReedbank(tu)
	if err != nil {
		t.Fatal(err)
	}
	if rows, filed := profileJobs(s.Quests); len(rows) != 0 || filed != 0 {
		t.Fatal("hidden job on a practice start")
	}
	check := func(pad bool, wantTitle, wantHint string) {
		t.Helper()
		title, hint := profileSkill(s.World, pad)
		if title != wantTitle || hint != wantHint {
			t.Fatalf("pad=%t: got %q / %q, want %q / %q", pad, title, hint, wantTitle, wantHint)
		}
		if !fonts.Fits(engineMetrics{}, title, 17, 177) || !fonts.Fits(engineMetrics{}, hint, 14, 177) {
			t.Fatalf("skill card overflow: %q / %q", title, hint)
		}
	}
	w := s.World
	w.Progress.XP = w.Progression.Level1XP - 10
	check(false, "First skill", "Earn 10 more XP in hunts")
	w.Progress = sim.Progress{Level: 1, SkillPoints: 1, XP: w.Progression.Level1XP}
	check(false, "Spend 1 point in Skills", "or press Enter in the field")
	check(true, "Spend 1 point in Skills", "or press Start in the field")
	if err := w.Learn(sim.Sweep); err != nil {
		t.Fatal(err)
	}
	const name = "Palm Wave (Sweep)"
	check(false, name, "Use L in a hunt")
	check(true, name, "Use Y in a hunt")
	for slot := range sim.ChordSlots {
		if err := w.Bind(sim.Sweep, slot); err != nil {
			t.Fatal(err)
		}
		prompt := hud.Build(w).Skill
		if prompt == nil {
			t.Fatalf("no HUD prompt for slot %d", slot)
		}
		check(true, name, "Use "+prompt.Button+" in a hunt")
		check(false, name, "Use L in a hunt")
	}
	if err := w.Unbind(); err != nil {
		t.Fatal(err)
	}
	check(true, name, "Use Y in a hunt")

	s, err = expedition.NewSluice(tu)
	if err != nil {
		t.Fatal(err)
	}
	if err := s.World.Bind(sim.HeavyStrike, sim.ChordSlot(true, true, sim.FaceRight)); err != nil {
		t.Fatal(err)
	}
	check(true, "Heavy Strike", "Use ZL+ZR+A in a hunt")
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	check(true, "Heavy Strike", "Use Y in a hunt")
}
