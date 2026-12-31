package trial_test

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestEscape(t *testing.T) {
	for _, full := range []bool{false, true} {
		for _, step := range []bool{false, true} {
			r := setup(t, trial.Escape)
			r.Kit.Full = full
			for i := 1; i <= 125; i++ {
				r.Step(trial.Demo(i, step))
				w, k := r.World, &r.Kit
				if w.Player.HP != 100 {
					t.Fatalf("unexpected impact at %d", i)
				}
				switch i {
				case 1:
					if k.Wheel.X != 408*sim.Unit || w.Player.MP != 55 {
						t.Fatal("throw")
					}
				case 30:
					if k.Grenade.X != 264*sim.Unit || k.Grenade.Fuse != 72 {
						t.Fatal("drop")
					}
				case 54:
					if !k.Wheel.Swapped || w.Player.X != 408*sim.Unit || k.Grenade.X != 264*sim.Unit {
						t.Fatal("swap moved the fuse")
					}
				case 66:
					if !k.Wheel.Shock || len(k.Wheel.Hits) != 2 {
						t.Fatalf("shock %+v", k.Wheel)
					}
				case 102:
					if !k.Grenade.Burst || len(k.Grenade.Hits) != 2 || w.Monsters[0].HP != 4 || w.Monsters[1].HP != 4 {
						t.Fatalf("burst %+v", k.Grenade)
					}
				case 109, 124:
					if w.Monsters[0].X != 252*sim.Unit || w.Monsters[1].X != 276*sim.Unit {
						t.Fatalf("split pack at %d: %+v", i, w.Monsters)
					}
				case 125:
					want := 1
					if step {
						want = 2
					}
					mp := 52 // 60 - 16 spent + eight 15-tick recoveries
					if full {
						mp++
					}
					if r.Snap.Close == nil || len(r.Snap.Close.Hits) != want || w.Kills != want || w.Earned != 10*want || w.Player.MP != mp {
						t.Fatalf("step %t full %t: close %+v kills %d earned %d MP %d", step, full, r.Snap.Close, w.Kills, w.Earned, w.Player.MP)
					}
				}
			}
		}
	}
}

func TestTradePlacesAcrossReedbank(t *testing.T) {
	r := setup(t, trial.Banks)
	w, v := r.World, &r.Kit.Wheel
	if !r.Ready || w.Player.X != 656*sim.Unit || w.Player.Y != 272*sim.Unit {
		t.Fatal("expected to start facing the first bank")
	}
	// Cross every gap and the wide central shelf, then throw back down.
	// Wait out real cooldowns so an unstable landing fails the next throw.
	heights := []int{272, 224, 176, 128, 128, 176, 224}
	for _, dir := range []int{1, -1} {
		w.Player.Facing = dir
		for i := 1; i < len(heights); i++ {
			to := i
			if dir < 0 {
				to = len(heights) - 1 - i
			}
			fromX, fromY := w.Player.X, w.Player.Y
			x, y := (656+144*to)*sim.Unit, heights[to]*sim.Unit
			r.Step(sim.Command{Wheel: true})
			if !v.Thrown || v.X != x || v.Y != y {
				t.Fatalf("throw to bank %d facing %d: %+v", to, dir, v)
			}
			for range r.Kit.Tuning.Wheel.Flight {
				r.Step(sim.Command{})
			}
			if !v.CanSwap(w) {
				t.Fatalf("landing mark blocked at bank %d", to)
			}
			r.Step(sim.Command{Wheel: true})
			if !v.Swapped || v.X != fromX || v.Y != fromY || w.Player.X != x || w.Player.Y != y || w.Stuck() {
				t.Fatalf("bank %d: player %+v, wheel %+v", to, w.Player, v)
			}
			for range v.Cooldown {
				r.Step(sim.Command{})
			}
			if !w.Player.Grounded || w.Player.Y != y || w.Player.HP != 100 {
				t.Fatalf("failed to hold bank %d: %+v", to, w.Player)
			}
		}
	}
}

