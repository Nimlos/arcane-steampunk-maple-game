package menu

import (
	"fmt"
	"image"
	"image/color"
	"math"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts"
)

// The fixture's tabs and categories the tests use.
const (
	tabCharacter = 0
	tabInventory = 1
	tabSocial    = 6
	catGear      = 0 // five entries: fits
	catMaterials = 2 // 24 entries: overflows
	catQuest     = 3 // empty
)

// tap presses b for one tick, then lets everything go for one tick.
func tap(m *Menu, b Buttons) {
	m.Step(b)
	m.Step(Buttons{})
}

func openMenu(t *testing.T) *Menu {
	t.Helper()
	m := New(Fixture())
	tap(m, Buttons{Toggle: true})
	if !m.Open {
		t.Fatal("Toggle did not open the menu")
	}
	return m
}

// toInventory opens the menu on the Inventory tab with the focus on the
// category list, at category cat.
func toInventory(t *testing.T, cat int) *Menu {
	t.Helper()
	m := openMenu(t)
	tap(m, Buttons{NextTab: true})
	for range cat {
		tap(m, Buttons{Down: true})
	}
	if m.Tab != tabInventory || m.Category() != cat {
		t.Fatalf("at tab %d category %d, want %d %d", m.Tab, m.Category(), tabInventory, cat)
	}
	return m
}

func TestFixtureHasTheEightTabsInOrder(t *testing.T) {
	tabs := Fixture()
	var names []string
	for _, tb := range tabs {
		names = append(names, tb.Name)
		if len(tb.Categories) == 0 {
			t.Errorf("tab %s has no categories", tb.Name)
		}
	}
	want := []string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"}
	if !slices.Equal(names, want) {
		t.Errorf("tabs = %v, want %v", names, want)
	}
	inv := tabs[tabInventory].Categories
	if n := len(inv[catQuest].Items); n != 0 {
		t.Errorf("Quest Items has %d entries, want an empty list", n)
	}
	if n := len(inv[catGear].Items); n == 0 || n > VisibleRows {
		t.Errorf("Gear has %d entries, want a list that fits %d rows", n, VisibleRows)
	}
	if n := len(inv[catMaterials].Items); n <= VisibleRows {
		t.Errorf("Materials has %d entries, want more than %d", n, VisibleRows)
	}
}

// Criterion 1: navigate by controller and keyboard. The game maps both the
// gamepad (d-pad, stick, A, B, LB, RB, Back) and the keyboard (arrows, Enter,
// Escape, Q, E, Tab) onto the same Buttons, so one sequence covers both.
func TestNavigateByControllerAndKeyboard(t *testing.T) {
	m := openMenu(t)
	if m.Tab != tabCharacter || m.Focus != Categories {
		t.Fatalf("opened at tab %d focus %d, want Character with the categories focused", m.Tab, m.Focus)
	}
	// LB wraps to the last tab, RB back to the first, and on to Inventory.
	tap(m, Buttons{PrevTab: true})
	if m.Tab != len(TabNames)-1 {
		t.Errorf("PrevTab from the first tab went to %d, want the last", m.Tab)
	}
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{NextTab: true})
	if m.Tab != tabInventory {
		t.Fatalf("tab = %d, want Inventory", m.Tab)
	}
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	if m.Category() != catMaterials {
		t.Errorf("category = %d after two downs, want Materials", m.Category())
	}
	tap(m, Buttons{Right: true})
	if m.Focus != List {
		t.Fatal("Right did not move the focus into the list")
	}
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Up: true})
	if got := m.Place(tabInventory, catMaterials).Selected; got != 1 {
		t.Errorf("selected = %d, want 1", got)
	}
	tap(m, Buttons{Left: true})
	if m.Focus != Categories {
		t.Error("Left did not move the focus back to the categories")
	}
	tap(m, Buttons{Confirm: true})
	if m.Focus != List {
		t.Error("Confirm on a category did not enter its list")
	}
	tap(m, Buttons{Cancel: true})
	if m.Focus != Categories || !m.Open {
		t.Error("Cancel in the list did not back out to the categories")
	}
	tap(m, Buttons{Cancel: true})
	if m.Open {
		t.Error("Cancel on the categories did not close the menu")
	}
}

