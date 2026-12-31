package sim

import "testing"

func TestGrenadeJumpLob(t *testing.T) {
	cfg := grenadeTestTuning
	for _, age := range []int{3, 23} {
		w := yardWorld(t)
		p := &w.Player
		p.X = px(360)
		floor := p.Y
		k := Machinist{Tuning: MachinistTuning{Grenade: cfg}}
		s := SnapTrial{Kit: &k}
		for i := range age {
			s.Step(w, Command{Jump: i == 0, Move: -1})
		}
		x, y, vy, mp := p.X, p.Y, p.VY, p.MP
		s.Step(w, Command{Grenade: true})
		g := &k.Grenade
		if !g.Thrown || g.Armed || g.FromX != x || g.FromY != y || g.X != x-px(cfg.Range) || g.Y != floor {
			t.Fatalf("age %d, bad launch %+v", age, g)
		}
		if p.Grounded || p.Y != y+vy || p.MP != mp-cfg.Cost || g.Cooldown != cfg.Cooldown {
			t.Fatalf("age %d, jump or price changed %+v", age, p)
		}
		if ax, ay := g.Position(cfg.Flight); ax != x || ay != y-px(14) {
			t.Fatalf("age %d, launch at %d,%d", age, ax, ay)
		}
		for i := 1; i < cfg.Flight; i++ {
			// Turn back and try bursting two ticks before landing.
			s.Step(w, Command{Move: 1, Grenade: i == cfg.Flight-2})
			if g.Flight != cfg.Flight-i || g.Fuse != 0 || g.Burst || g.Armed || g.X != x-px(cfg.Range) || g.Y != floor {
				t.Fatalf("age %d, flight +%d changed %+v", age, i, g)
			}
		}
		s.Step(w, Command{Grenade: true})
		ax, ay := g.Position(cfg.Flight)
		if ax != g.X || ay != floor || !g.Armed || !g.Burst || g.Fuse != 0 || g.Cooldown != cfg.Cooldown-cfg.Flight {
			t.Fatalf("age %d, landing burst %+v", age, g)
		}
		if p.Grounded != (age == 23) || p.MP != mp-cfg.Cost+1 {
			t.Fatalf("age %d, landing or mana changed %+v", age, p)
		}
	}
}

func TestGrenadeAirDrop(t *testing.T) {
	w := yardWorld(t)
	w.Player.X, w.Player.Y, w.Player.Grounded = px(264), px(102), false
	w.Player.MP = grenadeTestTuning.Cost
	var g Grenade
	cfg := grenadeTestTuning
	if !g.cast(w, cfg, true) || g.Armed || g.Flight != cfg.Flight || w.Player.MP != 0 {
		t.Fatalf("bad release %+v", g)
	}
	w.Player.X = px(400)
	last := g.FromY - px(14)
	for i := 1; i <= cfg.Flight; i++ {
		g.tick()
		x, y := g.Position(cfg.Flight)
		if x != px(264) || y <= last || g.Armed != (i == cfg.Flight) {
			t.Fatalf("drop +%d at %d,%d: %+v", i, x, y, g)
		}
		last = y
	}
	if last != px(160) || g.Fuse != cfg.Fuse {
		t.Fatalf("bad landing %+v", g)
	}
	for i := 1; i <= cfg.Fuse+1; i++ {
		g.tick()
		if g.Burst != (i == cfg.Fuse) {
			t.Fatalf("burst at +%d from landing: %+v", i, g)
		}
	}
}

func TestGrenadeAirTerrain(t *testing.T) {
	cfg := grenadeTestTuning
	for _, drop := range []bool{false, true} {
		w := yardWorld(t)
		w.Map.Tops = make([]bool, len(w.Map.Solid))
		for col := range w.Map.W {
			w.Map.Tops[8*w.Map.W+col] = true
		}
		for _, y := range []int{127, 128, 129} {
			p := &w.Player
			p.X, p.Y, p.Grounded = px(264), px(y), false
			want := px(128)
			if y > 128 {
				want = px(160)
			}
			var g Grenade
			if !g.cast(w, cfg, drop) || g.Y != want {
				t.Fatalf("drop %t, release y%d: %+v", drop, y, g)
			}
		}
	}
	w := yardWorld(t)
	p := &w.Player
	p.X, p.Y, p.Grounded = px(688), px(101), false
	var g Grenade
	if !g.cast(w, cfg, false) || g.X != px(832) || g.Y != px(160) {
		t.Fatalf("failed to cross the dip: %+v", g)
	}
}

func TestGrenadeAirRejected(t *testing.T) {
	for _, tc := range []string{"void", "side", "wall", "ceiling"} {
		t.Run(tc, func(t *testing.T) {
			w := yardWorld(t)
			p := &w.Player
			p.X, p.Y, p.Grounded = px(264), px(101), false
			switch tc {
			case "void":
				clear(w.Map.Solid)
			case "side":
				p.X = px(840)
			case "wall":
				for row := range w.Map.H {
					w.Map.Solid[row*w.Map.W+20] = true
				}
			case "ceiling":
				// The arc clears the release point upwards, hitting this overhang.
				p.Y = px(95)
				w.Map.Solid[4*w.Map.W+19] = true
			}
			var g Grenade
			mp := p.MP
			if g.cast(w, grenadeTestTuning, false) || !g.Blocked || g.Thrown || g.Flight+g.Fuse+g.Cooldown != 0 || p.MP != mp {
				t.Fatalf("invalid shot %+v, MP %d", g, p.MP)
			}
			g.tick()
			if g.Blocked {
				t.Fatal("blocked cue carried over")
			}
		})
	}
}
