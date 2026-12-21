package quest

import "testing"

func TestBeginExpeditionTracksSpring(t *testing.T) {
	j := Sample()
	j.BeginExpedition()
	if j.Status(SpringID) != Active || j.Progress(SpringID) != 0 {
		t.Fatalf("spring %v %d", j.Status(SpringID), j.Progress(SpringID))
	}
	if j.Slot(SpringID) != 1 || j.Slot("pump") != 0 {
		t.Errorf("slots %v", j.Tracker())
	}
}

func TestSpringCompletesOnceAndRevisitsDoNotCount(t *testing.T) {
	j := Sample()
	j.BeginExpedition()
	for range 5 {
		j.ObserveExpedition(false, false)
	}
	if j.Status(SpringID) != Active {
		t.Fatal("completed early")
	}
	for range 5 {
		j.ObserveExpedition(true, false)
	}
	if j.Status(SpringID) != Completed || j.Progress(SpringID) != 1 || j.Slot(SpringID) != -1 {
		t.Errorf("status %v progress %d slot %d", j.Status(SpringID), j.Progress(SpringID), j.Slot(SpringID))
	}
}

func TestSpringProgressSurvivesUntrackAndSlotChange(t *testing.T) {
	j := Sample()
	j.BeginExpedition()
	_ = j.Untrack(1)
	_ = j.Track(SpringID, 2)
	if j.Status(SpringID) != Active || j.Slot(SpringID) != 2 {
		t.Errorf("status %v slot %d", j.Status(SpringID), j.Slot(SpringID))
	}
	j.ObserveExpedition(true, false)
	if j.Status(SpringID) != Completed {
		t.Error("untracked or moved spring did not complete")
	}
}

func TestSpringKeepQuestAndAbandonUntilFreshExpedition(t *testing.T) {
	j := Sample()
	j.BeginExpedition()
	_ = j.Abandon(SpringID, true)
	if j.Status(SpringID) != Active || j.Slot(SpringID) != 1 {
		t.Fatal("keep quest changed the spring")
	}
	_ = j.Abandon(SpringID, false)
	if j.Status(SpringID) != Available || j.Slot(SpringID) != -1 || j.Slot("pump") != 0 {
		t.Fatalf("abandon: %v %v", j.Status(SpringID), j.Tracker())
	}
	j.ObserveExpedition(true, false)
	if j.Status(SpringID) != Available {
		t.Error("an abandoned spring completed")
	}
	j.ObserveExpedition(false, true)
	if j.Status(SpringID) != Active || j.Progress(SpringID) != 0 || j.Slot(SpringID) < 0 || j.Abandoned(SpringID) {
		t.Errorf("fresh expedition did not restore: %v %v", j.Status(SpringID), j.Tracker())
	}
}

func TestSpringRestartResetsCompleted(t *testing.T) {
	j := Sample()
	j.BeginExpedition()
	j.ObserveExpedition(true, false)
	j.ObserveExpedition(false, true)
	if j.Status(SpringID) != Active || j.Progress(SpringID) != 0 {
		t.Fatal("restart did not reset")
	}
	j.ObserveExpedition(true, false)
	if j.Status(SpringID) != Completed {
		t.Error("second expedition did not complete")
	}
}
