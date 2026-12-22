package quest

import "testing"

func titles(es []Entry) []string {
	var o []string
	for _, e := range es {
		o = append(o, e.Quest.Title)
	}
	return o
}

func has(es []Entry, id string) bool {
	for _, e := range es {
		if e.ID == id {
			return true
		}
	}
	return false
}

func TestAvailableHidesUndiscoveredRegionsAndSecrets(t *testing.T) {
	j := Sample()
	av := j.Flat(Available)
	if has(av, "deep") {
		t.Fatal("undiscovered region quest shown")
	}
	if has(av, "vein") {
		t.Fatal("hidden story shown")
	}
	if !has(av, "lantern") || !has(av, "ferry") {
		t.Fatalf("ordinary quests missing: %v", titles(av))
	}
	d := j.Detail("lantern")
	if d[1] != "Giver: Keeper Ansel" || d[2] != "Where: Market square" {
		t.Fatalf("detail %v", d)
	}
	j.Discover("Undercity")
	j.Find("vein")
	av = j.Flat(Available)
	if !has(av, "deep") || !has(av, "vein") {
		t.Fatal("discovered or found quests not shown")
	}
	if err := New(j.quests).Accept("deep"); err == nil {
		t.Fatal("accepted a quest from an undiscovered region")
	}
}

func TestGroupsByRegion(t *testing.T) {
	g := Sample().Groups(Active)
	if len(g) != 2 || g[0].Region != "Caelbridge" || g[1].Region != "Glasswater" {
		t.Fatalf("groups %+v", g)
	}
}

func TestReplaceAndUntrackKeepProgress(t *testing.T) {
	j := Sample()
	if err := j.Advance("survey", 2); err != nil {
		t.Fatal(err)
	}
	_ = j.Track("survey", 0) // replaces pump
	if j.Tracker()[0] != "survey" || j.Status("pump") != Active || j.Progress("pump") != 1 {
		t.Fatalf("replace lost state: %v", j.Tracker())
	}
	_ = j.Untrack(0)
	if j.Tracker()[0] != "" || j.Progress("survey") != 2 || j.Status("survey") != Active {
		t.Fatal("untrack lost progress")
	}
	_ = j.Track("pump", 2)
	_ = j.Track("pump", 1) // moves, never twice
	if j.Tracker() != [Slots]string{"", "pump", ""} {
		t.Fatalf("slots %v", j.Tracker())
	}
	if j.Track("lantern", 0) == nil || j.Track("pump", 3) == nil {
		t.Fatal("bad track accepted")
	}
}

func TestAbandonDefaultsToKeep(t *testing.T) {
	j := Sample()
	_ = j.Abandon("pump", true)
	if j.Status("pump") != Active || j.Progress("pump") != 1 || j.Slot("pump") != 0 {
		t.Fatal("keep changed the quest")
	}
}

func TestAbandonResetsClearsOnlyMatchingSlot(t *testing.T) {
	j := Sample()
	_ = j.Track("survey", 2)
	_ = j.Advance("survey", 2)
	w := j.Warning("pump")
	if len(w) != 3 || w[1] != "Tracker slot 1 is cleared." || w[2] != "Restart with Foreman Odel." {
		t.Fatalf("warning %v", w)
	}
	if err := j.Abandon("pump", false); err != nil {
		t.Fatal(err)
	}
	if j.Status("pump") != Available || j.Progress("pump") != 0 {
		t.Fatal("not reset to Available")
	}
	if j.Tracker() != [Slots]string{"", "", "survey"} || j.Progress("survey") != 2 {
		t.Fatalf("other slot disturbed: %v", j.Tracker())
	}
	if !has(j.Flat(Available), "pump") {
		t.Fatal("not back in Available")
	}
	if err := j.Accept("pump"); err != nil {
		t.Fatal("cannot restart", err)
	}
}

func TestAbandonLastActiveQuestKeepsTrackerNumbers(t *testing.T) {
	j := Sample()
	_ = j.Track("survey", 2)
	_ = j.Abandon("survey", false)
	m := j.TrackerModel()
	if m[0].ID != "pump" || m[0].Number != 1 || m[1].ID != "" || m[2].ID != "" || m[2].Number != 3 {
		t.Fatalf("model %+v", m)
	}
	_ = j.Abandon("pump", false)
	if len(j.Flat(Active)) != 0 || j.Tracker() != [Slots]string{} {
		t.Fatal("active quests or slots remain")
	}
	if j.Abandon("pump", false) == nil {
		t.Fatal("abandoned an available quest")
	}
}

