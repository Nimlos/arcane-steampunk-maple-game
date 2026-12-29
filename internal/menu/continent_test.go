package menu

import (
	"maps"
	"testing"

	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

func TestWorldMapThroughProfile(t *testing.T) {
	c, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	s, m := routeSkills(t, expedition.NewReedbank)
	m.UseWorldMap(c)
	r := NewRouter(m)
	before, visited := s.Map, maps.Clone(s.Visited)
	press := func(b Buttons) AtlasState {
		t.Helper()
		for _, input := range []Buttons{b, b, {}} {
			if _, play := r.Route(sim.Command{Move: 1, Attack: true}, input, true); play {
				t.Fatal("atlas leaked input to gameplay")
			}
		}
		a, _ := m.Atlas()
		return a
	}
	back := Buttons{Cancel: true, Device: settings.Keyboard}
	accept := Buttons{Confirm: true, Device: settings.Controller}
	right := Buttons{Right: true}
	search := Buttons{SettingsInput: settings.Input{Held: settings.X}}
	press(Buttons{Toggle: true})
	press(Buttons{PrevTab: true})
	press(search) // Map motion off
	press(back)
	if a := press(search); !m.MapActive() || a.World != nil {
		t.Fatal("expected live Glasswater chart")
	}
	press(right)
	a := press(back)
	if a.World != c || a.Region != c.Home || a.Inspect || a.Tick != 0 || r.Owner().Prompts[1].Glyph != "Enter" {
		t.Fatalf("world selection or device: %+v", a)
	}
	r.Route(sim.Command{}, Buttons{}, false)
	r.Route(sim.Command{}, accept, true)
	if held, _ := m.Atlas(); !r.Holding() || held != a || r.Owner().Kind != OwnerReconnect {
		t.Fatal("reconnect changed world focus")
	}
	r.Route(sim.Command{}, Buttons{}, true)
	if a := press(accept); !a.opensRoute() || r.Owner().Prompts[1].Glyph != "A" {
		t.Fatal("held inspect opened route or wrong prompt")
	}
	if a := press(right); !a.Inspect || a.Site != 1 {
		t.Fatal("delta town missing")
	}
	if a := press(accept); !a.Inspect || a.Site != 1 {
		t.Fatal("town opened playable route")
	}
	press(right)
	if a := press(accept); a.World != nil || a.Offset != 1 {
		t.Fatal("Caelbridge lost chart focus")
	}
	press(back)
	if a := press(Buttons{Left: true}); a.Region == c.Home {
		t.Fatal("no directional move")
	}
	if a := press(accept); !a.Inspect || a.Tick != 0 {
		t.Fatal("region or reduced motion lost")
	}
	if a := press(search); a != (AtlasState{}) || !m.MapActive() {
		t.Fatal("find me did not restore live stop")
	}
	press(back)
	press(accept)
	press(back)
	press(back)
	if !m.CharacterActive() {
		t.Fatal("expected Character")
	}
	press(search)
	press(back)
	press(Buttons{PrevTab: true})
	if !m.JournalActive() {
		t.Fatal("shoulder did not leave world")
	}
	if a := press(Buttons{NextTab: true}); !m.MapActive() || a.World != nil {
		t.Fatal("expected live chart on return")
	}
	press(back)
	held := sim.Command{Move: 1, Attack: true}
	if _, play := r.Route(held, Buttons{Toggle: true}, true); play {
		t.Fatal("close stepped the game")
	}
	if cmd, play := r.Route(held, Buttons{}, true); !play || cmd != (sim.Command{}) {
		t.Fatal("input held over close escaped into gameplay")
	}
	if m.Open || before != s.Map || !maps.Equal(visited, s.Visited) || s.Vein || s.StationDiscovered("terminal") {
		t.Fatal("browsing changed the trip or close failed")
	}
}