func TestBanksAimAndAssembly(t *testing.T) {
	r := setup(t, trial.Banks)
	r.Step(sim.Command{Wheel: true, Drop: true})
	if !r.Kit.Wheel.Thrown || r.Kit.Wheel.Y != 272*sim.Unit {
		t.Fatal("Down should target the ground under the shelf")
	}
	r.Kit.Full = true
	r.Reset(trial.Banks, sim.Command{})
	r.Step(sim.Command{Jump: true})
	for range 6 {
		r.Step(sim.Command{})
	}
	r.Step(sim.Command{Wheel: true})
	for range r.Kit.Tuning.Wheel.Recovery {
		r.Step(sim.Command{})
	}
	for range r.Kit.Tuning.Assembly.Hold {
		r.Step(sim.Command{Assembly: true})
	}
	a := r.Kit.Assembly
	if !a.Remote || r.Kit.Wheel.Available() || a.X != 800*sim.Unit || a.Y != 224*sim.Unit {
		t.Fatalf("crab missed the wheel on the bank: %+v", a)
	}
}

func TestPressAndReset(t *testing.T) {
	r := setup(t, trial.Escape)
	for i := 1; i <= 66; i++ {
		r.Step(sim.Command{Wheel: i == 1})
		if r.Kit.PressHit != (i == 66) {
			t.Fatalf("press at %d", i)
		}
	}
	if r.World.Player.HP != 90 {
		t.Fatal("press damage")
	}
	r.Kit.Full = true
	held := sim.Command{Wheel: true, Grenade: true, Assembly: true}
	r.Reset(trial.Escape, held)
	r.Step(held)
	if !r.Ready || r.Kit.Tick != 0 || r.Kit.Wheel.Cooldown != 0 || r.World.Player.MP != 60 {
		t.Fatal("restart carried state")
	}
}

func TestWheelSpent(t *testing.T) {
	r := setup(t, trial.CatchBoth)
	r.Kit.Full = true
	for i := 1; i <= 105; i++ {
		r.Step(sim.Command{Wheel: i == 1 || i == 101, Grenade: i == 15, Assembly: i >= 36 && i < 48})
		k := &r.Kit
		if i == 47 && (!k.Assembly.Remote || k.Wheel.Available() || k.Grenade.Fuse == 0) {
			t.Fatalf("assembly %+v", k)
		}
		if i == 47+k.Tuning.Assembly.StrikeDelay {
			if !k.Assembly.Strike || len(k.Assembly.Hits) != 2 {
				t.Fatal("wheel did not anchor the two-shell strike")
			}
		} else if k.Assembly.Strike || len(k.Assembly.Hits) > 0 {
			t.Fatalf("unexpected assembly strike on tick %d", i)
		}
		if k.Wheel.Swapped || r.World.Player.X != 264*sim.Unit {
			t.Fatal("spent wheel swapped")
		}
	}
	if r.World.Kills != 2 {
		t.Fatal("fuse was lost")
	}
}

func TestResetDuringAssembly(t *testing.T) {
	r := setup(t, trial.PickOne)
	r.Kit.Full = true
	r.Step(sim.Command{Assembly: true})
	r.Step(sim.Command{})
	if !r.Kit.Assembly.Built {
		t.Fatal("no local launch")
	}
	r.Reset(trial.PickOne, sim.Command{})
	for range r.Kit.Tuning.Assembly.StrikeDelay + 1 {
		r.Step(sim.Command{Move: -1})
		if r.Kit.Assembly.Strike || len(r.Kit.Assembly.Hits) > 0 || r.Kit.Assembly.Cooldown != 0 {
			t.Fatal("a launched crab carried into the next attempt")
		}
	}
}

func TestInterruptDevices(t *testing.T) {
	r := setup(t, trial.CatchBoth)
	r.Kit.Full = true
	for i := 1; i <= 40; i++ {
		r.Step(sim.Command{Wheel: i == 1, Grenade: i == 15, Assembly: i >= 36})
	}
	k := &r.Kit
	fuse, window := k.Grenade.Fuse, k.Wheel.Window
	if k.Assembly.Held == 0 {
		t.Fatal("no pending hold")
	}
	held := sim.Command{Assembly: true}
	r.Interrupt(held)
	if k.Assembly.Held != 0 || k.Grenade.Fuse != fuse || k.Wheel.Window != window {
		t.Fatal("interrupt changed devices")
	}
	for range 20 {
		r.Step(held)
	}
	if k.Assembly.Cooldown > 0 || !k.Wheel.Available() || k.Grenade.Fuse != fuse-20 {
		t.Fatal("resumed hold spent a device")
	}
}

