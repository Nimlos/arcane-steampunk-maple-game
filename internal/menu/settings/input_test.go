package settings

import (
	"errors"
	"testing"
)

// rig drives a Session tick by tick.
type rig struct {
	t    *testing.T
	s    *Session
	held Buttons
	sx   float64
	sy   float64
	left Dest
	n    int // tick count
}

func newRig(t *testing.T, p *Profile) *rig {
	r := &rig{t: t, s: NewSession(p)}
	r.tick() // neutral opening tick
	return r
}

func (r *rig) tick() Dest {
	d := r.s.Step(Input{Held: r.held, StickX: r.sx, StickY: r.sy})
	r.n++
	if d != DestNone {
		r.left = d
	}
	return d
}

func (r *rig) hold(b Buttons)    { r.held |= b }
func (r *rig) release(b Buttons) { r.held &^= b }
func (r *rig) ticks(n int) {
	for range n {
		r.tick()
	}
}

// tap presses for one tick then releases for one tick.
func (r *rig) tap(b Buttons) Dest {
	r.hold(b)
	d := r.tick()
	r.release(b)
	if d2 := r.tick(); d == DestNone {
		d = d2
	}
	return d
}

func (r *rig) vals() [3]int {
	return [3]int{r.s.M.Value(self), r.s.M.Value(party), r.s.M.Value(others)}
}

func (r *rig) holdTo(b Buttons, id string, want int) {
	r.hold(b)
	for i := 0; i < 400 && r.s.M.Value(id) != want; i++ {
		r.tick()
	}
	r.release(b)
	r.tick()
}

func TestRepeatFiveStepsTick21ThenEverySix(t *testing.T) {
	r := newRig(t, Controller)
	r.hold(Left)
	got := map[int]int{}
	for i := 0; i <= 27; i++ {
		r.tick()
		got[i] = r.s.M.Value(self)
	}
	for tick, want := range map[int]int{0: 95, 20: 95, 21: 90, 26: 90, 27: 85} {
		if got[tick] != want {
			t.Fatalf("tick %d self %d, want %d", tick, got[tick], want)
		}
	}
	if r.vals()[1] != 70 || r.vals()[2] != 30 {
		t.Fatal("party and others must not change")
	}
}

func TestEndpointClampsAndRepeatStops(t *testing.T) {
	r := newRig(t, Controller)
	r.holdTo(Left, self, 0)
	r.hold(Left)
	r.ticks(60)
	if r.vals()[0] != 0 {
		t.Fatalf("clamp low: %d", r.vals()[0])
	}
	r.release(Left)
	r.tick()
	r.hold(Right)
	r.ticks(400)
	if r.vals()[0] != 100 {
		t.Fatalf("clamp high: %d", r.vals()[0])
	}
}

func TestFreshToggleAndChoiceBehaviour(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(B)
	r.tap(Down) // accessibility
	r.tap(A)
	if r.s.FocusID() != "accessibility.colour_cues" {
		t.Fatal(r.s.FocusID())
	}
	r.tap(Left) // choices wrap
	if r.s.M.Value("accessibility.colour_cues") != 2 {
		t.Fatal("choice must wrap to the last option")
	}
	r.tap(Down)
	r.tap(Left) // fresh Left sets Off, already Off
	if r.s.M.Value("accessibility.reduce_flashing") != 0 {
		t.Fatal("Left sets Off")
	}
	r.tap(Right)
	r.tap(Right)
	if r.s.M.Value("accessibility.reduce_flashing") != 1 {
		t.Fatal("Right sets On and stays On")
	}
	// A held choice never repeats past its first step.
	r.tap(Up)
	before := r.s.M.Value("accessibility.colour_cues")
	r.hold(Right)
	r.ticks(60)
	r.release(Right)
	if r.s.M.Value("accessibility.colour_cues") != (before+1)%3 {
		t.Fatal("held choice must step once")
	}
}

