package expedition

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func TestVeyraStreet(t *testing.T) {
	// Planner order is stable. The eight physical doors follow the street.
	checkCityStreet(t, Veyra, []string{
		"road-10-n07", "road-n07-08", "road-n07-12", "road-n07-11",
		"road-n07-05", "road-09-n07", "floating-stones", "fall-curtain",
	})
}

func TestVeyraWalkways(t *testing.T) {
	checkWalkways(t, Veyra, [][]int{{0, 1, 2, 3, 4}, {4, 3, 2, 1, 0}, {5, 6, 7}, {7, 6, 5}})
}

func TestVeyraLoad(t *testing.T) {
	s, err := NewWorld(mapTuning(t), Veyra)
	if err != nil {
		t.Fatal(err)
	}
	name, x, y, near := s.Speaker()
	if name != "Edda Wren" || x != 1540 || y != 256 || near || s.HoistTick() != -1 {
		t.Fatal("expected Edda just west of the meeting place")
	}
	talk, confirm := sim.Command{Attack: true}, sim.Command{Confirm: true, Jump: true}
	progress := s.World.Progress
	for _, side := range []int{1, -1} {
		s.World.Player.X = (x+side*28)*sim.Unit + side
		s.Step(talk)
		s.World.Player.X -= side
		s.Step(talk)
		if _, _, _, near := s.Speaker(); !near || s.Dialogue != nil {
			t.Fatal("holding talk across the edge of reach opened a conversation")
		}
		talkInputs(s, sim.Command{}, talk)
		if d := s.Dialogue; d == nil || d.Speaker != name || d.Contract != "" || !slices.Equal(d.Choices, []string{"Load the cart", "Just watch"}) {
			t.Fatalf("unexpected offer %+v", d)
		}
		talkInputs(s, sim.Command{Move: 1}, confirm, sim.Command{}, talk, sim.Command{Cancel: true})
		if s.Dialogue != nil || s.HoistTick() != -1 {
			t.Fatal("declining or cancelling started the cart")
		}
	}
	s.Step(talk)
	s.Step(confirm)
	for tick := range 384 {
		if s.HoistTick() != tick || s.Dialogue != nil || !s.World.Player.Grounded {
			t.Fatalf("interrupted at tick %d, got %d", tick, s.HoistTick())
		}
		if _, _, _, near := s.Speaker(); near {
			t.Fatal("Edda offered a second cart mid-crossing")
		}
		s.Step(sim.Command{Attack: tick%2 == 0, Confirm: true, Jump: true})
	}
	if _, _, _, near := s.Speaker(); !near || s.HoistTick() != -1 || s.World.Progress != progress || len(s.Quests.Flat(quest.Active)) != 0 {
		t.Fatal("expected the next cart without changing the traveller's progress")
	}
	// Walk across the moving load without losing a movement tick. Leave
	// through the next arch before the new cart arrives, then turn back.
	talkInputs(s, talk, confirm)
	for range 221 {
		s.Step(sim.Command{Move: 1})
	}
	if e, ok := s.AtExit(); !ok || e.To != "road-n07-08" || s.HoistTick() != 222 {
		t.Fatalf("could not keep walking to the kite road during a delivery: %+v", e)
	}
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "road-n07-08" || s.HoistTick() != -1 {
		t.Fatal("cart followed traveller out of the market")
	}
	s.enter(Veyra, x, sim.Command{})
	if _, _, _, near := s.Speaker(); !near || s.HoistTick() != -1 {
		t.Fatal("cart resumed on return")
	}
	talkInputs(s, talk, confirm)
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.HoistTick() != -1 || s.World.Player.X != s.Map.Spawn[0]*sim.Unit {
		t.Fatal("cart survived restart")
	}
}
