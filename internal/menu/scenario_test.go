package menu

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts"
)

// stickDeadZone is how far the stick must tilt to move the menu's focus, as
// in cmd/game.
const stickDeadZone = 0.3

// shot is the game as a scenario snapshots it.
type shot struct {
	Menu   view
	Char   *charscreen.State
	Place  Place
	Frame  Frame
	Player sim.Player
	// World is the whole expedition, with its own copy of the monsters.
	World sim.World
	// Skills is set while the Skills 03 screen is up.
	Skills *skillShot
	// Journal is set while the Journal 03 screen is up.
	Journal *journalShot
	// Worn and Gear are the loadout: what the sheet wears and the bag's
	// Gear stacks, by name with their counts.
	Worn [character.SlotCount]character.Item
	Gear []string
}

// journalShot is the Journal 03 screen at a snapshot.
type journalShot struct {
	Status    quest.Status
	Selected  string
	Tracker   [quest.Slots]string
	Active    []string
	Available []string
	// Ops is the display list, measured with the game's font.
	Ops []charscreen.Op
}

// skillShot is the Skills 03 screen at a snapshot.
type skillShot struct {
	Skill        string
	Ticks        int
	Paused       bool
	Jobs, Points int
	Rank         int
	Scroll       int
	Slots        []string
}

// replayLive binds the replayed menu's Skills tab to the replayed world, as
// cmd/game does on the expedition.
var replayLive bool

// replayScenario runs scenarios/<name>.json through a Gate and the
// expedition the way cmd/game does: each tick reads the gameplay command,
// which replay.Parse builds, and the menu's buttons, which menuButtons builds
// from the same held inputs, and the world steps only when the gate lets it.
func replayScenario(t *testing.T, name string) ([2]int, map[string]shot) {
	t.Helper()
	return replayWith(t, name, (*Menu).UseJournalScreen)
}

// replayWith is replayScenario with journal choosing how the Journal shows.
func replayWith(t *testing.T, name string, journal func(*Menu)) ([2]int, map[string]shot) {
	t.Helper()
	raw, err := os.ReadFile(filepath.Join("..", "..", "scenarios", name+".json"))
	if err != nil {
		t.Fatal(err)
	}
	script, err := replay.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	var sc struct {
		Screen [2]int `json:"screen"`
		Steps  []struct {
			Advance  int    `json:"advance"`
			Press    string `json:"press"`
			Release  string `json:"release"`
			Snapshot string `json:"snapshot"`
			Stick    *struct {
				Stick string  `json:"stick"`
				X     float64 `json:"x"`
				Y     float64 `json:"y"`
			} `json:"stick"`
		} `json:"steps"`
	}
	if err := json.Unmarshal(raw, &sc); err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	lv, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tu, lv)
	mm := New(Fixture())
	mm.UseCharacterScreen()
	mm.UseInventoryGrid()
	mm.UseSkillsScreen()
	journal(mm)
	if replayLive {
		mm.UseExpedition(func() *sim.World { return w })
		// The game's HUD study opens the Journal tab and B closes the menu
		// there, so the next Tab opens on the Journal. The replay has no HUD
		// study, so it starts where the game would be.
		if name == "restart-combat-choice" {
			mm.Tab = 3
		}
	}
	g := NewGate(mm)
	held := map[string]bool{}
	var sx, sy float64
	tick := 0
	shots := map[string]shot{}
	for _, st := range sc.Steps {
		switch {
		case st.Press != "":
			held[norm(st.Press)] = true
		case st.Release != "":
			delete(held, norm(st.Release))
		case st.Stick != nil:
			if st.Stick.Stick == "left" {
				sx, sy = st.Stick.X, st.Stick.Y
			}
		case st.Snapshot != "":
			m := g.Menu
			v := view{Open: m.Open, Tab: m.Tab, Cat: m.Category(), Focus: m.Focus}
			if m.Modal != nil {
				d := *m.Modal
				v.Modal = &d
			}
			var ch *charscreen.State
			if m.Char != nil {
				c := *m.Char
				ch = &c
			}
			var sk *skillShot
			if m.SkillsActive() {
				id, ticks, paused := m.Preview()
				sk = &skillShot{Skill: id, Ticks: ticks, Paused: paused, Jobs: len(m.Skills.Jobs), Points: m.Skills.Points,
					Rank: m.Skills.Rank(id), Scroll: m.JobScroll(), Slots: slices.Clone(m.Skills.Slots)}
			}
			var jr *journalShot
			if m.JournalActive() {
				s, _ := m.journalStatus()
				jr = &journalShot{Status: s, Selected: m.selectedQuest(), Tracker: m.Quests.Tracker()}
				// The Journal's scenarios use the keyboard, so it names the prompts.
				was := m.profile
				m.profile = settings.Keyboard
				jr.Ops = m.JournalOps(newGameFont(t))
				m.profile = was
				for _, e := range m.Quests.Flat(quest.Active) {
					jr.Active = append(jr.Active, e.ID)
				}
				for _, e := range m.Quests.Flat(quest.Available) {
					jr.Available = append(jr.Available, e.ID)
				}
			}
			ws := *w
			ws.Monsters = slices.Clone(w.Monsters)
			gear := []string{}
			for _, g := range m.Bag.Stacks(inventory.Gear) {
				gear = append(gear, fmt.Sprintf("%s x%d", g.Name, g.Qty))
			}
			shots[st.Snapshot] = shot{Worn: m.Sheet.Worn, Gear: gear, World: ws, Journal: jr, Char: ch, Menu: v, Place: m.Place(m.Tab, m.Category()), Frame: Layout(m), Player: w.Player, Skills: sk}
		case st.Advance > 0:
			for range st.Advance {
				if c, ok := g.Route(script.Commands[tick], menuButtons(held, sx, sy)); ok {
					w.Step(c)
				}
				tick++
			}
		}
	}
	return sc.Screen, shots
}

