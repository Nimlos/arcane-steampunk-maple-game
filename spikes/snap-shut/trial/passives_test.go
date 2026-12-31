package trial_test

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestCopperReplay(t *testing.T) {
	r := setup(t, trial.Copper)
	if !r.Ready || !r.Kit.Full || r.World.Player.MP != 8 {
		t.Fatal("expected low-mana practice with the full kit")
	}
	refund := 0
	for tick := 0; tick <= 76; tick++ {
		r.Step(trial.PassiveDemo(trial.Copper, tick))
		refund += r.Kit.Refunded
		switch tick {
		case 11:
			if r.Snap.Close == nil || len(r.Snap.Close.Hits) != 2 || refund != 1 || r.World.Player.MP != 4 {
				t.Fatal("expected one refund at the paired bite")
			}
		case 41:
			if r.Kit.Grenade.Flight == 0 || r.World.Player.MP != 0 {
				t.Fatal("refund and regeneration should fund the throw")
			}
		case 76:
			if !r.Kit.Grenade.Burst || len(r.Kit.Grenade.Hits) != 2 || refund != 1 {
				t.Fatal("second press should burst on the same pair")
			}
		}
	}
	r.Reset(trial.Hunt, sim.Command{})
	if !r.Kit.Full || r.World.Player.MP != 60 {
		t.Fatal("hunt should keep the kit and restore normal mana")
	}
}

func TestGlassReplay(t *testing.T) {
	for _, enhanced := range []bool{false, true} {
		r := setup(t, trial.Copper)
		r.Kit.EnhancedGlass = enhanced
		r.Reset(trial.Glass, sim.Command{})
		if !r.Kit.Full || r.Kit.EnhancedGlass != enhanced || r.Kit.Escape {
			t.Fatal("wrong kit or press enabled")
		}
		// In the original the front shell spends the shield. With the push
		// the shield survives the step back and catches the rear shell.
		at, shell := 25, 1
		if enhanced {
			at, shell = 90, 0
		}
		for tick := 0; tick <= at; tick++ {
			r.Step(trial.PassiveDemo(trial.Glass, tick))
			if r.Snap.Blocked != (tick == 15) {
				t.Fatalf("enhanced=%v unexpected block timing at %d", enhanced, tick)
			}
			if tick < at && (r.World.Player.HP != 100 || r.Kit.Bubble.Absorbed != 0) {
				t.Fatalf("enhanced=%v early damage at %d", enhanced, tick)
			}
		}
		if r.Kit.Bubble.Absorbed != 5 || r.World.HitBy != shell || r.World.Player.HP != 95 {
			t.Fatalf("enhanced=%v expected five absorbed from shell %d", enhanced, shell)
		}
	}
}
