package main

import (
	"cmp"
	"strings"
	"testing"

	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func TestGameStart(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	tu.Player.MaxHP = 137
	for _, key := range []string{"ARCANE_EXPEDITION", mapEnv, "ARCANE_MOTION", travellerEnv, frameStatsEnv} {
		t.Setenv(key, "")
	}
	for _, tc := range []struct {
		route, room string
		reports     int
		skill       sim.Skill
	}{
		{"", "station", 0, sim.NoSkill},
		{"caelbridge", "station", 0, sim.NoSkill},
		{"machinist", "station", 0, sim.NoSkill},
		{"vanguard", "station", 0, sim.NoSkill},
		{"appearance", "station", 0, sim.NoSkill},
		{"terminal", "terminal", 0, sim.NoSkill},
		{"landing", "landing", 1, sim.NoSkill},
		{"current", "landing", 2, sim.NoSkill},
		{"reedbank", "reedbank", 0, sim.NoSkill},
		{"ferns", "fern-pools", 0, sim.NoSkill},
		{"orchard", "orchard", 0, sim.Sweep},
		{"sluice", "sluice", 0, sim.HeavyStrike},
	} {
		t.Run(cmp.Or(tc.route, "default"), func(t *testing.T) {
			if tc.route != "" {
				t.Setenv("ARCANE_EXPEDITION", tc.route)
				// Explicit trips take priority over pumping station controls.
				t.Setenv(mapEnv, "missing.tmj")
				t.Setenv("ARCANE_MOTION", "1")
			}
			var g game
			if err := g.startSession(tu, false); err != nil {
				t.Fatal(err)
			}
			if g.route == nil || g.session != nil {
				t.Fatal("expected only the Caelbridge trip")
			}
			s := g.route
			reports := len(s.Quests.Flat(quest.Completed))
			if s.Map.ID != tc.room || reports != tc.reports || s.World.Progress.Skill != tc.skill {
				t.Fatalf("unexpected start at %s with %d reports and skill %v", s.Map.ID, reports, s.World.Progress.Skill)
			}
			if s.World.Player.HP != tu.Player.MaxHP {
				t.Fatal("trip lost the chosen tuning")
			}
		})
	}
	for _, tc := range []struct {
		key, value string
		room       playtest.Room
	}{
		{"ARCANE_EXPEDITION", "pump", playtest.Expedition},
		{mapEnv, "../../data/maps/box-expedition.tmj", playtest.Expedition},
		{"ARCANE_MOTION", "1", playtest.Platform},
		{travellerEnv, "1", playtest.Expedition},
		{frameStatsEnv, "1", playtest.Expedition},
	} {
		t.Run(tc.key, func(t *testing.T) {
			t.Setenv(tc.key, tc.value)
			var g game
			if err := g.startSession(tu, false); err != nil {
				t.Fatal(err)
			}
			if g.route != nil || g.session == nil || g.session.Current != tc.room || g.session.World().Player.HP != tu.Player.MaxHP {
				t.Fatal("expected only the requested pumping station playtest with the chosen tuning")
			}
			if tc.key == mapEnv && g.session.World().Map.File != tc.value {
				t.Fatal("ignored custom map")
			}
		})
	}

	t.Run("bad-route", func(t *testing.T) {
		t.Setenv("ARCANE_EXPEDITION", "typo")
		t.Setenv("ARCANE_MOTION", "1")
		var g game
		err := g.startSession(tu, false)
		if err == nil || !strings.Contains(err.Error(), "ARCANE_EXPEDITION") || !strings.Contains(err.Error(), "typo") {
			t.Fatalf("expected a route error, got %v", err)
		}
	})
	t.Run("release", func(t *testing.T) {
		t.Setenv("ARCANE_EXPEDITION", "orchard")
		t.Setenv(mapEnv, "missing.tmj")
		t.Setenv("ARCANE_MOTION", "1")
		var g game
		if err := g.startSession(tu, true); err != nil {
			t.Fatal(err)
		}
		if g.route != nil || g.session == nil || g.session.Current != playtest.Expedition {
			t.Fatal("release screenshots must use the pumping station")
		}
	})
}