// view is the menu's state at a snapshot, copied out of it.
type view struct {
	Open  bool
	Tab   int
	Cat   int
	Focus Column
	Modal *Modal
}

func (v view) Category() int { return v.Cat }

func norm(in string) string {
	if strings.HasPrefix(in, "key:") {
		return strings.ToLower(in)
	}
	return in
}

// menuButtons builds the menu's buttons from the held inputs as cmd/game's
// readMenu reads the devices.
func menuButtons(h map[string]bool, x, y float64) Buttons {
	var held settings.Buttons
	if h["key:x"] || h["gamepad:X"] {
		held |= settings.X
	}
	if h["key:y"] || h["gamepad:Y"] {
		held |= settings.Y
	}
	if h["key:space"] || h["gamepad:RT"] {
		held |= settings.ZR
	}
	return Buttons{
		SettingsInput: settings.Input{Held: held},
		FailNext:      h["key:f5"],
		SkipTime:      h["key:f6"],
		CycleList:     h["key:f7"],
		Toggle:        h["key:tab"] || h["gamepad:Back"],
		Up:            h["key:arrowup"] || h["gamepad:Up"] || y <= -stickDeadZone,
		Down:          h["key:arrowdown"] || h["gamepad:Down"] || y >= stickDeadZone,
		Left:          h["key:arrowleft"] || h["gamepad:Left"] || x <= -stickDeadZone,
		Right:         h["key:arrowright"] || h["gamepad:Right"] || x >= stickDeadZone,
		PrevTab:       h["key:q"] || h["gamepad:LB"],
		NextTab:       h["key:e"] || h["gamepad:RB"],
		Confirm:       h["key:enter"] || h["gamepad:A"],
		Cancel:        h["key:escape"] || h["key:backspace"] || h["gamepad:B"],
		ZL:            h["key:c"] || h["gamepad:LT"],
	}
}