func TestRowStopsAtEndsAndMemoryRestoresRowAndOffset(t *testing.T) {
	r := newRig(t, Controller)
	for range 8 {
		r.tap(Down)
	}
	if r.s.FocusID() != "interface.chat" {
		t.Fatal("down must stop at the last row:", r.s.FocusID())
	}
	if got := r.s.ListOffset("interface"); got != 43 {
		t.Fatalf("offset %d, want 43 after five Downs and more", got)
	}
	r.tap(B)
	if r.s.Level() != LevelCategory {
		t.Fatal("B returns to category")
	}
	r.tap(Up)
	r.tap(Down)
	r.tap(Right) // restores row
	if r.s.Level() != LevelRow || r.s.FocusID() != "interface.chat" || r.s.ListOffset("interface") != 43 {
		t.Fatal("row and offset not restored", r.s.FocusID())
	}
	for range 8 {
		r.tap(Up)
	}
	if r.s.FocusID() != "interface.self" || r.s.ListOffset("interface") != 0 {
		t.Fatal("up must stop at the first row", r.s.FocusID())
	}
}

func TestEmptyAndUnavailableStates(t *testing.T) {
	m := NewWith([]Category{{"a", "A", nil}, {"b", "B", []Row{{"b.x", "X", Slider, nil, 50}}}})
	s := NewSessionWith(m, Controller)
	s.Step(Input{})
	if s.Level() != LevelCategory || s.FocusID() != "category:a" {
		t.Fatal("empty category keeps focus on its plate")
	}
	s.Step(Input{Held: A})
	s.Step(Input{})
	if s.Level() != LevelCategory {
		t.Fatal("A on an empty category stays put")
	}
	if p := s.Footer()[1]; p.Enabled {
		t.Fatal("Select is muted on an empty category")
	}
	s.Step(Input{Held: Down})
	s.Step(Input{})
	s.Step(Input{Held: A})
	s.Step(Input{})
	s.SetUnavailable("b.x", "Needs a controller")
	s.Step(Input{Held: Right})
	if s.M.Value("b.x") != 50 || s.Unavailable("b.x") == "" {
		t.Fatal("unavailable row must not change and must explain why")
	}
	if s.Footer()[1].Enabled {
		t.Fatal("Adjust muted on unavailable row")
	}
}

func TestVectorUndoAfterApply(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(Left)
	r.tap(Left)
	r.tap(A)
	r.tap(Left)
	r.tap(Left)
	r.tap(X)
	if r.vals() != [3]int{90, 70, 30} || r.s.M.Value(self) != r.s.M.AppliedValue(self) {
		t.Fatalf("after X %v", r.vals())
	}
	if r.s.M.CanUndo() || r.s.Footer()[4].Enabled {
		t.Fatal("second X disabled")
	}
	r.tap(X)
	if r.s.FocusID() != self || r.vals()[0] != 90 {
		t.Fatal("focus and value unchanged")
	}
}

func TestVectorAllZeroThenUndo(t *testing.T) {
	r := newRig(t, Controller)
	r.holdTo(Left, self, 0)
	r.tap(Down)
	r.holdTo(Left, party, 0)
	r.tap(Down)
	r.holdTo(Left, others, 0)
	if r.vals() != [3]int{0, 0, 0} {
		t.Fatal(r.vals())
	}
	r.tap(X)
	if r.vals() != [3]int{100, 70, 30} {
		t.Fatal(r.vals())
	}
}

// editTwoCategories leaves Self 95 and Reduce flashing On, focus on the latter.
func editTwoCategories(r *rig) {
	r.tap(Left)
	r.tap(B)
	r.tap(Down)
	r.tap(A)
	r.tap(Down)
	r.tap(Right)
}

