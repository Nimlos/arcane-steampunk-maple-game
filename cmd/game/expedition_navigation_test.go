package main

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func checkNavigation(t *testing.T, s *expedition.Session, focused int) fieldNavigation {
	t.Helper()
	n := navigation(s, focused)
	for _, line := range []string{n.title, n.cue} {
		size := float64(navigationSize(line))
		if line == "" || !fonts.Fits(engineMetrics{}, line, size, navigationWidth) {
			t.Errorf("%s text outside console gap: %q at size %.0f", s.Map.Name, line, size)
		}
	}
	if strings.HasPrefix(n.cue, "Up ") != (n.accent == gold) {
		t.Errorf("action accent disagrees with prompt: %+v", n)
	}
	return n
}

func TestNavigationDoors(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	p := &s.World.Player
	for _, m := range maps {
		if m.ID == "cabin" {
			continue
		}
		s.Map = m
		p.Y, p.Grounded = m.Floor*sim.Unit, true
		for _, x := range []int{14, m.Width / 2, m.Width - 14} {
			p.X = x * sim.Unit
			n := checkNavigation(t, s, -1)
			if compactSigns(m.ID) && ((x == 14 && !strings.HasSuffix(n.cue, "→")) || (x == m.Width-14 && !strings.HasPrefix(n.cue, "←"))) {
				t.Errorf("directions on %s at x=%d: %s", m.ID, x, n.cue)
			}
		}
		for _, e := range m.Exits {
			p.X = e.X * sim.Unit
			want := s.Name(e.To)
			if e.To == "cabin" {
				want = "Sail to Glasswater"
				if m.ID == "landing" {
					want = "Sail to Caelbridge"
				}
			}
			if got := checkNavigation(t, s, -1); got.cue != "Up "+want {
				t.Errorf("%s door: %+v", m.ID, got)
			}
			s.Dialogue = &expedition.Dialogue{}
			if got := checkNavigation(t, s, -1); got.cue != "Journey paused" {
				t.Errorf("door shown during conversation: %+v", got)
			}
			s.Dialogue = nil
			s.World.Choice.Open = true
			if got := checkNavigation(t, s, -1); got.cue != "Journey paused" {
				t.Errorf("door shown during training: %+v", got)
			}
			s.World.Choice.Open = false
			p.Grounded = false
			if got := checkNavigation(t, s, -1); got.accent == gold {
				t.Errorf("airborne prompt in %s", m.ID)
			}
			p.Grounded = true
		}
	}
}

func TestNavigationFerry(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, start := range []func(tuning.Tuning) (*expedition.Session, error){expedition.NewTerminal, expedition.NewLanding} {
		s, err := start(tu)
		if err != nil {
			t.Fatal(err)
		}
		dest := "Glasswater"
		if s.Map.ID == "landing" {
			dest = "Caelbridge"
		}
		for _, e := range s.Exits() {
			if e.To == "cabin" {
				s.World.Player.X = e.X * sim.Unit
			}
		}
		s.Step(sim.Command{Up: true})
		if s.Map.ID != "cabin" {
			t.Fatal("failed to board")
		}
		for _, tc := range []struct {
			tick int
			cue  string
		}{
			{0, "Departure in 3 s"}, {expedition.CountdownTicks - 1, "Departure in 1 s"},
			{expedition.CountdownTicks, "Docking in 10 s"}, {expedition.ArrivalTick - 1, "Docking in 1 s"},
			{expedition.ArrivalTick, "← Exit"},
		} {
			s.Elapsed = tc.tick
			got := checkNavigation(t, s, -1)
			if !strings.HasSuffix(got.title, dest) || got.cue != tc.cue {
				t.Errorf("to %s at %d: %+v", dest, tc.tick, got)
			}
		}
		s.World.Player.X = s.Exits()[0].X * sim.Unit
		if got := checkNavigation(t, s, -1); got.cue != "Up   "+dest {
			t.Errorf("arrival: %+v", got)
		}
	}
}

func TestNavigationObjectives(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	check := func(err error) {
		t.Helper()
		if err != nil {
			t.Fatal(err)
		}
	}
	rooms, err := expedition.Load()
	check(err)
	visit := func(id string, x, y int) {
		for _, room := range rooms {
			if room.ID == id {
				s.Map = room
				break
			}
		}
		p := &s.World.Player
		p.X, p.Y, p.Grounded = x*sim.Unit, y*sim.Unit, true
	}
	track := func(id string, title string) {
		t.Helper()
		check(s.Quests.Accept(id))
		check(s.Quests.Track(id, 2))
		if got := checkNavigation(t, s, 2); got.title != title || navigationGoal(s, 0) != "" || navigationGoal(s, -1) != "" {
			t.Errorf("wrong tracked goal: %+v", got)
		}
	}
	cue := func(want string) {
		t.Helper()
		if got := checkNavigation(t, s, 2); got.cue != want {
			t.Errorf("want %q, got %+v", want, got)
		}
	}
	track(expedition.ContractID, "Dewclaw · Reedbank")
	visit("reedbank", 100, 272)
	cue("Hunt a Dewclaw")
	check(s.Quests.Advance(expedition.ContractID, 1))
	cue("Report at the pier")
	s.Vein = true
	cue("Hidden vein found")

	for _, first := range []int{0, 1} {
		s, err = expedition.NewLanding(tu)
		check(err)
		track(expedition.OrchardContractID, "Find Bellfruit Orchard")
		visit("orchard", 96, 256)
		cue("Core and dormouse")
		visit("orchard", 518, 256)
		cue("Up   Inspect fruit")
		visit("orchard", 96, 256)
		check(s.Quests.Check(expedition.OrchardContractID, first))
		cue([]string{"Hunt a dormouse", "Inspect bitten core"}[first])
		check(s.Quests.Check(expedition.OrchardContractID, 1-first))
		cue("Report at the pier")
	}
	s, err = expedition.NewCurrent(tu)
	check(err)
	track(expedition.SluiceContractID, "Reach Hollow Sluice")
	visit("reedbank", 96, 272)
	cue("Reach Hollow Sluice")
	visit("sluice", 96, 256)
	cue("Climb both ledges")
	visit("sluice", 1200, 256)
	cue("← Climb the ledges")
	visit("sluice", 464, 160)
	cue("Up   Watch current")
	check(s.Quests.Check(expedition.SluiceContractID, 0))
	cue("Gate at far arch")
	visit("sluice", 1120, 256)
	cue("Gate wheel →")
	visit("sluice", 1260, 256)
	cue("← Gate wheel")
	visit("sluice", 1200, 256)
	cue("Up   Gate wheel")
	check(s.Quests.Check(expedition.SluiceContractID, 1))
	cue("← Return to orchard")
	visit("sluice", 96, 256)
	cue("Report at the pier")
}
