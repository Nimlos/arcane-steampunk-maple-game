package main

import (
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func shortcutGame(t *testing.T) *game {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	if err := s.Quests.Accept(expedition.ContractID); err != nil {
		t.Fatal(err)
	}
	if err := s.Quests.Track(expedition.ContractID, 2); err != nil {
		t.Fatal(err)
	}
	m := menu.New(menu.Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(s.Quests)
	m.UseExpedition(func() *sim.World { return s.World })
	return &game{route: s, gate: menu.NewRouter(m)}
}

// As in Update, read held buttons before the gate and act only once it
// has assigned control. Return the command and whether the world steps.
func shortcutTick(g *game, c sim.Command, b menu.Buttons, number int, connected bool) (sim.Command, bool) {
	if !g.prepareJournal(c, &b, sealKeys{pressed: number, held: number != 0}) {
		return sim.Command{}, false
	}
	c, play := g.gate.Route(c, b, connected)
	if g.openTrackedQuest(c, b, play) {
		return sim.Command{}, false
	}
	return c, play
}

func TestTrackedQuestSeals(t *testing.T) {
	g := shortcutGame(t)
	m, j := g.gate.Menu, quest.ReviewSample()
	g.route.Quests = j
	m.UseLiveJournal(j)
	ids := [quest.Slots]string{"ferry", "survey", "lantern"}
	for slot, id := range ids {
		if err := j.Track(id, slot); err != nil {
			t.Fatal(err)
		}
	}
	for i, id := range ids {
		_, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, i+1, true)
		_, device := m.Atlas()
		if play || !m.JournalActive() || device != settings.Keyboard || m.Focus != menu.List ||
			j.Flat(quest.Active)[m.FocusNow().Row].ID != id {
			t.Fatalf("key %d did not open %s", i+1, id)
		}
		// Escape returns to the opening seal, even when another number
		// is pressed on the same tick.
		if _, play := shortcutTick(g, sim.Command{Cancel: true}, menu.Buttons{Cancel: true}, 1, true); play || m.Open || g.shortcut.focused(j) != i {
			t.Fatalf("escape lost slot %d", i)
		}
	}
	if err := j.Untrack(2); err != nil {
		t.Fatal(err)
	}
	if g.shortcut.focused(j) != 0 {
		t.Fatal("focus did not return to first occupied slot")
	}
	if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 3, true); !play || m.Open {
		t.Fatal("untracked slot opened")
	}
	if err := j.Track("ferry", 2); err != nil {
		t.Fatal(err)
	}
	shortcutTick(g, sim.Command{}, menu.Buttons{Down: true}, 0, true)
	if !m.JournalActive() || j.Flat(quest.Active)[m.FocusNow().Row].ID != "survey" {
		t.Fatal("Down missed first occupied slot")
	}
	for range menu.RepeatDelay + 3 {
		shortcutTick(g, sim.Command{}, menu.Buttons{Down: true}, 0, true)
	}
	if j.Flat(quest.Active)[m.FocusNow().Row].ID != "survey" {
		t.Fatal("held opener scrolled the list")
	}
	// Reassign the contract in the Journal, leaving another seal above it.
	if err := j.Track("ferry", 0); err != nil {
		t.Fatal(err)
	}
	if err := j.Track("survey", 2); err != nil {
		t.Fatal(err)
	}
	shortcutTick(g, sim.Command{Cancel: true}, menu.Buttons{Cancel: true, Down: true}, 0, true)
	if m.Open || g.shortcut.focused(j) != 2 {
		t.Fatal("focus did not follow the reassigned contract")
	}
	if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{Down: true}, 0, true); !play || m.Open {
		t.Fatal("held Down reopened the Journal after Escape")
	}
}

