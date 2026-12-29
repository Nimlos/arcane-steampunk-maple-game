package menu

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/quest"
)

func names(m *Menu, st quest.Status) []string {
	var out []string
	for _, e := range m.Quests.Flat(st) {
		out = append(out, e.Quest.Title)
	}
	return out
}

func TestExpeditionAfterJournalReview(t *testing.T) {
	m := New(Fixture())
	m.UseJournalScreen()
	m.BeginExpedition()
	m.Open, m.Tab = true, 3
	jtap(m, Buttons{CycleList: true}) // F7 replaces the expedition journal.
	closeMenu(m)

	m.ObserveExpedition(false, false)
	if _, ok := m.Quests.Quest(quest.SpringID); ok {
		t.Fatal("resuming play added the spring to the review sample")
	}
	m.ObserveExpedition(false, true)
	if _, ok := m.Quests.Quest(quest.SpringID); !ok || m.Quests.Status(quest.SpringID) != quest.Active || m.Quests.Slot(quest.SpringID) < 0 {
		t.Fatal("restart did not restore and track the spring")
	}
	m.ObserveExpedition(true, false)
	if m.Quests.Status(quest.SpringID) != quest.Completed {
		t.Fatal("the restored spring did not complete on arrival")
	}
}

func TestSpringObjectiveInTheLiveJournal(t *testing.T) {
	m := New(Fixture())
	m.BeginExpedition()
	if !slices.Contains(names(m, quest.Active), "Reach the spring") || m.Quests.Slot(quest.SpringID) < 0 {
		t.Fatalf("not active and tracked: %v %v", names(m, quest.Active), m.Quests.Tracker())
	}
	m.ObserveExpedition(true, false)
	m.ObserveExpedition(true, false)
	if !slices.Contains(names(m, quest.Completed), "Reach the spring") || m.Quests.Progress(quest.SpringID) != 1 {
		t.Fatal("not completed once")
	}
	// The Journal's list shows it too.
	found := false
	for _, tab := range m.Tabs {
		for _, c := range tab.Categories {
			for _, it := range c.Items {
				found = found || (c.Name == "Completed" && it.Name == "Glasswater - Reach the spring")
			}
		}
	}
	if !found {
		t.Error("the Completed list does not show the entry")
	}
	m.ObserveExpedition(false, true)
	if !slices.Contains(names(m, quest.Active), "Reach the spring") || slices.Contains(names(m, quest.Completed), "Reach the spring") {
		t.Error("a fresh expedition did not restore the objective")
	}
}
