package expedition

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func TestCaptainSignal(t *testing.T) {
	s, err := NewWorld(mapTuning(t), Keelward)
	if err != nil {
		t.Fatal(err)
	}
	name, x, y, near := s.Speaker()
	if name != "Captain Iven" || x != 1750 || y != 256 || near || s.HoistTick() != -1 {
		t.Fatal("expected the captain ahead and the hoist at rest")
	}
	talk, confirm := sim.Command{Attack: true}, sim.Command{Confirm: true, Jump: true}
	for _, side := range []int{1, -1} {
		p := &s.World.Player
		p.X = (x+side*28)*sim.Unit + side
		s.Step(talk)
		p.X -= side
		s.Step(talk)
		if _, _, _, near := s.Speaker(); !near || s.Dialogue != nil {
			t.Fatal("holding talk across the edge of reach opened a conversation")
		}
		talkInputs(s, sim.Command{}, talk)
		if d := s.Dialogue; d == nil || d.Speaker != name || d.Contract != "" || !slices.Equal(d.Choices, []string{"Give signal", "Just watch"}) {
			t.Fatalf("unexpected offer %+v", d)
		}
		talkInputs(s, sim.Command{Move: 1}, confirm)
		if s.Dialogue != nil || s.HoistTick() != -1 {
			t.Fatal("Just watch gave the signal")
		}
		talkInputs(s, talk, sim.Command{Cancel: true})
		if s.Dialogue != nil || s.HoistTick() != -1 {
			t.Fatal("cancelling gave the signal")
		}
	}

	progress := s.World.Progress
	s.Step(talk)
	s.Step(confirm)
	for tick := range 120 {
		if s.HoistTick() != tick || s.Dialogue != nil || !s.World.Player.Grounded {
			t.Fatalf("signal interrupted at tick %d, got %d", tick, s.HoistTick())
		}
		s.Step(sim.Command{Attack: tick%2 == 0, Confirm: true, Jump: true})
	}
	if _, _, _, near := s.Speaker(); !near || s.HoistTick() != -1 || s.World.Progress != progress || len(s.Quests.Flat(quest.Active)) != 0 {
		t.Fatal("the test must finish at rest without advancing the traveller")
	}
	s.Step(talk)
	s.Step(confirm)
	if s.HoistTick() != 0 {
		t.Fatal("could not repeat the practice signal")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.HoistTick() != -1 || s.World.Player.X != s.Map.Spawn[0]*sim.Unit {
		t.Fatal("signal survived restart")
	}
}

func TestCaptainAfterReports(t *testing.T) {
	s, err := NewWorld(mapTuning(t), Keelward)
	if err != nil {
		t.Fatal(err)
	}
	s.Quests = currentTrip(t).Quests
	if err := s.Quests.Accept(SluiceContractID); err != nil {
		t.Fatal(err)
	}
	for i := range sluiceContract.Checklist {
		if err := s.Quests.Check(SluiceContractID, i); err != nil {
			t.Fatal(err)
		}
	}
	if !s.fileReport(SluiceContractID) {
		t.Fatal("missing last report")
	}
	s.World.Player.X = 1724 * sim.Unit
	s.Step(sim.Command{Attack: true})
	s.Step(sim.Command{Confirm: true})
	if s.HoistTick() != 0 || len(s.Quests.Flat(quest.Completed)) != 3 {
		t.Fatal("the Glasswater epilogue displaced the captain's signal")
	}
	s.World.Player.X = s.Map.Exits[0].X * sim.Unit
	s.Step(sim.Command{Up: true})
	if s.Map.ID == Keelward || s.HoistTick() != -1 {
		t.Fatal("the signal continued outside the dry dock")
	}
	s.enter(Keelward, 1724, sim.Command{})
	if _, _, _, near := s.Speaker(); !near || s.HoistTick() != -1 {
		t.Fatal("the signal resumed on return")
	}
}
