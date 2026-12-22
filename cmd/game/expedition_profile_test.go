package main

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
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
	w := s.World
	check := func(want, key string, pad bool) {
		t.Helper()
		title, hint := profileSkill(w, pad)
		if title != want || !strings.Contains(hint, key) || !fonts.Fits(engineMetrics{}, hint, 14, 177) {
			t.Fatalf("unexpected skill text %s %s", title, hint)
		}
	}
	w.Progress.XP = w.Progression.Level1XP - 10
	check("First skill", "10 more XP", false)
	w.Progress = sim.Progress{Level: 1, SkillPoints: 1, XP: w.Progression.Level1XP}
	check("Skill ready", "Enter", false)
	check("Skill ready", "Start", true)
	if err := w.Learn(sim.Sweep); err != nil {
		t.Fatal(err)
	}
	check("Sweep", "Use L", false)
	check("Sweep", "Use Y", true)
}
