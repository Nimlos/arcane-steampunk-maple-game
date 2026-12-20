package playtest

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func TestInactiveRoomsKeepTheirMana(t *testing.T) {
	s := start(t)
	for room := range Count {
		s.Current = room
		w := s.World()
		if mp, maximum := w.MP(); mp != maximum || mp != 80 || w.Player.ManaTicks != 0 {
			t.Fatalf("room %d starts with %d of %d MP", room, mp, maximum)
		}
		w.Player.MP = 0
		for range 5 {
			s.Step(sim.Command{})
		}
	}
	for room := range Count {
		s.Current = room
		if p := s.World().Player; p.MP != 0 || p.ManaTicks != 5 {
			t.Fatalf("room %d has %d MP and %d ticks after other rooms ran", room, p.MP, p.ManaTicks)
		}
	}
}

func TestEveryRoomRestartsAtFullMana(t *testing.T) {
	s := start(t)
	for room := range Count {
		s.Current = room
		s.World().Player.MP = 0
		for range sim.RestartHoldTicks {
			s.Step(sim.Command{Restart: true})
		}
		if p := s.World().Player; p.MP != 80 || p.ManaTicks != 0 {
			t.Fatalf("room %d restarted with %d MP and %d ticks", room, p.MP, p.ManaTicks)
		}
		s.Step(sim.Command{})
	}
}
