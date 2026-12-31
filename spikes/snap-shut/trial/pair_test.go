package trial_test

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestPairPatrolIsolation(t *testing.T) {
	r := setup(t, trial.Hunt)
	original := r.World
	r.Reset(trial.Pair, sim.Command{})
	pair := r.World
	if r.Ready || !r.Kit.Hunt || r.Kit.Escape || pair.Player.X != original.Player.X || len(pair.Monsters) != 3 || pair.Monsters[2] != original.Monsters[2] {
		t.Fatal("Pair should change only the opening patrols")
	}
	for i, m := range pair.Monsters[:2] {
		if m.X != original.Monsters[i].X || m.MinX != 250*sim.Unit || m.MaxX != 614*sim.Unit || m.Marker.Area != pair.Monsters[0].Marker.Area {
			t.Fatalf("unexpected shared patrol %+v", m)
		}
	}
	r.Step(sim.Command{})
	if pair.Monsters[0].X <= original.Monsters[0].X || pair.Monsters[1].X >= original.Monsters[1].X {
		t.Fatal("patrol waited for input")
	}
	r.Reset(trial.Hunt, sim.Command{})
	if !slices.Equal(r.World.Monsters, original.Monsters) || r.World.Monsters[0].MaxX != 390*sim.Unit || r.World.Monsters[1].MinX != 474*sim.Unit {
		t.Fatal("shared patrol leaked into Hunt")
	}
}

func TestPairPullAndStep(t *testing.T) {
	for _, tc := range []struct {
		name              string
		mode              trial.Mode
		steps, gap, kills int
		waitForFuse       bool
	}{
		{"separate patrols", trial.Hunt, 5, 84, 1, false},
		{"just outside", trial.Pair, 4, 24, 1, false},
		{"just inside", trial.Pair, 5, 24, 2, false},
		{"fuse expiry", trial.Pair, 5, 24, 2, true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := setup(t, tc.mode)
			r.Kit.Full = true
			w := r.World
			// Walk to x286, wait for the shells, then lob to x430.
			for range 76 {
				r.Step(sim.Command{Move: 1})
			}
			for range 15 {
				r.Step(sim.Command{})
			}
			// Burst on landing or let the fuse expire. Count from the burst.
			r.Step(sim.Command{Grenade: true})
			wait := r.Kit.Tuning.Grenade.Flight
			if tc.waitForFuse {
				wait += r.Kit.Tuning.Grenade.Fuse
			}
			for range wait - 1 {
				r.Step(sim.Command{})
			}
			// Four steps put x442 just beyond the 144 px reach. A fifth
			// moves the player from x296 to x298.5.
			for tick := range 23 {
				c := sim.Command{Grenade: tick == 0 && !tc.waitForFuse, Skill: tick == 11}
				if tick > 0 && tick <= tc.steps {
					c.Move = 1
				}
				r.Step(c)
				if tick == 0 && (len(r.Kit.Grenade.Hits) != 2 || w.Monsters[0].HP != 15 || w.Monsters[1].HP != 15) {
					t.Fatal("grenade did not hit both shells once")
				}
				if tick == 8 && w.Monsters[1].X-w.Monsters[0].X != tc.gap*sim.Unit {
					t.Fatalf("unexpected gap after pull, want %d px", tc.gap)
				}
			}
			if r.Snap.Close == nil || len(r.Snap.Close.Hits) != tc.kills || w.Kills != tc.kills || w.Earned != 10*tc.kills || r.Kit.Refunded != 1 {
				t.Fatalf("bite %+v, kills %d, XP %d, refund %d", r.Snap.Close, w.Kills, w.Earned, r.Kit.Refunded)
			}
			if tc.kills == 1 {
				if w.Monsters[1].HP != 15 || w.Monsters[1].Chasing != (tc.mode == trial.Pair) {
					t.Fatal("only the shared patrol can pursue across the gap")
				}
				return
			}
			for range w.Monsters[0].Body.RespawnDelay - 1 {
				r.Step(sim.Command{})
			}
			if !w.Monsters[0].Removed || !w.Monsters[1].Removed {
				t.Fatal("early respawn")
			}
			r.Step(sim.Command{})
			for _, m := range w.Monsters[:2] {
				if m.Removed || m.Respawns != 1 || m.X != m.Marker.At.X*sim.Unit || m.MinX != 250*sim.Unit || m.MaxX != 614*sim.Unit {
					t.Fatalf("respawn lost the shared patrol %+v", m)
				}
			}
		})
	}
}
