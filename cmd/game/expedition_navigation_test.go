package main

import (
	"encoding/json/v2"
	"os"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func checkNavigation(t *testing.T, s *expedition.Session, focused int) fieldNavigation {
	t.Helper()
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	n := navigation(s, chart, focused)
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
			if compactSigns(m) && ((x == 14 && !strings.HasSuffix(n.cue, "→")) || (x == m.Width-14 && !strings.HasPrefix(n.cue, "←"))) {
				t.Errorf("directions on %s at x=%d: %s", m.ID, x, n.cue)
			}
		}
		for _, e := range m.Exits {
			p.X = e.X * sim.Unit
			want := s.Name(e.To)
			if !compactSigns(m) || m.ID == "landing" && e.To == "reedbank" {
				want = atlas.ExitLabel(s, m, e)
			}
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
	cue("← West")
	visit("sluice", 96, 256)
	cue("Report at the pier")
}

// The loop fixture replaces only the two rooms' exits. Load them in
// both orders to catch any coupling between a compass label and an index.
func TestNavigationForks(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, reverse := range []bool{false, true} {
		s, err := expedition.NewLanding(tu)
		if err != nil {
			t.Fatal(err)
		}
		for _, id := range []string{"landing", "orchard"} {
			raw, err := os.ReadFile("../../internal/expedition/testdata/loop/" + id + ".json")
			if err != nil {
				t.Fatal(err)
			}
			var fork expedition.Map
			if err := json.Unmarshal(raw, &fork); err != nil {
				t.Fatal(err)
			}
			if reverse {
				slices.Reverse(fork.Exits)
			}
			s.Room(id).Exits = fork.Exits
		}
		if err := s.Quests.Accept(expedition.OrchardContractID); err != nil {
			t.Fatal(err)
		}
		if err := s.Quests.Track(expedition.OrchardContractID, 0); err != nil {
			t.Fatal(err)
		}
		check := func(x int, want string) fieldNavigation {
			t.Helper()
			s.World.Player.X = x * sim.Unit
			got := checkNavigation(t, s, 0)
			if got.cue != want {
				t.Errorf("%s x%d reverse=%t: got %q, want %q", s.Map.ID, x, reverse, got.cue, want)
			}
			return got
		}
		pins := func(want ...int) {
			t.Helper()
			_, exits := minimapMarkers(s)
			var dots []int
			for _, e := range exits {
				dots = append(dots, minimapPoint(s.Map, e.X, s.Map.Floor).X)
			}
			slices.Sort(dots)
			if !slices.Equal(dots, want) {
				t.Errorf("%s dots %v, want %v", s.Map.ID, dots, want)
			}
		}
		for i, e := range s.Map.Exits {
			s.Map.Exits[i].Secret = e.To != "cabin"
		}
		pins(36)
		check(544, "← Ferry")
		for i := range s.Map.Exits {
			s.Map.Exits[i].Secret = false
		}
		pins(36, 85, 111)
		check(14, "Ferry →  East 1 →")
		check(176, "← Ferry  East 1 →")
		check(544, "← East 1  East 2 →")
		check(624, "← East 2  ← East 1")
		check(592, "Up East exit 2")
		if got := check(432, "Up East exit 1"); got.title != "Find Bellfruit Orchard" {
			t.Errorf("tracked goal lost at new door: %+v", got)
		}

		// Taking the shortcut in one direction reveals the link. A
		// secret return still stays off signs, prompts and the minimap.
		s.Step(sim.Command{Up: true})
		pins(19, 93, 115)
		check(912, "← West  Landing →")
		check(960, "Up Glasswater Landing")
		check(1232, "Up East exit 2")
		back := slices.IndexFunc(s.Map.Exits, func(e expedition.Exit) bool { return e.To == "landing" })
		if back < 0 {
			t.Fatal("missing orchard shortcut")
		}
		s.Map.Exits[back].Secret = true
		pins(19, 115)
		check(1232, "Up East exit")
		if got := check(960, "Core and dormouse"); got.accent == gold {
			t.Fatal("secret return prompted travel")
		}
		s.Map.Exits[back].Secret = false
		check(960, "Up Glasswater Landing")
		s.Step(sim.Command{})
		s.Step(sim.Command{Up: true})
		check(544, "← Orchard  East 2 →")
		check(592, "Up East exit 2")
		check(432, "Up Bellfruit Orchard")
		s.Step(sim.Command{})
		s.Step(sim.Command{Up: true})
		check(48, "Up West exit")
		s.Step(sim.Command{})
		s.Step(sim.Command{Up: true})
		// Both endpoints of the last connection are visited, but it
		// remains unnamed until crossing it back to the pier.
		check(48, "Up West exit")
		s.Step(sim.Command{})
		s.Step(sim.Command{Up: true})
		if s.Map.ID != "landing" || s.World.Player.X != 544*sim.Unit {
			t.Fatal("did not return to the willow")
		}
		check(544, "← Orchard  Reedbank →")
		check(624, "← Reedbank  ← Orchard")
		check(592, "Up Reedbank Trail")
		check(432, "Up Bellfruit Orchard")
	}
}

func TestKeelwardStreetDirections(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tu, expedition.Keelward)
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		x    int
		want string
	}{
		{144, "← Fish curing"}, {900, "Caelbridge →"}, {1098, "Up Caelbridge"}, {1146, "← Caelbridge"},
		{2053, "Water clocks →"}, {2240, "← Water clocks"}, {2950, "East exit 2 →"},
	} {
		s.World.Player.X = tc.x * sim.Unit
		if got := checkNavigation(t, s, -1).cue; got != tc.want {
			t.Errorf("at x%d got %q, want %q", tc.x, got, tc.want)
		}
	}
	s.World.Player.X = 3104 * sim.Unit
	s.Step(sim.Command{Up: true})
	s.Step(sim.Command{})
	for _, e := range s.Map.Exits {
		if e.To == expedition.Keelward {
			s.World.Player.X = e.X * sim.Unit
			s.Step(sim.Command{Up: true})
			break
		}
	}
	if got := checkNavigation(t, s, -1).cue; got != "Shipyard Shelves →" {
		t.Fatalf("the travelled shipyard trail should be named, got %q", got)
	}
}

func TestVeyraStreetDirections(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tu, expedition.Veyra)
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		x    int
		want string
	}{
		{144, "← West exit 1"}, {448, "Up Water clocks"}, {784, "Up Thaw pastures"},
		{900, "Tea lift →"}, {960, "Up   Ride lift"}, {1010, "← Tea lift"},
		{1184, "← Nurseries"}, {1600, "← Edda Wren"}, {2016, "Kite school →"},
		{2416, "Up Shell buttons"}, {2752, "Up Moth watching"}, {3056, "East exit 4 →"},
	} {
		s.World.Player.X = tc.x * sim.Unit
		if got := checkNavigation(t, s, -1).cue; got != tc.want {
			t.Errorf("at x%d got %q, want %q", tc.x, got, tc.want)
		}
	}
}
