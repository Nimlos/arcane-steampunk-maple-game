package expedition

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func practiceSluice(t *testing.T) *Session {
	t.Helper()
	s, err := NewSluice(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	return s
}

// Starting from practice spawn, stop on the west inlay. The ram reaches
// the far end, then turns back towards the iris on tick 414.
func TestSluiceTakeoffWindow(t *testing.T) {
	for _, test := range []struct{ delay, hp int }{{0, 100}, {22, 100}, {23, 75}} {
		s := practiceSluice(t)
		for range 160 {
			s.Step(sim.Command{Move: 1})
		}
		for range 254 {
			s.Step(sim.Command{})
		}
		w := s.World
		ram := &w.Monsters[0]
		if w.Player.X != 496*sim.Unit || ram.X != 548*sim.Unit || ram.Pause != 45 || ram.Dir != 1 {
			t.Fatalf("missed marker or turn at x%d, ram x%d, pause %d", w.Player.X/sim.Unit, ram.X/sim.Unit, ram.Pause)
		}
		for range test.delay {
			s.Step(sim.Command{})
		}
		for n := range 128 {
			s.Step(sim.Command{Jump: n == 0, Move: 1})
		}
		if w.Player.HP != test.hp || (test.hp == 100 && w.Player.X != 816*sim.Unit) {
			t.Fatalf("delay %d reached %d with %d HP", test.delay, w.Player.X/sim.Unit, w.Player.HP)
		}
	}
}

func TestSluiceHeavyStrikeAndRestart(t *testing.T) {
	s := practiceSluice(t)
	start := s.World
	for n := 1; n <= 215; n++ {
		s.Step(sim.Command{Move: 1, Skill: n == 207})
	}
	if start.Monsters[0].HP != 60 || start.Player.HP != 100 {
		t.Fatalf("first strike left ram %d, traveller %d", start.Monsters[0].HP, start.Player.HP)
	}
	s.enter("orchard", 1184, sim.Command{})
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	w := s.World
	if s.Map.ID != "sluice" || w == start || len(s.Visited) != 1 || w.Player.X != 96*sim.Unit || w.Progress.Skill != sim.HeavyStrike || w.Monsters[0].HP != 80 {
		t.Fatalf("practice restart went to %s with %+v", s.Map.ID, w.Progress)
	}
}
