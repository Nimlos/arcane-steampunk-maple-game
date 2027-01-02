package main

import (
	"maps"
	"reflect"
	"strings"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestLocalMapControls(t *testing.T) {
	g := shortcutGame(t)
	s, m := g.route, g.gate.Menu
	// Walk into the plaza. Its west exit leads back to the station.
	s.World.Player.X = 576 * sim.Unit
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "plaza" {
		t.Fatal("expected plaza")
	}
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	g.journey = &expeditionArt{chart: chart}
	m.UseLocalMap(g.localPage)
	before, visited := s.World.Player, maps.Clone(s.Visited)
	press := func(b menu.Buttons) menu.AtlasState {
		t.Helper()
		for _, in := range []menu.Buttons{b, b, {}} {
			if _, play := g.gate.Route(sim.Command{Move: 1, Up: true}, in, true); play {
				t.Fatal("input reached the field")
			}
		}
		a, _ := m.Atlas()
		return a
	}
	enter := menu.Buttons{Confirm: true, Device: settings.Keyboard}
	accept := menu.Buttons{Confirm: true, Device: settings.Controller}
	find := menu.Buttons{SettingsInput: settings.Input{Held: settings.X}}
	press(menu.Buttons{Toggle: true})
	press(find)
	press(menu.Buttons{Right: true})
	if a := press(enter); a.Local != nil || a.Offset != 1 {
		t.Fatal("charted terminal opened before first visit")
	}
	press(find)
	if a := press(enter); a.Local == nil || a.Point != 0 || g.gate.Owner().Prompts[1].Glyph != "Enter" {
		t.Fatal("did not open plaza")
	}
	if a := press(accept); a.Offset != -1 || a.Point != 4 || g.gate.Owner().Prompts[1].Glyph != "A" {
		t.Fatal("expected return portal in station")
	}
	if a := press(menu.Buttons{Right: true}); a.Point != 0 {
		t.Fatal("point selection did not wrap once")
	}
	if a := press(accept); a.Point != 0 || a.Offset != -1 {
		t.Fatal("landmark travelled")
	}
	if a := press(menu.Buttons{Cancel: true}); a.Local != nil || a.Offset != -1 {
		t.Fatal("lost station selection")
	}
	press(accept)
	if a := press(find); a.Local != nil || a.Offset != 0 {
		t.Fatal("find me did not reset to plaza")
	}
	press(enter)
	press(menu.Buttons{PrevTab: true})
	if !m.JournalActive() {
		t.Fatal("expected journal")
	}
	if a := press(menu.Buttons{NextTab: true}); a.Local != nil || !m.MapActive() {
		t.Fatal("expected regional chart")
	}
	if s.Map.ID != "plaza" || !reflect.DeepEqual(before, s.World.Player) || !maps.Equal(visited, s.Visited) || s.StationDiscovered("terminal") || s.UsedExit("plaza", "station") {
		t.Fatal("local inspection changed the trip")
	}
}

func TestLocalMapsFit(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	c, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	for _, room := range s.Route() {
		s.Visited[room.ID] = true
	}
	s.Vein = true
	for i, stop := range c.Stops {
		room := s.Room(stop.ID)
		l := c.Browse(s.Discovery, s.Map.ID, "", i).Local(s, "")
		if l == nil || l.Room != room {
			t.Fatalf("missing %s", room.ID)
		}
		pins := localPins(l)
		for k, p := range l.Points {
			pt := pins[k]
			if pt.X < 23 || pt.X > 465 || pt.Y < 194 || pt.Y > 260 {
				t.Errorf("%s pin outside the diagram: %v", p.Name, pt)
			}
			for _, other := range pins[:k] {
				d := pt.Sub(other)
				if d.X*d.X+d.Y*d.Y < 23*23 {
					t.Errorf("%s pins overlap: %v", room.ID, pins)
				}
			}
			heading, note := localNote(s, room, p)
			for _, title := range []string{heading, p.Label()} {
				if !fonts.Fits(engineMetrics{}, title, 13, 130) {
					t.Errorf("long title %q", title)
				}
			}
			if len(fonts.Wrap(engineMetrics{}, note, 12, 124)) > 4 {
				t.Errorf("long note %q", note)
			}
		}
	}
}

func TestKeelwardMap(t *testing.T) {
	checkCityMap(t, expedition.Keelward, "Dry dock")
}

func TestVeyraMap(t *testing.T) {
	checkCityMap(t, expedition.Veyra, "Lift market")
}

func checkCityMap(t *testing.T, city, meeting string) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tu, city)
	if err != nil {
		t.Fatal(err)
	}
	c, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	m := menu.New(menu.Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(s.Quests)
	m.UseExpedition(func() *sim.World { return s.World })
	g := &game{route: s, gate: menu.NewRouter(m), journey: &expeditionArt{chart: c}}
	m.UseLocalMap(g.localPage)
	region := c.Browse(s.Discovery, s.Map.ID, "", 0)
	if stop := c.Stops[region.Selected]; stop.Camera != s.CameraX() || stop.Detail == s.Map.Name {
		t.Fatalf("expected the meeting place at the centre of town, got %s at %d", stop.Detail, stop.Camera)
	}
	press := func(b menu.Buttons) {
		g.gate.Route(sim.Command{}, b, true)
		g.gate.Route(sim.Command{}, menu.Buttons{}, true)
	}
	press(menu.Buttons{Toggle: true})
	for range 4 {
		press(menu.Buttons{NextTab: true})
	}
	press(menu.Buttons{Confirm: true})
	state, _ := m.Atlas()
	local, ok := state.Local.(*atlas.Local)
	if !ok || local.Points[state.Point].Label() != meeting || !local.Points[state.Point].Note.Panorama {
		t.Fatal("opening the map should show the meeting place")
	}
	for _, p := range local.Points {
		if p.Kind == atlas.Portal {
			continue
		}
		if !fonts.Fits(engineMetrics{}, p.Label(), 13, 130) || !fonts.Fits(engineMetrics{}, p.Note.Heading, 13, 130) ||
			len(fonts.Wrap(engineMetrics{}, p.Note.Detail, 12, 124)) > 4 {
			t.Errorf("local card does not fit: %s", p.Name)
		}
	}
	name, x, _, _ := s.Speaker()
	s.World.Player.X = x * sim.Unit
	local = region.Local(s, "")
	if p := local.Points[local.First()]; p.Kind != atlas.NPC || p.Label() != name {
		t.Fatalf("expected %s at x%d, got %+v", name, x, p)
	}
}