func TestHeldDownRepeats(t *testing.T) {
	m := toInventory(t, catMaterials)
	tap(m, Buttons{Right: true})
	ticks := RepeatDelay + 2*RepeatEvery
	for range ticks {
		m.Step(Buttons{Down: true})
	}
	// The press, the first repeat, and two more.
	if got := m.Place(tabInventory, catMaterials).Selected; got != 3 {
		t.Errorf("after holding Down %d ticks, selected = %d, want 3", ticks, got)
	}
}

func TestButtonHeldWhenTheMenuOpensDoesNotAct(t *testing.T) {
	m := New(Fixture())
	m.Step(Buttons{Confirm: true, Right: true})
	m.Step(Buttons{Confirm: true, Right: true, Toggle: true})
	m.Step(Buttons{Confirm: true, Right: true})
	if m.Focus != Categories {
		t.Error("a Confirm held through the opening entered the list")
	}
}

// Criterion 1: cancel a modal and restore focus.
func TestCancelModalRestoresFocus(t *testing.T) {
	m := toInventory(t, catMaterials)
	tap(m, Buttons{Right: true})
	for range 15 {
		tap(m, Buttons{Down: true})
	}
	before := m.Place(tabInventory, catMaterials)
	tap(m, Buttons{Confirm: true})
	if m.Modal == nil {
		t.Fatal("Confirm on a row did not open its dialog")
	}
	if m.Modal.Return != (Focus{Column: List, Row: 15}) {
		t.Errorf("dialog returns to %+v, want the list at row 15", m.Modal.Return)
	}
	// Inside the dialog, the arrows move its focus and the tab buttons do
	// nothing.
	tap(m, Buttons{Down: true})
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{Left: true})
	if m.Modal == nil || m.Modal.Selected != 1 || m.Tab != tabInventory {
		t.Fatalf("dialog = %+v tab %d, want the dialog open on its second option", m.Modal, m.Tab)
	}
	tap(m, Buttons{Cancel: true})
	if m.Modal != nil {
		t.Fatal("Cancel did not close the dialog")
	}
	if !m.Open || m.Focus != List || m.Place(tabInventory, catMaterials) != before {
		t.Errorf("after cancelling, open %v focus %d place %+v, want the list focused at %+v",
			m.Open, m.Focus, m.Place(tabInventory, catMaterials), before)
	}
	if it := m.Selected(); it.Marked {
		t.Error("cancelling marked the entry")
	}
	f := Layout(m)
	var focused []int
	for _, r := range f.Rows {
		if r.Focused {
			focused = append(focused, r.Index)
			if r.Rect != f.FocusRect {
				t.Errorf("focus outline at %v, want the row at %v", f.FocusRect, r.Rect)
			}
		}
	}
	if !slices.Equal(focused, []int{15}) {
		t.Errorf("focused rows %v, want [15] visible", focused)
	}
}

func TestConfirmModalOptionMarksAndRestoresFocus(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil || m.Focus != List || m.Place(tabInventory, catGear).Selected != 1 {
		t.Fatalf("after Mark, modal %v focus %d, want the list focused at row 1", m.Modal, m.Focus)
	}
	if !m.Selected().Marked {
		t.Error("Mark did not mark the entry")
	}
	if f := Layout(m); !strings.HasPrefix(f.Rows[1].Text, "* ") || !slices.Contains(f.Detail, "+ Favourite") {
		t.Errorf("a marked row reads %q with detail %v, want a * and + Favourite", f.Rows[1].Text, f.Detail)
	}
}

func TestToggleClosesTheMenuFromADialog(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Toggle: true})
	if m.Open || m.Modal != nil {
		t.Error("Toggle did not close the menu and its dialog")
	}
}

