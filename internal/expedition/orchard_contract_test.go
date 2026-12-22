package expedition

import (
	"os"
	"strings"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

func landingTrip(t *testing.T) *Session {
	t.Helper()
	s, err := NewLanding(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestOrchardContractReplay(t *testing.T) {
	load := func(name string) replay.Script {
		t.Helper()
		r, err := replay.Load(os.DirFS("testdata"), name+".json")
		if err != nil {
			t.Fatal(err)
		}
		return r
	}
	r := load("rind")
	const id = OrchardContractID
	for _, start := range []string{"landing", "station"} {
		t.Run(start, func(t *testing.T) {
			s := landingTrip(t)
			tick, xp := 0, 0
			if start == "station" {
				s = freshTrip(t)
				if s.Quests.Accept(id) != quest.ErrNotOffered {
					t.Fatal("accepted a hidden lead")
				}
				first := load("contract")
				for i, c := range first.Commands[:first.Snapshots["completed"]] {
					s.Step(c)
					if i+1 < first.Snapshots["reply"] && len(s.Quests.Flat(quest.Available)) > 0 && s.Quests.Status(ContractID) == quest.Active {
						t.Fatal("follow-up leaked before the report")
					}
				}
				// The first trip ends on the right edge of the steward's reach.
				for range 8 {
					s.Step(sim.Command{Move: -1})
				}
				tick, xp = r.Snapshots["start"], 10
			}
			for _, want := range []struct {
				key, room string
				status    quest.Status
				progress  int
				phrase    string
			}{
				{"start", "landing", quest.Available, 0, ""},
				{"rind-offer", "landing", quest.Available, 0, "dormouse"},
				{"rind-taken", "landing", quest.Active, 0, "willow"},
				{"orchard", "orchard", quest.Active, 0, ""},
				{"cheek", "orchard", quest.Active, 1, ""},
				{"core", "orchard", quest.Active, 1, ""},
				{"inspect", "orchard", quest.Active, 2, "cheek"},
				{"rind-report", "landing", quest.Active, 2, "bellfruit"},
				{"match", "landing", quest.Completed, 2, "dormice"},
				{"hold", "landing", quest.Completed, 2, "Corrupted aether"},
				{"sluice-lead", "landing", quest.Completed, 2, "Hollow Sluice"},
				{"steward-again", "landing", quest.Completed, 2, "staying here"},
			} {
				end, ok := r.Snapshots[want.key]
				if !ok || end < tick {
					t.Fatal(want.key)
				}
				for ; tick < end; tick++ {
					c := r.Commands[tick]
					if c.RemoveNearest || c.Restart {
						t.Fatal("unexpected debug input")
					}
					// Previously visited patrols have different positions. Make
					// up distance lost to contact on the two Reedbank crossings.
					if start == "station" && c.Up && s.Map.ID == "reedbank" {
						for range 24 {
							if _, ok := s.AtExit(); ok {
								break
							}
							s.Step(sim.Command{Move: r.Commands[tick-1].Move})
						}
					}
					s.Step(c)
				}
				j := s.Quests
				if s.Map.ID != want.room || j.Status(ContractID) != quest.Completed || j.Status(id) != want.status || j.Progress(id) != want.progress || (j.Slot(id) == 0) != (want.status == quest.Active) {
					t.Fatalf("%s: room %s, %v %d slot %d", want.key, s.Map.ID, j.Status(id), j.Progress(id), j.Slot(id))
				}
				if want.phrase != "" && (s.Dialogue == nil || s.Dialogue.Contract != id || !strings.Contains(s.Dialogue.Text, want.phrase)) {
					t.Fatalf("%s: %+v", want.key, s.Dialogue)
				}
				if want.progress > 0 && (!j.Checked(id, huntDormouse) || s.World.Progress.XP != xp+10) {
					t.Fatalf("%s: expected one hunt and no extra reward", want.key)
				}
				if start == "landing" && s.World.Player.HP != 100 {
					t.Fatalf("%s: practice route took a hit", want.key)
				}
			}
		})
	}
}

func TestCoreFirstAndRestart(t *testing.T) {
	s := landingTrip(t)
	const id = OrchardContractID
	talk, ok, up := sim.Command{Attack: true}, sim.Command{Confirm: true, Jump: true}, sim.Command{Up: true}
	s.enter("landing", 208, sim.Command{})
	talkInputs(s, talk, ok, sim.Command{Move: 1}, ok)
	if s.Quests.Status(id) != quest.Available || s.Dialogue != nil {
		t.Fatal("decline changed job")
	}
	talkInputs(s, talk, ok, ok, ok)
	if s.Quests.Untrack(0) != nil {
		t.Fatal("missing tracker")
	}
	s.enter("orchard", 518, sim.Command{})
	p := &s.World.Player
	p.Y = 160 * sim.Unit
	if _, _, _, near := s.Core(); near {
		t.Fatal("reached through shelf")
	}
	p.Y = 256 * sim.Unit
	p.X = 542*sim.Unit + 1
	s.Step(up)
	p.X = 518 * sim.Unit
	s.Step(up)
	if s.Dialogue != nil || s.Quests.Progress(id) != 0 {
		t.Fatal("held Up inspected on approach")
	}
	s.Step(sim.Command{})
	s.Step(up)
	before := s.World.Monsters[0]
	for range 60 {
		s.Step(up)
	}
	if s.Dialogue == nil || s.World.Monsters[0] != before || s.Quests.Progress(id) != 1 || s.Quests.ActiveObjective(id) != orchardContract.Checklist[huntDormouse] {
		t.Fatal("inspection must pause the hunt and leave a distinct objective")
	}
	talkInputs(s, ok, up)
	if s.Dialogue != nil || s.Quests.Ready(id) {
		t.Fatal("credited a second inspection")
	}
	s.World.KilledAll = []int{0, 1}
	s.creditHunt()
	if !s.Quests.Ready(id) || s.Quests.Slot(id) != -1 {
		t.Fatal("untracked hunt lost credit")
	}
	s.enter("landing", 208, sim.Command{})
	talkInputs(s, talk, sim.Command{Move: 1}, ok)
	if !s.Quests.Ready(id) {
		t.Fatal("Later discarded the report")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "landing" || s.Quests.Status(ContractID) != quest.Completed || s.Quests.Status(id) != quest.Available || s.Quests.Progress(id) != 0 {
		t.Fatal("practice checkpoint not restored")
	}
}
