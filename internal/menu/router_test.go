package menu

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

func labels(o Owner) string {
	var s []string
	for _, p := range o.Prompts {
		s = append(s, p.Glyph+" "+p.Label)
	}
	return strings.Join(s, "|")
}

type rig struct {
	t         *testing.T
	r         *Router
	connected bool
	steps     int
	leaked    []sim.Command
}

func newRig(t *testing.T) *rig {
	return &rig{t: t, r: NewRouter(New(Fixture())), connected: true}
}

// tick routes one tick and counts world steps and any nonzero command that
// reaches the world while the menu or a hold owns the input.
func (g *rig) tick(c sim.Command, b Buttons) {
	g.t.Helper()
	out, play := g.r.Route(c, b, g.connected)
	if play {
		g.steps++
	}
	if !play && out != (sim.Command{}) {
		g.t.Fatalf("paused tick returned %+v", out)
	}
	if play && g.r.Owner().Kind != OwnerGame {
		g.t.Fatalf("world stepped under owner %v", g.r.Owner().Kind)
	}
	if play && g.r.Menu.Open {
		g.leaked = append(g.leaked, out)
	}
}

func (g *rig) tap(c sim.Command, b Buttons) {
	g.tick(c, b)
	g.tick(sim.Command{}, Buttons{})
}

var pad = settings.Controller

func TestTabModalFocusReturnAndPrompts(t *testing.T) {
	g := newRig(t)
	if o := g.r.Owner(); o.Kind != OwnerGame || labels(o) != "Back Menu" {
		t.Fatalf("game owner %v %q", o.Kind, labels(o))
	}
	g.tap(sim.Command{}, Buttons{Toggle: true, Device: pad})
	g.tap(sim.Command{}, Buttons{NextTab: true})
	g.tap(sim.Command{}, Buttons{NextTab: true}) // off Settings-adjacent tabs
	o := g.r.Owner()
	if o.Kind != OwnerTab || labels(o) != "B Close|A Select|L/R Tab" {
		t.Fatalf("tab owner %v %q", o.Kind, labels(o))
	}
	g.tap(sim.Command{}, Buttons{Confirm: true})
	g.tap(sim.Command{}, Buttons{Down: true})
	if g.r.Owner().Kind != OwnerTab || g.r.Menu.Focus != List {
		t.Fatal("did not enter list")
	}
	row := g.r.Menu.FocusNow().Row
	g.tap(sim.Command{}, Buttons{Confirm: true})
	o = g.r.Owner()
	if o.Kind != OwnerModal || o.Return != returnName(Focus{List, row}) || labels(o) != "B Close|A Choose" {
		t.Fatalf("modal owner %v return %q %q", o.Kind, o.Return, labels(o))
	}
	// Keyboard labels change, positions stay.
	g.tick(sim.Command{}, Buttons{Device: settings.Keyboard})
	if labels(g.r.Owner()) != "Esc Close|Enter Choose" {
		t.Fatalf("keyboard prompts %q", labels(g.r.Owner()))
	}
	g.tap(sim.Command{}, Buttons{Cancel: true})
	if g.r.Owner().Kind != OwnerTab || g.r.Menu.Focus != List || g.r.Menu.FocusNow().Row != row {
		t.Fatal("focus did not return to the opening row")
	}
	if g.steps != 0 {
		t.Fatalf("world stepped %d ticks while the menu was open", g.steps)
	}
}

func openSettings(g *rig) {
	g.tap(sim.Command{}, Buttons{Toggle: true, Device: pad})
	g.tap(sim.Command{}, Buttons{PrevTab: true, Device: pad})
	if !g.r.Menu.SettingsActive() {
		g.t.Fatal("settings not active")
	}
}

