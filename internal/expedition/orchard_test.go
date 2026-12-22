package expedition

import (
	"os"
	"testing"

	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func TestOrchardSweepAndRestart(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := NewOrchard(tu)
	if err != nil {
		t.Fatal(err)
	}
	start := s.World
	script, err := replay.Load(os.DirFS("testdata"), "orchard.json")
	if err != nil {
		t.Fatal(err)
	}
	for i, c := range script.Commands {
		s.Step(c)
		w := s.World
		if w != start || w.Player.HP != 100 {
			t.Fatalf("left safe retreat at tick %d", i+1)
		}
		switch i + 1 {
		case 136:
			if w.Monsters[1].X-w.Monsters[0].X != 24*sim.Unit {
				t.Fatal("pair no longer has a four pixel gap")
			}
		case 164:
			if w.Player.X != 506*sim.Unit || len(w.Monsters) != 2 {
				t.Fatal("wrong Sweep position or pair")
			}
			for _, m := range w.Monsters {
				if m.HP != 20 || !m.Chasing || m.Stagger == 0 {
					t.Fatalf("missed Sweep at x=%d", m.X/sim.Unit)
				}
			}
		case 176:
			if w.Player.X != 476*sim.Unit {
				t.Fatal("missed retreat")
			}
		}
	}
	if len(script.Commands) < 176 {
		t.Fatal("replay ended before retreat")
	}
	// Restart after a transfer must also resume at the practice start.
	s.enter("sluice", 96, sim.Command{})
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	w := s.World
	if s.Map.ID != "orchard" || w == start || len(s.Visited) != 1 || w.Player.X != 96*sim.Unit || w.Progress.Skill != sim.Sweep || w.Monsters[0].HP != 30 {
		t.Fatalf("practice restart went to %s with %+v", s.Map.ID, w.Progress)
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.World != w {
		t.Fatal("held restart repeated")
	}
}
