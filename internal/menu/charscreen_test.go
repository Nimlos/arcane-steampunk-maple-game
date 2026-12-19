package menu

import (
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

// Criterion 5: the draft survives a disconnect, held buttons do nothing until
// released, and a button held through a close never reaches the world.
func TestCharacterReconnectAndHeldRelease(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	r := NewRouter(m)
	step := func(b Buttons, connected bool) (sim.Command, bool) {
		c, ok := r.Route(sim.Command{Attack: b.SettingsInput.Held&settings.X != 0, Cancel: b.Cancel}, b, connected)
		r.Route(sim.Command{}, Buttons{}, connected)
		return c, ok
	}
	x := Buttons{SettingsInput: settings.Input{Held: settings.X}}
	step(Buttons{Toggle: true}, true)
	step(x, true)
	step(Buttons{Right: true}, true)
	step(Buttons{}, false)
	r.Route(sim.Command{}, Buttons{Confirm: true}, true)
	r.Route(sim.Command{}, Buttons{Confirm: true}, true)
	if m.Char.Delta[0] != 1 || m.Char.Base[0] != 12 || !m.Char.Editing {
		t.Fatalf("held button after reconnect acted: %+v", *m.Char)
	}
	r.Route(sim.Command{}, Buttons{}, true)
	step(Buttons{Confirm: true}, true)
	if m.Char.Base[0] != 13 {
		t.Fatal("a fresh press applies")
	}
	step(Buttons{Cancel: true}, true)
	// B closes from the equipment view and stays hidden while held.
	r.Route(sim.Command{Cancel: true}, Buttons{Cancel: true}, true)
	c, ok := r.Route(sim.Command{Cancel: true}, Buttons{Cancel: true}, true)
	if m.Open || !ok || c.Cancel {
		t.Errorf("held B leaked: open %v step %v %+v", m.Open, ok, c)
	}
}

// Criterion 5: tab changes leave a clean screen for the other tabs, and
// Settings is reached as before.
func TestCharacterLeavesToOtherTabs(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	tap := func(b Buttons) { m.Step(b); m.Step(Buttons{}) }
	tap(Buttons{Toggle: true})
	tap(Buttons{NextTab: true})
	if m.Tab != 1 || m.CharacterActive() {
		t.Fatalf("tab %d", m.Tab)
	}
	tap(Buttons{PrevTab: true})
	tap(Buttons{PrevTab: true})
	if !m.SettingsActive() {
		t.Fatal("LB from Character must reach Settings")
	}
}

// Criterion 3, through the two Effects snapshots: hud-camera-limits shows the
// list before any time passes, and hud-contact shows it after F6 passes 10 s,
// with Dented armour (8 s) expired and the other timers moved.
func TestEffectExpiryScenarios(t *testing.T) {
	_, s := replayScenario(t, "hud-camera-limits")
	before := s["character-effects-before-expiry"].Char
	_, s = replayScenario(t, "hud-contact")
	after := s["character-effect-expired"].Char
	if before == nil || after == nil || !before.Effects || !after.Effects {
		t.Fatal("both snapshots must show the Effects list")
	}
	left := func(c *charscreen.State) map[string]int {
		m := map[string]int{}
		for _, e := range c.Entries {
			m[e.Name] = e.Seconds
		}
		return m
	}
	b, a := left(before), left(after)
	if len(b) != 7 || b["Dented armour"] != 8 || b["Steady hand"] != 840 {
		t.Errorf("before expiry: %v", b)
	}
	if _, ok := a["Dented armour"]; ok || len(a) != 6 || a["Steady hand"] != 830 {
		t.Errorf("after expiry: %v", a)
	}
}
