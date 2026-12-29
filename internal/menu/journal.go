package menu

import (
	"fmt"

	"arcanesteampunk/internal/quest"
)

// The Journal dialogs' options.
const (
	OptionUntrack = "Untrack"
	OptionAbandon = "Abandon quest..."
	OptionKeep    = "Keep quest"
	OptionConfirm = "Abandon quest"
)

// ModalKind says which dialog is open.
type ModalKind int

// The dialog kinds.
const (
	// ModalList is the plain Mark dialog and the Attributes dialog.
	ModalList ModalKind = iota
	// ModalQuest offers tracker slots, Untrack and Abandon for an active quest.
	ModalQuest
	// ModalAbandon asks to confirm abandoning; Keep quest is the default.
	ModalAbandon
	// ModalTrack picks a tracker slot on Journal 03.
	ModalTrack
)

func trackOption(slot int) string { return fmt.Sprintf("Track in slot %d", slot+1) }

// JournalItems lists the quests of a status, grouped by region, with the
// detail pane's lines.
func JournalItems(j *quest.Journal, st quest.Status) []Item {
	es := j.Flat(st)
	out := make([]Item, len(es))
	for i, e := range es {
		out[i] = Item{Name: e.Quest.Region + " - " + e.Quest.Title, Detail: j.Detail(e.ID)}
	}
	return out
}

// refreshJournal rebuilds the Journal tab's lists from the quest journal.
func (m *Menu) refreshJournal() {
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[3] {
			continue
		}
		for i := range m.Tabs[t].Categories {
			c := &m.Tabs[t].Categories[i]
			for _, st := range []quest.Status{quest.Active, quest.Available, quest.Completed} {
				if c.Name == st.String() {
					c.Items = JournalItems(m.Quests, st)
				}
			}
		}
	}
}

// journalStatus returns the status of the current Journal category.
func (m *Menu) journalStatus() (quest.Status, bool) {
	if m.Tabs[m.Tab].Name != TabNames[3] || m.Quests == nil {
		return 0, false
	}
	for _, st := range []quest.Status{quest.Active, quest.Available, quest.Completed} {
		if m.Current().Name == st.String() {
			return st, true
		}
	}
	return 0, false
}

// selectedQuest returns the selected Journal entry's quest ID.
func (m *Menu) selectedQuest() string {
	st, ok := m.journalStatus()
	if !ok {
		return ""
	}
	es := m.Quests.Flat(st)
	if i := m.place().Selected; i < len(es) {
		return es[i].ID
	}
	return ""
}

// openJournal handles Select on an active quest and reports whether it took
// the press.
func (m *Menu) openJournal() bool {
	if st, ok := m.journalStatus(); !ok || st != quest.Active {
		return false
	}
	opts := make([]string, 0, quest.Slots+3)
	for i := 0; i < quest.Slots; i++ {
		opts = append(opts, trackOption(i))
	}
	opts = append(opts, OptionUntrack, OptionAbandon, OptionClose)
	m.Modal = &Modal{Title: m.Selected().Name, Options: opts, Kind: ModalQuest, Return: m.FocusNow()}
	return true
}

// stepJournalModal runs the focused option of a quest dialog and reports
// whether the dialog stays open.
func (m *Menu) stepJournalModal() bool {
	d, id := m.Modal, m.selectedQuest()
	o := d.Options[d.Selected]
	switch {
	case d.Kind == ModalAbandon:
		if o == OptionConfirm {
			_ = m.Quests.Abandon(id, false)
			m.afterJournalChange()
		}
	case o == OptionAbandon:
		d.Kind, d.Options, d.Selected = ModalAbandon, []string{OptionKeep, OptionConfirm}, 0
		d.Lines = m.Quests.Warning(id)
		return true
	case o == OptionUntrack:
		if sl := m.Quests.Slot(id); sl >= 0 {
			_ = m.Quests.Untrack(sl)
		}
		m.afterJournalChange()
	case o == OptionClose:
	default:
		_ = m.Quests.Track(id, d.Selected)
		m.afterJournalChange()
	}
	return false
}

// afterJournalChange rebuilds the lists and keeps every selection in range.
func (m *Menu) afterJournalChange() {
	m.refreshJournal()
	t := m.Tab
	for c := range m.Tabs[t].Categories {
		p := &m.places[t][c]
		n := len(m.Tabs[t].Categories[c].Items)
		p.Selected = max(0, min(p.Selected, n-1))
		p.Scroll = ScrollFor(p.Selected, p.Scroll, n, VisibleRows)
	}
	if len(m.Current().Items) == 0 {
		m.Modal.Return = Focus{Column: Categories}
	} else {
		m.Modal.Return.Row = m.place().Selected
	}
}

// OpenQuest opens the menu on the Journal's entry for the active quest id,
// with the list focused, and reports whether there is one. Cancel from that
// list closes the menu again. The caller opens it between ticks; buttons
// already down at the last Step do nothing until pressed again.
func (m *Menu) OpenQuest(id string) bool {
	row := -1
	for i, e := range m.Quests.Flat(quest.Active) {
		if e.ID == id {
			row = i
		}
	}
	if row < 0 {
		return false
	}
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[3] {
			continue
		}
		for c := range m.Tabs[t].Categories {
			if m.Tabs[t].Categories[c].Name != quest.Active.String() {
				continue
			}
			m.refreshJournal()
			m.Open, m.direct, m.Modal, m.held = true, true, nil, 0
			m.Tab, m.category[t], m.Focus = t, c, List
			p := &m.places[t][c]
			p.Selected = row
			p.Scroll = ScrollFor(row, p.Scroll, len(m.Tabs[t].Categories[c].Items), VisibleRows)
			return true
		}
	}
	return false
}

// BeginExpedition starts the expedition's "Reach the spring" objective in the
// Journal and rebuilds its lists.
func (m *Menu) BeginExpedition() {
	m.Quests.BeginExpedition()
	m.syncJournal()
}

// ObserveExpedition feeds the Journal from the expedition world each tick, as
// quest.Journal.ObserveExpedition says, and rebuilds the lists when the
// objective's status or the tracker changed. Never call it for a practice room.
func (m *Menu) ObserveExpedition(reached, restarted bool) {
	j := m.Quests
	// F7's review sample has no spring objective. A restart adds it back.
	var status quest.Status
	if _, ok := j.Quest(quest.SpringID); ok {
		status = j.Status(quest.SpringID)
	} else if !restarted {
		return
	}
	tracker := j.Tracker()
	j.ObserveExpedition(reached, restarted)
	if restarted || status != j.Status(quest.SpringID) || tracker != j.Tracker() {
		m.syncJournal()
	}
}
