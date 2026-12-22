package expedition

import (
	"os"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

func currentTrip(t *testing.T) *Session {
	t.Helper()
	s, err := NewCurrent(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func currentScript(t *testing.T, name string) replay.Script {
	t.Helper()
	r, err := replay.Load(os.DirFS("testdata"), name+".json")
	if err != nil {
		t.Fatal(err)
	}
	return r
}

// Two capture-length scripts form one uninterrupted journey. No shortcuts,
// debug removals, attacks in a hunt or free healing between checkpoints.
func TestSluiceContractReplay(t *testing.T) {
	s := currentTrip(t)
	const id = SluiceContractID
	type stage struct {
		status         quest.Status
		progress, slot int
	}
	offer := stage{quest.Available, 0, -1}
	accepted := stage{quest.Active, 0, 0}
	watched := stage{quest.Active, 1, 0}
	ready := stage{quest.Active, 2, 0}
	done := stage{quest.Completed, 2, -1}
	r := currentScript(t, "current")
	tick := 0
	check := func(mark, room string, want stage, fragment string) {
		t.Helper()
		end, ok := r.Snapshots[mark]
		if !ok || end <= tick {
			t.Fatalf("missing or misplaced checkpoint %s", mark)
		}
		for ; tick < end; tick++ {
			c := r.Commands[tick]
			if c.Restart || c.RemoveNearest || c.Skill || (c.Attack && len(s.Map.Patrols) > 0) {
				t.Fatalf("%s: unexpected input at tick %d", mark, tick+1)
			}
			s.Step(c)
			if s.World.Player.HP != 100 || s.World.Progress.XP != 0 || len(s.World.KilledAll) > 0 {
				t.Fatalf("%s: unexpected combat at tick %d in %s", mark, tick+1, s.Map.ID)
			}
		}
		j := s.Quests
		got := stage{j.Status(id), j.Progress(id), j.Slot(id)}
		if s.Map.ID != room || want != got || s.GateClosed() != (want.progress == 2) || j.Ready(id) != (want == ready) {
			t.Fatalf("%s: in %s with %+v gate=%t ready=%t, want %s %+v", mark, s.Map.ID, got, s.GateClosed(), j.Ready(id), room, want)
		}
		d := s.Dialogue
		if fragment != "" && (d == nil || d.Contract != id || !strings.Contains(strings.ToLower(d.Text), fragment)) {
			t.Fatalf("%s: expected dialogue mentioning %q, got %+v", mark, fragment, d)
		}
	}
	check("pier", "landing", offer, "")
	check("offer", "landing", offer, "")
	if s.Dialogue == nil || !slices.Equal(s.Dialogue.Choices, []string{"Take contract", "Maybe later"}) {
		t.Fatal("steward did not offer the optional investigation")
	}
	check("accepted", "landing", accepted, "")
	check("reedbank", "reedbank", accepted, "")
	check("orchard", "orchard", accepted, "")
	check("sluice", "sluice", accepted, "")
	check("watch", "sluice", accepted, "")
	if x, y, label, near := s.SluiceTarget(); !near || label != "Watch" || x != 464 || y != 160 {
		t.Fatal("missing watch ledge prompt")
	}
	check("current", "sluice", watched, "leaf")
	check("lookout", "sluice", watched, "")
	if x, y, label, near := s.SluiceTarget(); !near || label != "Gate" || x != 1200 || y != 256 {
		t.Fatal("missing gate prompt")
	}
	check("gates", "sluice", watched, "")
	if s.Dialogue == nil || !slices.Equal(s.Dialogue.Choices, []string{"Orchard gate", "River gate"}) {
		t.Fatal("gate choice unavailable")
	}
	check("river", "sluice", watched, "")
	if s.Dialogue == nil || s.Dialogue.Selected != 1 {
		t.Fatal("failed to select river gate")
	}
	check("wrong", "sluice", watched, "river")
	check("retry", "sluice", watched, "")
	check("closed", "sluice", ready, "orchard")
	check("return", "sluice", ready, "")
	if _, _, label, _ := s.SluiceTarget(); label != "" {
		t.Fatal("left a marker after closure")
	}
	check("back-orchard", "orchard", ready, "")
	check("back-reedbank", "reedbank", ready, "")
	if tick != len(r.Commands) {
		t.Fatal("unplayed input after the outbound script")
	}

	r, tick = currentScript(t, "current-return"), 0
	check("back-pier", "landing", ready, "")
	check("report", "landing", ready, "")
	if s.Dialogue == nil || !slices.Equal(s.Dialogue.Choices, []string{"Give report", "Later"}) {
		t.Fatal("no report choice")
	}
	check("reply", "landing", done, "")
	check("closing", "landing", done, "trees")
	if !s.Dialogue.PickersNote {
		t.Fatal("missing note from the pickers")
	}
	check("complete", "landing", done, "")
	check("pickers", "landing", done, "pickers")
	check("back-cabin", "cabin", done, "")
	check("back-quay", "terminal", done, "")
	check("clerk", "plaza", done, "map")
	check("conductor", "station", done, "basket")
	check("home", "station", done, "")
	if tick != len(r.Commands) || s.Dialogue != nil || len(s.Visited) != 8 || len(s.Quests.Flat(quest.Completed)) != 3 || len(s.Quests.Flat(quest.Available)) != 0 {
		t.Fatal("expected a free-roaming traveller with all three reports filed at home")
	}
}

func TestSluiceContractUnlock(t *testing.T) {
	s := landingTrip(t)
	r := currentScript(t, "rind")
	const id = SluiceContractID
	for _, c := range r.Commands[:r.Snapshots["rind-report"]] {
		s.Step(c)
	}
	if s.Quests.Accept(id) != quest.ErrNotOffered || len(s.Quests.Flat(quest.Available)) != 0 {
		t.Fatal("the third job appeared before reporting the orchard findings")
	}
	s.Step(sim.Command{Confirm: true})
	if offers := s.Quests.Flat(quest.Available); len(offers) != 1 || offers[0].ID != id || s.Quests.Slot(id) != -1 {
		t.Fatal("filing the orchard report should reveal the third job without accepting it")
	}
}

func TestSluiceContractSequence(t *testing.T) {
	s := currentTrip(t)
	const id = SluiceContractID
	talk, ok, up := sim.Command{Attack: true}, sim.Command{Jump: true, Confirm: true}, sim.Command{Up: true}
	s.enter("landing", 208, sim.Command{})
	talkInputs(s, talk, ok, sim.Command{Move: 1}, ok)
	if s.Dialogue != nil || s.Quests.Status(id) != quest.Available {
		t.Fatal("declining accepted the contract")
	}
	talkInputs(s, talk, ok, ok, ok)
	if s.Quests.Untrack(0) != nil {
		t.Fatal("missing tracker")
	}
	s.enter("sluice", GateWheelX, sim.Command{})
	talkInputs(s, up)
	if s.Dialogue == nil || len(s.Dialogue.Choices) != 1 || !strings.Contains(s.Dialogue.Text, "ledge") {
		t.Fatal("expected guidance at the lookout before visiting the watch ledge")
	}
	talkInputs(s, ok)
	if s.GateClosed() || s.Quests.Progress(id) != 0 {
		t.Fatal("skipped the observation")
	}
	s.enter("sluice", 464, sim.Command{})
	s.Step(up)
	s.World.Player.Y = 160 * sim.Unit
	s.Step(up)
	if s.Dialogue != nil || s.Quests.Progress(id) != 0 {
		t.Fatal("observed from below the ledge or with a held input")
	}
	s.Step(sim.Command{})
	s.Step(up)
	ram := s.World.Monsters[0]
	for range 60 {
		s.Step(up)
	}
	if s.Dialogue == nil || s.World.Monsters[0] != ram || s.Quests.Progress(id) != 1 {
		t.Fatal("observation did not pause the patrol")
	}
	talkInputs(s, ok)
	s.enter("sluice", GateWheelX, sim.Command{})
	talkInputs(s, up, sim.Command{Cancel: true})
	if s.GateClosed() || s.Quests.Ready(id) {
		t.Fatal("cancel closed gate")
	}
	talkInputs(s, up, ok, ok)
	if !s.GateClosed() || !s.Quests.Ready(id) || s.Quests.Slot(id) != -1 {
		t.Fatal("untracked gate action did not count correctly")
	}
	// Failed return crossing still leaves the report pending.
	s.World.Player.HP = 1
	for range 300 {
		s.Step(sim.Command{Move: -1})
		if s.Map.ID == "plaza" {
			break
		}
	}
	if s.Map.ID != "plaza" || !s.GateClosed() || !s.Quests.Ready(id) {
		t.Fatal("defeat should keep the gate closed and preserve the report")
	}
	s.enter("landing", 208, sim.Command{})
	talkInputs(s, talk, sim.Command{Move: 1}, ok)
	if !s.Quests.Ready(id) || s.Dialogue != nil {
		t.Fatal("Later discarded the pending report")
	}
	if s.Quests.Abandon(id, false) != nil || !s.GateClosed() || s.Quests.Progress(id) != 0 {
		t.Fatal("abandoning should reset evidence and leave the feeder closed")
	}
	talkInputs(s, talk, ok, ok, ok)
	s.enter("sluice", 464, sim.Command{})
	s.World.Player.Y = 160 * sim.Unit
	talkInputs(s, up, ok)
	s.enter("sluice", 1200, sim.Command{})
	talkInputs(s, up, ok)
	if !s.Quests.Ready(id) || !s.GateClosed() || s.Dialogue == nil || !strings.Contains(s.Dialogue.Text, "still") {
		t.Fatal("reinspection did not confirm the existing seal")
	}
	talkInputs(s, ok)
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "landing" || s.GateClosed() || s.Quests.Status(id) != quest.Available || s.Quests.Progress(id) != 0 || len(s.Quests.Flat(quest.Completed)) != 2 {
		t.Fatal("restart retained the field state or lost the practice start")
	}
}

// Replay the whole story from the train without using either practice start.
// Each revisit resumes the actual patrol positions. On repeat crossings of
// Reedbank, time jumps from the approaching Dewclaw instead of the fresh
// spawns assumed by the individual capture scripts.
func TestCaelbridgeContractChain(t *testing.T) {
	s := freshTrip(t)
	play := func(name, from, to string, reports, xp int) {
		t.Helper()
		r := currentScript(t, name)
		start, ok := r.Snapshots[from]
		if from != "" && !ok || r.Snapshots[to] <= start {
			t.Fatalf("%s: invalid segment %q to %q", name, from, to)
		}
		for _, c := range r.Commands[start:r.Snapshots[to]] {
			if c.Restart || c.RemoveNearest {
				t.Fatal("unexpected debug input")
			}
			if name != "contract" && s.Map.ID == "reedbank" && c.Move != 0 {
				c.Jump = false
				for _, m := range s.World.Monsters {
					gap := (m.X - s.World.Player.X) * c.Move
					if !m.Removed && gap > 0 && gap <= 44*sim.Unit && s.World.Player.Grounded {
						c.Jump = true
					}
				}
			}
			s.Step(c)
			if s.World.Player.HP < 90 {
				t.Fatalf("%s: lost unexpected health in %s", name, s.Map.ID)
			}
		}
		if len(s.Quests.Flat(quest.Completed)) != reports || s.World.Progress.XP != xp || s.World.Player.HP != 90 {
			t.Fatalf("%s: %s x%d, %d HP, %d XP, %d reports", name, s.Map.ID, s.World.Player.X/sim.Unit, s.World.Player.HP, s.World.Progress.XP, len(s.Quests.Flat(quest.Completed)))
		}
	}
	play("contract", "", "completed", 1, 10)
	// Walk from the right edge of the steward's reach to the counter.
	for range 8 {
		s.Step(sim.Command{Move: -1})
	}
	play("rind", "start", "rind-finished", 2, 20)
	play("current", "pier", "back-reedbank", 2, 20)
	play("current-return", "", "home", 3, 20)
	if s.Map.ID != "station" || !s.GateClosed() {
		t.Fatal("did not bring the final report home")
	}
}