func TestLocalFerry(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, start := range []func(tuning.Tuning) (*expedition.Session, error){expedition.NewTerminal, expedition.NewLanding} {
		s, err := start(tu)
		if err != nil {
			t.Fatal(err)
		}
		dest, x := "landing", 576
		if s.Map.ID == "landing" {
			dest, x = "terminal", 128
		}
		s.World.Player.X = x * sim.Unit
		s.Step(sim.Command{Up: true})
		c, err := atlas.Load(s.Route())
		if err != nil {
			t.Fatal(err)
		}
		for _, stage := range []struct {
			tick int
			want string
		}{
			{0, "Departure in 3 s"},
			{expedition.CountdownTicks, "Docking in 10 s"},
			{expedition.ArrivalTick, "Docked"},
		} {
			s.Elapsed = stage.tick
			l := c.Browse(s.Discovery, s.Map.ID, "", 0).Local(s, dest)
			if l.Count() != 6 || l.Points[0].Preview.ID != dest || l.Points[0].Follow {
				t.Fatal("wrong cabin door")
			}
			_, note := localNote(s, l.Room, l.Points[0])
			if !strings.HasPrefix(note, stage.want) || s.Elapsed != stage.tick || s.Visited[dest] {
				t.Fatalf("tick %d note %q", stage.tick, note)
			}
		}
		s.Step(sim.Command{})
		s.World.Player.X = 48 * sim.Unit
		s.Step(sim.Command{Up: true})
		if s.Map.ID != dest {
			t.Fatal("disembarkation failed")
		}
		offset := -1
		if dest == "terminal" {
			offset = 1
		}
		l := c.Browse(s.Discovery, dest, "", offset).Local(s, dest)
		if l.Points[0].Preview.ID == dest || !l.Points[0].Follow {
			t.Fatal("boarding page didn't choose opposite shore")
		}
	}
}
