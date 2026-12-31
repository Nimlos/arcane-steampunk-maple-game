package trial_test

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

// Tick zero throws the wheel. The next Step is the first Assembly press.
func wheelBeforeHold(t *testing.T, tick int) *trial.Trial {
	t.Helper()
	r := setup(t, trial.CatchBoth)
	r.Kit.Full = true
	for i := 0; i < tick; i++ {
		r.Step(sim.Command{Wheel: i == 0})
	}
	return r
}

func TestAssemblyOnWheelLanding(t *testing.T) {
	// The throw costs five. Recovery restores one MP by the earliest
	// launch and all five by the end of the wheel window.
	for _, test := range []struct {
		start, mp int
		launch    bool
	}{
		{11, 56, false}, // no buffering before landing
		{12, 44, true},
		{13, 44, true},
		{14, 44, true}, // ordinary recovery complete
		{108, 48, true},
		{109, 60, false}, // wheel expires on commitment
	} {
		start := test.start
		r := wheelBeforeHold(t, start)
		k := &r.Kit
		x, y := k.Wheel.X, k.Wheel.Y
		for i := 1; i <= 12; i++ {
			r.Step(sim.Command{Assembly: true})
			tick := start + i - 1
			if k.WheelLanding() != (tick == 12 || tick == 13) {
				t.Fatalf("incorrect landing indicator at tick %d", tick)
			}
			held := 0
			if start >= 12 && i < 12 {
				held = i
			}
			if k.Assembly.Held != held {
				t.Fatalf("press at %d, held %d updates: %+v", start, i, k.Assembly)
			}
		}
		a := k.Assembly
		if a.Built != test.launch || a.Remote != test.launch || a.Rejected != (start == 109) {
			t.Fatalf("press at %d: %+v", start, a)
		}
		if r.World.Player.MP != test.mp {
			t.Fatalf("press at %d left %d MP, want %d", start, r.World.Player.MP, test.mp)
		}
		if test.launch {
			if a.X != x || a.Y != y || k.Wheel.Available() || a.Cooldown != 1440 || k.Recovery != 38 {
				t.Fatalf("press at %d: incorrect launch %+v", start, k)
			}
		} else if a.Cooldown != 0 || k.Wheel.Available() != (start == 11) {
			t.Fatalf("press at %d spent a device", start)
		}
	}
}

func TestAssemblyLandingRelease(t *testing.T) {
	for _, start := range []int{12, 13, 14} {
		for _, held := range []int{1, 11} {
			r := wheelBeforeHold(t, start)
			for range held {
				r.Step(sim.Command{Assembly: true})
			}
			r.Step(sim.Command{})
			a := r.Kit.Assembly
			if a.Built != (start == 14) || a.Remote || a.Held != 0 || !r.Kit.Wheel.Available() {
				t.Fatalf("press at %d released after %d: %+v", start, held, a)
			}
			if start < 14 && (a.Cooldown != 0 || r.World.Player.MP < 55) {
				t.Fatal("short landing hold spent mana or started a cooldown")
			}
		}
	}
}

func TestAssemblyLandingCancel(t *testing.T) {
	r := wheelBeforeHold(t, 12)
	r.Step(sim.Command{Assembly: true})
	r.Step(sim.Command{CancelAssembly: true})
	if a := r.Kit.Assembly; a.Held != 0 || a.Built || a.Rejected || !r.Kit.Wheel.Available() {
		t.Fatalf("cancelled hold: %+v", a)
	}
	r.Step(sim.Command{Grenade: true})
	if !r.Kit.Grenade.Thrown {
		t.Fatal("grenade blocked after cancelled hold")
	}
	for range 12 {
		r.Step(sim.Command{Assembly: true})
	}
	if !r.Kit.Wheel.Available() || r.Kit.Assembly.Held != 0 || r.Kit.Assembly.Cooldown != 0 {
		t.Fatal("landing exception bypassed grenade recovery")
	}
}
