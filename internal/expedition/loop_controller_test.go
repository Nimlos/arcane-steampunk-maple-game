package expedition_test

import (
	"encoding/json"
	"flag"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

var loopOut = flag.String("loop-out", "", "write the verified controller scenarios for factory/capture to this directory")

type padStep struct {
	Press    string `json:"press,omitempty"`
	Release  string `json:"release,omitempty"`
	Advance  int    `json:"advance,omitempty"`
	Snapshot string `json:"snapshot,omitempty"`
}

// Assemble both captures from the tested walks. Insert menu visits without
// adding a tick in the field, including when Up is still held on arrival.
func loopSteps(t *testing.T, trip string) []padStep {
	t.Helper()
	var steps []padStep
	snap := func(name string) { steps = append(steps, padStep{Snapshot: name}) }
	hold := func(key string, ticks int) {
		key = "gamepad:" + key
		steps = append(steps, padStep{Press: key}, padStep{Advance: ticks}, padStep{Release: key})
	}
	tap := func(key string) {
		hold(key, 1)
		steps = append(steps, padStep{Advance: 1})
	}
	browse := func(name string, fork bool) {
		tap("Back")
		tap("X")
		if fork {
			snap(name + "-chart")
			tap("B")
			snap(name + "-world")
			tap("X")
		}
		tap("A")
		if fork {
			// The shortcut is the third point from the right in both rooms.
			for range 3 {
				tap("Left")
			}
		}
		snap(name + "-local")
		hold("Back", 1)
	}
	sail := func(shore string) {
		hold("Up", 1)
		hold("Left", 19)
		browse(shore, false)
		steps = append(steps, padStep{Advance: expedition.ArrivalTick - 20})
		snap(shore + "-approach")
		steps = append(steps, padStep{Advance: 1})
		snap(shore + "-docked")
		hold("Up", 1)
		snap(shore)
	}
	pad := func(key string) string {
		switch key {
		case "key:ArrowRight":
			return "gamepad:Right"
		case "key:ArrowUp":
			return "gamepad:Up"
		case "key:Space":
			return "gamepad:A"
		}
		return key
	}
	walk := func(file, from, until string) {
		t.Helper()
		raw, err := os.ReadFile("testdata/" + file + ".json")
		if err != nil {
			t.Fatal(err)
		}
		var capture struct{ Steps []padStep }
		if err := json.Unmarshal(raw, &capture); err != nil {
			t.Fatal(err)
		}
		for _, event := range capture.Steps {
			if from != "" {
				if event.Snapshot == from {
					from = ""
				}
				continue
			}
			if event.Snapshot == "" {
				event.Press, event.Release = pad(event.Press), pad(event.Release)
				steps = append(steps, event)
				continue
			}
			switch event.Snapshot {
			case "door":
				snap("fork")
				browse("before", true)
			case "crossed":
				snap("crossed")
				browse("after", true)
			case "reedbank", "orchard":
				snap(event.Snapshot)
			}
			if event.Snapshot == until {
				return
			}
		}
		if until != "" {
			t.Fatalf("%s: missing %s", file, until)
		}
	}
	// Starting at the quay fits both full voyages into the capture
	// driver's 3,600 ticks. TestLoopCircuits covers the station approach.
	steps = append(steps, padStep{Advance: 1})
	walk("outward", "terminal", "boarding")
	sail("landing")
	if trip == "home" {
		walk("outward", "landing", "orchard")
	}
	tap("Back")
	tap("X")
	snap("arrival-chart")
	hold("Back", 1)
	walk("loop/"+trip, "", "")
	snap("pier")
	if trip == "home" {
		hold("Left", 102)
	} else {
		hold("Left", 166)
	}
	sail("terminal")
	return steps
}

func TestLoopController(t *testing.T) {
	for _, trip := range []string{"home", "reverse"} {
		t.Run(trip, func(t *testing.T) {
			steps := loopSteps(t, trip)
			raw, err := json.Marshal(map[string]any{
				"criterion": "Find both routes between Glasswater Landing and Bellfruit Orchard and sail home at level 0.",
				"screen":    [2]int{640, 360},
				"steps":     steps,
			})
			if err != nil {
				t.Fatal(err)
			}
			script, err := replay.Parse(raw)
			if err != nil {
				t.Fatal(err)
			}
			if len(script.Commands) > 3600 || len(script.Snapshots) > 24 {
				t.Fatal("controller replay exceeds factory/capture limits")
			}
			playLoop(t, trip, steps, script)
			if *loopOut != "" {
				if err := os.WriteFile(filepath.Join(*loopOut, trip+".json"), raw, 0600); err != nil {
					t.Fatal(err)
				}
			}
		})
	}
}

func playLoop(t *testing.T, trip string, steps []padStep, script replay.Script) {
	t.Helper()
	s := expedition.NewLoopAtForTest(t, "terminal")
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	world, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	m := menu.New(menu.Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(s.Quests)
	m.UseExpedition(func() *sim.World { return s.World })
	m.UseWorldMap(world)
	m.UseLocalMap(func(offset int, from string) menu.LocalPage {
		if page := chart.Browse(s.Discovery, s.Map.ID, "", offset).Local(s, from); page != nil {
			return page
		}
		return nil
	})
	r := menu.NewRouter(m)
	before, after := "orchard", "landing"
	if trip == "reverse" {
		before, after = after, before
	}
	check := func(name string) {
		t.Helper()
		state, _ := m.Atlas()
		page, _ := state.Local.(*atlas.Local)
		switch name {
		case "arrival-chart", "before-chart", "after-chart":
			view := chart.Browse(s.Discovery, s.Map.ID, "", state.Offset)
			line := slices.ContainsFunc(view.Links, func(link atlas.Link) bool {
				a, b := chart.Stops[link.From].ID, chart.Stops[link.To].ID
				return a == before && b == after || a == after && b == before
			})
			if !m.MapActive() || state.World != nil || page != nil || state.Offset != 0 || line != (name == "after-chart") {
				t.Fatalf("%s: wrong chart or shortcut visibility", name)
			}
		case "before-world", "after-world":
			if !m.MapActive() || state.World != world || state.Region != world.Home {
				t.Fatalf("%s: missing World", name)
			}
		case "before-local", "after-local":
			if page == nil || page.Room != s.Map {
				t.Fatalf("%s: missing Local", name)
			}
			p := page.Points[state.Point]
			if p.Kind != atlas.Portal || name == "before-local" && (p.Preview != nil || p.Follow) ||
				name == "after-local" && (p.Preview == nil || p.Preview.ID != before || !p.Follow) {
				t.Fatalf("%s: wrong return path %+v", name, p)
			}
		case "landing-local", "terminal-local":
			if s.Elapsed != 19 || page == nil || page.Room.ID != "cabin" || page.Points[0].Preview == nil || page.Points[0].Preview.ID+"-local" != name {
				t.Fatalf("%s: wrong cabin countdown or door", name)
			}
		case "landing-approach", "terminal-approach":
			if s.Elapsed != expedition.ArrivalTick-1 || len(s.Exits()) != 0 {
				t.Fatalf("%s: early docking", name)
			}
		case "landing-docked", "terminal-docked":
			if door, ok := s.AtExit(); !ok || door.To+"-docked" != name || s.Elapsed != expedition.ArrivalTick {
				t.Fatalf("%s: wrong docking door", name)
			}
		case "fork":
			if door, ok := s.AtExit(); !ok || s.Map.ID != before || door.To != after || s.Visited["reedbank"] != (trip == "home") {
				t.Fatal("wrong approach")
			}
		case "crossed":
			if s.Map.ID != after || !s.UsedExit(before, after) || s.UsedExit(after, before) {
				t.Fatal("wrong crossing")
			}
		case "pier":
			if s.Map.ID != "landing" || !s.Visited["reedbank"] || !s.Visited["orchard"] {
				t.Fatal("incomplete circuit")
			}
		default:
			if s.Map.ID != name {
				t.Fatalf("at %s, expected %s", s.Map.ID, name)
			}
		}
	}
	held := map[string]bool{}
	tick := 0
	for _, event := range steps {
		switch {
		case event.Press != "":
			held[event.Press] = true
		case event.Release != "":
			delete(held, event.Release)
		case event.Snapshot != "":
			check(event.Snapshot)
		default:
			for range event.Advance {
				c := script.Commands[tick]
				tick++
				b := menu.Buttons{Toggle: held["gamepad:Back"], Left: c.Move < 0, Right: c.Move > 0, Up: c.Up, Confirm: c.Confirm, Cancel: c.Cancel}
				if held["gamepad:X"] {
					b.SettingsInput = settings.Input{Held: settings.X}
				}
				if m.Open || b.Toggle {
					player, patrols, elapsed := s.World.Player, slices.Clone(s.World.Monsters), s.Elapsed
					discovery := s.Discovery.CloneForTest()
					if _, play := r.Route(c, b, true); play || !reflect.DeepEqual(player, s.World.Player) || !slices.Equal(patrols, s.World.Monsters) ||
						!reflect.DeepEqual(discovery, s.Discovery) || elapsed != s.Elapsed {
						t.Fatalf("tick %d: map input changed the expedition", tick)
					}
					continue
				}
				cmd, play := r.Route(c, b, true)
				if !play || cmd.Attack || cmd.Skill || cmd.Restart {
					t.Fatalf("tick %d: expected a walk", tick)
				}
				s.Step(cmd)
				if s.World.Player.HP != 100 || s.World.Progress != (sim.Progress{}) {
					t.Fatalf("tick %d: expected full health at level 0 in %s", tick, s.Map.ID)
				}
			}
		}
	}
	if s.Map.ID != "terminal" || s.Quests.Status(expedition.ContractID) != quest.Available || m.Open {
		t.Fatal("expected to finish on the quay without a contract")
	}
}