// Criterion 1, through scenarios/ui-menu-navigation.json: the controller
// opens the menu, changes tab and category, scrolls with the stick, and
// opens and cancels a dialog; the keyboard does the same on another row.
// Each cancel puts the focus back on the row that opened the dialog.
func TestNavigationScenario(t *testing.T) {
	screen, s := replayScenario(t, "ui-menu-navigation")
	if screen != [2]int{640, 360} {
		t.Errorf("screen %v", screen)
	}
	if s["gameplay"].Menu.Open || !s["pad-open"].Menu.Open || s["pad-open"].Frame.Tab != "Character" {
		t.Error("Back did not open the menu on Character")
	}
	pl := s["pad-list"]
	if pl.Frame.Tab != "Inventory" || pl.Menu.Category() != catMaterials || pl.Menu.Focus != List {
		t.Fatalf("pad-list: tab %s category %d focus %d, want Inventory's Materials list", pl.Frame.Tab, pl.Menu.Category(), pl.Menu.Focus)
	}
	if pl.Place.Selected < 3*invscreen.Columns {
		t.Errorf("pad-list: place %+v, want the held stick to reach the bottom row", pl.Place)
	}
	pm := s["pad-modal"]
	if pm.Menu.Modal == nil || pm.Menu.Modal.Selected != 1 || pm.Menu.Modal.Return != (Focus{List, pl.Place.Selected}) {
		t.Errorf("pad-modal: modal %+v, want it open on Close, returning to row %d", pm.Menu.Modal, pl.Place.Selected)
	}
	pc := s["pad-cancelled"]
	if pc.Menu.Modal != nil || pc.Menu.Focus != List || pc.Place != pl.Place {
		t.Errorf("pad-cancelled: focus %d place %+v, want the list focused at %+v", pc.Menu.Focus, pc.Place, pl.Place)
	}
	km := s["key-modal"]
	if km.Menu.Modal == nil || km.Menu.Modal.Title != LongName {
		t.Fatalf("key-modal: modal %+v, want the long-named entry's dialog", km.Menu.Modal)
	}
	kc := s["key-cancelled"]
	if kc.Menu.Modal != nil || kc.Menu.Focus != List || kc.Place.Selected != 1 || kc.Menu.Category() != catGear {
		t.Errorf("key-cancelled: focus %d place %+v, want Gear's list at row 1", kc.Menu.Focus, kc.Place)
	}
	if s["closed"].Menu.Open {
		t.Error("Tab did not close the menu")
	}
	if a, b := s["closed"].Player, s["gameplay"].Player; a.X != b.X || a.Y != b.Y {
		t.Error("the world moved while the menu was open")
	}
	for _, phase := range []string{"peak", "before-landing", "landed"} {
		tap, hold := s["tap-"+phase].Player, s["hold-"+phase].Player
		if tap.Y != hold.Y || tap.Grounded != hold.Grounded || tap.Grounded != (phase == "landed") {
			t.Errorf("%s after menu close: tap %+v, hold %+v", phase, tap, hold)
		}
	}
}

// Criterion 2, through scenarios/ui-menu-lists.json.
func TestListsScenario(t *testing.T) {
	screen, s := replayScenario(t, "ui-menu-lists")
	if screen != [2]int{1280, 720} {
		t.Errorf("screen %v", screen)
	}
	if f := s["fits"].Frame; f.Empty || f.Scrollbar.Active || len(f.Rows) != 5 {
		t.Errorf("fits: %d rows, active %v", len(f.Rows), f.Scrollbar.Active)
	}
	if f := s["empty"].Frame; !f.Empty || f.Scrollbar.Active || s["empty"].Menu.Category() != catQuest {
		t.Errorf("empty: empty %v, active %v", f.Empty, f.Scrollbar.Active)
	}
	// The grid shows all 24 Materials, so it has no scrollbar: the two
	// snapshots are its first and bottom rows.
	if p := s["overflow-top"].Place; p.Selected >= invscreen.Columns {
		t.Errorf("overflow-top: %+v, want the top row", p)
	}
	os := s["overflow-scrolled"]
	if os.Place.Selected != 3*invscreen.Columns {
		t.Errorf("overflow-scrolled: %+v, want the bottom row", os.Place)
	}
	if g := s["gear-selected"].Place; g.Selected != 3 {
		t.Errorf("gear-selected: %+v", g)
	}
	mr := s["materials-remembered"]
	if mr.Menu.Category() != catMaterials || mr.Place != os.Place {
		t.Errorf("materials-remembered: place %+v, want %+v", mr.Place, os.Place)
	}
	if gr := s["gear-remembered"]; gr.Place.Selected != 3 || gr.Menu.Focus != List {
		t.Errorf("gear-remembered: %+v", gr.Place)
	}
}

