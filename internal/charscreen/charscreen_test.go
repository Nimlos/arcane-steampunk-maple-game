package charscreen

import (
	"crypto/sha256"
	"fmt"
	"image"
	"os"
	"slices"
	"strings"
	"testing"
)

// run steps s once per press.
func run(s *State, presses ...Input) (exit Exit) {
	for _, in := range presses {
		exit = s.Step(in)
	}
	return exit
}

var (
	up, down    = Input{Up: true}, Input{Down: true}
	left, right = Input{Left: true}, Input{Right: true}
	a, b        = Input{A: true}, Input{B: true}
	x, y        = Input{X: true}, Input{Y: true}
	fail        = Input{FailNext: true}
	skip        = Input{Skip: true}
)

func click(px, py int) Input { return Input{Click: &image.Point{X: px, Y: py}} }

func texts(s *State) string {
	var out []string
	for _, op := range Layout(s, []string{"Character"}, Prompts{"A", "B", "X", "Y", "L", "R"}) {
		if op.Kind == Text {
			out = append(out, op.Text)
		}
	}
	return strings.Join(out, "\n")
}

// Criterion 1: all 26 approved inputs match the manifest, and every embedded
// copy is byte for byte the approved file.
func TestAll26ApprovedInputs(t *testing.T) {
	raw, err := os.ReadFile("../../docs/production/character/approved-art.sha256")
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(strings.TrimSpace(string(raw)), "\n")
	if len(lines) != 26 {
		t.Fatalf("%d inputs, want 26", len(lines))
	}
	var copied []string
	for _, l := range lines {
		f := strings.Fields(l)
		data, err := os.ReadFile("../../" + f[1])
		if err != nil {
			t.Fatal(err)
		}
		if got := fmt.Sprintf("%x", sha256.Sum256(data)); got != f[0] {
			t.Errorf("%s changed", f[1])
		}
		if rel, ok := strings.CutPrefix(f[1], "docs/art/studies/"); ok {
			copied = append(copied, rel)
			data, err := files.ReadFile("art/" + rel)
			if err != nil || fmt.Sprintf("%x", sha256.Sum256(data)) != f[0] {
				t.Errorf("embedded %s is not the approved file: %v", rel, err)
			}
		}
	}
	for _, p := range sheetPaths {
		if !slices.Contains(copied, p) {
			t.Errorf("%s is not an approved input", p)
		}
	}
}

// Every sprite the screen can draw lies inside its picture.
func TestLayoutSpritesExist(t *testing.T) {
	sheets, err := Sheets()
	if err != nil {
		t.Fatal(err)
	}
	s := New()
	var states []*State
	keep := func(in ...Input) {
		run(s, in...)
		c := *s
		states = append(states, &c)
	}
	keep()
	keep(a)
	keep(a, down, down)
	keep(a, a)
	keep(b, x, right)
	keep(y)
	keep(y, b)
	seen := map[string]bool{}
	for _, st := range states {
		for _, op := range Layout(st, []string{"Character"}, Prompts{}) {
			if op.Kind != Sprite {
				continue
			}
			img := sheets[op.Sheet]
			if img == nil || !op.Src.In(img.Bounds()) {
				t.Fatalf("%s %v outside its sheet", op.Sheet, op.Src)
			}
			seen[op.Sheet] = true
		}
	}
	// The dual pose and crit are covered by the loop below.
	for _, f := range Figures {
		if sheets[f] == nil {
			t.Errorf("missing %s", f)
		}
	}
	for _, want := range []string{"character-caelbridge/caelbridge.png", vesselHP, vesselMP, "character-slot/slot.png", "character-crit/crit.png"} {
		if !seen[want] {
			t.Errorf("never drew %s", want)
		}
	}
}

// Criterion 1: all twelve slots can be focused and named, and the two rings
// are inspected independently.
func TestTwelveSlotsAndBothRings(t *testing.T) {
	for i := range Slots {
		s := New()
		s.Slot = i
		run(s, a)
		if got := texts(s); !strings.Contains(got, Labels[i]) {
			t.Errorf("slot %d: %s not shown", i, Labels[i])
		}
	}
	s := New()
	run(s, right, up, a)
	if s.Slot != 10 || !strings.Contains(texts(s), "No bonuses") {
		t.Fatalf("ring 2: slot %d", s.Slot)
	}
	run(s, up)
	if got := texts(s); s.Slot != 9 || !strings.Contains(got, "Violet Ring") || strings.Contains(got, "No bonuses") {
		t.Fatalf("ring 1: slot %d", s.Slot)
	}
	// Edges stop.
	run(s, b, right, down, down, down, down, down, down, down)
	if s.Slot != 11 {
		t.Errorf("slot %d, want the right column's end", s.Slot)
	}
}

// Criterion 2: the picker switches shield, dual and staff; the linked bonus
// counts once; B restores focus to the invoking hand.
func TestHandPickerAndLinkedBonus(t *testing.T) {
	s := New()
	run(s, a, a, down)
	if !s.Picking || s.Pair != 0 {
		t.Fatal("browsing must not equip")
	}
	run(s, b)
	if s.Picking || s.Slot != MainHand || s.Pair != 0 {
		t.Fatalf("cancel: %d %d", s.Slot, s.Pair)
	}
	run(s, a, down, a)
	if s.Pair != 1 || s.Slot != MainHand || s.Item(OffHand) != "knife" {
		t.Fatalf("dual: %d", s.Pair)
	}
	run(s, right, a, a, down, a)
	if s.Pair != 2 || s.Slot != OffHand || s.Item(OffHand) != Linked {
		t.Fatalf("staff: %d %d", s.Pair, s.Slot)
	}
	got := s.Bonuses()
	s.Pair = 0
	other := s.Bonuses()
	// The staff adds 6 attack once, the gloves 1.
	if got["Attack"] != 7 || got["Intelligence"] != 3+2+5 || other["Attack"] != 9 {
		t.Errorf("bonuses %v %v", got, other)
	}
	s.Pair = 2
	run(s, a)
	if !strings.Contains(texts(s), "Staff bonuses count once") {
		t.Error("linked off hand must explain")
	}
	// Choosing the equipped pair does nothing.
	run(s, a, a)
	if !s.Picking || s.Slot != OffHand {
		t.Error("equipped pair must not confirm")
	}
	run(s, b)
	if s.Slot != OffHand || s.Pair != 2 {
		t.Error("B must restore the invoking hand")
	}
}

