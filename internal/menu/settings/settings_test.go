package settings

import (
	"errors"
	"testing"
)

const (
	self   = "interface.self"
	party  = "interface.party"
	others = "interface.others"
)

func step(t *testing.T, m *Model, id string, dir, n int) {
	t.Helper()
	for range n {
		if err := m.Step(id, dir); err != nil {
			t.Fatal(err)
		}
	}
}

func TestStartValuesAndFixtureOrder(t *testing.T) {
	m := New()
	if m.Focus != self || m.Value(self) != 100 || m.Value(party) != 70 || m.Value(others) != 30 {
		t.Fatalf("start: focus %q %d/%d/%d", m.Focus, m.Value(self), m.Value(party), m.Value(others))
	}
	for _, id := range []string{"interface.minimap", "interface.quest_tracker", "interface.chat"} {
		if m.Value(id) != 1 {
			t.Fatalf("%s = %d, want On", id, m.Value(id))
		}
	}
	want := []string{"display", "audio", "controls", "gameplay", "interface", "accessibility"}
	for i, c := range m.Categories() {
		if c.ID != want[i] {
			t.Fatalf("category %d = %q, want %q", i, c.ID, want[i])
		}
	}
	if m.Value("accessibility.reduce_flashing") != 0 || m.Value("accessibility.reduce_motion") != 0 || m.Still() {
		t.Fatal("both reductions must start off")
	}
	if m.Dirty() {
		t.Fatal("new session must be clean")
	}
}

func TestUndoReturnsToLatestApply(t *testing.T) {
	m := New()
	step(t, m, self, -1, 2) // 90
	if err := m.Apply(); err != nil {
		t.Fatal(err)
	}
	step(t, m, self, -1, 2) // 80
	if !m.CanUndo() || m.Value(self) != 80 {
		t.Fatal("expected dirty at 80")
	}
	m.Undo()
	if m.Value(self) != 90 || m.AppliedValue(self) != 90 {
		t.Fatalf("after undo self %d applied %d, want 90", m.Value(self), m.AppliedValue(self))
	}
	if m.CanUndo() || m.Undo() {
		t.Fatal("second Undo must be disabled")
	}
	if m.Focus != self {
		t.Fatal("focus changed")
	}
}

func TestManualReturnToAppliedIsClean(t *testing.T) {
	m := New()
	step(t, m, self, -1, 2)
	m.Apply()
	step(t, m, self, -1, 1)
	m.Step("interface.chat", 1) // wraps Off
	if !m.Dirty() || !m.DirtyCategory("interface") || m.DirtyCategory("audio") {
		t.Fatal("expected only interface dirty")
	}
	step(t, m, self, 1, 1)
	m.Step("interface.chat", 1)
	if m.Dirty() || m.CanUndo() {
		t.Fatal("manual return to Applied must clear Edited and Undo")
	}
}

func TestCategoryDefaultsPreservesOtherEdits(t *testing.T) {
	m := New()
	step(t, m, self, -1, 1)
	m.Set("accessibility.screen_shake", 0)
	m.Step("accessibility.reduce_flashing", 1)
	if err := m.DefaultsCategory("accessibility"); err != nil {
		t.Fatal(err)
	}
	if m.Value("accessibility.screen_shake") != 50 || m.Value("accessibility.reduce_flashing") != 0 {
		t.Fatal("accessibility not reset")
	}
	if m.Value(self) != 95 {
		t.Fatalf("interface edit lost: %d", m.Value(self))
	}
	if m.DefaultsCategory("nope") == nil {
		t.Fatal("unknown category must error")
	}
}

func TestApplyFailurePreservesBaseline(t *testing.T) {
	m := New()
	step(t, m, self, -1, 2)
	fail := errors.New("disk")
	m.ApplyHook = func(map[string]int) error { return fail }
	if err := m.Apply(); !errors.Is(err, fail) {
		t.Fatalf("err %v", err)
	}
	if m.AppliedValue(self) != 100 || m.Value(self) != 90 || !m.Dirty() {
		t.Fatal("failed Apply changed baseline or draft")
	}
	m.Undo()
	if m.Value(self) != 100 {
		t.Fatal("Undo must return to the old baseline")
	}
	step(t, m, self, -1, 2)
	m.ApplyHook = nil
	if err := m.Apply(); err != nil || m.AppliedValue(self) != 90 {
		t.Fatal("retry should succeed")
	}
}

func TestReopenRetainsAppliedValues(t *testing.T) {
	m := New()
	step(t, m, self, -1, 2)
	m.Apply()
	step(t, m, party, -1, 3)
	m.Focus = "interface.chat"
	m.Reopen()
	if m.Value(self) != 90 || m.Value(party) != 70 || m.Dirty() || m.Focus != self {
		t.Fatalf("reopen: %d %d dirty %v focus %q", m.Value(self), m.Value(party), m.Dirty(), m.Focus)
	}
}

func TestManualPauseIndependentOfDraft(t *testing.T) {
	m := New()
	step(t, m, self, -1, 1)
	m.TogglePause()
	if !m.ManualPause || m.Dirty() == false || m.Value(self) != 95 {
		t.Fatal("pause must not touch the draft")
	}
	m.Undo()
	m.Reopen()
	if !m.ManualPause {
		t.Fatal("Undo/Reopen must keep manual pause")
	}
	m.Step("accessibility.reduce_motion", 1)
	if !m.Still() || !m.ManualPause {
		t.Fatal("reduction forces Still without changing manual pause")
	}
}

func TestSliderClampAndUnknownRow(t *testing.T) {
	m := New()
	step(t, m, self, 1, 3)
	if m.Value(self) != 100 {
		t.Fatal("clamp high")
	}
	step(t, m, self, -1, 30)
	if m.Value(self) != 0 {
		t.Fatal("clamp low")
	}
	if !errors.Is(m.Step("x.y", 1), ErrUnknownRow) {
		t.Fatal("unknown row")
	}
}

func TestDirtyCategoryEveryCategoryAndUnknown(t *testing.T) {
	m := New()
	for _, c := range m.Categories() {
		if m.DirtyCategory(c.ID) {
			t.Fatalf("%s dirty on a clean model", c.ID)
		}
	}
	if m.DirtyCategory("nope") || m.DirtyCategory("") {
		t.Fatal("unknown category must be clean")
	}
	step(t, m, self, -1, 1)
	for _, c := range m.Categories() {
		_ = m.DirtyCategory(c.ID)
	}
	if !m.DirtyCategory("interface") || m.DirtyCategory("accessibility") || m.DirtyCategory("controls") {
		t.Fatal("only interface should be dirty")
	}
}
