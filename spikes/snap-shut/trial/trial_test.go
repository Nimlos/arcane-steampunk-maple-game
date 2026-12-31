package trial_test

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func setup(t *testing.T, mode trial.Mode) *trial.Trial {
	t.Helper()
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Reset(mode, sim.Command{})
	return r
}

// Starting from the same spawn, a one-update tap and a continued press
// must match through impact, recovery and the next legal cast.
func TestReplay(t *testing.T) {
	for _, test := range []struct {
		name                string
		mode                trial.Mode
		ticks, cost, damage int
		ids                 []int
	}{
		{"near", trial.PickOne, 3, 3, 13, []int{1}},
		{"far", trial.CatchBoth, 12, 5, 17, []int{1, 2}},
	} {
		t.Run(test.name, func(t *testing.T) {
			r := setup(t, test.mode)
			for _, held := range []bool{false, true} {
				r.Reset(test.mode, sim.Command{})
				for range 30 {
					r.Step(sim.Command{})
				}
				w := r.World
				if !r.Ready || w.Player.X != 264*sim.Unit || w.Player.MP != 60 {
					t.Fatal("setup drifted before first input")
				}
				for i := 1; i <= test.ticks; i++ {
					r.Step(sim.Command{Skill: i == 1 || held})
					first := w.Monsters[0]
					if !r.Snap.Locked || r.Snap.X != first.X || r.Snap.Y != first.Y-first.Body.Height/2 {
						t.Fatalf("lock lost on update %d", i)
					}
					if w.Player.MP != 60-test.cost {
						t.Fatalf("wrong cost on update %d", i)
					}
					if i < test.ticks && (r.Snap.Close != nil || first.HP != 30 || w.Monsters[1].HP != 30) {
						t.Fatal("an open hook dealt damage")
					}
				}
				bite := r.Snap.Close
				if bite == nil || bite.X != r.Snap.X || bite.Y != r.Snap.Y {
					t.Fatalf("failed to bite at the current centre: %+v", bite)
				}
				var ids []int
				for _, h := range bite.Hits {
					ids = append(ids, h.TargetID)
					if w.Monsters[h.Target].Stagger == 0 || h.HP != 30-test.damage {
						t.Fatalf("wrong stagger or damage: %+v", h)
					}
				}
				if !slices.Equal(ids, test.ids) {
					t.Fatalf("hit %v, want %v", ids, test.ids)
				}
				for range sim.SnapRecovery + test.ticks {
					r.Step(sim.Command{Skill: held})
					if r.Snap.Close != nil || r.Snap.Age != 0 {
						t.Fatal("duplicate cast")
					}
				}
			}
		})
	}
}

func TestJumpPastFirstShell(t *testing.T) {
	r := setup(t, trial.PickOne)
	// Tap in midair on update 12. The nearer shell is behind at 22.
	// Running right crosses the midpoint on the impact update.
	for i := 1; i <= 22; i++ {
		r.Step(sim.Command{Skill: i == 12, Move: 1, Jump: i == 1})
	}
	w := r.World
	if !r.Snap.Locked || r.Snap.X != w.Monsters[0].X || r.Snap.X >= w.Player.X {
		t.Fatal("missed the closer shell behind the player")
	}
	r.Step(sim.Command{Move: 1})
	bite, second := r.Snap.Close, w.Monsters[1]
	if w.Player.Grounded || bite == nil || len(bite.Hits) != 1 || bite.Hits[0].Target != 1 ||
		bite.X != second.X || bite.Y != second.Y-second.Body.Height/2 {
		t.Fatalf("did not retarget in midair: %+v", bite)
	}
}

func TestHuntAndInterruptions(t *testing.T) {
	r := setup(t, trial.Hunt)
	if r.World.Player.X != 96*sim.Unit || len(r.World.Monsters) != 3 || r.World.Monsters[0].X != 320*sim.Unit {
		t.Fatal("practice changed the hunt")
	}
	held := sim.Command{Skill: true, Guard: true}
	r.World.Player.X = 225 * sim.Unit
	r.Step(held)
	if !r.Snap.Flying() {
		t.Fatal("failed to start throw")
	}
	r.Interrupt(held)
	for range 12 {
		r.Step(held)
	}
	r.Step(sim.Command{})
	if r.Snap.Close != nil || r.Snap.Age != 0 || r.World.Player.MP != 55 {
		t.Fatal("interruption refunded or retriggered a cast")
	}
	r.Reset(trial.Hunt, sim.Command{ZL: true})
	r.Step(sim.Command{Skill: true, ZL: true})
	r.Step(held)
	r.Step(sim.Command{})
	if r.Snap.Close != nil || r.World.Player.MP != 60 {
		t.Fatal("hidden modifier leaked a tap")
	}
	r.World.Player.X = 225 * sim.Unit
	r.Step(held)
	if !r.Snap.Flying() {
		t.Fatal("fresh press failed")
	}
	old := r.World
	old.Player.X, old.Player.HP = old.Monsters[0].X, 1
	r.Step(held)
	if r.World == old || r.Mode != trial.Hunt || r.Snap.Age != 0 || r.World.Player.MP != 60 {
		t.Fatal("defeat failed to restart hunt")
	}
	for range 12 {
		r.Step(held)
		if r.Snap.Age != 0 || r.World.Player.MP != 60 {
			t.Fatal("held input survived restart")
		}
	}
}

func TestPairRewardsAndRespawn(t *testing.T) {
	r := setup(t, trial.CatchBoth)
	for range 2 {
		for i := 1; i <= 12; i++ {
			r.Step(sim.Command{Skill: i == 1})
		}
		if r.Snap.Close == nil || len(r.Snap.Close.Hits) != 2 {
			t.Fatal("pair failed")
		}
		if r.World.Kills == 0 {
			for range sim.SnapRecovery - 1 {
				r.Step(sim.Command{})
			}
		}
	}
	w := r.World
	if w.Earned != 20 || w.Kills != 2 || !slices.Equal(w.KilledAll, []int{0, 1}) {
		t.Fatal("pair did not share normal defeat results")
	}
	for range w.Monsters[0].Body.RespawnDelay {
		r.Step(sim.Command{})
	}
	for _, m := range w.Monsters {
		if m.Removed || m.HP != m.Body.MaxHP || m.X != m.Marker.At.X*sim.Unit {
			t.Fatal("practice respawn drifted")
		}
	}
}
