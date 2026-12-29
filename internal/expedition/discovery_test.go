package expedition

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func TestEntranceDiscovery(t *testing.T) {
	s, err := NewLanding(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	// The two entrances to this connection are independently concealed.
	s.Map.Exits[1].Secret = true
	s.maps["reedbank"].Exits[0].Secret = true
	s.World.Player.X = 592 * sim.Unit
	s.Step(sim.Command{})
	if _, ok := s.AtExit(); ok || len(s.Exits()) != 1 || s.Exits()[0].To != "cabin" || s.Travelled("landing", "reedbank") {
		t.Fatal("walking over the hidden entrance revealed it")
	}
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "reedbank" || !s.Travelled("reedbank", "landing") || len(s.Exits()) != 1 || s.Exits()[0].To != "orchard" {
		t.Fatal("lost crossing or revealed the hidden return entrance")
	}
	s.Step(sim.Command{})
	s.World.Player.X = 48 * sim.Unit
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "landing" || len(s.Exits()) != 2 || len(s.Map.Exits) != 2 {
		t.Fatal("discovered entrance missing on return")
	}
	s.Step(sim.Command{})
	s.World.Player.X = 592 * sim.Unit
	s.Step(sim.Command{Up: true})
	if len(s.Exits()) != 2 {
		t.Fatal("discovered return door missing")
	}

	// Find the vein, then lose the fight. Recovery at the fountain must
	// not invent a direct path back to the bank.
	w := s.World
	w.Player.X, w.Player.Y = 1216*sim.Unit, 128*sim.Unit
	s.Step(sim.Command{})
	w.Player.X, w.Player.Y, w.Player.HP = w.Monsters[0].X, s.Map.Floor*sim.Unit, 1
	s.Step(sim.Command{})
	if s.Map.ID != "plaza" || !s.Vein || !s.StationDiscovered("landing") || !s.Travelled("landing", "reedbank") || s.Travelled("reedbank", "plaza") || s.World.Progress.XP != 0 {
		t.Fatalf("defeat changed discovery or XP: %s %+v", s.Map.ID, s.Discovery)
	}
	fresh, err := NewLanding(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	fresh.Map.Exits[1].Secret = true
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	for _, trip := range []*Session{s, fresh} {
		if trip.Map.ID != "landing" || !trip.StationDiscovered("landing") || trip.StationDiscovered("terminal") || len(trip.Visited) != 1 || trip.Vein || len(trip.Exits()) != 1 || trip.Travelled("reedbank", "landing") {
			t.Fatalf("discovery carried into fresh trip: %+v", trip.Discovery)
		}
	}
}