func TestDirtyExitModalOwnsInputAndReturnsFocus(t *testing.T) {
	g := newRig(t)
	openSettings(g)
	if g.r.Owner().Kind != OwnerSettings {
		t.Fatal("settings owner")
	}
	g.tap(sim.Command{}, Buttons{Left: true})
	if !g.r.Menu.Settings.M.Dirty() {
		t.Fatal("edit did not dirty the draft")
	}
	focus := g.r.Menu.Settings.FocusID()
	g.tap(sim.Command{}, Buttons{NextTab: true})
	o := g.r.Owner()
	if o.Kind != OwnerSettingsModal || o.Return != focus || len(o.Prompts) != 2 || o.Prompts[0].Label != "Keep editing" {
		t.Fatalf("dirty exit owner %v return %q %q", o.Kind, o.Return, labels(o))
	}
	tab := g.r.Menu.Tab
	g.tap(sim.Command{}, Buttons{Cancel: true}) // Keep editing
	if g.r.Owner().Kind != OwnerSettings || g.r.Menu.Tab != tab || !g.r.Menu.Settings.M.Dirty() || g.r.Menu.Settings.FocusID() != focus {
		t.Fatal("keep editing lost the draft or focus")
	}
	if g.steps != 0 {
		t.Fatal("world stepped under settings")
	}
}

func TestReconnectHoldsUntilNeutralAndLeaksNothing(t *testing.T) {
	g := newRig(t)
	openSettings(g)
	g.tap(sim.Command{}, Buttons{Left: true})
	draft := g.r.Menu.Settings.M.Dirty()
	g.connected = false
	// Player keeps hammering while the pad is gone.
	g.tick(sim.Command{Jump: true, Attack: true}, Buttons{Confirm: true})
	o := g.r.Owner()
	if o.Kind != OwnerReconnect || !strings.Contains(labels(o), "Reconnect") {
		t.Fatalf("reconnect owner %v %q", o.Kind, labels(o))
	}
	g.connected = true
	g.tick(sim.Command{Jump: true}, Buttons{Confirm: true}) // still held
	if g.r.Owner().Kind != OwnerReconnect {
		t.Fatal("hold ended with a button down")
	}
	g.tick(sim.Command{}, Buttons{})
	if g.r.Owner().Kind != OwnerSettings || g.r.Menu.Settings.M.Dirty() != draft {
		t.Fatal("did not return to Settings with its draft")
	}
	g.tick(sim.Command{}, Buttons{Confirm: true}) // first press after: latched as a fresh press is fine, but must not leave
	if g.steps != 0 {
		t.Fatal("world stepped")
	}
}

func TestPausedSimAndNeutralReleaseBlockLeaks(t *testing.T) {
	g := newRig(t)
	w := sim.Command{Jump: true, Attack: true, Move: 1}
	// Menu opens while jump and attack are held, and they stay held through close.
	g.tick(w, Buttons{Toggle: true, Device: pad})
	g.tick(w, Buttons{})
	g.tick(w, Buttons{Toggle: true})
	if g.steps != 0 {
		t.Fatalf("world stepped %d ticks while the menu was open or closing", g.steps)
	}
	// Held buttons stay hidden from the world until released.
	for i := 0; i < 5; i++ {
		out, play := g.r.Route(w, Buttons{}, true)
		if !play || out != (sim.Command{}) {
			t.Fatalf("leaked %+v", out)
		}
	}
	var out sim.Command
	var play bool
	// Disconnect with the menu closed and a button held: world pauses, and
	// reconnect with the jump still held does not resume or jump.
	g.connected = false
	_, play = g.r.Route(sim.Command{Jump: true}, Buttons{}, false)
	if play {
		t.Fatal("world stepped while the controller was gone")
	}
	_, play = g.r.Route(sim.Command{Jump: true}, Buttons{}, true)
	if play {
		t.Fatal("world resumed with jump held")
	}
	out, play = g.r.Route(sim.Command{}, Buttons{}, true)
	if !play || out != (sim.Command{}) {
		t.Fatalf("not neutral after release: %v %+v", play, out)
	}
	if out, play = g.r.Route(sim.Command{Jump: true}, Buttons{}, true); !play || !out.Jump {
		t.Fatal("a fresh jump after the release must reach the world")
	}
	// Room switches ride on the world step: none happen while paused.
	for _, c := range g.leaked {
		if c != (sim.Command{}) {
			t.Fatalf("leak %+v", c)
		}
	}
}
