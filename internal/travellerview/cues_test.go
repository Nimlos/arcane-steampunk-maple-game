package travellerview

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func (r *rig) cue(c sim.Command) Cue {
	r.w.Step(c)
	return r.a.Observe(r.w, c)
}

func TestFootfallsMatchGaitContacts(t *testing.T) {
	for _, tc := range []struct {
		speed    int
		cue      Cue
		interval int
	}{
		{sim.Unit, WalkStep, 18},
		{3 * sim.Unit, RunStep, 12},
	} {
		r := newRig(t, mapOf(floor))
		r.w.Body.WalkSpeed = tc.speed
		for tick := 1; tick <= 72; tick++ {
			want := Silent
			if tick == 1 || tick%tc.interval == 0 {
				want = tc.cue
			}
			if got := r.cue(right); got != want {
				t.Fatalf("speed %d, tick %d: cue %d, want %d", tc.speed, tick, got, want)
			}
		}
	}
}

func TestJumpAndLandingPlayOnce(t *testing.T) {
	r := newRig(t, mapOf(floor))
	held := sim.Command{Jump: true, Move: 1}
	if r.cue(held) != Takeoff {
		t.Fatal("missing takeoff")
	}
	for range 60 {
		got := r.cue(held)
		if r.w.Player.Grounded {
			if got != Touchdown {
				t.Fatalf("landing cue %d", got)
			}
			for range 7 {
				if r.cue(held) != Silent {
					t.Fatal("double contact after landing")
				}
			}
			return
		}
		if got != Silent {
			t.Fatalf("airborne cue %d", got)
		}
	}
	t.Fatal("never landed")
}

func TestLedgeAndRespawnCues(t *testing.T) {
	for _, bottom := range []int{16, 20, 30} {
		m := mapOf(func(x, y int) bool { return x < 13 && y >= 12 || y >= bottom })
		m.Spawn.Y = 12 * tile
		r := newRig(t, m)
		for tick := 0; tick < 100; tick++ {
			got := r.cue(right)
			if r.w.Respawns > 0 {
				if bottom != 30 || got != Silent {
					t.Fatalf("unexpected respawn or cue %d", got)
				}
				break
			}
			if r.a.state == Land {
				want := Touchdown
				if bottom == 20 {
					want = HardLanding
				}
				if got != want {
					t.Fatalf("drop to %d: cue %d, want %d", bottom, got, want)
				}
				break
			}
			if got == Takeoff || (!r.w.Player.Grounded && got != Silent) {
				t.Fatalf("ledge cue %d", got)
			}
			if tick == 99 {
				t.Fatal("neither landed nor respawned")
			}
		}
	}
}

func TestFootfallsRequireTravel(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return floor(x, y) || x == 14 }))
	r.step(right, 40)
	for range 20 {
		if r.cue(right) != Silent {
			t.Fatal("footsteps into wall")
		}
	}
	r.w.Player.Knockback, r.w.Player.KnockbackDir = 5, -1
	r.a.prevKnock = 5
	for range 5 {
		if r.cue(none) != Silent {
			t.Fatal("footsteps from shove")
		}
	}
	for i := range 8 {
		c := none
		if i%2 == 0 {
			c = left
		}
		if r.cue(c) != Silent && i != 0 {
			t.Fatal("rapid taps retriggered footstep")
		}
	}
}
