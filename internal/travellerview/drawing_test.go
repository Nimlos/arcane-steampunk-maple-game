package travellerview

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

func (r *rig) checkDrawing(sheet string, cell int) {
	r.t.Helper()
	for range 2 { // An extra draw must not advance the transition.
		if got, n := r.a.Drawing(); got != sheet || n != cell {
			r.t.Fatalf("%s, frame %d: drew %s %d, want %s %d", r.a.State(), r.a.Frame(), got, n, sheet, cell)
		}
	}
}

func TestRunChangesAndInterrupts(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(right, 5)
	r.checkDrawing("stride", 2)
	r.step(none, 1)
	r.checkDrawing("stride", 25)
	r.step(none, 1)
	r.checkDrawing("stride", 28)
	r.step(none, 9)
	r.checkDrawing("", 0)
	r.step(right, 11)
	r.checkDrawing("", 0) // steady D
	r.step(left, 1)
	r.checkDrawing("stride", 8)
	r.step(left, 9)
	r.step(none, 1)
	r.checkDrawing("stride", 16)
	r.step(jump, 1)
	r.checkDrawing("air", 0)

	r = newRig(t, mapOf(floor))
	r.step(right, 33)
	r.step(left, 1)
	r.checkDrawing("stride", 4)
	r = newRig(t, mapOf(floor))
	r.w.Body.WalkSpeed = sim.Unit
	r.step(right, 23)
	r.checkDrawing("walk", 7)
	r.w.Body.WalkSpeed = 640
	r.step(right, 1)
	r.checkDrawing("stride", 20)
}

func TestLandingJoins(t *testing.T) {
	for _, tc := range []struct {
		name                 string
		approach, land, next sim.Command
		reach, contact, join int
	}{
		{"far hand", right, right, right, 30, 32, 33},
		{"near hand", none, right, right, 54, 32, 33},
		{"turn", right, left, left, 30, 36, 37},
		{"second jump", none, none, jump, 12, 14, 40},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := newRig(t, mapOf(floor))
			c := tc.approach
			c.Jump = true
			r.step(c, 1)
			r.step(tc.approach, 18)
			if c.Move == 0 {
				r.checkDrawing("air", 8)
			} else {
				r.checkDrawing("air", 26)
			}
			r.step(tc.approach, 12)
			if tc.name == "near hand" {
				r.step(right, 1)
			} else {
				r.step(tc.approach, 1)
			}
			r.checkDrawing("air", tc.reach)
			r.step(tc.approach, 8)
			r.step(tc.land, 1)
			r.checkDrawing("air", tc.contact)
			r.step(tc.next, 1)
			r.checkDrawing("air", tc.join)
		})
	}
}

func TestAirInterruptions(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return floor(x, y) || y == 10 }))
	r.step(jump, 1)
	r.step(none, 5)
	r.checkDrawing("air", 48)
	r = newRig(t, mapOf(func(x, y int) bool { return y >= 16 && x < 16 || y >= 19 }))
	r.step(right, 44)
	r.checkDrawing("air", 51)
	r = newRig(t, mapOf(floor))
	r.step(sim.Command{Jump: true, Move: 1}, 1)
	r.step(right, 15)
	r.step(left, 1)
	r.checkDrawing("air", 45)
	r.step(left, 3)
	r.checkDrawing("air", 27)
}

func TestRunningAttackKeepsFeetAndLockedFacing(t *testing.T) {
	r := newRig(t, arena(500))
	for tick := range 16 {
		c := right
		c.Attack = tick == 0
		if tick >= 10 {
			c = left
		}
		r.step(c, 1)
		if r.a.Facing() != 1 {
			t.Fatal("swing turned around")
		}
		col := r.a.frame - 23
		if tick >= 10 {
			col = 43 + r.a.frame - 36
		}
		r.checkDrawing("combat", (r.a.Frame()-67)*55+col)
	}
}

func TestEffectEndsWhenMovementTakesOver(t *testing.T) {
	for _, sk := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		r := newRig(t, arena(230))
		r.w.Progress.Skill = sk
		seen := false
		for tick := range 45 {
			r.step(sim.Command{Skill: tick == 0, Move: 1}, 1)
			fx, _ := r.a.Effect()
			if fx != nil {
				seen = true
			}
			if r.a.Reaction() == ReactNone && fx != nil {
				t.Fatalf("tick %d: stale %s", tick, fx.Name)
			}
		}
		if !seen || r.a.Reaction() != ReactNone {
			t.Errorf("skill %v did not play and finish", sk)
		}
	}
}

func TestStandingPalmFollowsPreparation(t *testing.T) {
	r := newRig(t, arena(500))
	r.w.Progress.Skill = sim.Sweep
	for tick := range 9 {
		r.step(sim.Command{Skill: tick == 0}, 1)
		fx, pose := r.a.Effect()
		if fx == nil {
			t.Fatal("missing palm")
		}
		if tick < 8 {
			r.checkDrawing("combat", (26+pose)*55)
		} else {
			r.checkDrawing("", 0)
			if pose != 7 || r.a.Frame() != 146 {
				t.Fatal("release lost contact pose")
			}
		}
	}
}
