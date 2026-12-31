package machinist

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestJumpingGrenade(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	for _, full := range []bool{false, true} {
		r.Kit.Full = full
		r.Reset(trial.CatchBoth, sim.Command{})
		s := listeningMix()
		step := func(c sim.Command) { r.Step(c); s.update(r) }
		starts := func(name string) int { return s.cue(name).(*testVoice).starts }
		step(sim.Command{Jump: true})
		for range 6 {
			step(sim.Command{})
		}
		p := &r.World.Player
		x, y := p.X, p.Y
		step(sim.Command{Grenade: true})
		g := &r.Kit.Grenade
		if !g.Thrown || g.FromX != x || g.FromY != y || p.MP != 54 || starts("fresh-lob") != 1 {
			t.Fatalf("jumping throw failed: %+v", g)
		}
		// Steer away from the grenade. The target stays fixed and the
		// petals and fuse stay closed until the grenade touches down.
		for range 17 {
			step(sim.Command{Move: -1})
			if g.Fuse != 0 || starts("fuse") != 0 || len(g.Hits) != 0 {
				t.Fatal("grenade armed in flight")
			}
		}
		step(sim.Command{})
		if p.Grounded || !g.Armed || g.X != 408*sim.Unit || g.Y != 272*sim.Unit || g.Fuse != 72 || starts("fuse") != 1 {
			t.Fatalf("expected the grenade to land first: %+v", g)
		}
		step(sim.Command{Grenade: true})
		if p.Grounded || !g.Burst || len(g.Hits) != 2 || starts("fresh-early") != 1 || p.MP != 55 || g.Cooldown != 461 {
			t.Fatalf("airborne burst failed: %+v", g)
		}
	}
}

func TestJumpingGrenadeOnBanks(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	for _, drop := range []bool{false, true} {
		r.Reset(trial.Banks, sim.Command{})
		for i := range 12 {
			r.Step(sim.Command{Jump: i == 0})
		}
		x := r.World.Player.X
		r.Step(sim.Command{Grenade: true, Drop: drop})
		g := &r.Kit.Grenade
		if !g.Thrown || g.Flight != 18 || g.Fuse != 0 {
			t.Fatalf("expected a flight, got %+v", g)
		}
		for range 18 {
			r.Step(sim.Command{Move: 1})
		}
		wantX, wantY := 800*sim.Unit, 224*sim.Unit
		if drop {
			wantX, wantY = x, 272*sim.Unit
		}
		if !g.Armed || g.X != wantX || g.Y != wantY {
			t.Fatalf("wrong landing for drop=%t: %+v", drop, g)
		}
	}
}
