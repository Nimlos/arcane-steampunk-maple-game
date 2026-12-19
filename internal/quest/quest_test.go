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
