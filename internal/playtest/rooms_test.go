package playtest

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func start(t *testing.T) *Session {
	t.Helper()
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tune, m)
}

func TestArenaPractice(t *testing.T) {
	s := start(t)
	s.Step(sim.Command{Move: 1})
	expedition := s.World()
	before := expedition.Player.X
	s.Current = Arena
	w := s.World()
	if !w.CanChoose() || len(w.Monsters) == 0 {
		t.Fatal("arena needs a point and enemies")
	}
	for _, m := range w.Monsters {
		if m.Marker.Kind != level.KindOrdinary {
			t.Fatal(m.Marker)
		}
	}
	s.Step(sim.Command{Menu: true})
	s.Step(sim.Command{Move: 1})
	s.Step(sim.Command{Confirm: true})
	s.Step(sim.Command{Skill: true})
	for range 10 {
		s.Step(sim.Command{})
	}
	mp := w.Player.MP
	if w.Progress.Skill != sim.Sweep || mp >= w.Body.MaxMP {
		t.Fatal("sweep did not fire")
	}
	s.Current = Platform
	for range 20 {
		s.Step(sim.Command{})
	}
	s.Current = Arena
	if s.World().Player.MP != mp {
		t.Fatal("inactive arena advanced")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if !w.Restarted || !w.CanChoose() || w.Player.MP != w.Body.MaxMP {
		t.Fatal("restart did not restore fresh arena")
	}
	s.Current = Expedition
	if s.World() != expedition || expedition.Player.X != before || expedition.Progress.Level != 0 {
		t.Fatal("expedition changed during practice")
	}
}

func TestCourse(t *testing.T) {
	s := start(t)
	s.Current = Platform
	w := s.World()
	if len(w.Monsters) != 0 {
		t.Fatal("monsters on course")
	}
	// Walk to each lip and jump while holding the direction of travel.
	for _, dir := range []int{1, -1} {
		for i := 0; i < len(courseLedges)-1; i++ {
			from := i
			if dir < 0 {
				from = len(courseLedges) - 1 - i
			}
			p, next := courseLedges[from], courseLedges[from+dir]
			edge := p.right
			if dir < 0 {
				edge = p.left
			}
			for n := 0; n < 100 && (edge*tile*sim.Unit-w.Player.X)*dir > 4*sim.Unit; n++ {
				s.Step(sim.Command{Move: dir})
			}
			s.Step(sim.Command{Jump: true, Move: dir})
			for n := 0; n < 60 && !w.Player.Grounded; n++ {
				s.Step(sim.Command{Move: dir})
			}
			x := w.Player.X / sim.Unit
			if w.Respawns != 0 || !w.Player.Grounded || w.Player.Y != next.row*tile*sim.Unit || x < next.left*tile || x >= next.right*tile {
				t.Fatalf("jump from %d toward %d landed at %d,%d", from, from+dir, x, w.Player.Y/sim.Unit)
			}
		}
	}
}

func TestMissedJump(t *testing.T) {
	s := start(t)
	s.Current = Platform
	w := s.World()
	for range 40 {
		s.Step(sim.Command{Move: 1})
	}
	for range 60 {
		s.Step(sim.Command{})
	}
	x, y := w.SpawnPoint()
	if w.Respawns != 1 || w.Player.X != x || w.Player.Y != y {
		t.Fatal("fall did not return to spawn")
	}
}

// The Skills tab reads the expedition only: in a practice room Live is nil,
// and what a practice room learns stays out of the expedition.
func TestLiveWorldIsTheExpeditionAlone(t *testing.T) {
	s := start(t)
	exp := s.World()
	if s.Live() != exp {
		t.Fatal("the expedition is not live on the expedition")
	}
	s.Current = Arena
	if s.Live() != nil {
		t.Fatal("the arena is live")
	}
	for _, c := range []sim.Command{{Menu: true}, {}, {Move: 1}, {}, {Confirm: true}, {}} {
		s.Step(c)
	}
	if s.World().Progress.Skill != sim.Sweep {
		t.Fatal("the arena did not learn")
	}
	s.Current = Platform
	if s.Live() != nil {
		t.Fatal("the platform is live")
	}
	s.Current = Expedition
	if s.Live() != exp || exp.Progress != (sim.Progress{}) {
		t.Errorf("the expedition changed: %+v", exp.Progress)
	}
}