func TestSlotNumbersOpenCorrectEntries(t *testing.T) {
	j := Sample()
	_ = j.Accept("lantern")
	_ = j.Track("survey", 1)
	_ = j.Track("lantern", 2)
	_ = j.Abandon("pump", false)
	m := j.TrackerModel()
	if m[1].Title != "Reedbank Survey" || m[2].Title != "Lantern Keeper's Request" {
		t.Fatalf("model %+v", m)
	}
}

func TestCompletingLeavesTracker(t *testing.T) {
	j := Sample()
	_ = j.Advance("pump", 5)
	if j.Status("pump") != Completed || j.Slot("pump") != -1 || j.Progress("pump") != 3 {
		t.Fatal("completion")
	}
}

func TestReportWaitsAtGoalAndCompletesOnce(t *testing.T) {
	q := Quest{ID: "strap", Region: "Caelbridge", Goal: 1, Objective: "Hunt a Dewclaw", ReportTo: "See the steward", Outcome: "Straps reinforced."}
	j := New([]Quest{q})
	j.Discover(q.Region)
	if j.Ready("unknown") || j.Report("unknown") != ErrUnknown || j.Report(q.ID) != ErrNotActive {
		t.Fatal("invalid report before acceptance")
	}
	if err := j.Accept(q.ID); err != nil {
		t.Fatal(err)
	}
	if j.Report(q.ID) != ErrNotReady || j.Ready(q.ID) || j.Detail(q.ID)[2] != "Objective: "+q.Objective {
		t.Fatal("report before progress")
	}
	_ = j.Track(q.ID, 2)
	_ = j.Advance(q.ID, 1)
	_ = j.Advance(q.ID, 1)
	if !j.Ready(q.ID) || j.Progress(q.ID) != 1 || j.Slot(q.ID) != 2 || j.Detail(q.ID)[2] != "Objective: "+q.ReportTo {
		t.Fatal("report-ready quest must stay active and tracked at the goal")
	}
	if err := j.Report(q.ID); err != nil {
		t.Fatal(err)
	}
	if j.Ready(q.ID) || j.Slot(q.ID) != -1 || j.Status(q.ID) != Completed || j.Detail(q.ID)[1] != "Outcome: "+q.Outcome {
		t.Fatal("reported quest did not leave the tracker with its outcome")
	}
	if j.Report(q.ID) != ErrNotActive || j.Accept(q.ID) != ErrNotOffered {
		t.Fatal("repeated the completed contract")
	}
}

func TestDistinctTasksInEitherOrder(t *testing.T) {
	q := Quest{ID: "pair", Region: "Glasswater", Objective: "Find both", Checklist: []string{"Inspect", "Hunt"}, ReportTo: "Report"}
	for first := range 2 {
		j := New([]Quest{q})
		j.Discover(q.Region)
		if j.Check(q.ID, first) != ErrNotActive || j.Accept(q.ID) != nil || j.ActiveObjective(q.ID) != q.Objective {
			t.Fatal("unexpected initial checklist")
		}
		if j.Advance(q.ID, 2) != ErrChecklist || j.Check(q.ID, -1) != ErrChecklist || j.Check(q.ID, 2) != ErrChecklist {
			t.Fatal("accepted invalid task")
		}
		for range 2 {
			if err := j.Check(q.ID, first); err != nil {
				t.Fatal(err)
			}
		}
		if j.Progress(q.ID) != 1 || j.ActiveObjective(q.ID) != q.Checklist[1-first] || j.Report(q.ID) != ErrNotReady {
			t.Fatal("repeated credit or wrong remaining task")
		}
		if j.Check(q.ID, 1-first) != nil || !j.Ready(q.ID) || j.ActiveObjective(q.ID) != q.ReportTo {
			t.Fatal("wrong report state")
		}
		if j.Abandon(q.ID, false) != nil || j.Accept(q.ID) != nil || j.Checked(q.ID, 0) || j.Checked(q.ID, 1) || j.Progress(q.ID) != 0 {
			t.Fatal("tasks survived abandonment")
		}
	}
}
