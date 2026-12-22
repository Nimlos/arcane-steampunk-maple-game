package menu

import (
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func TestExpeditionMapControls(t *testing.T) {
	m := New(Fixture())
	m.Tab = 4
	m.Open = true
	if m.MapActive() {
		t.Fatal("the ordinary menu must keep its sample map")
	}
	m.UseLiveJournal(quest.New(nil))
	r := NewRouter(m)
	press := func(b Buttons) {
		t.Helper()
		if _, play := r.Route(sim.Command{}, b, true); play {
			t.Fatal("map input advanced the game")
		}
	}
	move := Buttons{Right: true, Device: settings.Keyboard}
	press(move)
	press(move)
	a, p := m.Atlas()
	if !m.MapActive() || p != settings.Keyboard || a.Offset != 1 || len(r.Owner().Prompts) != 5 {
		t.Fatal("held Right moved twice or wrong device")
	}
	r.Route(sim.Command{}, Buttons{}, false)
	press(Buttons{Left: true})
	if held, _ := m.Atlas(); held != a || !r.Holding() {
		t.Fatal("reconnect changed the chart")
	}
	press(Buttons{})
	press(Buttons{Confirm: true, Device: settings.Controller})
	if a, p := m.Atlas(); a.Offset != 0 || p != settings.Controller || m.Modal != nil {
		t.Fatal("find me should only centre the chart")
	}
	press(Buttons{Left: true})
	press(Buttons{PrevTab: true})
	if !m.JournalActive() {
		t.Fatal("left shoulder did not return to journal")
	}
	press(Buttons{NextTab: true})
	if a, _ := m.Atlas(); !m.MapActive() || a.Offset != 0 {
		t.Fatal("returning to chart must start on current area")
	}
	press(Buttons{NextTab: true})
	press(Buttons{})
	press(Buttons{NextTab: true})
	if m.Tab != 5 {
		t.Fatal("right shoulder did not open professions")
	}
	press(Buttons{PrevTab: true})
	press(Buttons{Cancel: true})
	if !m.Open || m.Tab != 0 {
		t.Fatal("back should return to Character")
	}
}
