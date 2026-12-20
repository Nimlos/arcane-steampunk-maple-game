package menu

import (
	"testing"

	"arcanesteampunk/internal/quest"
)

// Criteria 1 to 3 of card 274, through scenarios/melee-moving.json (the
// journal-* snapshots).
func TestJournalScenario(t *testing.T) {
	_, s := replayScenario(t, "melee-moving")
	want := func(name, selected string, st quest.Status, tracker [quest.Slots]string) {
		t.Helper()
		j := s[name].Journal
		if j == nil || j.Status != st || j.Selected != selected || j.Tracker != tracker {
			t.Errorf("%s: %+v", name, j)
		}
	}
	want("journal-active", "survey", quest.Active, [quest.Slots]string{"pump", "lantern", "survey"})
	want("journal-replaced", "ferry", quest.Active, [quest.Slots]string{"pump", "ferry", "survey"})
	want("journal-available", "lantern", quest.Available, [quest.Slots]string{"pump", "ferry", "survey"})
	want("journal-abandon-confirm", "survey", quest.Active, [quest.Slots]string{"pump", "ferry", "survey"})
	want("journal-abandoned", "ferry", quest.Active, [quest.Slots]string{"pump", "ferry", ""})
	c := s["journal-abandon-confirm"].Menu.Modal
	if c == nil || c.Kind != ModalAbandon || c.Selected != 0 || c.Options[0] != OptionKeep {
		t.Errorf("confirm: %+v", c)
	}
	if av := s["journal-available"].Journal.Available; len(av) != 1 {
		t.Errorf("available lists %v, want only the abandoned quest, no hidden ones", av)
	}
}

func jtap(m *Menu, b Buttons) {
	m.Step(b)
	m.Step(Buttons{})
}

func TestJournalAbandonDefaultKeepsQuestAndEscapeKeeps(t *testing.T) {
	m := New(Fixture())
	m.Open, m.Tab = true, 3
	jtap(m, Buttons{Right: true})
	jtap(m, Buttons{Confirm: true}) // quest dialog on the first active quest
	for range 4 {
		jtap(m, Buttons{Down: true})
	}
	jtap(m, Buttons{Confirm: true}) // abandon confirmation
	jtap(m, Buttons{Confirm: true}) // Keep quest, the default
	if m.Modal != nil || m.Quests.Status("pump") != quest.Active || m.Quests.Progress("pump") != 1 || m.Quests.Slot("pump") != 0 {
		t.Fatal("default did not keep the quest")
	}
}

func TestJournalUntrackKeepsProgressAndLastQuestAbandon(t *testing.T) {
	m := New(Fixture())
	m.Open, m.Tab = true, 3
	jtap(m, Buttons{Right: true})
	jtap(m, Buttons{Confirm: true})
	for range 3 {
		jtap(m, Buttons{Down: true})
	}
	jtap(m, Buttons{Confirm: true}) // Untrack
	if m.Quests.Slot("pump") != -1 || m.Quests.Progress("pump") != 1 || m.Quests.Status("pump") != quest.Active {
		t.Fatal("untrack lost progress")
	}
	for range 2 { // abandon both active quests in turn
		jtap(m, Buttons{Confirm: true})
		for range 4 {
			jtap(m, Buttons{Down: true})
		}
		jtap(m, Buttons{Confirm: true})
		jtap(m, Buttons{Down: true})
		jtap(m, Buttons{Confirm: true})
	}
	if n := len(m.Quests.Flat(quest.Active)); n != 0 || len(m.Current().Items) != 0 || m.Modal != nil {
		t.Fatalf("active left: %d, modal %v", n, m.Modal)
	}
	if m.Focus != Categories {
		t.Error("focus stays on an empty list")
	}
}
