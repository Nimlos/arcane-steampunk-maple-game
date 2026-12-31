package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

var assemblyTestTuning = AssemblyTuning{
	Cost: 12, Cooldown: 1440, Radius: 96, Damage: 26, Hold: 12, Recovery: 38, StrikeDelay: 25,
}

func advanceToStrike(t *testing.T, a *Assembly, w *World, cfg AssemblyTuning) {
	t.Helper()
	for age := 0; age < cfg.StrikeDelay; age++ {
		if a.Strike || a.resolve(w, cfg) != 0 || len(a.Hits) > 0 {
			t.Fatalf("premature sweep at age %d", age)
		}
		a.tick()
	}
	if !a.Strike || a.Built || a.Cooldown != cfg.Cooldown-cfg.StrikeDelay {
		t.Fatalf("incorrect strike timing: %+v", a)
	}
}

func TestAssemblyLocalSweep(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.Player.X = 300 * Unit
	template := w.Monsters[0]
	for i, offset := range []int{-24, 24, 48, -72} {
		m := template
		m.Marker.ID = i + 2
		m.X += offset * Unit
		w.Monsters = append(w.Monsters, m)
	}
	cfg := assemblyTestTuning
	var a Assembly
	wheel := Wheel{Window: 80, X: 444 * Unit, Y: w.Player.Y}
	for i := 1; i < cfg.Hold; i++ {
		a.tick()
		if a.cast(w, cfg, &wheel, i == 1, true) || a.Held != i || w.Player.MP != w.Body.MaxMP {
			t.Fatalf("committed on held update %d", i)
		}
	}
	a.tick()
	if !a.cast(w, cfg, &wheel, false, false) || !a.Built || a.Remote || !wheel.Available() {
		t.Fatal("short release should keep the wheel and build locally")
	}
	if a.X != w.Player.X || w.Player.MP != w.Body.MaxMP-12 || a.Cooldown != cfg.Cooldown {
		t.Fatal("incorrect local cast payment, location or cooldown")
	}
	advanceToStrike(t, &a, w, cfg)
	if a.resolve(w, cfg) != 0 || len(a.Hits) != 4 {
		t.Fatal("incorrect local target cap")
	}
	for i, m := range w.Monsters {
		if i == 4 && m.HP != 30 || i < 4 && m.HP != 4 {
			t.Fatalf("shell %d has %d HP after sweep", i, m.HP)
		}
	}
	if w.Monsters[0].push != 0 || w.Monsters[1].push <= 0 || w.Monsters[2].push >= 0 {
		t.Fatal("the claws did not close inward")
	}
	a.tick()
	if a.Strike || a.Hits != nil || a.resolve(w, cfg) != 0 || w.Kills > 0 {
		t.Fatal("sweep persisted into the next update")
	}
}

func TestAssemblyRemoteBoundary(t *testing.T) {
	cfg := assemblyTestTuning
	for _, expires := range []bool{false, true} {
		w := yardWorld(t, level.KindOrdinary)
		w.Player.MP = cfg.Cost
		m := &w.Monsters[0]
		m.HP = cfg.Damage
		wheel := Wheel{Window: cfg.Hold + 1, Cooldown: 180, X: m.X, Y: m.Y}
		if expires {
			wheel.Window--
		}
		var a Assembly
		for i := 1; i <= cfg.Hold; i++ {
			wheel.tick()
			a.tick()
			built := a.cast(w, cfg, &wheel, i == 1, true)
			if built != (i == cfg.Hold && !expires) || a.Rejected != (i == cfg.Hold && expires) {
				t.Fatalf("wheel expiry %v on update %d: %+v", expires, i, a)
			}
		}
		if expires {
			if a.resolve(w, cfg) != 0 || a.Cooldown != 0 || w.Player.MP != cfg.Cost || m.Removed {
				t.Fatal("expiry spent resources or triggered a local sweep")
			}
		} else {
			if !a.Remote || a.X != m.X || a.Y != m.Y || wheel.Available() || wheel.Cooldown != 180-cfg.Hold {
				t.Fatal("remote build should spend only the wheel, preserving its cooldown")
			}
			if w.Player.MP != 0 || a.Cooldown != cfg.Cooldown {
				t.Fatal("remote build failed to pay on launch")
			}
			advanceToStrike(t, &a, w, cfg)
			if a.resolve(w, cfg) != m.Body.XP || !m.Removed || w.Kills != 1 || w.Player.MP != 0 {
				t.Fatal("remote strike failed to award the kill")
			}
		}
		for _, down := range []bool{true, false} {
			a.tick()
			if a.cast(w, cfg, &wheel, false, down) || a.Rejected || a.Remote || a.Held != 0 {
				t.Fatal("hold or release retriggered the build")
			}
		}
	}
}

func TestAssemblyTargetsAtStrike(t *testing.T) {
	cfg := assemblyTestTuning
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Player.X = 300 * Unit
	inside, outside := w.Player.X, w.Player.X+(cfg.Radius+1)*Unit
	w.Monsters[0].X, w.Monsters[1].X = inside, outside
	var a Assembly
	var wheel Wheel
	a.cast(w, cfg, &wheel, true, true)
	a.tick()
	if !a.cast(w, cfg, &wheel, false, false) {
		t.Fatal("failed to launch")
	}
	advanceToStrike(t, &a, w, cfg)
	// On the closing update, movement precedes collision resolution.
	w.Monsters[0].X, w.Monsters[1].X = outside, inside
	w.Player.X = outside
	a.resolve(w, cfg)
	if len(a.Hits) != 1 || a.Hits[0].Target != 1 || w.Monsters[0].HP != 30 || w.Monsters[1].HP != 4 {
		t.Fatalf("wrong targets at the fixed landing: %+v", a.Hits)
	}
}

func TestAssemblyInterruptAndRecovery(t *testing.T) {
	cfg := assemblyTestTuning
	w := yardWorld(t)
	var wheel Wheel
	a := Assembly{Cooldown: 1}
	if a.cast(w, cfg, &wheel, true, true) || !a.Rejected || a.Held != 0 {
		t.Fatal("accepted during cooldown")
	}
	a.tick()
	w.Player.MP = cfg.Cost - 1
	if a.cast(w, cfg, &wheel, true, true) || !a.Rejected || a.Held != 0 {
		t.Fatal("accepted without enough mana")
	}
	w.Player.MP++
	a.tick()
	a.cast(w, cfg, &wheel, true, true)
	if a.Held != 1 {
		t.Fatal("did not accept fresh press after recovery")
	}
	a.Interrupt()
	a.tick()
	if a.cast(w, cfg, &wheel, false, false) || a.Built || w.Player.MP != cfg.Cost {
		t.Fatal("interruption triggered a local build")
	}
}
