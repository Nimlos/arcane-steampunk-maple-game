package trial_test

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

// Throw at 0, press Snap at 19, close at 30. A fresh trigger on tick
// 31 must work, even though a new cast still has to wait until 49.
func TestTriggerDuringSnapRecovery(t *testing.T) {
	for _, wheel := range []bool{false, true} {
		for _, press := range []int{29, 30, 31, 48, 49} {
			r := setup(t, trial.CatchBoth)
			r.Kit.Full = true
			k := &r.Kit
			var triggers int
			for i := 0; i <= 50; i++ {
				// Holding through closure must not queue a rejected press.
				down := i == 0 || i >= press
				r.Step(sim.Command{Wheel: wheel && down, Grenade: !wheel && down, Skill: i == 19})
				if i == 30 && (r.Snap.Close == nil || len(r.Snap.Close.Hits) != 2 || k.Refunded != 1) {
					t.Fatal("device interrupted the catch")
				}
				if k.Wheel.Swapped || k.Grenade.Burst {
					triggers++
					if i != press || k.Wheel.Swapped != wheel || r.Snap.Recovery != 49-i {
						t.Fatalf("wheel %v pressed at %d, triggered at %d with recovery %d", wheel, press, i, r.Snap.Recovery)
					}
				}
			}
			if (press > 30 && triggers != 1) || (press <= 30 && triggers != 0) {
				t.Fatalf("wheel %v pressed at %d triggered %d times", wheel, press, triggers)
			}
			// One throw, one ranged bite, one refund and three mana ticks.
			cost, cooldown := k.Tuning.Grenade.Cost, k.Grenade.Cooldown
			want := k.Tuning.Grenade.Cooldown
			if wheel {
				cost, cooldown, want = k.Tuning.Wheel.Cost, k.Wheel.Cooldown, k.Tuning.Wheel.Cooldown
			}
			if r.World.Player.MP != 60-cost-5+1+3 || cooldown != want-50 {
				t.Fatal("second press changed the price or restarted the cooldown")
			}
		}
	}
}

func TestSnapRecoveryStillBlocksFreshCasts(t *testing.T) {
	for _, c := range []sim.Command{{Wheel: true}, {Grenade: true}, {Assembly: true}, {Skill: true}, {Attack: true}} {
		r := setup(t, trial.CatchBoth)
		r.Kit.Full = true
		r.Step(sim.Command{Skill: true})
		for range 28 {
			r.Step(sim.Command{})
		}
		r.Step(c)
		k := &r.Kit
		if r.Snap.Recovery != 1 || k.Wheel.Thrown || k.Grenade.Thrown || k.Assembly.Held != 0 || r.Snap.Age != 0 || r.World.Player.Swing.Active {
			t.Fatalf("recovery skipped for %+v", c)
		}
	}
}