func TestVectorTwoCategoriesDefaultsAndUndoStartOnCancel(t *testing.T) {
	r := newRig(t, Controller)
	editTwoCategories(r)
	if r.s.M.Value(self) != 95 || r.s.M.Value("accessibility.reduce_flashing") != 1 {
		t.Fatal("edits")
	}
	if !r.s.M.DirtyCategory("interface") || !r.s.M.DirtyCategory("accessibility") {
		t.Fatal("both categories dirty")
	}
	if !r.s.M.Still() || r.s.Preview().Phase != PreviewHold {
		t.Fatal("reduce flashing holds the preview at tick 21")
	}
	foc := r.s.FocusID()
	for _, b := range []Buttons{X, Y} {
		r.tap(b)
		if m := r.s.Modal(); m.Selected != 0 || m.Options[0] != "Cancel" {
			t.Fatalf("modal must start on Cancel: %+v", m)
		}
		r.tap(Left)
		r.tap(Down) // underlying actions are blocked
		r.tap(B)
		if r.s.Modal().Kind != ModalNone || r.s.FocusID() != foc || r.s.M.Value(self) != 95 || r.s.M.Value("accessibility.reduce_flashing") != 1 {
			t.Fatal("cancel must keep edits and focus")
		}
	}
	r.tap(Y)
	r.tap(Right)
	r.tap(A)
	if r.s.M.Value("accessibility.reduce_flashing") != 0 || r.s.M.Value(self) != 95 || r.s.M.ManualPause {
		t.Fatal("confirmed Y resets only Accessibility")
	}
	if r.s.M.Still() {
		t.Fatal("still must clear")
	}
	r.tap(X) // one dirty category: no dialog
	if r.s.Modal().Kind != ModalNone || r.s.M.Value(self) != 100 {
		t.Fatal("single-category Undo needs no dialog")
	}
}

func TestUndoMultiCategoryConfirmed(t *testing.T) {
	r := newRig(t, Controller)
	editTwoCategories(r)
	r.tap(X)
	r.tap(Right)
	r.tap(A)
	if r.s.M.Dirty() || r.s.Modal().Kind != ModalNone {
		t.Fatal("confirmed Undo restores baseline")
	}
}

func TestDefaultsOnCleanCategoryNeedsNoDialog(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(B)
	r.tap(Down)
	r.tap(A)
	r.tap(Down)
	r.tap(Down) // text size
	r.tap(Right)
	r.tap(A) // applied: category is clean but off its default
	if r.s.M.DirtyCategory("accessibility") || r.s.M.AtDefaults("accessibility") {
		t.Fatal("setup")
	}
	r.tap(Y)
	if r.s.Modal().Kind != ModalNone || !r.s.M.AtDefaults("accessibility") || !r.s.M.Dirty() {
		t.Fatal("clean category Defaults applies without a dialog")
	}
}

func TestPromptParityAndFooterSlots(t *testing.T) {
	a, b := newRig(t, Controller), newRig(t, Keyboard)
	for step := 0; step < 3; step++ {
		fa, fb := a.s.Footer(), b.s.Footer()
		if len(fa) != len(fb) {
			t.Fatal("slot counts differ")
		}
		for i := range fa {
			if fa[i].Slot != fb[i].Slot || fa[i].Label != fb[i].Label || fa[i].Enabled != fb[i].Enabled {
				t.Fatalf("prompt %d differs: %+v vs %+v", i, fa[i], fb[i])
			}
		}
		if fa[0].Glyph == fb[0].Glyph {
			t.Fatal("glyphs must follow the device")
		}
		a.tap(Left)
		b.tap(Left)
		a.tap(B)
		b.tap(B)
	}
	r := newRig(t, Controller)
	rows := r.s.Footer()
	if rows[0].Label != "Category" || rows[1].Label != "Adjust" || rows[3].Label != "Apply" || rows[3].Enabled || rows[4].Enabled {
		t.Fatalf("row footer %+v", rows)
	}
	r.tap(B)
	cats := r.s.Footer()
	if cats[0].Label != "Back" || cats[1].Label != "Select" || cats[3].Enabled {
		t.Fatalf("category footer %+v", cats)
	}
}