// Criterion 2: a pointer click on the inspected item again deselects it and
// leaves it equipped.
func TestPointerDeselectKeepsEquipment(t *testing.T) {
	s := New()
	run(s, click(30, 260))
	if !s.Detail || s.Slot != MainHand {
		t.Fatalf("click: %d %v", s.Slot, s.Detail)
	}
	run(s, click(30, 260))
	if s.Detail || s.Selected || s.Item(MainHand) != "blade" || !strings.Contains(texts(s), "Select an item") {
		t.Errorf("deselect: %+v", *s)
	}
	run(s, click(30, 260), click(400, 280), click(140, 215))
	if s.Pair != 2 {
		t.Errorf("pointer equip: pair %d picking %v", s.Pair, s.Picking)
	}
}

// Criterion 3: apply 12 to 13, preview 14, visit Effects, cancel back to 13.
func TestApplyPreviewEffectsCancel(t *testing.T) {
	s := New()
	run(s, x, right, a)
	if s.Base[0] != 13 || s.Left() != 2 {
		t.Fatalf("apply: %v %d", s.Base, s.Left())
	}
	run(s, left)
	if s.Base[0] != 13 || s.Delta[0] != 0 {
		t.Fatal("left must not remove an applied point")
	}
	run(s, right, y)
	if !s.Effects || s.Delta[0] != 1 || !strings.Contains(texts(s), "Back to Strength") {
		t.Fatal("effects over a draft")
	}
	run(s, b, x)
	if s.Base[0] != 13 || s.Delta[0] != 0 || s.Left() != 2 || !s.Editing || s.Row != 0 {
		t.Errorf("cancel: %v %v %d", s.Base, s.Delta, s.Left())
	}
	run(s, right, right, right)
	if s.Left() != 0 || !strings.Contains(texts(s), "No points left") {
		t.Errorf("pool: %d", s.Left())
	}
}

// Criterion 3: dirty exits, the two-row cancel and failed commits.
func TestDirtyExitsAndFailedCommit(t *testing.T) {
	draft := func() *State { s := New(); run(s, x, right); return s }
	for _, c := range []struct {
		in   Input
		want Exit
	}{{b, Stay}, {Input{Toggle: true}, Close}, {Input{PrevTab: true}, PrevTab}, {Input{NextTab: true}, NextTab}} {
		s := draft()
		if got := run(s, c.in); got != Stay || s.Dialog != LeaveDialog || s.Choice != 0 {
			t.Fatalf("%+v: exit %d dialog %d", c.in, got, s.Dialog)
		}
		if run(s, a); s.Dialog != NoDialog || s.Delta[0] != 1 {
			t.Fatal("keep editing")
		}
		if got := run(s, c.in, down, down, a); got != c.want || s.Delta[0] != 0 || s.Base[0] != 12 {
			t.Errorf("discard: exit %d want %d", got, c.want)
		}
		s = draft()
		got := run(s, c.in, fail, down, a)
		if got != Stay || !s.Failed || s.Dialog != LeaveDialog || s.Base[0] != 12 || s.Delta[0] != 1 {
			t.Fatalf("failed apply and leave: %d %+v", got, *s)
		}
		if got := run(s, a); got != c.want || s.Base[0] != 13 {
			t.Errorf("retry: exit %d base %d", got, s.Base[0])
		}
	}
	s := draft()
	run(s, down, right, x)
	if s.Dialog != CancelDialog || s.Choice != 0 {
		t.Fatal("two rows must ask")
	}
	run(s, down, a)
	if s.Spent() != 0 || !s.Editing {
		t.Error("discard stays in attributes")
	}
	s = draft()
	run(s, fail, a)
	if !s.Failed || s.Base[0] != 12 || s.Delta[0] != 1 || !strings.Contains(texts(s), "Apply failed") {
		t.Error("failed apply keeps the draft")
	}
	s = New()
	run(s, a, a, down, fail, a)
	if !s.Failed || s.Pair != 0 || !s.Picking {
		t.Error("failed equip keeps the pair")
	}
}

// Criterion 3: effects expire; the focus takes the next, then the previous,
// then the list is empty.
func TestEffectExpiry(t *testing.T) {
	s := New()
	run(s, y, down, skip)
	if len(s.Entries) != 6 || s.Entries[s.Focused].Name != "Violet charm" {
		t.Fatalf("next: %v", s.Entries[s.Focused])
	}
	run(s, down, down, down, down, down, skip, skip, skip, skip)
	if s.Entries[s.Focused].Name != "Iron resolve" {
		t.Errorf("previous: %v", s.Entries)
	}
	s = New()
	run(s, Input{CycleList: true}, y, skip)
	if len(s.Entries) != 0 || !strings.Contains(texts(s), "No active effects") {
		t.Errorf("empty: %v", s.Entries)
	}
	run(s, Input{CycleList: true}, Input{CycleList: true})
	if !strings.Contains(texts(s), "Effects unavailable") {
		t.Error("missing")
	}
	run(s, a)
	if len(s.Entries) != 7 {
		t.Error("retry")
	}
}
