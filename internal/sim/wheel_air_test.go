package sim

import "testing"

func TestWheelJumpExchange(t *testing.T) {
	// Throw on the way up or down. The wheel lands before the player.
	for _, jumpAge := range []int{3, 23} {
		w := yardWorld(t)
		p := &w.Player
		p.X = 264 * Unit
		floor := p.Y
		k := Machinist{Tuning: MachinistTuning{Wheel: testWheel}}
		s := SnapTrial{Kit: &k}
		for i := range jumpAge {
			s.Step(w, Command{Jump: i == 0})
		}
		x, y, mana := p.X, p.Y, p.MP
		v := &k.Wheel
		s.Step(w, Command{Wheel: true})
		if !v.Thrown || v.FromX != x || v.FromY != y || y >= floor || v.X != x+testWheel.Range*Unit || v.Y != floor || p.Grounded || p.MP != mana-testWheel.Cost {
			t.Fatalf("jump age %d: unexpected airborne throw %+v, player %+v", jumpAge, v, p)
		}
		for i := 1; i < testWheel.Flight; i++ {
			s.Step(w, Command{Move: 1})
			if v.CanSwap(w) || v.Flight != testWheel.Flight-i {
				t.Fatalf("jump age %d: premature swap on update %d", jumpAge, i)
			}
		}
		if p.Grounded || p.Y >= floor {
			t.Fatal("expected to still be jumping when the wheel lands")
		}
		departure, destination := p.X, v.X
		s.Step(w, Command{Wheel: true})
		if !v.Swapped || !p.Grounded || p.VY != 0 || p.Y != floor || p.X != destination || p.MP != mana-testWheel.Cost || w.Stuck() {
			t.Fatalf("jump age %d: failed airborne swap %+v, player %+v", jumpAge, v, p)
		}
		if v.X != departure || v.Y != floor || v.Catch != testWheel.Catch || v.Cooldown != testWheel.Cooldown-testWheel.Flight || v.Available() {
			t.Fatalf("jump age %d: abandoned wheel %+v", jumpAge, v)
		}
		s.Step(w, Command{})
		if !p.Grounded || p.Y != floor || v.Swapped || v.Catch != testWheel.Catch-1 {
			t.Fatal("exchange did not settle on the floor")
		}
	}
}

func TestWheelJumpTerrain(t *testing.T) {
	w := yardWorld(t)
	p := &w.Player
	p.X, p.Y, p.Grounded = 264*Unit, 101*Unit, false
	// A one-way walkway above the yard is the first supporting floor.
	w.Map.Tops = make([]bool, len(w.Map.Solid))
	for i := 0; i < w.Map.W; i++ {
		w.Map.Tops[8*w.Map.W+i] = true
	}
	var v Wheel
	if !v.cast(w, testWheel, false) || v.Y != 128*Unit {
		t.Fatalf("expected the upper walkway, got %+v", v)
	}
	for range testWheel.Flight {
		v.tick()
	}
	p.Y = v.Y + Unit
	if !v.CanSwap(w) || !v.cast(w, testWheel, false) || p.Y != 128*Unit || v.Y != 160*Unit {
		t.Fatal("could not swap onto the walkway after falling beneath it")
	}

	w.Map.Tops = nil
	p.X, p.Y, p.Grounded = 688*Unit, 101*Unit, false
	v = Wheel{}
	if !v.cast(w, testWheel, false) || v.X != 832*Unit || v.Y != 160*Unit {
		t.Fatalf("airborne throw failed to cross the dip: %+v", v)
	}
	clear(w.Map.Solid)
	v = Wheel{}
	mana := p.MP
	if v.cast(w, testWheel, false) || !v.Blocked || v.Cooldown > 0 || p.MP != mana {
		t.Fatal("a throw over open air should fail without a cost")
	}
}

func TestWheelAbovePit(t *testing.T) {
	w := yardWorld(t)
	// Remove the lower row beneath the dip, leaving no departure floor.
	for col := 46; col < 49; col++ {
		w.Map.Solid[11*w.Map.W+col] = false
	}
	p := &w.Player
	p.X, p.Y, p.Grounded = 760*Unit, 117*Unit, false
	var v Wheel
	if !v.cast(w, testWheel, false) || v.X != 904*Unit || v.Y != 160*Unit {
		t.Fatalf("no throw above open space: %+v", v)
	}
	for range testWheel.Flight {
		v.tick()
	}
	p.Y, p.VY = 153*Unit, Unit
	if !v.cast(w, testWheel, false) || p.X != 904*Unit || p.Y != 160*Unit || !p.Grounded || p.VY != 0 ||
		v.X != 760*Unit || v.Y != 153*Unit {
		t.Fatalf("could not escape pit: player %+v wheel %+v", *p, v)
	}
}
