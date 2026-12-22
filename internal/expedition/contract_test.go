package expedition

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func talkInputs(s *Session, commands ...sim.Command) {
	for _, cmd := range commands {
		s.Step(cmd)
		s.Step(sim.Command{})
	}
}

func TestTalkRequiresFreshPressOnSpeakerFloor(t *testing.T) {
	s := freshTrip(t)
	p := &s.World.Player
	for _, side := range []int{-1, 1} {
		p.X = (272 + side*24) * sim.Unit
		if _, _, _, ok := s.Speaker(); !ok {
			t.Fatal("expected conductor at edge of range")
		}
		p.X += side
		if _, _, _, ok := s.Speaker(); ok {
			t.Fatal("fractional position rounded into range")
		}
	}
	p.X = 272 * sim.Unit
	p.Y--
	if _, _, _, ok := s.Speaker(); ok {
		t.Fatal("can speak on wrong floor")
	}
	p.Y++
	p.Grounded = false
	if _, _, _, ok := s.Speaker(); ok {
		t.Fatal("can speak midair")
	}
	p.Grounded = true
	p.X = 240 * sim.Unit
	for range 10 {
		s.Step(sim.Command{Move: 1, Attack: true})
	}
	if _, _, _, ok := s.Speaker(); !ok || s.Dialogue != nil {
		t.Fatal("holding attack on approach should walk past the conductor")
	}
	s.Step(sim.Command{})
	s.World.Progress = sim.Progress{Level: 1, SkillPoints: 1, XP: s.World.Progression.Level1XP}
	s.Step(sim.Command{Attack: true, Menu: true, Confirm: true})
	if !s.World.Choice.Open || s.Dialogue != nil {
		t.Fatal("skill choice must take priority")
	}
}

func TestContractDeclineCancelAndHeldConfirm(t *testing.T) {
	s := freshTrip(t)
	s.enter("plaza", 448, sim.Command{})
	s.Step(sim.Command{})
	talk, a := sim.Command{Attack: true}, sim.Command{Jump: true, Confirm: true}
	talkInputs(s, talk, a, sim.Command{Move: 1}, a)
	if s.Dialogue != nil || s.Quests.Status(ContractID) != quest.Available {
		t.Fatal("Maybe later changed the contract")
	}
	talkInputs(s, talk, a, sim.Command{Cancel: true})
	if s.Dialogue != nil || s.Quests.Status(ContractID) != quest.Available {
		t.Fatal("cancel accepted the contract")
	}
	talkInputs(s, talk)
	for range 100 {
		s.Step(sim.Command{Jump: true, Confirm: true, Move: 1})
	}
	if s.Dialogue == nil || len(s.Dialogue.Choices) != 2 || s.Quests.Status(ContractID) != quest.Available || s.World.Player.X != 448*sim.Unit {
		t.Fatal("holding A skipped the offer or moved the player")
	}
	s.Step(sim.Command{})
	talkInputs(s, sim.Command{Move: -1}, a)
	for range 20 {
		s.Step(sim.Command{Jump: true, Confirm: true, Move: 1, Attack: true})
	}
	if s.Dialogue != nil || s.Quests.Status(ContractID) != quest.Active || !s.World.Player.Grounded || s.World.Player.X != 448*sim.Unit {
		t.Fatal("closing dialogue reopened it, moved or jumped")
	}
	talkInputs(s, sim.Command{}, talk)
	if s.Dialogue == nil || !strings.Contains(s.Dialogue.Text, "pennant") {
		t.Fatal("fresh press did not open reminder")
	}
}

func TestContractPracticeAndUntrackedHunt(t *testing.T) {
	s, err := NewOrchard(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	j := s.Quests
	if len(j.Flat(quest.Available)) != 0 {
		t.Fatal("practice run revealed an unvisited region")
	}
	s.enter("reedbank", 96, sim.Command{})
	hunt := func() {
		for range 100 {
			s.Step(sim.Command{Move: 1})
		}
		for range 100 {
			s.Step(sim.Command{Attack: true})
		}
	}
	hunt()
	if !s.World.Monsters[0].Removed {
		t.Fatal("expected a practice defeat")
	}
	s.enter("plaza", 448, sim.Command{})
	s.Step(sim.Command{})
	talk, enter := sim.Command{Attack: true}, sim.Command{Confirm: true, Menu: true}
	talkInputs(s, talk)
	if s.Dialogue == nil || !strings.Contains(s.Dialogue.Text, "already") {
		t.Fatal("clerk forgot earlier visit")
	}
	talkInputs(s, enter, enter, enter)
	if j.Progress(ContractID) != 0 || j.Untrack(0) != nil {
		t.Fatal("prior defeat credited or contract missing")
	}
	for _, id := range []string{"orchard", "sluice"} {
		s.enter(id, 96, sim.Command{})
		s.World.KilledAll = []int{0}
		s.creditHunt()
	}
	s.enter("reedbank", 96, sim.Command{})
	s.Step(sim.Command{RemoveNearest: true})
	if j.Progress(ContractID) != 0 {
		t.Fatal("unrelated defeat or debug removal counted")
	}
	for range s.World.Monsters[0].RespawnIn {
		s.Step(sim.Command{})
	}
	hunt()
	if !j.Ready(ContractID) || j.Slot(ContractID) != -1 || s.World.Progress.XP != s.World.Progression.Level1XP {
		t.Fatal("untracked, capped hunt did not count correctly")
	}
	s.enter("landing", 208, sim.Command{})
	talkInputs(s, talk, sim.Command{Move: 1}, enter)
	if s.Dialogue != nil || !j.Ready(ContractID) {
		t.Fatal("Later discarded report")
	}
	if err := j.Abandon(ContractID, false); err != nil {
		t.Fatal(err)
	}
	s.enter("plaza", 448, sim.Command{})
	s.Step(sim.Command{})
	talkInputs(s, talk, enter, enter, enter)
	if j.Status(ContractID) != quest.Active || j.Progress(ContractID) != 0 || j.Slot(ContractID) != 0 || !s.Visited["reedbank"] || s.World.Progress.XP != s.World.Progression.Level1XP {
		t.Fatal("reacceptance should clear only contract progress")
	}
}

func TestContractRecoveryAndRestart(t *testing.T) {
	s := freshTrip(t)
	if err := s.Quests.Accept(ContractID); err != nil {
		t.Fatal(err)
	}
	shots := playFrom(t, s, false, "training", "recovery")
	if shots["recovery"].Room != "plaza" || !s.Quests.Ready(ContractID) {
		t.Fatal("report missing after death")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "station" || s.Quests.Status(ContractID) != quest.Available || s.Quests.Progress(ContractID) != 0 {
		t.Fatal("restart retained the previous job")
	}
}