func TestKeyboardProfileMapsToSameActions(t *testing.T) {
	for raw, want := range map[string]Buttons{
		"key:Enter": A, "key:Escape": B, "key:Backspace": B, "key:Q": L, "key:E": R, "key:Tab": R,
		"key:Space": ZR, "key:X": X, "key:Y": Y, "key:ArrowLeft": Left,
	} {
		if got := Keyboard.Mask([]string{raw}); got != want {
			t.Fatalf("%s = %b, want %b", raw, got, want)
		}
	}
	if Controller.Mask([]string{"gamepad:RT", "gamepad:Start", "gamepad:LB", "nonsense"}) != ZR|Close|L {
		t.Fatal("controller mask")
	}
}

func TestBackTabAndCloseRequestsWhenClean(t *testing.T) {
	for _, c := range []struct {
		b    Buttons
		want Dest
	}{{L, DestPrevTab}, {R, DestNextTab}, {Close, DestClose}} {
		r := newRig(t, Controller)
		if d := r.tap(c.b); d != c.want {
			t.Fatalf("%b -> %v, want %v", c.b, d, c.want)
		}
	}
	r := newRig(t, Controller)
	r.tap(B)
	if d := r.tap(B); d != DestBack {
		t.Fatalf("category B = %v", d)
	}
}

func TestZRManualPauseAndReductionsEitherOrder(t *testing.T) {
	r := newRig(t, Controller)
	r.ticks(10)
	if r.s.Preview().Phase != 10+1-1 && r.s.Preview().Paused {
		t.Fatal("running preview")
	}
	r.tap(ZR)
	if !r.s.M.ManualPause || !r.s.Preview().Paused || r.s.Preview().Phase != PreviewHold {
		t.Fatal("ZR pauses at tick 21")
	}
	if r.s.M.Dirty() {
		t.Fatal("pause is independent of the draft")
	}
	for _, order := range [][2]string{{"accessibility.reduce_flashing", "accessibility.reduce_motion"}, {"accessibility.reduce_motion", "accessibility.reduce_flashing"}} {
		s := NewSession(Controller)
		s.M.ManualPause = false
		s.M.Set(order[0], 1)
		s.M.Set(order[1], 1)
		s.Step(Input{})
		if !s.Preview().Still || s.Preview().Phase != PreviewHold {
			t.Fatal("either reduction forces Still")
		}
		s.M.Set(order[0], 0)
		s.Step(Input{})
		if !s.Preview().Still {
			t.Fatal("one reduction left")
		}
		s.M.Set(order[1], 0)
		s.Step(Input{})
		if s.Preview().Still || s.Preview().Paused || s.Preview().Phase != PreviewHold+1 {
			t.Fatalf("both cleared resumes from the displayed pose: %+v", s.Preview())
		}
	}
	// Manual preference survives both reductions and is restored.
	s := NewSession(Controller)
	s.M.ManualPause = true
	s.M.Set("accessibility.reduce_motion", 1)
	s.M.Set("accessibility.reduce_motion", 0)
	if !s.Paused() {
		t.Fatal("manual preference restored")
	}
	// ZR is ignored while a reduction forces Still.
	s2 := NewSession(Controller)
	s2.Step(Input{})
	s2.M.Set("accessibility.reduce_motion", 1)
	s2.Step(Input{Held: ZR})
	if s2.M.ManualPause {
		t.Fatal("ZR cue removed while reduced")
	}
	// Frames are identical while held and edits show at once.
	p1 := s2.Preview()
	s2.Step(Input{})
	s2.M.Set(self, 40)
	p2 := s2.Preview()
	if p1.Phase != p2.Phase || p2.Self != 40 {
		t.Fatal("held phase, immediate intensity")
	}
}

func TestDefaultsAndUndoUpdateStill(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(B)
	r.tap(Down)
	r.tap(A)
	r.tap(Down)
	r.tap(Right)
	if !r.s.M.Still() {
		t.Fatal("still")
	}
	r.tap(X)
	if r.s.M.Still() {
		t.Fatal("Undo clears reduction")
	}
}

