package sim

import (
	"arcanesteampunk/internal/level"
	"testing"
)

func TestBasicAttackWindow(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		for enter := 8; enter <= 12; enter++ {
			w := arena(t)
			w.Player.X = px(320)
			w.Player.Facing = dir
			i := addMonster(t, w, level.KindOrdinary, w.Player.X+dir*(boxEdge(w)+px(10)+enter*w.Body.WalkSpeed))
			m := &w.Monsters[i]
			// Moving through the edge on tick 11 still connects. Tick 12 is too late.
			for tick := 0; tick < 21; tick++ {
				w.Step(Command{Move: dir, Attack: tick == 0})
				hit := enter < 12 && tick >= enter
				want := m.Body.MaxHP
				if hit {
					want -= w.Attack.Damage
				}
				s := w.Player.Swing
				if m.HP != want || s.Hit != hit || s.Resolved != (tick >= min(11, enter)) || s.Resolved && s.ResolvedAt != min(11, enter) {
					t.Fatalf("dir %d, entry %d, tick %d: hp %d, swing %+v", dir, enter, tick, m.HP, s)
				}
			}
		}
	}
}

func TestContactMargin(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		for edge := 0; edge < 4; edge++ {
			for _, depth := range []int{0, Unit, 2 * Unit, 2*Unit + 1} {
				w := arena(t)
				i := addMonster(t, w, kind, w.Player.X)
				m := &w.Monsters[i]
				l, top, r, b := w.Bounds()
				if r-l != px(24) || b-top != px(48) {
					t.Fatal("terrain body changed")
				}
				switch edge {
				case 0:
					m.X = l - m.Body.Width/2 + depth
				case 1:
					m.X = r + m.Body.Width/2 - depth
				case 2:
					m.Y = top + depth
				case 3:
					m.Y = b + m.Body.Height - depth
				}
				w.contact()
				if (w.Hits == 1) != (depth > px(2)) {
					t.Fatalf("%s edge %d depth %d: %d hits", kind, edge, depth, w.Hits)
				}
			}
		}
	}
}

func TestStaggerAndPush(t *testing.T) {
	for _, tc := range []struct {
		kind            string
		ticks, distance int
	}{{level.KindOrdinary, 12, 8}, {level.KindTough, 8, 4}} {
		for _, dir := range []int{-1, 1} {
			w := yardWorld(t, tc.kind)
			m := &w.Monsters[0]
			m.Pause = 60
			w.Player.X = m.X - dir*px(40)
			w.Player.Facing = dir
			x := m.X
			swingOnce(w)
			// Step into the monster during stagger. Only recovery should cost HP.
			w.Player.X = x
			for tick := 0; tick < tc.ticks; tick++ {
				if m.Stagger != tc.ticks-tick || w.Hits != 0 {
					t.Fatalf("%s tick %d: stagger %d, hits %d", tc.kind, tick, m.Stagger, w.Hits)
				}
				if tick >= 4 && m.X != x+dir*px(tc.distance) {
					t.Fatalf("%s tick %d: displacement %d", tc.kind, tick, m.X-x)
				}
				w.Step(Command{})
			}
			if m.Stagger != 0 || w.Hits != 1 || m.X != x+dir*(px(tc.distance)-m.Body.ChaseSpeed) {
				t.Fatalf("recovery: %+v, hits %d", *m, w.Hits)
			}
		}
	}
}

func TestCrowdedPatrol(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	a, b := &w.Monsters[0], &w.Monsters[1]
	a.X, b.X = a.MinX, a.MinX
	a.Pause, b.Pause = 60, 60
	for i := 0; i < 20; i++ {
		x := b.X
		w.Step(Command{})
		if a.X != a.MinX || b.X < x || b.X-x > 3*Unit/2 {
			t.Fatalf("tick %d: positions %d and %d", i, a.X, b.X)
		}
	}
	if b.X-a.X != px(24) {
		t.Fatalf("spacing %d, want 24 pixels", b.X-a.X)
	}
	// Forced overlap in a corner. Stagger holds one monster in place.
	a.X, b.X = b.MaxX, b.MaxX
	b.Stagger = 8
	w.Step(Command{})
	if b.X != b.MaxX || a.X >= b.X {
		t.Fatal("expected only the unstaggered monster to move")
	}
}

func TestTargetSelectionInStack(t *testing.T) {
	w := arena(t)
	first := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
	second := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
	for _, want := range []int{first, second, first} {
		swingOnce(w)
		if s := w.Player.Swing; s.Target != want || len(s.Hits) != 1 {
			t.Fatalf("got %+v, want only %d", s, want)
		}
		for w.Player.Swing.Active {
			w.Step(Command{})
		}
	}
	// The more recently struck target still wins if its center is closer,
	// even when both bodies straddle the player's center.
	w.Monsters[first].X = w.Player.X + px(2)
	w.Monsters[second].X = w.Player.X + px(8)
	if got, ok := w.SwingTarget(1); !ok || got != first {
		t.Fatal("distance must beat recency")
	}
}
