package trial_test

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestDividendOnClosure(t *testing.T) {
	for _, tc := range []struct {
		name         string
		full         bool
		refund, want int
	}{
		{"opening", false, 1, 0},
		{"full", true, 1, 1},
		{"capped", true, 8, 5},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := setup(t, trial.CatchBoth)
			r.Kit.Full, r.Kit.Tuning.Refund = tc.full, tc.refund
			for i := 1; i < 12; i++ {
				r.Step(sim.Command{Skill: i == 1})
				if r.Kit.Refunded != 0 || r.World.Player.MP != 55 {
					t.Fatalf("premature refund on update %d", i)
				}
			}
			r.Step(sim.Command{})
			if r.Snap.Close == nil || len(r.Snap.Close.Hits) != 2 || r.Kit.Refunded != tc.want || r.World.Player.MP != 55+tc.want {
				t.Fatalf("pair earned %d, MP %d", r.Kit.Refunded, r.World.Player.MP)
			}
			r.Step(sim.Command{})
			if r.Kit.Refunded != 0 || r.World.Player.MP != 55+tc.want {
				t.Fatal("duplicate refund after closure")
			}
		})
	}
}

func TestDividendUsesPaidReach(t *testing.T) {
	r := setup(t, trial.CatchBoth)
	r.Kit.Full = true
	// Start at 49 px, then move inside close range before impact.
	r.World.Player.X = r.World.Monsters[0].X - 49*sim.Unit
	r.World.RemoveMonster(1)
	r.Step(sim.Command{Skill: true})
	for range 11 {
		r.Step(sim.Command{Move: 1})
	}
	if r.Snap.Close == nil || len(r.Snap.Close.Hits) != 1 || r.Kit.Refunded != 1 || r.World.Player.MP != 56 {
		t.Fatal("moving into melee range lost the ranged hit refund")
	}
}

func TestDividendNeedsRangedHit(t *testing.T) {
	for _, tc := range []struct {
		name      string
		mode      trial.Mode
		interrupt sim.Command
		wantMP    int
	}{
		{"close", trial.PickOne, sim.Command{}, 57},
		{"miss", trial.CatchBoth, sim.Command{}, 55},
		{"recall", trial.CatchBoth, sim.Command{ZL: true}, 55},
		{"guard", trial.CatchBoth, sim.Command{Guard: true}, 55},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r := setup(t, tc.mode)
			r.Kit.Full = true
			r.Step(sim.Command{Skill: true})
			if tc.name == "miss" {
				r.World.RemoveMonster(0)
				r.World.RemoveMonster(1)
			}
			for i := 2; i <= 12; i++ {
				r.Step(tc.interrupt)
				if r.Kit.Refunded != 0 || r.World.Player.MP != tc.wantMP {
					t.Fatalf("unexpected refund on update %d", i)
				}
			}
		})
	}
}
