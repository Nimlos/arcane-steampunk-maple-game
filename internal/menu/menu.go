// Package menu is the UI study's full-screen menu: the eight approved tabs,
// each with categories on the left, a list in the middle and a detail pane on
// the right, driven by a controller or a keyboard. It reads fixture data, so
// it works apart from the gameplay systems, and it never reads a device or
// the clock: Step takes one Buttons per tick, as the simulation takes one
// command, so the same buttons always give the same state.
//
// Gate routes each tick's input either to the menu or to the game, so that
// nothing pressed in the menu reaches gameplay.
package menu

import (
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skills"
)

// Buttons is one tick of the menu's buttons, each down or up. The menu acts
// when a button goes down; Up and Down also repeat while held.
type Buttons struct {
	// Toggle opens and closes the menu.
	Toggle bool
	// ZL, with SettingsInput's ZR, changes the Inventory category.
	ZL bool
	// Up, Down, Left and Right move the focus.
	Up, Down, Left, Right bool
	// PrevTab and NextTab move to the tab on either side, wrapping around.
	PrevTab, NextTab bool
	// Confirm opens the focused entry or picks the focused option; Cancel
	// backs out of a dialog, then out of the list, then out of the menu.
	Confirm, Cancel bool
	// Extra controls are consumed only on the Settings tab.
	SettingsInput settings.Input
	Device        *settings.Profile
	Pointer       *SettingsHit
	PointerX      int
	// The pointer press and review fixtures of the Character screen.
	Click                         bool
	ClickX, ClickY                int
	FailNext, SkipTime, CycleList bool
}

// Column is the part of a tab that has the focus.
type Column int

// The columns that take the focus.
const (
	// Categories is the category list on the left.
	Categories Column = iota
	// List is the entry list in the middle.
	List
)

// Repeat timing for a held Up or Down, in ticks: the first repeat comes
// RepeatDelay ticks after the press, then one every RepeatEvery ticks.
const (
	RepeatDelay = 18
	RepeatEvery = 4
)

// Place is where a category's list stands: the selected entry and the first
// visible row. Each category keeps its own.
type Place struct {
	Selected, Scroll int
}

// Focus names one focusable spot: a column and, in the list, the row.
type Focus struct {
	Column Column
	Row    int
}

// Modal is an open dialog over the list. It remembers the control that
// opened it, so closing it returns the focus there.
type Modal struct {
	// Title is the entry's name.
	Title string
	// Options are the dialog's choices, and Selected the focused one.
	Options  []string
	Selected int
	// Return is where the focus goes back to when the dialog closes.
	Return Focus
	// Kind is which dialog this is, and Lines the text under its options.
	Kind  ModalKind
	Lines []string
	// questID ties a Journal 03 dialog to its original quest across list updates.
	questID string
	// Skill is the skill a Skills dialog acts on, and Pick the slot being
	// moved in the bindings dialog, or -1.
	Skill string
	Pick  int
}

// The modal's options.
const (
	OptionMark   = "Mark"
	OptionUnmark = "Unmark"
	OptionClose  = "Close"
)

// Menu is the menu's state.
type Menu struct {
	Settings *settings.Session
	// Grid shows the Inventory tab as the Inventory 02 slot grid.
	Grid bool
	// Screen shows the Skills tab as the Skills 03 screen, with preview its
	// moving preview.
	Screen  bool
	preview skillPreview
	// Illustrated shows the Journal tab as the Journal 03 screen, and
	// hudRequest asks the game to show the HUD its View HUD left for.
	Illustrated      bool
	hudRequest       bool
	machinistRequest bool
	vanguardRequest  bool
	Wardrobe         Wardrobe
	// Sheet is the Character tab's equipment and attribute draft.
	Sheet *character.Sheet
	// Char is the Character 03 screen, or nil for the plain lists, and
	// profile the device whose prompts it shows.
	Char    *charscreen.State
	profile *settings.Profile
	// Quests is the Journal tab's quest state.
	Quests                   *quest.Journal
	liveJournal              bool
	atlas                    AtlasState
	continent                *continent.Chart
	worldRegion              func() int
	localMap                 func(offset int, from string) LocalPage
	hideTracker, hideMinimap bool
	stillMap, stationSound   bool
	tripEffectStep           int
	tripMusic, tripSFX       int
	// Bag is the Inventory tab's stacks, and Compare the ring compared: 0
	// for Ring 1 and 1 for Ring 2.
	Bag     *inventory.Bag
	Compare int
	// kit is the expedition's journal counts and letter.
	kit Kit
	// Skills is the Skills tab's jobs, ranks and bindings, and jobScroll
	// the first visible job in the job history.
	Skills    *skills.State
	jobScroll int
	// world, study, liveOn and liveKey bind the Skills tab to the expedition:
	// see UseExpedition.
	world func() *sim.World
	// refGear is the gear total the mode starts with, charLive says the
	// Character screen shows the world's attributes, charStudy holds the
	// sample's meanwhile, and charDeep shows that screen on the expedition
	// instead of its profile page.
	refGear    sim.Gear
	charLive   bool
	charDeep   bool
	charKey    charLiveKey
	charStudy  charscreen.Study
	study      *skills.State
	liveOn     bool
	liveKey    liveKey
	pointerTab int
	// Tabs is the data the menu shows. Its order is the tab order.
	Tabs []Tab
	// Open reports whether the menu is on screen.
	Open bool
	// Tab is the current tab, and Focus the column with the focus.
	Tab   int
	Focus Column
	// Modal is the open dialog, or nil.
	Modal *Modal

	// category is each tab's current category, and places each category's
	// list position, by tab and category.
	category []int
	places   [][]Place

	// direct is set while the Journal entry opened from the combat overlay
	// has the focus, so backing out returns straight to it.
	direct bool

	prev Buttons
	// held counts the ticks Up or Down has been held, for the repeat.
	held int
}

