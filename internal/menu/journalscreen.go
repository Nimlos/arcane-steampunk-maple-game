package menu

import (
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/journalscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"
)

// UseJournalScreen replaces the Journal tab's lists with the Journal 03
// screen. The game turns it on. The quests, tracker and each category's
// selection stay the menu's own.
func (m *Menu) UseJournalScreen() { m.Illustrated = true }

// UseLiveJournal binds Journal 03 to the current expedition. Step keeps the
// lists in sync as the expedition accepts, advances and reports quests.
func (m *Menu) UseLiveJournal(j *quest.Journal) {
	m.UseJournalScreen()
	if m.Quests != j || !m.liveJournal {
		// A new run, including a restart, starts with the starting kit.
		m.Quests, m.liveJournal = j, true
		m.resetKit()
	}
	m.hudRequest, m.direct = false, false
	if m.journalScreen() {
		m.Modal = nil
	}
	m.syncJournal()
}

// LiveJournal reports whether the journal belongs to the expedition.
func (m *Menu) LiveJournal() bool { return m.liveJournal }

// journalScreen reports whether the current tab is shown as Journal 03.
func (m *Menu) journalScreen() bool { return m.Illustrated && m.Tabs[m.Tab].Name == TabNames[3] }

// JournalActive reports whether the Journal 03 screen has the menu.
func (m *Menu) JournalActive() bool { return m.Open && m.journalScreen() }

// TakeHUDRequest reports, once, that View HUD closed the menu to show the
// tracker on the HUD.
func (m *Menu) TakeHUDRequest() bool {
	r := m.hudRequest
	m.hudRequest = false
	return r
}

// ReturnFromHUD reopens the Journal where View HUD left it. The caller calls
// it between ticks; buttons down at the last Step do nothing until pressed
// again.
func (m *Menu) ReturnFromHUD() {
	m.Open, m.direct, m.Modal, m.held, m.Focus = true, false, nil, 0, List
	m.syncJournal()
}

// journalScroll keeps the selection visible.
func (m *Menu) journalScroll() {
	st, ok := m.journalStatus()
	if !ok {
		return
	}
	p := m.place()
	p.Scroll = journalscreen.Scroll(m.Quests.Flat(st), p.Selected, p.Scroll)
}

// switchStatus moves to the next category in direction dir, wrapping.
func (m *Menu) switchStatus(dir int) {
	n := len(m.Tabs[m.Tab].Categories)
	m.category[m.Tab] = (m.Category() + dir + n) % n
	m.journalScroll()
}

// syncJournal brings the Journal's lists and selections up to date with the
// quests, which the game also changes outside the menu, so that navigation
// and dialogs act on what the screen draws.
func (m *Menu) syncJournal() {
	m.refreshJournal()
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[3] {
			continue
		}
		for c, cat := range m.Tabs[t].Categories {
			p := &m.places[t][c]
			p.Selected = max(0, min(p.Selected, len(cat.Items)-1))
		}
	}
}