// Criterion 3, through scenarios/ui-menu-sizes.json: long names at
// 1920x1080, and A and the stick held through the menu's closing reach the
// game only after they are let go.
func TestSizesScenario(t *testing.T) {
	screen, s := replayScenario(t, "ui-menu-sizes")
	if screen != [2]int{1920, 1080} {
		t.Errorf("screen %v", screen)
	}
	for _, n := range []string{"social-long-name", "inventory-long-name"} {
		f := s[n].Frame
		var row Row
		for _, r := range f.Rows {
			if r.Focused {
				row = r
			}
		}
		if !strings.HasSuffix(row.Text, "...") || len(row.Text) > RowChars || len(f.Detail) < 2 {
			t.Errorf("%s: row %q, detail %v; want a shortened row and a wrapped name", n, row.Text, f.Detail)
		}
	}
	if s["dialog-a-held"].Menu.Modal == nil {
		t.Fatal("A did not open the dialog")
	}
	start := s["dialog-a-held"].Player
	closed := s["closed-holding-a"]
	if closed.Menu.Open {
		t.Fatal("Back did not close the menu")
	}
	if p := closed.Player; p.X != start.X || p.Y != start.Y || !p.Grounded {
		t.Errorf("closed-holding-a: player at %d,%d grounded %v, want still at %d,%d", p.X, p.Y, p.Grounded, start.X, start.Y)
	}
	if p := s["released"].Player; p.X != start.X || !p.Grounded {
		t.Errorf("released: player %+v", p)
	}
	if p := s["fresh-jump"].Player; p.Grounded || p.Y >= start.Y {
		t.Errorf("fresh-jump: player at y %d grounded %v, want a jump after A is pressed again", p.Y, p.Grounded)
	}
}

// Criteria 1 and 2, through the brass-* snapshots that end scenarios/ui-menu-
// navigation.json (native), -lists.json (2x) and -sizes.json (3x): both meter
// frames at three fill levels, then a scrolled list and an empty one in the
// brass panels. Navigation stops after the scrolled list (16-snapshot cap).
func TestBrassSnapshots(t *testing.T) {
	for name, screen := range map[string][2]int{"navigation": {640, 360}, "lists": {1280, 720}, "sizes": {1920, 1080}} {
		got, s := replayScenario(t, "ui-menu-"+name)
		if got != screen {
			t.Errorf("%s: screen %v, want %v", name, got, screen)
		}
		if m := s["brass-meters"]; !m.Menu.Open || m.Frame.Tab != "Professions" || len(m.Frame.Meters) != 6 {
			t.Errorf("%s brass-meters: tab %q, %d globes", name, m.Frame.Tab, len(m.Frame.Meters))
		} else {
			for k := 0; k < 6; k += 3 {
				lv := map[uiparts.Level]bool{}
				for _, g := range m.Frame.Meters[k : k+3] {
					lv[g.Level] = true
				}
				if len(lv) != 3 {
					t.Errorf("%s brass-meters: globes %d-%d show %d fill levels, want 3", name, k, k+2, len(lv))
				}
			}
		}
		if b := s["brass-scrolled"]; b.Frame.Tab != "Inventory" || b.Menu.Category() != catMaterials || b.Place.Selected < invscreen.Columns {
			t.Errorf("%s brass-scrolled: %q %+v, want a lower row of Materials", name, b.Frame.Tab, b.Place)
		}
		if name == "navigation" {
			continue // 16-snapshot cap: the empty state is checked at 2x and 3x only
		}
		if f := s["brass-empty"].Frame; !f.Empty || s["brass-empty"].Menu.Category() != catQuest {
			t.Errorf("%s brass-empty: empty %v active %v", name, f.Empty, f.Scrollbar.Active)
		}
	}
}