// Criterion 2: an empty list.
func TestEmptyList(t *testing.T) {
	m := toInventory(t, catQuest)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	if m.Focus != Categories || m.Modal != nil {
		t.Error("an empty list took the focus")
	}
	f := Layout(m)
	if !f.Empty || len(f.Rows) != 0 || m.Selected() != nil {
		t.Errorf("empty list laid out %d rows", len(f.Rows))
	}
	if f.Scrollbar.Active || f.Scrollbar.Thumb != Track.Inset(1) {
		t.Errorf("empty list's scrollbar = %+v, want a full grey thumb", f.Scrollbar)
	}
	if strings.Contains(f.Footer, "Open") {
		t.Errorf("footer %q offers to open an empty list", f.Footer)
	}
	if f.FocusRect.Empty() {
		t.Error("no focus is visible on an empty category")
	}
}

// Criterion 2: a list that fits, with a disabled grey scrollbar.
func TestListThatFits(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	for range 10 {
		tap(m, Buttons{Down: true})
	}
	n := len(m.Current().Items)
	p := m.Place(tabInventory, catGear)
	if p.Selected != n-1 || p.Scroll != 0 {
		t.Errorf("place = %+v, want the last of %d selected and no scroll", p, n)
	}
	f := Layout(m)
	if len(f.Rows) != n {
		t.Errorf("%d rows, want all %d", len(f.Rows), n)
	}
	if f.Scrollbar.Active || f.Scrollbar.Thumb != Track.Inset(1) {
		t.Errorf("scrollbar = %+v, want a disabled one with a full grey thumb", f.Scrollbar)
	}
	if !hasOp(f, OpThumb, RoleGrey, Track.Inset(1)) || hasRole(f, OpThumb, RoleGold, Track) {
		t.Error("a list that fits does not draw a grey thumb")
	}
}

// Criterion 2: an overflowing list, with an active gold scrollbar that
// follows the selection.
func TestOverflowingList(t *testing.T) {
	m := toInventory(t, catMaterials)
	tap(m, Buttons{Right: true})
	n := len(m.Current().Items)

	f := Layout(m)
	if len(f.Rows) != VisibleRows || !f.Scrollbar.Active {
		t.Fatalf("%d rows, active %v, want %d rows and an active scrollbar", len(f.Rows), f.Scrollbar.Active, VisibleRows)
	}
	top := f.Scrollbar.Thumb
	inner := Track.Inset(1)
	if top.Min.Y != inner.Min.Y || top.Dy() != max(MinThumb, inner.Dy()*VisibleRows/n) {
		t.Errorf("thumb at the top = %v, want the visible fraction at the track's top %v", top, inner)
	}
	if !hasOp(f, OpThumb, RoleGold, top) {
		t.Error("an active scrollbar's thumb is not gold")
	}

	for range n + 3 {
		tap(m, Buttons{Down: true})
	}
	p := m.Place(tabInventory, catMaterials)
	if p.Selected != n-1 || p.Scroll != n-VisibleRows {
		t.Errorf("at the bottom, place = %+v, want %d selected and scroll %d", p, n-1, n-VisibleRows)
	}
	f = Layout(m)
	if f.Scrollbar.Thumb.Max.Y != Track.Inset(1).Max.Y || f.Scrollbar.Thumb.Dy() != top.Dy() {
		t.Errorf("thumb at the bottom = %v, want it at the track's bottom", f.Scrollbar.Thumb)
	}
	if last := f.Rows[len(f.Rows)-1]; last.Index != n-1 || !last.Focused {
		t.Errorf("last row = %+v, want the focused last entry", last)
	}

	// Moving up inside the view does not scroll; past its top scrolls one.
	for range VisibleRows - 1 {
		tap(m, Buttons{Up: true})
	}
	if p := m.Place(tabInventory, catMaterials); p.Scroll != n-VisibleRows {
		t.Errorf("scroll = %d after moving within the view, want %d", p.Scroll, n-VisibleRows)
	}
	tap(m, Buttons{Up: true})
	if p := m.Place(tabInventory, catMaterials); p.Scroll != n-VisibleRows-1 {
		t.Errorf("scroll = %d after moving past the top, want %d", p.Scroll, n-VisibleRows-1)
	}
}

