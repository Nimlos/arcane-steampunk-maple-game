package main

import (
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

func TestHuntingGrounds(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	sites, err := expedition.HuntSites()
	if err != nil {
		t.Fatal(err)
	}
	world, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	lens := lensFor(menu.AtlasState{World: world})
	screens, platforms := 0, 0
	for slug, site := range sites {
		t.Run(slug, func(t *testing.T) {
			t.Setenv("ARCANE_EXPEDITION", slug)
			var g game
			if err := g.startSession(tune, false); err != nil {
				t.Fatal(err)
			}
			s := g.route
			room := s.Map
			if room.ID != slug || room.Site == nil || room.Name == "" || len(s.Route()) != 9 || len(s.World.Monsters) != 0 || len(s.Exits()) != 1 {
				t.Fatal("expected one empty hunting ground with one passage")
			}
			screens += len(room.CameraStops)
			platforms += len(room.Shelves)
			scene, err := scenestudy.LoadLayers(art.Hunts, "scenes/"+slug+"/game.json", view.Width, view.Height)
			if err != nil {
				t.Fatal(err)
			}
			if scene.Scene.Title != site.Title || scene.Scene.Target != "" || len(scene.Sprites) == 0 {
				t.Fatal("missing or incorrect game scene")
			}
			chart, err := atlas.Load(s.Route())
			if err != nil {
				t.Fatal(err)
			}
			v := chart.Browse(s.Discovery, slug, "", 0)
			if chart.Stops[v.Selected].ID != slug || v.Hunt != nil || v.Local(s, "").Count() != len(room.CameraStops)+1 {
				t.Fatal("incorrect local map")
			}
			if world.Regions[travellerRegion(world, s)].ID != site.Region || lens.you(world, s) != lens.pin(site.Point) {
				t.Fatal("incorrect continent marker")
			}
			checkNavigation(t, s, -1)
			travel := func(dir int, to string) {
				t.Helper()
				for range 220 {
					if e, ok := s.AtExit(); ok && e.To == to {
						break
					}
					s.Step(sim.Command{Move: dir})
				}
				checkNavigation(t, s, -1)
				s.Step(sim.Command{Up: true})
				if s.Map.ID != to {
					t.Fatalf("expected travel to %s, in %s", to, s.Map.ID)
				}
				if _, ok := s.AtExit(); ok {
					t.Fatal("arrived inside exit")
				}
				s.Step(sim.Command{})
			}
			travel(-1, "landing")
			travel(1, slug)
			if !s.UsedExit(slug, "landing") || !s.UsedExit("landing", slug) {
				t.Fatal("passage missing from discovery")
			}
			for range sim.RestartHoldTicks {
				s.Step(sim.Command{Restart: true})
			}
			if s.Map.ID != slug || s.Visited["landing"] || s.World.Player.X != room.Spawn[0]*sim.Unit {
				t.Fatal("restart did not reset the selected ground")
			}
		})
	}
	if len(sites) != 20 || screens != 100 || platforms != 241 {
		t.Fatalf("got %d grounds, %d screens, %d platforms", len(sites), screens, platforms)
	}
}