// New returns a closed menu over tabs, on the first tab with every list at
// its top.
func New(tabs []Tab) *Menu {
	m := &Menu{Sheet: character.New(), Quests: quest.Sample(), Bag: inventory.Sample(), Skills: skills.Sample(6), Tabs: tabs, category: make([]int, len(tabs)), places: make([][]Place, len(tabs))}
	m.tripMusic, m.tripSFX = settings.DefaultMusic, settings.DefaultEffects
	for i, t := range tabs {
		m.places[i] = make([]Place, len(t.Categories))
	}
	m.refreshCharacter()
	m.refreshJournal()
	m.refreshInventory()
	m.refreshSkills()
	return m
}

// Category returns the current tab's current category index.
func (m *Menu) Category() int { return m.category[m.Tab] }

// Place returns the list position of the given tab's category.
func (m *Menu) Place(tab, category int) Place { return m.places[tab][category] }

// Current returns the current category.
func (m *Menu) Current() *Category { return &m.Tabs[m.Tab].Categories[m.Category()] }

// place returns the current category's list position.
func (m *Menu) place() *Place { return &m.places[m.Tab][m.Category()] }

// Selected returns the current category's selected entry, or nil when the
// list is empty.
func (m *Menu) Selected() *Item {
	c := m.Current()
	if len(c.Items) == 0 {
		return nil
	}
	return &c.Items[m.place().Selected]
}

// FocusNow returns where the focus is now, under any dialog.
func (m *Menu) FocusNow() Focus {
	f := Focus{Column: m.Focus}
	if m.Focus == List {
		f.Row = m.place().Selected
	}
	return f
}

// Step advances the menu by one tick with b. A closed menu only watches
// Toggle, and opens when it goes down. The tick that opens or closes the menu
// does nothing else, and a button that is already down when the menu opens
// acts only after it is let go and pressed again.
func (m *Menu) Step(b Buttons) {
	prev := m.prev
	m.prev = b
	m.syncLive()
	if m.Illustrated {
		m.syncJournal()
	}
	// Deferred first, so it runs after Settings has taken over.
	defer m.stepPreview()
	if m.SettingsActive() {
		m.stepSettings(b)
		return
	}
	defer func() {
		if m.SettingsActive() {
			if m.Settings == nil {
				m.Settings = settings.NewSession(b.Device)
			} else {
				m.Settings.Reopen()
			}
			m.pointerTab = -1
			m.stepSettings(b)
		}
	}()
	pressed := func(now, before bool) bool { return now && !before }

	if b.Device != nil {
		m.profile = b.Device
	}
	if m.CharacterActive() {
		m.stepCharacter(b, prev)
		return
	}

	if pressed(b.Toggle, prev.Toggle) {
		m.Open = !m.Open
		m.resetAtlas()
		m.direct = false
		m.Modal = nil
		m.held = 0
		if m.Char != nil {
			m.Char.Reopen()
		}
		m.refreshLoadout()
		return
	}
	if !m.Open {
		return
	}

	if m.ReferenceActive() {
		m.stepReference(b, prev)
		return
	}
	if m.MapActive() {
		m.stepAtlas(b, prev)
		return
	}

	// Up and Down act when they go down, then repeat while held.
	dir := 0
	if b.Up != b.Down {
		dir = 1
		if b.Up {
			dir = -1
		}
		if pressed(b.Up, prev.Up) || pressed(b.Down, prev.Down) {
			m.held = 0
		} else {
			m.held++
			if m.held < RepeatDelay || (m.held-RepeatDelay)%RepeatEvery != 0 {
				dir = 0
			}
		}
	} else {
		m.held = 0
	}

	if m.skillsScreen() {
		m.stepScreen(b, prev, dir)
		return
	}
	if m.journalScreen() {
		m.stepJournal(b, prev, dir)
		return
	}
	if m.Modal == nil {
		m.stepInventory(b, prev)
		m.stepSkills(b, prev)
	}
	if m.Modal == nil && m.gridTab() {
		m.stepGrid(b, prev, dir)
		return
	}
	switch {
	case m.Modal != nil:
		m.stepModal(dir, pressed(b.Confirm, prev.Confirm), pressed(b.Cancel, prev.Cancel))
	case pressed(b.Cancel, prev.Cancel):
		if m.Focus == List && m.direct {
			m.Open, m.direct = false, false
		} else if m.Focus == List {
			m.Focus = Categories
		} else {
			m.Open = false
		}
	case pressed(b.PrevTab, prev.PrevTab):
		m.direct = false
		m.switchTab(-1)
	case pressed(b.NextTab, prev.NextTab):
		m.direct = false
		m.switchTab(1)
	case m.Focus == Categories:
		switch {
		case pressed(b.Right, prev.Right) || pressed(b.Confirm, prev.Confirm):
			if len(m.Current().Items) > 0 {
				m.Focus = List
			}
		case dir != 0:
			n := len(m.Tabs[m.Tab].Categories)
			m.category[m.Tab] = max(0, min(m.Category()+dir, n-1))
			m.syncJobScroll()
		}
	case m.Focus == List:
		switch {
		case pressed(b.Left, prev.Left):
			m.direct = false
			m.Focus = Categories
		case pressed(b.Confirm, prev.Confirm):
			m.openModal()
		case dir != 0:
			m.move(dir)
		}
	}
}

