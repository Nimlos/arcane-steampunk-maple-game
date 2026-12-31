package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

var testWheel = WheelTuning{
	Cost: 5, Cooldown: 360, Range: 144, Flight: 12, Window: 120,
	Catch: 30, Radius: 48, Damage: 11, Recovery: 14,
}

func TestWheelTimers(t *testing.T) {
	w := yardWorld(t)
	w.Player.X, w.Player.MP = 264*Unit, 4
	var v Wheel
	if v.cast(w, testWheel, false) || w.Player.MP != 4 || v.Cooldown != 0 {
		t.Fatal("an unaffordable throw should spend nothing")
	}
	w.Player.MP = 5
	if !v.cast(w, testWheel, false) || !v.Thrown || w.Player.MP != 0 || v.X != 408*Unit {
		t.Fatalf("throw: %+v", v)
	}
	for elapsed := 1; elapsed <= 360; elapsed++ {
		v.tick()
		if v.Thrown || v.Available() != (elapsed >= 12 && elapsed < 120) {
			t.Fatalf("unexpected swap window after %d updates: %+v", elapsed, v)
		}
		switch elapsed {
		case 11:
			if v.cast(w, testWheel, false) {
				t.Fatal("swapped in flight")
			}
		case 119:
			last := v
			if !last.cast(w, testWheel, false) || !last.Swapped || w.Player.MP != 0 || w.Player.Protected != 0 {
				t.Fatal("last free swap failed or granted protection")
			}
			w.Player.X, w.Player.MP = 264*Unit, 5
		case 120, 359:
			if v.cast(w, testWheel, false) || w.Player.MP != 5 || w.Player.X != 264*Unit {
				t.Fatal("expired swap or early throw")
			}
		case 360:
			w.Player.Facing = -1
			if !v.cast(w, testWheel, false) || !v.Thrown || v.X != 120*Unit || w.Player.MP != 0 {
				t.Fatal("second throw unavailable")
			}
		}
	}
}

func TestWheelLanding(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	p := &w.Player
	p.X, p.MP = 264*Unit, 5
	var v Wheel
	if !v.cast(w, testWheel, false) {
		t.Fatal("failed to throw")
	}
	for range testWheel.Flight {
		v.tick()
	}
	blocked := func(reason string) {
		t.Helper()
		if v.CanSwap(w) || v.cast(w, testWheel, false) || !v.Blocked || !v.Available() || p.X != 264*Unit || p.MP != 0 {
			t.Fatalf("%s: expected a free retry, got %+v", reason, v)
		}
		v.tick()
	}
	wall := (v.Y/w.tile()-1)*w.Map.W + (v.X+p.X)/(2*w.tile())
	w.Map.Solid[wall] = true
	blocked("wall between player and wheel")
	w.Map.Solid[wall] = false
	floor := v.Y/w.tile()*w.Map.W + v.X/w.tile()
	w.Map.Solid[floor] = false
	blocked("gap")
	w.Map.Solid[floor] = true
	w.Map.Solid[floor-2*w.Map.W] = true
	blocked("insufficient headroom")
	w.Map.Solid[floor-2*w.Map.W] = false
	p.X += 5 * Unit
	if !v.CanSwap(w) || !v.cast(w, testWheel, false) || p.X != 408*Unit || v.X != 269*Unit || v.Available() || v.Blocked {
		t.Fatalf("swap after clearing the destination: %+v", v)
	}
	if v.resolve(w, testWheel, false, false) != 0 || w.Monsters[0].HP != 30 {
		t.Fatal("a clean swap dealt damage")
	}

	// The wheel can cross a gap and land on the other side.
	p.X, p.MP = 688*Unit, 5
	v = Wheel{}
	if !v.cast(w, testWheel, false) || v.X != 832*Unit || v.Y != 160*Unit {
		t.Fatalf("wheel failed to cross the dip: %+v", v)
	}
}

func TestWheelSwapOntoMonster(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	p, m := &w.Player, &w.Monsters[0]
	p.X, p.MP = 264*Unit, testWheel.Cost
	m.X = p.X + testWheel.Range*Unit
	var v Wheel
	if !v.cast(w, testWheel, false) || v.X != m.X {
		t.Fatal("monster shortened the throw")
	}
	for range testWheel.Flight {
		v.tick()
	}
	if !v.CanSwap(w) || !v.cast(w, testWheel, false) || !v.Swapped || v.Blocked || p.X != m.X || p.MP != 0 || p.Protected != 0 {
		t.Fatalf("expected a free swap onto the monster without protection: %+v", v)
	}
	hp := p.HP
	w.contact()
	if w.HitBy != 0 || p.HP != hp-m.Body.ContactDamage || p.Protected != w.Body.Protection {
		t.Fatal("expected ordinary contact damage and protection after landing")
	}
}

