package main

import (
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestWorldStartAndNavigation(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, key := range []string{"ARCANE_EXPEDITION", mapEnv, "ARCANE_MOTION", travellerEnv, frameStatsEnv} {
		t.Setenv(key, "")
	}
	var g game
	if err := g.startSession(tune, false); err != nil {
		t.Fatal(err)
	}
	s := g.route
	if s.Map.ID != "station" || s.Room("snow-line") == nil {
		t.Fatal("normal start must include the connected world")
	}
	c, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	if c.KnownDestination(s.Discovery, "town-05", "snow-line") != nil || c.KnownDestination(s.Discovery, "town-05", "road-04-05") == nil {
		t.Fatal("fresh chart must show public roads and withhold the hunting trail")
	}
	for _, m := range s.Route() {
		if m.Location == nil || m.Crossing() {
			continue
		}
		t.Setenv("ARCANE_EXPEDITION", "world/"+m.ID)
		if err := g.startSession(tune, false); err != nil {
			t.Fatal(err)
		}
		s = g.route
		if s.Map.ID != m.ID {
			t.Fatal("wrong world start")
		}
		v := c.Browse(s.Discovery, m.ID, "", 0)
		if c.Stops[v.Selected].ID != m.ID || v.Local(s, "") == nil {
			t.Errorf("%s missing local chart", m.ID)
		}
		for _, e := range m.Exits {
			if s.Hidden(e.To) {
				continue
			}
			for _, x := range []int{e.X - 24, e.X, e.X + 24} {
				s.World.Player.X = x * sim.Unit
				n := navigation(s, c, -1)
				if n.cue == "" || !fonts.Fits(engineMetrics{}, n.cue, float64(navigationSize(n.cue)), navigationWidth) {
					t.Errorf("%s at %d: %q", m.ID, x, n.cue)
				}
			}
		}
	}
}

func TestWorldFerryReturn(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, pair := range [][2]string{{"caelbridge", "town-01"}, {"town-12", "city-n10"}, {"basalt-dock", "outer-reef"}} {
		s, err := expedition.NewWorld(tune, pair[0])
		if err != nil {
			t.Fatal(err)
		}
		for i, origin := range pair {
			dest := pair[1-i]
			for _, e := range s.Exits() {
				if s.Room(e.To).Crossing() {
					s.World.Player.X = e.X * sim.Unit
				}
			}
			s.Step(sim.Command{Up: true})
			if !s.Map.Crossing() || s.Origin != origin || s.DockingTicks() <= expedition.SailingDuration {
				t.Fatal("incorrect boarding")
			}
			wait := s.DockingTicks()
			for range wait {
				if len(s.Exits()) != 0 {
					t.Fatal("early departure")
				}
				s.Step(sim.Command{})
			}
			exits := s.Exits()
			if len(exits) != 1 || exits[0].To != dest {
				t.Fatalf("expected only %s after docking", dest)
			}
			s.World.Player.X = exits[0].X * sim.Unit
			s.Step(sim.Command{Up: true})
			s.Step(sim.Command{})
			if s.Map.ID != dest || !s.StationDiscovered(dest) {
				t.Fatal("failed to discover return station")
			}
		}
	}
}
