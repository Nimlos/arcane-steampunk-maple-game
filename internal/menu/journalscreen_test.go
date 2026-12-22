package menu

import (
	"image"
	"image/draw"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

var (
	jA = Buttons{Confirm: true}
	jB = Buttons{Cancel: true}
	jU = Buttons{Up: true}
	jD = Buttons{Down: true}
	jL = Buttons{Left: true}
	jR = Buttons{Right: true}
	jX = Buttons{SettingsInput: settings.Input{Held: settings.X}}
	jY = Buttons{SettingsInput: settings.Input{Held: settings.Y}}
)

// journalMenu is the menu open on Journal 03 with the review sample.
func journalMenu(t *testing.T) *Menu {
	t.Helper()
	m := New(Fixture())
	m.UseJournalScreen()
	m.Open = true
	jtap(m, Buttons{NextTab: true})
	jtap(m, Buttons{NextTab: true})
	jtap(m, Buttons{NextTab: true})
	jtap(m, Buttons{CycleList: true})
	if !m.JournalActive() || m.Focus != List {
		t.Fatalf("not on Journal 03: tab %d", m.Tab)
	}
	return m
}

func taps(m *Menu, b ...Buttons) {
	for _, x := range b {
		jtap(m, x)
	}
}

func tracked(t *testing.T, m *Menu, want ...string) {
	t.Helper()
	got := m.Quests.Tracker()
	if !slices.Equal(got[:], want) {
		t.Errorf("tracker %v, want %v", got, want)
	}
}

// Criterion 1: each category lists its own quests; hidden ones never show.
func TestJournalScreenCategories(t *testing.T) {
	m := New(Fixture())
	m.UseJournalScreen()
	m.Open, m.Tab = true, 3
	for _, want := range []struct {
		st quest.Status
		n  int
	}{{quest.Active, 2}, {quest.Available, 2}, {quest.Completed, 18}} {
		st, _ := m.journalStatus()
		es := m.Quests.Flat(st)
		if st != want.st || len(es) != want.n {
			t.Errorf("%v lists %d, want %v with %d", st, len(es), want.st, want.n)
		}
		for _, e := range es {
			if e.ID == "vein" || e.ID == "deep" {
				t.Errorf("hidden quest %s listed", e.ID)
			}
		}
		jtap(m, jR)
	}
	jtap(m, Buttons{ZL: true}) // wraps from Active
	if st, _ := m.journalStatus(); st != quest.Completed {
		t.Errorf("ZL went to %v", st)
	}
}

// Criterion 2: track three, replace slot two, untrack it, reopen.
func TestJournalScreenTrackReplaceUntrackReopen(t *testing.T) {
	m := journalMenu(t)
	taps(m, jA, jA, jD, jA, jA, jD, jA, jA)
	tracked(t, m, "pump", "lantern", "survey")
	taps(m, jD, jA)
	if m.Modal == nil || m.Modal.Kind != ModalTrack {
		t.Fatalf("no slot dialog: %+v", m.Modal)
	}
	taps(m, jD, jA)
	tracked(t, m, "pump", "ferry", "survey")
	jtap(m, jA) // untrack
	tracked(t, m, "pump", "", "survey")
	taps(m, Buttons{Toggle: true}, Buttons{Toggle: true})
	if !m.JournalActive() || m.selectedQuest() != "ferry" || m.Quests.Progress("ferry") != 1 || m.Quests.Progress("lantern") != 0 ||
		m.Quests.Status("lantern") != quest.Active {
		t.Errorf("after reopening: %s %d", m.selectedQuest(), m.Quests.Progress("ferry"))
	}
	tracked(t, m, "pump", "", "survey")
	jtap(m, jA)
	if m.Modal == nil || m.Modal.Selected != 1 {
		t.Errorf("the empty slot is not offered first: %+v", m.Modal)
	}
	jtap(m, jB)
	tracked(t, m, "pump", "", "survey")
}

// Criterion 3: Keep quest is the default, both cancellations keep the quest,
// and confirming clears only its slot.
func TestJournalScreenAbandon(t *testing.T) {
	m := journalMenu(t)
	taps(m, jA, jA, jD, jA, jA) // pump in 1, lantern in 2
	for _, cancel := range []Buttons{jA, jB} {
		jtap(m, jY)
		if m.Modal == nil || m.Modal.Kind != ModalAbandon || m.Modal.Selected != 0 {
			t.Fatalf("dialog %+v", m.Modal)
		}
		jtap(m, cancel)
		if m.Modal != nil || m.Quests.Status("lantern") != quest.Active {
			t.Fatal("cancelling abandoned the quest")
		}
		tracked(t, m, "pump", "lantern", "")
	}
	taps(m, jY, jR, jA)
	if m.Quests.Status("lantern") != quest.Available || !m.Quests.Abandoned("lantern") {
		t.Fatal("not abandoned")
	}
	tracked(t, m, "pump", "", "")
}

// Criterion 3: abandoning the last active quest leaves an empty list whose A
// shows the Available quests.
func TestJournalScreenLastActiveQuest(t *testing.T) {
	m := journalMenu(t)
	for range 4 {
		taps(m, jY, jR, jA)
	}
	if len(m.Current().Items) != 0 || m.Modal != nil || m.Focus != List || m.place().Selected != 0 {
		t.Fatalf("left %d", len(m.Current().Items))
	}
	taps(m, jY, jD, jU)
	if m.Modal != nil {
		t.Fatal("a dialog opened on an empty list")
	}
	jtap(m, jA)
	if st, _ := m.journalStatus(); st != quest.Available || len(m.Current().Items) != 4 {
		t.Errorf("status %v, %d entries", st, len(m.Current().Items))
	}
}

// Criterion 3: B from an entry the HUD opened returns to that HUD row.
func TestJournalScreenReturnsToHUDRow(t *testing.T) {
	m := New(Fixture())
	m.UseJournalScreen()
	combathud.Seed(m.Quests)
	hud := combathud.New(100)
	hud.Step(combathud.Input{Down: true}, m.Quests.Tracker())
	r := hud.Step(combathud.Input{Confirm: true}, m.Quests.Tracker())
	if !m.OpenQuest(r.Open) || m.selectedQuest() != "survey" {
		t.Fatalf("opened %q", r.Open)
	}
	jtap(m, jB)
	if m.Open || hud.Focus != 1 || m.TakeHUDRequest() {
		t.Errorf("open %v, HUD row %d", m.Open, hud.Focus+1)
	}
}

// Criteria 3 and 5: X shows the HUD once, and the return keeps the place and
// ignores buttons still held.
func TestJournalScreenViewHUD(t *testing.T) {
	m := journalMenu(t)
	jtap(m, jD)
	m.Step(jX)
	if m.Open || !m.TakeHUDRequest() || m.TakeHUDRequest() {
		t.Fatal("View HUD did not ask for the HUD once")
	}
	m.Step(jB) // the study's Cancel, seen by the closed menu
	m.ReturnFromHUD()
	m.Step(jB)
	if !m.JournalActive() || m.selectedQuest() != "lantern" {
		t.Errorf("returned to %q, open %v", m.selectedQuest(), m.Open)
	}
}

// Criterion 5: a reconnect holds every action until all is released, a held
// button acts once, and the other tabs still change.
func TestJournalScreenReconnectAndHeld(t *testing.T) {
	m := journalMenu(t)
	r := NewRouter(m)
	r.Route(sim.Command{}, jA, false)
	r.Route(sim.Command{}, jA, true)
	if m.Modal != nil {
		t.Fatal("a held button acted after reconnecting")
	}
	r.Route(sim.Command{}, Buttons{}, true)
	for range 40 {
		r.Route(sim.Command{}, jA, true)
	}
	if m.Modal == nil || m.Modal.Kind != ModalTrack {
		t.Fatalf("held A: %+v", m.Modal)
	}
	tracked(t, m, "", "", "")
	if o := r.Owner(); o.Kind != OwnerModal {
		t.Errorf("owner %v", o.Kind)
	}
	taps(m, jB, Buttons{PrevTab: true})
	if m.Tab != 2 || m.JournalActive() {
		t.Errorf("tab %d", m.Tab)
	}
	taps(m, Buttons{NextTab: true})
	if o := r.Owner(); o.Kind != OwnerTab || o.Prompts[0].Label != "Character" {
		t.Errorf("owner %+v", o)
	}
	jtap(m, jB)
	if m.Tab != 0 || !m.Open {
		t.Errorf("B went to tab %d", m.Tab)
	}
}

// Criteria 1 and 2: quests seeded between two visits can all be selected.
func TestJournalScreenSeededBetweenVisits(t *testing.T) {
	m := New(Fixture())
	m.UseJournalScreen()
	m.Open = true
	taps(m, Buttons{NextTab: true}, Buttons{NextTab: true}, Buttons{NextTab: true})
	for _, e := range m.Quests.Flat(quest.Active) {
		if err := m.Quests.Abandon(e.ID, false); err != nil {
			t.Fatal(err)
		}
	}
	taps(m, Buttons{Toggle: true})
	combathud.Seed(m.Quests)
	taps(m, Buttons{Toggle: true})
	es := m.Quests.Flat(quest.Active)
	for _, e := range es {
		if m.selectedQuest() != e.ID {
			t.Errorf("selected %q, want %q", m.selectedQuest(), e.ID)
		}
		jtap(m, jD)
	}
	jtap(m, jY)
	if len(es) < 3 || m.Modal == nil || m.Modal.Kind != ModalAbandon {
		t.Errorf("%d quests, dialog %+v", len(es), m.Modal)
	}
}

// Criterion 1: Completed is drawn under its region headings with the selected
// quest's story and reward.
func TestJournalScreenCompletedView(t *testing.T) {
	m := journalMenu(t)
	taps(m, jR, jR)
	es := m.Quests.Flat(quest.Completed)
	var said []string
	for _, o := range m.JournalOps(perRune{1}) {
		if o.Kind == charscreen.Text {
			said = append(said, o.Text)
		}
	}
	all := strings.Join(said, " ")
	for _, want := range []string{"Completed", es[0].Quest.Region, "Rewards received", es[0].Quest.Reward} {
		if !strings.Contains(all, want) {
			t.Errorf("Completed view lacks %q: %s", want, all)
		}
	}
}

// Criterion 4: JOURNAL_FRAMES (the round's frames), JOURNAL_REFERENCE (the 1x
// assembly) and JOURNAL_REVIEW_DIR write the game's captures at 1x, 2x and
// 3x, nearest-scaled, alone and beside the assembly.
func TestJournalReviewScales(t *testing.T) {
	frames, ref, dir := os.Getenv("JOURNAL_FRAMES"), os.Getenv("JOURNAL_REFERENCE"), os.Getenv("JOURNAL_REVIEW_DIR")
	if frames == "" || ref == "" || dir == "" {
		t.Skip("set JOURNAL_FRAMES, JOURNAL_REFERENCE and JOURNAL_REVIEW_DIR to write the review pictures")
	}
	assembly := readPNG(t, ref)
	if assembly.Bounds().Size() != image.Pt(640, 360) {
		t.Fatalf("reference is %v, want the 640x360 assembly", assembly.Bounds())
	}
	frame := nativeFrame(t, filepath.Join(frames, "melee-moving", "journal-available.png"), 1)
	pair := image.NewRGBA(image.Rect(0, 0, 1280, 360))
	draw.Draw(pair, image.Rect(0, 0, 640, 360), frame, image.Point{}, draw.Src)
	draw.Draw(pair, image.Rect(640, 0, 1280, 360), assembly, assembly.Bounds().Min, draw.Src)
	for _, n := range []int{1, 2, 3} {
		scale := strconv.Itoa(n) + "x.png"
		writePNG(t, filepath.Join(dir, "journal-available-"+scale), enlarge(frame, n))
		writePNG(t, filepath.Join(dir, "journal-beside-assembly-"+scale), enlarge(pair, n))
	}
}

func TestLiveJournalFollowsContract(t *testing.T) {
	q := quest.Quest{ID: "cut", Title: "A Clean Cut", Region: "Caelbridge", Giver: "Commission clerk", Location: "Founders’ Plaza",
		Story: "Find out what sliced the basket strap.", Objective: "Hunt one Dewclaw on Reedbank Trail", Goal: 1, Reward: "An orchard lead",
		ReportTo: "Report to the pier steward at Glasswater Landing", Outcome: "The steward will reinforce the straps."}
	j := quest.New([]quest.Quest{q})
	m := New(Fixture())
	m.UseLiveJournal(j)
	m.Tab, m.Open = 3, true
	fm := newGameFont(t)
	display := func() string {
		t.Helper()
		ops := m.JournalOps(fm)
		paintOps(t, fm, ops)
		var lines []string
		for _, op := range ops {
			if op.Kind == charscreen.Text {
				lines = append(lines, op.Text)
			}
		}
		return strings.Join(lines, " ")
	}
	taps(m, Buttons{CycleList: true}, jY, jA)
	if !m.LiveJournal() || m.Quests != j || m.Selected() != nil || !strings.Contains(display(), "No available quests") {
		t.Fatal("sample leaked into an empty live journal")
	}
	j.Discover(q.Region)
	m.Step(Buttons{})
	if shown := display(); m.selectedQuest() != q.ID || !strings.Contains(shown, q.Giver) || strings.Contains(shown, q.Story) {
		t.Fatalf("available offer: %s", shown)
	}
	jtap(m, jX)
	if m.Open || m.TakeHUDRequest() {
		t.Fatal("View HUD should return to the expedition without starting the HUD study")
	}
	_ = j.Accept(q.ID)
	taps(m, Buttons{Toggle: true}, jL, jA, jD, jA)
	if j.Slot(q.ID) != 1 || !strings.Contains(display(), q.Objective) {
		t.Fatal("did not track the accepted objective in slot two")
	}
	_ = j.Advance(q.ID, 1)
	jtap(m, jA)
	if j.Slot(q.ID) != -1 || !j.Ready(q.ID) || !strings.Contains(display(), q.ReportTo) {
		t.Fatal("untracking lost the report objective")
	}
	taps(m, jA, jA, jY, jA)
	if !j.Ready(q.ID) || j.Slot(q.ID) != 0 {
		t.Fatal("default Keep quest changed report readiness")
	}
	taps(m, jY, jR, jA)
	if j.Ready(q.ID) || j.Progress(q.ID) != 0 || j.Slot(q.ID) != -1 || m.Selected() != nil || !j.Abandoned(q.ID) {
		t.Fatal("abandon failed to reset the last active contract")
	}
	_ = j.Accept(q.ID)
	_ = j.Advance(q.ID, 1)
	_ = j.Report(q.ID)
	jtap(m, jL)
	if shown := display(); !strings.Contains(shown, q.Outcome) || strings.Contains(shown, q.Story) {
		t.Fatalf("completed entry: %s", shown)
	}
	m.UseLiveJournal(quest.New(nil))
	if m.Selected() != nil || m.OpenQuest(q.ID) || !strings.Contains(display(), "No completed quests") {
		t.Fatal("retained old journal after restart")
	}
}

func TestJournalDialogCannotAbandonReplacement(t *testing.T) {
	m := New(Fixture())
	j := quest.Sample()
	m.UseLiveJournal(j)
	m.OpenQuest("pump")
	taps(m, jY, jR)
	_ = j.Advance("pump", 2)
	jtap(m, jA)
	if m.Modal != nil || j.Status("survey") != quest.Active {
		t.Fatal("confirmation applied to a different quest after list changed")
	}
}