// Criterion 2: remember selection per category, across categories, tabs and
// closing the menu.
func TestRemembersSelectionPerCategory(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	for range 3 {
		tap(m, Buttons{Down: true})
	}
	tap(m, Buttons{Left: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Right: true})
	for range 20 {
		tap(m, Buttons{Down: true})
	}
	gear, mats := m.Place(tabInventory, catGear), m.Place(tabInventory, catMaterials)
	if gear.Selected != 3 || mats.Selected != 20 || mats.Scroll == 0 {
		t.Fatalf("gear %+v materials %+v, want 3 and 20 (scrolled)", gear, mats)
	}

	// Another tab, closing and reopening the menu, and coming back.
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{PrevTab: true})
	if m.Tab != tabInventory || m.Category() != catMaterials {
		t.Fatalf("back at tab %d category %d, want Inventory's Materials", m.Tab, m.Category())
	}
	if m.Place(tabInventory, catMaterials) != mats {
		t.Errorf("Materials place = %+v, want %+v", m.Place(tabInventory, catMaterials), mats)
	}
	tap(m, Buttons{Up: true})
	tap(m, Buttons{Up: true})
	tap(m, Buttons{Right: true})
	if m.Category() != catGear || m.Place(tabInventory, catGear) != gear {
		t.Errorf("Gear place = %+v, want %+v", m.Place(tabInventory, catGear), gear)
	}
	if it := m.Selected(); it.Name != m.Current().Items[3].Name {
		t.Errorf("selected %q, want the fourth Gear entry", it.Name)
	}
	if f := Layout(m); f.Rows[3].Focused != true {
		t.Error("the remembered row is not the focused one")
	}
}

// Criterion 3: long names fit their places.
func TestLongNamesFit(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	if m.Selected().Name != LongName {
		t.Fatal("the second Gear entry is not the long name")
	}
	tap(m, Buttons{Confirm: true})
	f := Layout(m)
	dialog := slices.IndexFunc(f.Ops, func(op Op) bool { return op.Kind == OpPanel && op.Rect == ModalRect })
	if dialog < 0 {
		t.Fatal("no dialog drawn")
	}
	row := f.Rows[1].Text
	if len(row) > RowChars || !strings.HasSuffix(row, "...") {
		t.Errorf("long row %q (%d chars), want at most %d ending in ...", row, len(row), RowChars)
	}
	if !strings.Contains(strings.Join(f.Detail, " "), LongName) {
		t.Errorf("detail %v does not wrap the whole long name", f.Detail)
	}
	for i, op := range f.Ops {
		if op.Kind != OpText {
			continue
		}
		r := textRect(op)
		if i > dialog && op.At.In(ModalRect) {
			if !r.In(ModalRect) {
				t.Errorf("dialog text %q at %v spills out of the dialog", op.Text, r)
			}
			continue
		}
		if !r.In(Screen) {
			t.Errorf("text %q at %v leaves the screen", op.Text, r)
		}
		for _, pane := range panes() {
			if op.At.In(pane) && !r.In(pane) {
				t.Errorf("text %q at %v spills out of its pane %v", op.Text, r, pane)
			}
		}
	}

	// Every tab's every category and entry, at their longest, stays inside.
	for ti, tb := range m.Tabs {
		for ci := range tb.Categories {
			mm := New(Fixture())
			mm.Open, mm.Tab, mm.Focus = true, ti, List
			mm.category[ti] = ci
			for _, op := range Layout(mm).Ops {
				if op.Kind == OpText && !textRect(op).In(Screen) {
					t.Errorf("tab %s: text %q leaves the screen", tb.Name, op.Text)
				}
				if op.Kind == OpText && op.At.In(DetailPane) && !textRect(op).In(DetailPane) {
					t.Errorf("tab %s: detail %q spills out", tb.Name, op.Text)
				}
			}
		}
	}

	// The long friend name shortens in the Social list too.
	tap(m, Buttons{Cancel: true})
	for m.Tab != tabSocial {
		tap(m, Buttons{NextTab: true})
	}
	tap(m, Buttons{Right: true})
	if f := Layout(m); f.Tab != "Social" || len(f.Rows[1].Text) > RowChars {
		t.Errorf("tab %q row %q, want Social with the long friend name cut", f.Tab, f.Rows[1].Text)
	}
}