func TestSimultaneousBiteAndBurst(t *testing.T) {
	r := setup(t, trial.CatchBoth)
	for i := 1; i <= 91; i++ {
		r.Step(sim.Command{Grenade: i == 1, Skill: i == 80})
	}
	if !r.Kit.Grenade.Burst || r.Snap.Close == nil || r.World.Kills != 2 || len(r.World.KilledAll) != 2 || r.World.Earned != 20 {
		t.Fatal("lost shared defeat credit")
	}
}

// Exercise multiple respawns and cooldowns over ten simulated minutes.
// This checks resource bounds and state transitions, not balance.
func TestHuntEndurance(t *testing.T) {
	for _, mode := range []trial.Mode{trial.Hunt, trial.Pair, trial.Trio} {
		count := 3
		if mode == trial.Trio {
			count++
		}
		for _, full := range []bool{false, true} {
			r := setup(t, mode)
			r.Kit.Full = full
			r.Kit.EnhancedGlass = true
			dir := 1
			release := false
			var catches, swaps, bursts, crabs, kills int
			for tick := range 10 * 60 * sim.TicksPerSecond {
				x := r.World.Player.X / sim.Unit
				if x > 640 {
					dir = -1
				} else if x < 220 {
					dir = 1
				}
				c := sim.Command{Move: dir, Wheel: tick%400 == 0 || tick%400 == 54, Grenade: tick%512 == 30, Assembly: tick%1500 == 90, Skill: tick%51 == 10, Attack: tick%51 == 42}
				// A defeat hides held movement until the stick returns to neutral.
				if release {
					c = sim.Command{}
				}
				before := r.World
				r.Step(c)
				release = before != r.World
				k, w := &r.Kit, r.World
				if r.Snap.Close != nil && len(r.Snap.Close.Hits) > 0 {
					catches++
				}
				if k.Wheel.Swapped {
					swaps++
				}
				if k.Grenade.Burst {
					bursts++
				}
				if k.Assembly.Built {
					crabs++
				}
				kills += len(w.KilledAll)
				if w.Player.MP < 0 || w.Player.MP > w.Body.MaxMP || w.Stuck() || len(w.Monsters) != count || k.Full != full || k.Escape || k.PressHit {
					t.Fatalf("invalid hunt state at %d", tick)
				}
				for _, m := range w.Monsters {
					if m.X < m.MinX || m.X > m.MaxX {
						t.Fatalf("patrol escaped on tick %d", tick)
					}
				}
			}
			t.Logf("mode=%d full=%t catches=%d swaps=%d bursts=%d assemblies=%d kills=%d", mode, full, catches, swaps, bursts, crabs, kills)
			if min(catches, swaps, bursts, kills) < 2 || full != (crabs > 0) {
				t.Fatal("insufficient coverage or preset leak")
			}
		}
	}
}

func TestEscapeWithoutShock(t *testing.T) {
	for _, closeBite := range []bool{false, true} {
		r := setup(t, trial.Escape)
		r.Kit.Tuning.PressTick = 150 // Keep the hammer up until after the bite.
		for i := 1; i <= 125; i++ {
			c := trial.Demo(i, true)
			if closeBite && i >= 70 && i <= 113 {
				c.Move = -1
			}
			r.Step(c)
			if r.Kit.Wheel.Shock {
				t.Fatal("unexpected shock")
			}
			if i == 102 && (r.World.Monsters[0].HP != 15 || r.World.Monsters[1].HP != 15) {
				t.Fatal("grenade missed")
			}
		}
		if closeBite {
			for _, m := range r.World.Monsters {
				if m.HP != 2 {
					t.Fatalf("close bite left %d HP", m.HP)
				}
			}
		} else if r.World.Kills != 2 {
			t.Fatal("ranged bite failed to finish the pair")
		}
	}
}
