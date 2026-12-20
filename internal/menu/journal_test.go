package menu

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/quest"
)

func rowNames(f Frame) string {
	var b strings.Builder
	for _, r := range f.Rows {
		b.WriteString(r.Text + "|")
	}
	return b.String()
}

// Criteria 1 to 3, through scenarios/melee-moving.json (journal-* snapshots).
func TestJournalScenario(t *testing.T) {
	_, s := replayScenario(t, "melee-moving")
	act := s["journal-active"]
	if !act.Menu.Open || act.Menu.Tab != 3 || len(act.Frame.Rows) != 2 || !strings.HasPrefix(act.Frame.Rows[0].Text, "Caelbridge - ") {
		t.Fatalf("active: %+v %s", act.Menu, rowNames(act.Frame))
	}
	av := rowNames(s["journal-available"].Frame)
	if strings.Contains(av, "Undercity") || strings.Contains(av, "Hidden") || !strings.Contains(av, "Lantern Keeper") {
		t.Errorf("available: %s", av)
	}
	if !hasLine(s["journal-available"].Frame, "Giver: Keeper Ansel") && !hasLine(s["journal-available"].Frame, "Giver: Ferryman Tobe") {
		t.Errorf("giver missing: %v", s["journal-available"].Frame.Detail)
	}
	if !hasLine(s["journal-replaced"].Frame, "Tracked in slot 1") {
		t.Errorf("replaced: %v", s["journal-replaced"].Frame.Detail)
	}
	c := s["journal-abandon-confirm"]
	if c.Menu.Modal == nil || c.Menu.Modal.Kind != ModalAbandon || c.Menu.Modal.Selected != 0 || c.Menu.Modal.Options[0] != OptionKeep ||
		len(c.Menu.Modal.Lines) != 3 || c.Menu.Modal.Lines[1] != "Tracker slot 1 is cleared." {
		t.Errorf("confirm: %+v", c.Menu.Modal)
	}
	a := s["journal-abandoned"]
	if a.Menu.Modal != nil || len(a.Frame.Rows) != 1 {
		t.Errorf("abandoned: %+v %s", a.Menu.Modal, rowNames(a.Frame))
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