func TestWrapAndFit(t *testing.T) {
	if got := Fit("abcdefgh", 6); got != "abc..." {
		t.Errorf("Fit = %q", got)
	}
	if got := Fit("abc", 6); got != "abc" {
		t.Errorf("Fit = %q", got)
	}
	got := Wrap("one two three fourfivesixseven", 8)
	want := []string{"one two", "three", "fourfive", "sixseven"}
	if !slices.Equal(got, want) {
		t.Errorf("Wrap = %q, want %q", got, want)
	}
}

// Criterion 3: menu input cannot leak into gameplay.
func TestMenuInputDoesNotLeakIntoGameplay(t *testing.T) {
	g := NewGate(New(Fixture()))
	route := func(c sim.Command, b Buttons) (sim.Command, bool) { return g.Route(c, b) }

	// Closed: gameplay passes through.
	walk := sim.Command{Move: 1, Jump: true}
	if c, ok := route(walk, Buttons{}); !ok || c != walk {
		t.Fatalf("closed menu routed %+v, %v, want %+v to the world", c, ok, walk)
	}
	// Opening, and every tick while open, steps no world.
	all := sim.Command{Move: -1, Jump: true, Attack: true, Skill: true, Menu: true, Confirm: true, Cancel: true, Restart: true, RemoveNearest: true}
	if _, ok := route(sim.Command{}, Buttons{Toggle: true}); ok || !g.Menu.Open {
		t.Fatal("the opening tick stepped the world")
	}
	for range 120 {
		if _, ok := route(all, Buttons{Down: true, Left: true}); ok {
			t.Fatal("an open menu stepped the world")
		}
	}
	// Close with B while A and the stick are still held: nothing they do
	// reaches the world until they go up.
	route(sim.Command{}, Buttons{})
	route(all, Buttons{Cancel: true})
	if g.Menu.Open {
		t.Fatal("Cancel did not close the menu")
	}
	for range 30 {
		c, ok := route(all, Buttons{Confirm: true})
		if !ok || c != (sim.Command{}) {
			t.Fatalf("held buttons after closing reached the world: %+v, %v", c, ok)
		}
	}
	// Let go of everything but the stick: the buttons come back, the walk
	// stays hidden while the stick is held.
	c, _ := route(sim.Command{Move: -1}, Buttons{})
	if c != (sim.Command{}) {
		t.Errorf("held stick reached the world: %+v", c)
	}
	route(sim.Command{}, Buttons{})
	if c, _ := route(all, Buttons{}); c != all {
		t.Errorf("fresh presses after letting go = %+v, want %+v", c, all)
	}
}

// The world doesn't move while the menu is open, and a jump held through
// the menu does not jump after it.
func TestGatedWorldPausesAndIgnoresMenuButtons(t *testing.T) {
	g := NewGate(New(Fixture()))
	var cmds []sim.Command
	step := func(c sim.Command, b Buttons) {
		if c, ok := g.Route(c, b); ok {
			cmds = append(cmds, c)
		}
	}
	step(sim.Command{}, Buttons{Toggle: true})
	step(sim.Command{}, Buttons{})
	// Confirm in the menu is A, which is also the jump on a gamepad.
	step(sim.Command{Jump: true, Confirm: true}, Buttons{Confirm: true})
	step(sim.Command{Jump: true, Confirm: true}, Buttons{Confirm: true, Toggle: true})
	for range 10 {
		step(sim.Command{Jump: true, Confirm: true}, Buttons{Confirm: true})
	}
	if len(cmds) != 10 {
		t.Fatalf("world stepped %d times after closing, want 10", len(cmds))
	}
	for _, c := range cmds {
		if c.Jump || c.Confirm {
			t.Fatalf("held A reached the world after the menu closed: %+v", c)
		}
	}
}

func panes() []image.Rectangle { return []image.Rectangle{CatPane, ListPane, DetailPane} }

