package expedition_test

import (
	"maps"
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

// Pause on the orchard shortcut after walking the long way. Both rooms
// are familiar, but the traveller has never taken this path between them.
func TestLoopMapDiscovery(t *testing.T) {
	s := expedition.NewLoopForTest(t)
	expedition.LoopLegForTest(t, s, "outward.json", "orchard")
	expedition.LoopLegForTest(t, s, "loop/home.json", "door")
	door, ok := s.AtExit()
	if !ok || door.To != "landing" || s.Map.ID != "orchard" || !s.Visited["landing"] {
		t.Fatal("expected to be at the orchard shortcut after visiting Landing")
	}
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	browse := func(offset int) atlas.View {
		return chart.Browse(s.Discovery, s.Map.ID, "", offset)
	}
	shortcut := func() bool {
		for _, link := range browse(0).Links {
			a, b := chart.Stops[link.From].ID, chart.Stops[link.To].ID
			if a == "landing" && b == "orchard" || a == "orchard" && b == "landing" {
				return true
			}
		}
		return false
	}
	if shortcut() {
		t.Fatal("visiting both endpoints charted an unused path")
	}

	m := menu.New(menu.Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(s.Quests)
	m.UseExpedition(func() *sim.World { return s.World })
	m.UseLocalMap(func(offset int, from string) menu.LocalPage {
		if page := browse(offset).Local(s, from); page != nil {
			return page
		}
		return nil
	})
	router := menu.NewRouter(m)
	press := func(button menu.Buttons) menu.AtlasState {
		t.Helper()
		for _, input := range []menu.Buttons{button, {}} {
			if _, play := router.Route(sim.Command{}, input, true); play {
				t.Fatal("map input advanced the field")
			}
		}
		state, _ := m.Atlas()
		return state
	}
	player, patrols := s.World.Player, slices.Clone(s.World.Monsters)
	visited := maps.Clone(s.Visited)
	press(menu.Buttons{Toggle: true})
	press(menu.Buttons{SettingsInput: settings.Input{Held: settings.X}})
	confirm := menu.Buttons{Confirm: true}
	state := press(confirm)
	page, ok := state.Local.(*atlas.Local)
	if !ok || page.Room != s.Map {
		t.Fatal("missing orchard map")
	}
	index := slices.IndexFunc(page.Points, func(p atlas.Point) bool {
		return p.Kind == atlas.Portal && p.X == door.X
	})
	if index < 0 || page.Points[index].Preview != nil || page.Points[index].Follow {
		t.Fatal("expected a visible entrance with no destination preview")
	}
	for range index {
		press(menu.Buttons{Right: true})
	}
	if state := press(confirm); state.Local != page || state.Point != index {
		t.Fatal("followed the unused route through Local")
	}
	if !reflect.DeepEqual(player, s.World.Player) || !slices.Equal(patrols, s.World.Monsters) ||
		!maps.Equal(visited, s.Visited) || shortcut() {
		t.Fatal("browsing changed the traveller, patrol or chart")
	}

	// Closing on held Up must consume it. Only a fresh press can cross.
	up := sim.Command{Up: true}
	if _, play := router.Route(up, menu.Buttons{Toggle: true, Up: true}, true); play {
		t.Fatal("closing the map stepped the world")
	}
	for i, input := range []sim.Command{up, {}, up} {
		cmd, play := router.Route(input, menu.Buttons{Up: input.Up}, true)
		if !play {
			t.Fatal("field did not resume")
		}
		s.Step(cmd)
		if i < 2 && (s.Map.ID != "orchard" || shortcut()) {
			t.Fatal("held Up crossed the shortcut")
		}
	}
	if s.Map.ID != "landing" || !shortcut() || s.UsedExit("landing", "orchard") {
		t.Fatal("expected one crossing from orchard to landing")
	}
	local := browse(0).Local(s, "orchard")
	if local == nil {
		t.Fatal("missing Landing map")
	}
	p := local.Points[local.Focus]
	if !p.Follow || p.Preview == nil || p.Preview.ID != "orchard" {
		t.Fatal("newly travelled path missing on the local map")
	}
}

// Both east doors are uncharted when the ferry docks. A contract may
// identify the orchard on the chart without identifying its entrance.
func TestLoopLocalExits(t *testing.T) {
	for _, secret := range []bool{false, true} {
		s := expedition.NewLoopForTest(t)
		landing, orchard := s.Room("landing"), s.Room("orchard")
		for i, door := range orchard.Exits {
			if door.To == "landing" {
				orchard.Exits[i].Secret = secret
			}
		}
		slices.Reverse(landing.Exits)
		slices.Reverse(orchard.Exits)
		chart, err := atlas.Load(s.Route())
		if err != nil {
			t.Fatal(err)
		}
		expedition.LoopLegForTest(t, s, "outward.json", "landing")
		browse := func(offset int) atlas.View {
			return chart.Browse(s.Discovery, s.Map.ID, "orchard", offset)
		}
		doors := func(page *atlas.Local) []atlas.Point {
			t.Helper()
			if page == nil {
				t.Fatal("missing local map")
			}
			var exits []atlas.Point
			for _, p := range page.Points {
				if p.Kind == atlas.Portal {
					exits = append(exits, p)
				}
			}
			return exits
		}
		pier := doors(browse(0).Local(s, ""))
		if len(pier) != 3 || pier[0].Preview == nil || pier[0].Preview.ID != "cabin" {
			t.Fatalf("expected the ferry and two east exits: %+v", pier)
		}
		for i, want := range []string{"East exit 1", "East exit 2"} {
			p := pier[i+1]
			if p.Label() != want || p.Preview != nil || p.Follow {
				t.Fatalf("uncharted door %d: %+v", i, p)
			}
		}
		if target := browse(2); target.Hunt != nil || target.Local(s, "") != nil || chart.Stops[target.Selected].ID != "orchard" {
			t.Fatal("tracked orchard should be selectable without revealing its contents")
		}

		expedition.LoopLegForTest(t, s, "loop/reverse.json", "crossed")
		page := browse(0).Local(s, "landing")
		paths := doors(page)
		if !s.Travelled("landing", "orchard") || len(paths) == 0 || paths[0].Label() != "West exit" {
			t.Fatal("lost the crossed link or exposed the unused west path")
		}
		if secret {
			if len(paths) != 2 || paths[1].Label() != "East exit" || paths[1].Preview != nil {
				t.Fatalf("secret return affected the remaining exit: %+v", paths)
			}
			continue
		}
		if len(paths) != 3 || !paths[1].Follow || paths[1].Preview == nil || paths[1].Preview.ID != "landing" || paths[2].Label() != "East exit 2" {
			t.Fatalf("known door renumbered its neighbour: %+v", paths)
		}
		offset, from, ok := page.Portal(page.First())
		if !ok || from != "orchard" || offset == 0 {
			t.Fatal("return entrance did not get focus")
		}
		remote := browse(offset).Local(s, from)
		pier = doors(remote)
		if remote.Room != landing || len(pier) != 3 || !pier[1].Follow || pier[2].Label() != "East exit 2" || s.Map != orchard {
			t.Fatalf("wrong remote door order or browsing moved the traveller: %+v", pier)
		}
	}
}