func TestWheelPress(t *testing.T) {
	for _, elapsed := range []int{0, 29, 30} {
		w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
		w.Player.X = 264 * Unit
		w.Monsters[0].X, w.Monsters[1].X = 216*Unit, 300*Unit
		v := Wheel{Window: 1, X: 408 * Unit, Y: w.Player.Y, Cooldown: 240}
		if !v.cast(w, testWheel, false) {
			t.Fatal("failed to exchange")
		}
		for range elapsed {
			v.tick()
		}
		v.resolve(w, testWheel, true, false)
		if elapsed == 30 {
			if v.Shock || w.Monsters[0].HP != 30 {
				t.Fatal("late press caused a shock")
			}
			continue
		}
		if !v.Shock || len(v.Hits) != 2 || w.Monsters[0].HP != 19 || w.Monsters[1].HP != 19 ||
			w.Monsters[0].push >= 0 || w.Monsters[1].push <= 0 {
			t.Fatalf("unexpected press result on update %d: %+v", elapsed, v)
		}
		v.tick()
		v.resolve(w, testWheel, true, false)
		if v.Shock || len(v.Hits) != 0 || w.Monsters[0].HP != 19 || w.Monsters[1].HP != 19 {
			t.Fatal("a second blow repeated the shock")
		}
	}
}

func TestWheelHunt(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Monsters = append(w.Monsters, w.Monsters[1])
	w.Monsters[2].Marker.ID = 3
	w.Monsters[0].X, w.Monsters[1].X, w.Monsters[2].X = 300*Unit, 344*Unit, 332*Unit
	w.Monsters[0].HP = 11
	v := Wheel{X: 300 * Unit, Y: w.Player.Y, Catch: 30}
	v.resolve(w, testWheel, true, false)
	if v.Shock {
		t.Fatal("distant press caught, or contact triggered in practice")
	}
	v.tick()
	xp := v.resolve(w, testWheel, false, true)
	if !v.Shock || len(v.Hits) != 2 || w.Kills != 1 || xp != 10 || !w.Monsters[0].Removed ||
		w.Monsters[1].HP != 30 || w.Monsters[2].HP != 19 {
		t.Fatalf("unexpected Hunt shock: %+v, XP %d", v, xp)
	}
}

func TestWheelBanks(t *testing.T) {
	for _, tc := range []struct {
		name         string
		x, y, facing int
		down         bool
		wantX, wantY int
	}{
		{"up", 264, 160, 1, false, 408, 112},
		{"ground below shelf", 264, 160, 1, true, 408, 160},
		{"back down", 408, 112, -1, false, 264, 160},
		{"clip far edge", 312, 160, 1, false, 447, 112},
		{"clip near edge", 504, 160, -1, false, 368, 112},
		{"clear shelf", 320, 160, 1, false, 464, 160},
	} {
		t.Run(tc.name, func(t *testing.T) {
			w := yardWorld(t)
			w.Map.Tops = make([]bool, len(w.Map.Solid))
			for col := 23; col < 28; col++ {
				w.Map.Tops[7*w.Map.W+col] = true
			}
			p := &w.Player
			p.X, p.Y, p.Facing = tc.x*Unit, tc.y*Unit, tc.facing
			k := Machinist{Tuning: MachinistTuning{Wheel: testWheel}}
			s := SnapTrial{Kit: &k}
			s.Step(w, Command{Wheel: true, Drop: tc.down})
			v := &k.Wheel
			if !v.Thrown || v.X != tc.wantX*Unit || v.Y != tc.wantY*Unit {
				t.Fatalf("unexpected landing %+v", *v)
			}
			for i := 1; i < testWheel.Flight; i++ {
				s.Step(w, Command{})
			}
			s.Step(w, Command{Wheel: true})
			if !v.Swapped || p.X != tc.wantX*Unit || p.Y != tc.wantY*Unit || !p.Grounded || w.Stuck() ||
				v.X != tc.x*Unit || v.Y != tc.y*Unit {
				t.Fatalf("wrong exchange: player %+v wheel %+v", *p, *v)
			}
		})
	}
}

func TestWheelSolidTerrain(t *testing.T) {
	w := yardWorld(t)
	w.Player.X = 264 * Unit
	for col := 23; col < 28; col++ {
		w.Map.Solid[7*w.Map.W+col] = true
	}
	// A solid shelf allows a landing on top but blocks a descent through it.
	x, y, ok := wheelTarget(w, testWheel.Range, true)
	if !ok || x != 408*Unit || y != 112*Unit {
		t.Fatalf("expected to land on the solid shelf, got %d,%d", x/Unit, y/Unit)
	}
	// A wall spanning the whole height must stop the initial throw.
	for row := 0; row < 10; row++ {
		w.Map.Solid[row*w.Map.W+20] = true
	}
	x, y, ok = wheelTarget(w, testWheel.Range, false)
	if !ok || x != 320*Unit-w.Body.Width/2 || y != 160*Unit {
		t.Fatalf("expected to stop at the wall, got %d,%d", x/Unit, y/Unit)
	}
}

func TestWheelRiseLimit(t *testing.T) {
	w := yardWorld(t)
	w.Player.X = 264 * Unit
	w.Map.Tops = make([]bool, len(w.Map.Solid))
	w.Map.Tops[7*w.Map.W+19] = true // 48 px above the floor, from x304 to x320.
	for _, tc := range []struct{ reach, height int }{{47, 160}, {48, 112}} {
		x, y, ok := wheelTarget(w, tc.reach, false)
		if !ok || x != w.Player.X+tc.reach*Unit || y != tc.height*Unit {
			t.Fatalf("reach %d gave %d,%d", tc.reach, x/Unit, y/Unit)
		}
	}
}
