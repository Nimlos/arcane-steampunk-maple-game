package expedition

import (
	"os"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
)

// Follow the same inputs as the headless capture from a fresh station start.
// The hunt earns XP immediately. The job stays tracked until the report.
func TestContractReplay(t *testing.T) {
	script, err := replay.Load(os.DirFS("testdata"), "contract.json")
	if err != nil {
		t.Fatal(err)
	}
	type state struct {
		status             quest.Status
		progress, slot, xp int
		ready              bool
	}
	available := state{status: quest.Available, slot: -1}
	active := state{status: quest.Active, slot: 0}
	ready := state{status: quest.Active, progress: 1, slot: 0, xp: 10, ready: true}
	completed := state{status: quest.Completed, progress: 1, slot: -1, xp: 10}

	nextPage := []string{"Next"}
	closePage := []string{"Close"}
	s := freshTrip(t)
	tick := 0
	for _, want := range []struct {
		name, room      string
		contract        state
		speaker, phrase string
		choices         []string
	}{
		{"station", "station", available, "", "", nil},
		{"conductor", "station", available, "Conductor", "Commission", closePage},
		{"desk", "plaza", available, "", "", nil},
		{"strap", "plaza", available, "Commission clerk", "strap", nextPage},
		{"offer", "plaza", available, "Commission clerk", "Reedbank", []string{"Take contract", "Maybe later"}},
		{"accepted", "plaza", active, "Commission clerk", "pennant", closePage},
		{"tracked", "plaza", active, "", "", nil},
		{"boarding", "terminal", active, "", "", nil},
		{"steward", "landing", active, "Pier steward", "knot", closePage},
		{"reedbank", "reedbank", active, "", "", nil},
		{"engage", "reedbank", active, "", "", nil},
		{"credit", "reedbank", ready, "", "", nil},
		{"pier", "landing", ready, "", "", nil},
		{"report", "landing", ready, "Pier steward", "knot", []string{"Give report", "Later"}},
		{"reply", "landing", completed, "Traveller", "knot", nextPage},
		{"sleeves", "landing", completed, "Pier steward", "sleeves", nextPage},
		{"clue", "landing", completed, "Pier steward", "teeth", closePage},
		{"completed", "landing", completed, "", "", nil},
		{"thanks", "plaza", completed, "Commission clerk", "sleeves", closePage},
		{"plaza", "plaza", completed, "", "", nil},
	} {
		end, ok := script.Snapshots[want.name]
		if !ok || end <= tick {
			t.Fatalf("missing or out-of-order contract snapshot %q at tick %d", want.name, tick)
		}
		for ; tick < end; tick++ {
			c := script.Commands[tick]
			if c.RemoveNearest || c.Restart {
				t.Fatalf("unexpected input at tick %d", tick+1)
			}
			s.Step(c)
		}
		if s.Map.ID != want.room {
			t.Fatalf("%s at tick %d: in %s, want %s", want.name, tick, s.Map.ID, want.room)
		}
		j := s.Quests
		got := state{j.Status(ContractID), j.Progress(ContractID), j.Slot(ContractID), s.World.Progress.XP, j.Ready(ContractID)}
		if got != want.contract {
			t.Fatalf("%s: got %+v, want %+v", want.name, got, want.contract)
		}
		d := s.Dialogue
		if want.speaker == "" {
			if d != nil {
				t.Fatalf("%s: unexpected dialogue %+v", want.name, d)
			}
			continue
		}
		if d == nil || d.Speaker != want.speaker || !strings.Contains(d.Text, want.phrase) {
			t.Fatalf("%s: got %+v, want %s mentioning %q", want.name, d, want.speaker, want.phrase)
		}
		if !slices.Equal(d.Choices, want.choices) || d.Selected != 0 {
			t.Fatalf("%s: choices %v, selection %d, want %v", want.name, d.Choices, d.Selected, want.choices)
		}
	}
}