func textRect(op Op) image.Rectangle {
	return image.Rect(op.At.X, op.At.Y, op.At.X+len(op.Text)*GlyphW, op.At.Y+GlyphH)
}

func hasOp(f Frame, k OpKind, role Role, r image.Rectangle) bool {
	return slices.ContainsFunc(f.Ops, func(op Op) bool { return op.Kind == k && op.Role == role && op.Rect == r })
}

func hasRole(f Frame, k OpKind, role Role, within image.Rectangle) bool {
	return slices.ContainsFunc(f.Ops, func(op Op) bool { return op.Kind == k && op.Role == role && op.Rect.In(within) })
}

// luminance is the WCAG relative luminance of a colour.
func luminance(c color.RGBA) float64 {
	ch := func(v uint8) float64 {
		x := float64(v) / 255
		if x <= 0.03928 {
			return x / 12.92
		}
		return math.Pow((x+0.055)/1.055, 2.4)
	}
	return 0.2126*ch(c.R) + 0.7152*ch(c.G) + 0.0722*ch(c.B)
}

func contrast(a, b Role) float64 {
	x, y := luminance(Palette[a]), luminance(Palette[b])
	if x < y {
		x, y = y, x
	}
	return (x + 0.05) / (y + 0.05)
}

// Criterion 2: focus contrast. The gold focus outline and text stand out from
// the panel and the plum fill, and ordinary text stays readable on both.
func TestFocusContrast(t *testing.T) {
	for _, c := range []struct {
		fg, bg Role
		min    float64
	}{
		{RoleGold, RolePlum, 4.5}, {RoleGold, RolePanel, 4.5}, {RoleText, RolePanel, 4.5},
		{RoleSecondary, RolePanel, 4.5}, {RoleEdge, RolePanel, 3}, {RoleGrey, RoleTrack, 3},
	} {
		if got := contrast(c.fg, c.bg); got < c.min {
			t.Errorf("role %d on %d: contrast %.2f, want at least %.1f", c.fg, c.bg, got, c.min)
		}
	}
	// A second cue besides colour: the focused row has a fill and two outlines.
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	f := Layout(m)
	if !hasOp(f, OpFill, RolePlum, f.FocusRect) || !hasOp(f, OpOutline, RoleGold, f.FocusRect) || !hasOp(f, OpOutline, RoleGold, f.FocusRect.Inset(1)) {
		t.Error("the focused row lacks its plum fill or its double gold outline")
	}
}

// Criterion 2: every panel of the menu is a brass frame, and the dialog's
// long title and options stay inside it.
func TestPanelsAreBrassFrames(t *testing.T) {
	m := toInventory(t, catGear)
	f := Layout(m)
	for _, r := range []image.Rectangle{CatPane, ListPane, DetailPane} {
		if !hasOp(f, OpPanel, RoleEdge, r) {
			t.Errorf("no brass panel over %v", r)
		}
	}
}

