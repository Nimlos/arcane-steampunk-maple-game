package menu

import (
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func TestTripHUDPreferences(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	j := quest.ReviewSample()
	if err := j.Track("ferry", 1); err != nil {
		t.Fatal(err)
	}
	m.UseLiveJournal(j)
	slots := j.Tracker()
	check := func(minimap, tracker bool, effects int) {
		t.Helper()
		if m.MinimapVisible() != minimap || m.TrackerVisible() != tracker || m.SelfEffects() != effects {
			t.Fatalf("got minimap %t tracker %t effects %d, want %t %t %d", m.MinimapVisible(), m.TrackerVisible(), m.SelfEffects(), minimap, tracker, effects)
		}
		if j.Tracker() != slots || j.Progress("ferry") != 1 || !m.MapMotion() || m.StationSound() || m.Settings != nil {
			t.Fatal("HUD toggles changed the Journal, route map, audio or standalone study")
		}
	}
	left := Buttons{ZL: true}
	right := Buttons{SettingsInput: settings.Input{Held: settings.ZR}}
	check(true, true, 100)
	tap(m, Buttons{Toggle: true})
	// A trigger that was down when arriving from Character needs a fresh press.
	m.Step(Buttons{PrevTab: true, ZL: true})
	tap(m, left)
	check(true, true, 100)
	m.Step(left)
	tap(m, left)
	check(false, true, 100)
	tap(m, Buttons{Confirm: true})
	check(false, false, 100)
	tap(m, left)
	check(true, false, 100)
	for _, want := range []int{50, 0, 100, 50} {
		m.Step(right)
		tap(m, right)
		check(true, false, want)
	}
	tap(m, left)
	tap(m, Buttons{Toggle: true})
	if m.Open {
		t.Fatal("failed to resume")
	}
	m.UseLiveJournal(quest.New(nil))
	tap(m, Buttons{Toggle: true})
	check(false, false, 50)
	tap(m, Buttons{Cancel: true})
	if !m.CharacterActive() {
		t.Fatal("cancel did not return to Character")
	}
	m.Tab = 6
	tap(m, left)
	tap(m, right)
	check(false, false, 50)
}

func TestTripSettingsOwnerPrompts(t *testing.T) {
	m := New(Fixture())
	m.UseLiveJournal(quest.New(nil))
	m.Open, m.Tab = true, 7
	r := NewRouter(m)
	for _, tc := range []struct {
		profile *settings.Profile
		want    string
	}{
		{settings.Keyboard, "Esc Character|Q/E Tabs|Tab Close|Enter Tracker|X Map motion|Y Station|C Minimap|Space Your effects|Left/Right Music|Down/Up SFX"},
		{settings.Controller, "B Character|L/R Tabs|Back Close|A Tracker|X Map motion|Y Station|ZL Minimap|ZR Your effects|Left/Right Music|Down/Up SFX"},
	} {
		r.Route(sim.Command{}, Buttons{Device: tc.profile}, true)
		if got := labels(r.Owner()); got != tc.want {
			t.Errorf("%s prompts %q, want %q", tc.profile.Name, got, tc.want)
		}
	}
}

func TestTripHUDReconnectAndRelease(t *testing.T) {
	m := New(Fixture())
	m.UseLiveJournal(quest.New(nil))
	m.Open, m.Tab = true, 7
	r := NewRouter(m)
	for _, tc := range []struct {
		b Buttons
		c sim.Command
	}{
		{Buttons{ZL: true}, sim.Command{ZL: true}},
		{Buttons{SettingsInput: settings.Input{Held: settings.ZR}}, sim.Command{ZR: true}},
		{Buttons{SettingsInput: settings.Input{Held: settings.ZR}}, sim.Command{Jump: true}},
	} {
		show, effects := m.MinimapVisible(), m.SelfEffects()
		r.Route(sim.Command{}, Buttons{}, false)
		r.Route(tc.c, tc.b, true)
		if !r.Holding() || m.MinimapVisible() != show || m.SelfEffects() != effects {
			t.Fatal("input leaked through a reconnect hold")
		}
		r.Route(sim.Command{}, Buttons{}, true)
		r.Route(tc.c, tc.b, true)
		if r.Holding() || (m.MinimapVisible() == show && m.SelfEffects() == effects) {
			t.Fatal("fresh press after reconnect did not register")
		}
		close := tc.b
		close.Toggle = true
		if _, play := r.Route(tc.c, close, true); play || m.Open {
			t.Fatal("trip settings did not consume the closing tick")
		}
		if c, play := r.Route(tc.c, tc.b, true); !play || c != (sim.Command{}) {
			t.Fatalf("held control leaked into gameplay: %+v", c)
		}
		r.Route(sim.Command{}, Buttons{}, true)
		if c, play := r.Route(tc.c, tc.b, true); !play || c != tc.c {
			t.Fatalf("fresh gameplay control suppressed: %+v", c)
		}
		r.Route(sim.Command{}, Buttons{Toggle: true}, true)
		r.Route(sim.Command{}, Buttons{}, true)
	}
}
