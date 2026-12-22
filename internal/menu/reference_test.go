package menu

import (
	"testing"

	"arcanesteampunk/internal/quest"
)

func TestLiveReferenceNavigation(t *testing.T) {
	for _, tab := range []int{1, 2, 5, 6} {
		m := New(Fixture())
		m.Tab, m.Open = tab, true
		if m.ReferenceActive() {
			t.Fatalf("replaced the standalone %s study", TabNames[tab])
		}
		m.UseLiveJournal(quest.New(nil))
		m.Step(Buttons{Confirm: true, Down: true, Right: true})
		if !m.ReferenceActive() || m.Tab != tab || m.Modal != nil {
			t.Fatalf("entered a sample tab action on %s", TabNames[tab])
		}
		m.Step(Buttons{Cancel: true})
		if !m.Open || m.Tab != 0 || m.ReferenceActive() {
			t.Fatalf("cancel from %s should return to Character", TabNames[tab])
		}
		m.Tab = tab
		m.Step(Buttons{PrevTab: true})
		m.Step(Buttons{PrevTab: true})
		if m.Tab != tab-1 {
			t.Fatalf("held shoulder from %s landed on %d", TabNames[tab], m.Tab)
		}
		m.Tab = tab
		m.Step(Buttons{Toggle: true})
		if m.Open || m.ReferenceActive() {
			t.Fatal("toggle should close reference")
		}
	}
}