func TestDirtyLeaveKeepEditingFirstAndDiscard(t *testing.T) {
	for _, c := range []struct {
		b    Buttons
		want Dest
	}{{R, DestNextTab}, {L, DestPrevTab}, {Close, DestClose}} {
		r := newRig(t, Controller)
		r.tap(Left)
		if d := r.tap(c.b); d != DestNone || r.s.Pending() != c.want {
			t.Fatalf("dirty %b must hold %v", c.b, c.want)
		}
		m := r.s.Modal()
		if m.Kind != ModalLeave || m.Selected != 0 || m.Options[0] != "Keep editing" {
			t.Fatal("Keep editing first")
		}
		// Underlying actions are blocked.
		r.tap(R)
		r.tap(Close)
		r.tap(ZR)
		r.tap(Left)
		if r.s.M.ManualPause || r.s.Pending() != c.want || r.s.M.Value(self) != 95 {
			t.Fatal("blocked")
		}
		r.tap(B)
		if r.s.Pending() != DestNone || r.s.Modal().Kind != ModalNone || r.s.M.Value(self) != 95 || r.left != DestNone {
			t.Fatal("B cancels navigation")
		}
		r.tap(c.b)
		r.tap(Right)
		r.tap(Right)
		if d := r.tap(A); d != c.want {
			t.Fatalf("discard and leave: %v", d)
		}
		if r.s.M.Dirty() {
			t.Fatal("discard restores baseline")
		}
	}
	r := newRig(t, Controller)
	r.tap(Left)
	r.tap(B)
	if d := r.tap(B); d != DestNone || r.s.Modal().Kind != ModalLeave || r.s.Pending() != DestBack {
		t.Fatal("dirty category Back")
	}
}

func TestApplyFailureKeepsDestinationAndRetryLeavesOnce(t *testing.T) {
	r := newRig(t, Controller)
	fail := true
	r.s.M.ApplyHook = func(map[string]int) error {
		if fail {
			return errors.New("disk")
		}
		return nil
	}
	r.tap(Left)
	r.tap(R)
	r.tap(Right)
	if d := r.tap(A); d != DestNone {
		t.Fatal("failure must not leave")
	}
	if r.s.Err() == nil || r.s.Pending() != DestNextTab || r.s.Modal().Kind != ModalLeave || r.s.M.Value(self) != 95 || !r.s.M.Dirty() {
		t.Fatal("draft, destination and error preserved")
	}
	fail = false
	leaves := 0
	if r.tap(A) == DestNextTab {
		leaves++
	}
	for range 5 {
		if r.tap(A) != DestNone {
			leaves++
		}
	}
	if leaves != 1 || r.s.M.Dirty() || r.s.M.AppliedValue(self) != 95 || r.s.Err() != nil {
		t.Fatalf("leave once: %d", leaves)
	}
}

func TestApplyKeepsFocusAndFailureKeepsDraft(t *testing.T) {
	r := newRig(t, Controller)
	r.s.M.ApplyHook = func(map[string]int) error { return errors.New("no") }
	r.tap(Left)
	r.tap(A)
	if r.s.Err() == nil || r.s.M.AppliedValue(self) != 100 || r.s.M.Value(self) != 95 {
		t.Fatal("failed Apply")
	}
	r.s.M.ApplyHook = nil
	r.tap(A)
	if r.s.Err() != nil || r.s.M.AppliedValue(self) != 95 || r.s.FocusID() != self {
		t.Fatal("successful Apply keeps focus")
	}
}

func TestSimultaneousInputsBlocked(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(Left)
	r.hold(Close | A)
	r.tick()
	r.release(Close | A)
	r.tick()
	if r.s.Modal().Kind != ModalNone || r.s.M.Dirty() == false && r.s.M.Value(self) != 95 {
		t.Fatal("simultaneous close and apply must do nothing")
	}
	if r.s.M.AppliedValue(self) != 100 {
		t.Fatal("no implicit Apply")
	}
	// Close and confirm inside a dialog.
	r.tap(R)
	r.tap(Right)
	r.hold(Close | A)
	r.tick()
	if r.left != DestNone || r.s.M.AppliedValue(self) != 100 || r.s.Modal().Kind != ModalLeave {
		t.Fatal("simultaneous close and confirm must be ignored")
	}
}

