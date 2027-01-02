package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

func TestLiftStepStrideAndHits(t *testing.T) {
	for _, dir := range []int{1, -1} {
		w := yardWorld(t)
		start := px(320)
		w.Player.X = start
		// Near edges at 70 and 136 px, minus one subpixel, enter reach on
		// the first and last active ticks. The first lingers in reach.
		first := addMonster(t, w, level.KindOrdinary, start+dir*(px(80)-1))
		last := addMonster(t, w, level.KindOrdinary, start+dir*(px(146)-1))
		var v Vanguard
		for age := 0; age <= 15; age++ {
			in := VanguardInput{Move: -dir}
			if age == 0 {
				in = VanguardInput{Move: dir, Skill: LiftStep}
			}
			v.Step(w, in)
			wantX := start + dir*px(6*max(0, min(12, age-2)))
			if age == 15 {
				wantX -= dir * w.Body.WalkSpeed
			}
			if w.Player.X != wantX || !w.Player.Grounded {
				t.Fatalf("dir %d age %d: player %+v, want grounded at %d", dir, age, w.Player, wantX)
			}
			switch age {
			case 3, 14:
				want := first
				if age == 14 {
					want = last
				}
				if hits := v.Events.Hits; len(hits) != 1 || hits[0].Target != want || !w.Monsters[want].Chasing {
					t.Fatalf("dir %d age %d: hits %+v, want target %d only", dir, age, hits, want)
				}
			default:
				if len(v.Events.Hits) != 0 {
					t.Fatalf("dir %d age %d: extra hit %+v", dir, age, v.Events.Hits)
				}
			}
		}
		for _, m := range w.Monsters {
			if m.HP != m.Body.MaxHP-11 {
				t.Fatalf("expected a single 11 damage hit: %+v", m)
			}
		}
	}
}

func TestLiftStepTip(t *testing.T) {
	for _, heavy := range []bool{false, true} {
		w := yardWorld(t)
		start := w.Player.X
		tip := start + px(64)
		impact := 5
		if !heavy {
			tip += px(72)
			impact = 14
		}
		// Side by side in map order, but only one overlaps by a subpixel.
		outside := addMonster(t, w, level.KindOrdinary, tip+px(10))
		inside := addMonster(t, w, level.KindOrdinary, tip+px(10)-1)
		v := Vanguard{Weight: BallastTicks}
		for age := range 19 {
			v.Step(w, VanguardInput{Move: 1, Down: heavy, Skill: LiftStep})
			hits := v.Events.Hits
			if age == impact {
				if len(hits) != 1 || hits[0].Target != inside {
					t.Fatalf("heavy %v: wanted the inside edge only, got %+v", heavy, hits)
				}
			} else if len(hits) != 0 {
				t.Fatalf("heavy %v age %d: unexpected hit %+v", heavy, age, hits)
			}
		}
		if m := w.Monsters[outside]; m.HP != m.Body.MaxHP {
			t.Fatalf("heavy %v: damaged the target exactly at the tip", heavy)
		}
	}
}

func TestLiftStepJump(t *testing.T) {
	for _, press := range []int{0, 5} {
		w, control := yardWorld(t), yardWorld(t)
		w.Player.X = px(724) // A grounded stride would stop at the dip.
		var v Vanguard
		for tick := range 60 {
			in := VanguardInput{Jump: tick == 0}
			if tick == press {
				in.Skill = LiftStep
			}
			v.Step(w, in)
			control.Step(Command{Jump: tick == 0})
			p, q := w.Player, control.Player
			if p.Y != q.Y || p.VY != q.VY || p.Grounded != q.Grounded {
				t.Fatalf("press %d tick %d: jump changed from %+v to %+v", press, tick, q, p)
			}
		}
		if w.Player.X != px(796) || !w.Player.Grounded {
			t.Fatalf("press %d: expected to land across the dip, got %+v", press, w.Player)
		}
	}
}