// switchTab moves to the next tab in direction dir, wrapping, with the focus
// on its categories.
func (m *Menu) switchTab(dir int) {
	n := len(m.Tabs)
	m.Tab = (m.Tab + dir + n) % n
	m.refreshLoadout()
	m.resetAtlas()
	m.Focus = Categories
	if m.gridTab() || m.skillsScreen() || m.journalScreen() {
		m.Focus = List
	}
	m.syncJobScroll()
	if m.journalScreen() {
		m.journalScroll()
	}
}

// move moves the list's selection by dir, stopping at the ends, and scrolls
// just enough to keep it visible.
func (m *Menu) move(dir int) {
	p, n := m.place(), len(m.Current().Items)
	p.Selected = max(0, min(p.Selected+dir, n-1))
	p.Scroll = ScrollFor(p.Selected, p.Scroll, n, VisibleRows)
}

// ScrollFor returns the first visible row of an n-entry list showing rows
// rows at a time, scrolled as little as possible from scroll so that
// selected is visible.
func ScrollFor(selected, scroll, n, rows int) int {
	if selected < scroll {
		scroll = selected
	}
	if selected >= scroll+rows {
		scroll = selected - rows + 1
	}
	return max(0, min(scroll, n-rows))
}

// openModal opens the selected entry's dialog, remembering the row it came
// from.
func (m *Menu) openModal() {
	if m.openRings() {
		return
	}
	it := m.Selected()
	if it == nil {
		return
	}
	if m.openCharacter() || m.openJournal() || m.openInventory() || m.openSkills() {
		return
	}
	mark := OptionMark
	if it.Marked {
		mark = OptionUnmark
	}
	m.Modal = &Modal{Title: it.Name, Options: []string{mark, OptionClose}, Return: m.FocusNow()}
}

// stepModal moves the dialog's focus by dir, picks the focused option on
// confirm, and closes on cancel. Closing returns the focus to the control
// that opened the dialog.
func (m *Menu) stepModal(dir int, confirm, cancel bool) {
	d := m.Modal
	if d.Kind >= ModalSkill {
		m.stepSkillModal(dir, confirm, cancel)
		return
	}
	if d.Kind != ModalList {
		switch {
		case cancel:
		case confirm:
			if m.stepJournalModal() {
				return
			}
		default:
			d.Selected = max(0, min(d.Selected+dir, len(d.Options)-1))
			return
		}
		m.closeModal()
		return
	}
	if m.charModal() {
		if !cancel && !confirm {
			d.Selected = max(0, min(d.Selected+dir, len(d.Options)-1))
			return
		}
		if confirm && m.stepCharacterModal() {
			return
		}
		m.closeModal()
		return
	}
	switch {
	case cancel:
	case confirm:
		switch d.Options[d.Selected] {
		case OptionMark, OptionUnmark:
			it := m.Selected()
			it.Marked = !it.Marked
		case OptionFavourite, OptionUnfavourite:
			m.toggleFavourite()
		default:
			if isEquipOption(d.Options[d.Selected]) && !m.equipSelected(d.Options[d.Selected]) {
				return
			}
			if isRemoveOption(d.Options[d.Selected]) && !m.removeSelected(d.Options[d.Selected]) {
				return
			}
		}
	default:
		d.Selected = max(0, min(d.Selected+dir, len(d.Options)-1))
		return
	}
	m.closeModal()
}

// closeModal closes the dialog and returns the focus to the control that
// opened it.
func (m *Menu) closeModal() {
	d := m.Modal
	m.Focus = d.Return.Column
	if d.Return.Column == List {
		p := m.place()
		p.Selected = d.Return.Row
	}
	if d.Return.Column == List && !m.gridTab() && !m.skillsScreen() {
		p := m.place()
		p.Scroll = ScrollFor(p.Selected, p.Scroll, len(m.Current().Items), VisibleRows)
	}
	m.Modal = nil
}