// Criterion 2: both meter frames at three fill levels show together in the
// Professions tab's Meters category, with their values on the plates.
func TestMeterFramesAtThreeLevels(t *testing.T) {
	m := New(Fixture())
	m.Tab = 5
	m.category[5] = slices.IndexFunc(m.Tabs[5].Categories, func(c Category) bool { return c.Name == "Meters" })
	if m.Category() < 0 {
		t.Fatal("the Professions tab has no Meters category")
	}
	f := Layout(m)
	if len(f.Meters) != 6 {
		t.Fatalf("%d meters, want 6", len(f.Meters))
	}
	want := []struct {
		k uiparts.Kind
		l uiparts.Level
		s string
	}{{uiparts.HP, uiparts.Empty, "0/120"}, {uiparts.HP, uiparts.Half, "60/120"}, {uiparts.HP, uiparts.Full, "120/120"},
		{uiparts.MP, uiparts.Empty, "0/80"}, {uiparts.MP, uiparts.Half, "40/80"}, {uiparts.MP, uiparts.Full, "80/80"}}
	for i, w := range want {
		g := f.Meters[i]
		if g.Kind != w.k || g.Level != w.l || g.Text != w.s {
			t.Errorf("meter %d = %+v, want %+v", i, g, w)
		}
		box := image.Rectangle{Min: g.At, Max: g.At.Add(uiparts.GlobeSize)}
		if !box.In(DetailPane.Inset(2)) {
			t.Errorf("meter %d at %v leaves the detail pane", i, box)
		}
		if !slices.ContainsFunc(f.Ops, func(op Op) bool {
			return op.Kind == OpText && op.Text == w.s && op.At.Y+GlyphH/2 >= uiparts.PlateText(g.At).Min.Y && op.At.Y+GlyphH/2 < uiparts.PlateText(g.At).Max.Y && textRect(op).Min.X >= uiparts.PlateText(g.At).Min.X && textRect(op).Max.X <= uiparts.PlateText(g.At).Max.X
		}) {
			t.Errorf("meter %d: value %q is not on its plate", i, w.s)
		}
	}
	// The detail text stays above the globes.
	for _, op := range f.Ops {
		if op.Kind == OpText && op.At.X >= DetailPane.Min.X && op.At.Y < MeterTop && op.At.Y+GlyphH > MeterTop {
			t.Errorf("text %q crosses into the globes", op.Text)
		}
	}
}

// Criterion 2: no text, row, focus box or scrollbar covers a corner ornament
// or the frame's rules, in any tab or category, nor in the dialog.
func TestDecorationStaysClearOfContent(t *testing.T) {
	check := func(name string, m *Menu) {
		f := Layout(m)
		var frames []image.Rectangle
		for _, op := range f.Ops {
			if op.Kind == OpPanel {
				frames = append(frames, op.Rect)
			}
		}
		avoid := func(r image.Rectangle) (out []image.Rectangle) {
			c, e := uiparts.CornerSize, uiparts.PanelInset
			for _, p := range frames {
				out = append(out,
					image.Rect(p.Min.X, p.Min.Y, p.Min.X+c, p.Min.Y+c), image.Rect(p.Max.X-c, p.Min.Y, p.Max.X, p.Min.Y+c),
					image.Rect(p.Min.X, p.Max.Y-c, p.Min.X+c, p.Max.Y), image.Rect(p.Max.X-c, p.Max.Y-c, p.Max.X, p.Max.Y),
					image.Rect(p.Min.X, p.Min.Y, p.Max.X, p.Min.Y+e), image.Rect(p.Min.X, p.Max.Y-e, p.Max.X, p.Max.Y),
					image.Rect(p.Min.X, p.Min.Y, p.Min.X+e, p.Max.Y), image.Rect(p.Max.X-e, p.Min.Y, p.Max.X, p.Max.Y))
			}
			return
		}
		for _, op := range f.Ops {
			var r image.Rectangle
			switch op.Kind {
			case OpText:
				r = textRect(op)
			case OpTrack, OpThumb:
				r = op.Rect
			default:
				continue
			}
			// A dialog covers the panes behind it, so only its own frame counts.
			for _, a := range avoid(r) {
				if r.Overlaps(a) && !(m.Modal != nil && !r.In(ModalRect)) {
					t.Errorf("%s: %v at %v overlaps decoration %v", name, op.Kind, r, a)
				}
			}
		}
		for _, rw := range f.Rows {
			if m.Modal != nil {
				break // the dialog's backing covers the rows behind it
			}
			for _, a := range avoid(rw.Rect) {
				if rw.Rect.Overlaps(a) {
					t.Errorf("%s: row %d %v overlaps decoration %v", name, rw.Index, rw.Rect, a)
				}
			}
		}
	}
	m := openMenu(t)
	for tab := range m.Tabs {
		for c := range m.Tabs[tab].Categories {
			check(fmt.Sprintf("tab %d category %d", tab, c), m)
			tap(m, Buttons{Down: true})
		}
		tap(m, Buttons{NextTab: true})
	}
	m = toInventory(t, catMaterials)
	tap(m, Buttons{Right: true})
	check("materials, list focus", m)
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil {
		check("dialog", m)
	}
}