func TestTrackedQuestController(t *testing.T) {
	g := shortcutGame(t)
	m := g.gate.Menu
	pad := func(mask uint32, connected bool) (sim.Command, bool) {
		var c sim.Command
		var b menu.Buttons
		padApply(licpad.Sample{Buttons: mask, X: 2048, Y: 2048}, &c, &b, false)
		return shortcutTick(g, c, b, 0, connected)
	}
	const down = licpad.ButtonDown
	if _, play := pad(down, true); play || !m.JournalActive() || g.shortcut.focused(g.route.Quests) != 2 {
		t.Fatal("Down missed the only tracked quest in slot 3")
	}
	// A reconnect must wait for neutral even when the original Down
	// press would normally be hidden to prevent list repeats.
	pad(0, false)
	pad(down, true)
	if !g.gate.Holding() || !m.JournalActive() {
		t.Fatal("reconnected without releasing Down")
	}
	pad(0, true)
	const held = down | licpad.ButtonRight | licpad.ButtonBottom | licpad.ButtonLeftFace
	if _, play := pad(held, true); play || m.Open {
		t.Fatal("B did not return directly to the HUD")
	}
	if c, play := pad(held, true); !play || c != (sim.Command{}) || m.Open {
		t.Fatalf("held controls leaked after close: %+v", c)
	}
	pad(0, true)
	pad(0, false)
	pad(down, true)
	if !g.gate.Holding() || m.Open {
		t.Fatal("Down opened a journal while reconnecting")
	}
	pad(0, true)
	if _, play := pad(down, true); play || !m.JournalActive() {
		t.Fatal("fresh press after reconnect failed")
	}
}

func TestTrackedQuestGuards(t *testing.T) {
	g := shortcutGame(t)
	m, s := g.gate.Menu, g.route
	tick := func(c sim.Command, b menu.Buttons, number int) bool {
		_, play := shortcutTick(g, c, b, number, true)
		return play
	}
	down := menu.Buttons{Down: true}
	for _, c := range []sim.Command{{Jump: true}, {Up: true}, {Move: 1}, {Attack: true}, {Restart: true}} {
		if !tick(c, down, 0) || m.Open || !tick(sim.Command{}, down, 0) {
			t.Fatalf("Down stole action %+v or opened when held", c)
		}
		tick(sim.Command{}, menu.Buttons{}, 0)
	}
	s.Dialogue = &expedition.Dialogue{}
	if !tick(sim.Command{}, down, 3) || m.Open {
		t.Fatal("opened over dialogue")
	}
	s.Dialogue = nil
	s.World.Choice.Open = true
	if !tick(sim.Command{}, menu.Buttons{}, 3) || m.Open {
		t.Fatal("opened over skill choice")
	}
	s.World.Choice.Open = false
	if tick(sim.Command{}, menu.Buttons{Toggle: true}, 3) || !m.CharacterActive() {
		t.Fatal("stole menu opening tick")
	}
	m.Tab = 7
	tick(sim.Command{}, menu.Buttons{Confirm: true}, 0)
	tick(sim.Command{}, menu.Buttons{Toggle: true}, 0)
	if m.TrackerVisible() || !tick(sim.Command{}, down, 3) || m.Open {
		t.Fatal("hidden tracker took input")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	m.UseLiveJournal(s.Quests)
	if g.shortcut.focused(s.Quests) != -1 {
		t.Fatal("restart retained a tracked slot")
	}
}

func TestTrackedQuestResume(t *testing.T) {
	for _, pause := range []string{"reconnect", "help"} {
		t.Run(pause, func(t *testing.T) {
			g := shortcutGame(t)
			if pause == "reconnect" {
				shortcutTick(g, sim.Command{}, menu.Buttons{}, 0, false)
			} else {
				g.helpHeld = true
			}
			_, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 3, true)
			if play || g.gate.Menu.Open || !(g.gate.Holding() || g.helpHeld) {
				t.Fatal("first press opened the Journal or resumed play")
			}
			// A held key has no further press edge. It still blocks release.
			if g.prepareJournal(sim.Command{}, &menu.Buttons{}, sealKeys{held: true}) {
				t.Fatal("held number allowed routing")
			}
			if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 0, true); !play || g.gate.Holding() || g.helpHeld || g.gate.Menu.Open {
				t.Fatal("neutral release did not resume play")
			}
			if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 3, true); play || !g.gate.Menu.JournalActive() {
				t.Fatal("fresh number press failed")
			}
		})
	}
}

func TestTrackedQuestHelpFocus(t *testing.T) {
	g := shortcutGame(t)
	g.helpHeld = true
	// A digit pressed on the Help sheet never reached the game canvas.
	old := browserSealHeld
	t.Cleanup(func() { browserSealHeld = old })
	browserSealHeld = func() bool { return true }
	if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 0, true); play || !g.helpHeld {
		t.Fatal("resumed with a key held outside the canvas")
	}
	browserSealHeld = func() bool { return false }
	if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{Down: true}, 0, true); play || !g.helpHeld {
		t.Fatal("releasing a digit ignored a held direction")
	}
	if _, play := shortcutTick(g, sim.Command{}, menu.Buttons{}, 0, true); !play || g.helpHeld {
		t.Fatal("help did not release after all controls were neutral")
	}
}