func TestHeldActionsRequireReleaseAcrossBoundaries(t *testing.T) {
	// Held A across the dialog closing does not re-trigger anything.
	r := newRig(t, Controller)
	r.tap(Left)
	r.tap(R)
	r.hold(A)
	r.tick() // selects Keep editing
	r.ticks(30)
	if r.s.Modal().Kind != ModalNone {
		t.Fatal("A on Keep editing closes the dialog")
	}
	r.ticks(10)
	if r.s.M.AppliedValue(self) != 100 || r.left != DestNone {
		t.Fatal("held A must not Apply after the dialog closes")
	}
	r.release(A)
	r.tick()
	// Held Right at A-entry must not step the slider.
	r.tap(B)
	r.hold(Right)
	r.tick()
	r.ticks(40)
	before := r.s.M.Value(self)
	r.release(Right)
	r.tick()
	r.hold(Right)
	r.hold(A)
	r.tick()
	r.release(A)
	r.ticks(10)
	if r.s.M.Value(self) != before {
		t.Fatal("direction held through entry must wait for release")
	}
}

func TestDisconnectPreservesStateAndLeaksNothing(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(Left)
	r.tap(Close)
	if r.s.Modal().Kind != ModalLeave {
		t.Fatal("setup")
	}
	// B held at disconnect time, still held at reconnect.
	r.hold(B)
	for range 5 {
		r.s.Step(Input{Disconnected: true, Held: B})
	}
	for range 10 {
		r.tick()
	}
	if r.s.Modal().Kind != ModalLeave || r.s.Pending() != DestClose || r.s.M.Value(self) != 95 {
		t.Fatal("state preserved; held B must not cancel on reconnect")
	}
	if r.s.Latched()&B == 0 {
		t.Fatal("B stays latched for the gameplay gate")
	}
	r.release(B)
	r.tick()
	r.tap(B)
	if r.s.Modal().Kind != ModalNone || r.s.M.Value(self) != 95 || r.s.M.Dirty() == false {
		t.Fatal("B after reconnect restores the invoking control and draft")
	}
	if r.left != DestNone {
		t.Fatal("no implicit discard or leave")
	}
}

func TestStickDominantAxisLockAndNeutralRelease(t *testing.T) {
	r := newRig(t, Controller)
	r.sx, r.sy = 0.9, 0.6 // horizontal dominant
	r.tick()
	if r.s.M.Value(self) != 100 || r.s.FocusID() != self {
		// Right on a slider at 100 clamps; vertical must not move focus.
		t.Fatal("diagonal locks horizontal")
	}
	r.sx, r.sy = -0.9, 0.95 // vertical overtakes but the lock holds
	r.tick()
	if r.s.FocusID() != self || r.s.M.Value(self) != 95 {
		t.Fatalf("lock must hold the horizontal axis: %s %d", r.s.FocusID(), r.s.M.Value(self))
	}
	r.sx, r.sy = 0, 0.9 // horizontal released, vertical still held: locked out
	r.tick()
	r.tick()
	if r.s.FocusID() != self {
		t.Fatal("vertical stays locked until neutral")
	}
	r.sx, r.sy = 0, 0
	r.tick()
	r.sy = 0.9
	r.tick()
	if r.s.FocusID() != party {
		t.Fatal("after neutral, vertical works")
	}
	// Digital diagonal acts on one axis only.
	r.sy = 0
	r.tick()
	r.hold(Down | Left)
	r.tick()
	r.release(Down | Left)
	r.tick()
	if r.s.M.Value(party) != 70 {
		t.Fatal("diagonal acts on a single axis")
	}
}

func TestReopenKeepsPauseAndDropsDraft(t *testing.T) {
	r := newRig(t, Controller)
	r.tap(ZR)
	r.tap(Left)
	r.tap(B)
	r.s.Reopen()
	if r.s.M.Value(self) != 100 || !r.s.M.ManualPause || r.s.FocusID() != self || r.s.Level() != LevelRow {
		t.Fatal("reopen")
	}
}