func TestLiftStepLanding(t *testing.T) {
	w := yardWorld(t)
	// Catch the far bank at x=784 with just the forward foot on tick 3.
	// Although the center is still over the dip, the path ahead is clear.
	p := &w.Player
	p.X, p.Y, p.VY, p.Grounded = px(768), px(154), Unit, false
	var v Vanguard
	for age := range 15 {
		v.Step(w, VanguardInput{Skill: LiftStep})
		if p.Grounded != (age >= 3) {
			t.Fatalf("age %d: unexpected landing state %+v", age, p)
		}
	}
	if p.X != px(840) || p.Y != px(160) {
		t.Fatalf("the stride stopped on landing: %+v", p)
	}
}

func TestLiftStepTerrain(t *testing.T) {
	for _, terrain := range []string{"gap", "wall", "one-way"} {
		w := yardWorld(t)
		w.Player.X = px(300)
		const col = 21 // x = 336
		floor := 10*w.Map.W + col
		wantX := px(336) - w.Body.Width/2
		switch terrain {
		case "gap":
			w.Map.Solid[floor] = false // A single missing tile is narrower than the player.
		case "wall":
			w.Map.Solid[floor-w.Map.W] = true
			addMonster(t, w, level.KindOrdinary, px(364))
		case "one-way":
			w.Map.Solid[floor] = false
			w.Map.Tops = make([]bool, len(w.Map.Solid))
			w.Map.Tops[floor] = true
			wantX = px(372)
		}
		var v Vanguard
		for age := range 15 {
			v.Step(w, VanguardInput{Skill: LiftStep})
			if !w.Player.Grounded || w.Stuck() || len(v.Events.Hits) != 0 {
				t.Fatalf("%s age %d: player %+v, hits %+v", terrain, age, w.Player, v.Events.Hits)
			}
		}
		if w.Player.X != wantX {
			t.Fatalf("%s: stopped at %d, want %d", terrain, w.Player.X, wantX)
		}
	}
}

func TestLiftStepOccupiedLanding(t *testing.T) {
	w := yardWorld(t)
	start := w.Player.X
	// Two overlapping fronts take the entire thrust. An untouched third
	// monster at the destination can still hit and shove the player.
	third := addMonster(t, w, level.KindOrdinary, start+px(72))
	for range 2 {
		addMonster(t, w, level.KindOrdinary, start+px(32))
	}
	var v Vanguard
	for age := range 13 {
		v.Step(w, VanguardInput{Skill: LiftStep})
		if age == 3 && len(v.Events.Hits) != 2 {
			t.Fatalf("expected both fronts to take the thrust: %+v", v.Events)
		}
		if age < 11 && w.Player.Protected != 0 {
			t.Fatalf("unexpected protection at age %d", age)
		}
		if age == 11 && w.HitBy != third {
			t.Fatalf("expected contact with third target, hit by %d", w.HitBy)
		}
	}
	m := w.Monsters[third]
	if m.HP != m.Body.MaxHP || w.Hits != 1 || w.Player.X != start+px(60)-w.Body.KnockbackSpeed {
		t.Fatalf("expected one normal shove from untouched third monster: %+v, player %+v", m, w.Player)
	}
}

func TestLiftStepPlanted(t *testing.T) {
	w := yardWorld(t)
	start := w.Player.X
	for _, offset := range []int{42, 28, 36} {
		addMonster(t, w, level.KindOrdinary, start+px(offset))
	}
	v := Vanguard{Weight: BallastTicks}
	for age := range 19 {
		v.Step(w, VanguardInput{Move: 1, Down: true, Skill: LiftStep})
		if !v.Heavy || v.Weight != 0 || w.Player.X != start || !w.Player.Grounded {
			t.Fatalf("age %d: failed to plant with ballast, player %+v", age, w.Player)
		}
		hits := v.Events.Hits
		if age == 5 {
			if len(hits) != 2 || hits[0].Target != 1 || hits[1].Target != 2 {
				t.Fatalf("wanted nearest two targets: %+v", hits)
			}
		} else if len(hits) != 0 {
			t.Fatalf("unexpected hit on age %d: %+v", age, hits)
		}
	}
	for i, m := range w.Monsters {
		damage := m.Body.MaxHP - m.HP
		if i == 0 && damage != 0 || i != 0 && damage != 15 {
			t.Fatalf("target %d took %d damage", i, damage)
		}
	}
}
