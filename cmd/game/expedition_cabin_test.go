package main

import (
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

func TestCabinClocks(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewTerminal(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	study, err := scenestudy.LoadLayers(art.FS, "scenes/expedition-cabin/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	cabin := &landscape{study: study}
	a := expeditionArt{areas: map[string]*landscape{"terminal": {}, "cabin": cabin, "landing": {}}, herds: make(map[*sim.World]*creatureview.Herd)}
	a.arrive(s.World, tr)
	step := func(c sim.Command, n int) {
		for range n {
			a.step(s, c, tr)
		}
	}
	check := func(elapsed, ambient, door int) {
		t.Helper()
		if s.Map.ID != "cabin" || s.Elapsed != elapsed || cabin.tick != ambient {
			t.Fatalf("in %s at voyage %d, room %d, want cabin at %d, %d", s.Map.ID, s.Elapsed, cabin.tick, elapsed, ambient)
		}
		layers := make(map[string]scenestudy.Placement)
		for _, p := range cabin.place(nil, s.Map.ID, s.CameraX(), s) {
			layers[study.Scene.Layers[p.Layer].ID] = p
		}
		if p, ok := layers["Passing river"]; !ok || p.X != -s.WindowX() {
			t.Fatalf("at %d: river x %d, want %d", ambient, p.X, -s.WindowX())
		}
		for name, want := range map[string]int{"Left door": door, "NPC tea": ambient / 6 % 72} {
			if p, ok := layers[name]; !ok || p.Frame != want {
				t.Fatalf("at %d: %s frame %d, want %d", ambient, name, p.Frame, want)
			}
		}
	}

	const dock = expedition.ArrivalTick
	step(sim.Command{Move: 1}, 192)
	step(sim.Command{Up: true}, 1)
	check(0, 0, 0)
	step(sim.Command{Move: -1}, 19)
	step(sim.Command{}, dock-20)
	check(dock-1, dock-1, 0)
	step(sim.Command{}, 1)
	check(dock, dock, 1)
	step(sim.Command{}, 6)
	check(dock, dock+6, 1)
	s.World.Choice.Open = true
	step(sim.Command{}, 12)
	step(sim.Command{Cancel: true}, 1)
	check(dock, dock+6, 1)

	// Disembarking consumes one cabin tick. Time ashore consumes none.
	step(sim.Command{Up: true}, 1)
	step(sim.Command{Move: -1}, 19)
	step(sim.Command{Up: true}, 1)
	check(0, dock+7, 0)
	step(sim.Command{}, dock)
	check(dock, 2*dock+7, 1)
	step(sim.Command{}, 6)
	check(dock, 2*dock+13, 1)

	step(sim.Command{Restart: true}, sim.RestartHoldTicks)
	step(sim.Command{Move: 1}, 192)
	step(sim.Command{Up: true}, 1)
	check(0, 0, 0)
}