// stepJournal runs one tick of Journal 03. The quest list has the focus: Up
// and Down choose a quest, Left and Right or ZL and ZR the category. On an
// active quest A tracks or untracks it and Y asks to abandon it. X shows the
// HUD, B returns to the HUD that opened the entry or else to the Character
// screen, and L and R change tab.
func (m *Menu) stepJournal(b, prev Buttons, dir int) {
	pressed := func(now, before bool) bool { return now && !before }
	edge := func(k settings.Buttons) bool { return b.SettingsInput.Held&k != 0 && prev.SettingsInput.Held&k == 0 }
	m.Focus = List
	if m.Modal != nil {
		m.stepJournalDialog(b, prev, dir)
		return
	}
	// F7 loads the review sample, four of the sample quests under way.
	if !m.liveJournal && b.CycleList && !prev.CycleList {
		m.Quests = quest.ReviewSample()
		m.category[m.Tab], m.places[m.Tab] = 0, make([]Place, len(m.places[m.Tab]))
		m.refreshJournal()
		return
	}
	st, _ := m.journalStatus()
	id := m.selectedQuest()
	switch {
	case pressed(b.Cancel, prev.Cancel):
		if m.direct {
			m.Open, m.direct = false, false
		} else {
			m.switchTab(-m.Tab)
		}
	case pressed(b.PrevTab, prev.PrevTab):
		m.direct = false
		m.switchTab(-1)
	case pressed(b.NextTab, prev.NextTab):
		m.direct = false
		m.switchTab(1)
	case pressed(b.ZL, prev.ZL), pressed(b.Left, prev.Left):
		m.switchStatus(-1)
	case edge(settings.ZR), pressed(b.Right, prev.Right):
		m.switchStatus(1)
	case edge(settings.X):
		// The expedition already draws the live tracker on its own HUD.
		m.Open, m.direct, m.hudRequest = false, false, !m.liveJournal
	case pressed(b.Confirm, prev.Confirm):
		switch {
		case st != quest.Active:
		case id == "":
			m.switchStatus(1)
		case m.Quests.Slot(id) >= 0:
			_ = m.Quests.Untrack(m.Quests.Slot(id))
			m.refreshJournal()
		default:
			m.Modal = &Modal{questID: id, Title: m.Selected().Name, Kind: ModalTrack, Return: m.FocusNow(), Options: make([]string, quest.Slots)}
			for i, held := range m.Quests.Tracker() {
				if held == "" {
					m.Modal.Selected = i
					break
				}
			}
		}
	case edge(settings.Y):
		if st == quest.Active && id != "" {
			m.Modal = &Modal{questID: id, Title: m.Selected().Name, Kind: ModalAbandon, Return: m.FocusNow(), Options: []string{OptionKeep, OptionConfirm}}
		}
	case dir != 0:
		if n := len(m.Current().Items); n > 0 {
			m.place().Selected = (m.place().Selected + dir + n) % n
			m.journalScroll()
		}
	}
}

// stepJournalDialog runs one tick of the slot or abandonment dialog.
func (m *Menu) stepJournalDialog(b, prev Buttons, dir int) {
	pressed := func(now, before bool) bool { return now && !before }
	d := m.Modal
	if d.questID != m.selectedQuest() {
		m.Modal = nil
		return
	}
	if d.Kind == ModalAbandon {
		switch {
		case pressed(b.Left, prev.Left):
			dir = -1
		case pressed(b.Right, prev.Right):
			dir = 1
		}
	}
	switch {
	case pressed(b.Cancel, prev.Cancel):
		m.Modal = nil
	case pressed(b.Confirm, prev.Confirm):
		id := d.questID
		switch {
		case d.Kind == ModalTrack:
			_ = m.Quests.Track(id, d.Selected)
		case d.Options[d.Selected] == OptionConfirm:
			_ = m.Quests.Abandon(id, false)
		}
		m.Modal = nil
		m.refreshJournal()
		p := m.place()
		p.Selected = max(0, min(p.Selected, len(m.Current().Items)-1))
		m.journalScroll()
	case dir != 0:
		d.Selected = max(0, min(d.Selected+dir, len(d.Options)-1))
	}
}

// JournalOps is the Journal 03 screen's display list, with the prompts of the
// device last used. Text is measured with fm.
func (m *Menu) JournalOps(fm fonts.Metrics) []charscreen.Op {
	profile := m.profile
	if profile == nil {
		profile = settings.Controller
	}
	g := profile.Glyph
	st, _ := m.journalStatus()
	v := journalscreen.View{
		Journal: m.Quests, Status: st, Selected: m.place().Selected, Scroll: m.place().Scroll, Direct: m.direct, Tabs: TabNames,
		Prompts: journalscreen.Prompts{
			A: g[settings.A], B: g[settings.B], X: g[settings.X], Y: g[settings.Y], L: g[settings.L], R: g[settings.R],
			ZL: zlGlyph(profile), ZR: g[settings.ZR],
		},
	}
	if d := m.Modal; d != nil {
		v.Focus, v.Mode = d.Selected, journalscreen.Abandon
		if d.Kind == ModalTrack {
			v.Mode = journalscreen.Slots
		}
	}
	return journalscreen.Layout(v, fm)
}
