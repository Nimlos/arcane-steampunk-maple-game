package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

func TestSnapRangeAndPayment(t *testing.T) {
	for _, test := range []struct {
		distance, cost, ticks, damage int
	}{
		{48 * Unit, 3, 3, 13},
		{48*Unit + 1, 5, 12, 17},
		{144 * Unit, 5, 12, 17},
		{144*Unit + 1, 3, 3, 0},
	} {
		for mp := 2; mp <= 5; mp++ {
			w := yardWorld(t, level.KindOrdinary)
			w.Player.X, w.Player.MP = 352*Unit, mp
			m := &w.Monsters[0]
			m.X, m.Pause = w.Player.X-test.distance, 60
			var s SnapTrial
			s.Step(w, Command{Skill: true})
			if mp < test.cost {
				if s.NeedMP != test.cost || w.Player.MP != mp || s.Age != 0 || s.Locked {
					t.Fatalf("distance %d, MP %d: rejected incorrectly: %+v", test.distance, mp, s)
				}
				w.Player.MP = 5
				for range test.ticks {
					s.Step(w, Command{Skill: true})
					if s.NeedMP != 0 || s.Age != 0 || s.Close != nil || w.Player.MP != 5 {
						t.Fatal("denied press retried")
					}
				}
				continue
			}
			if s.Age != 1 || s.NeedMP != 0 || w.Player.MP != mp-test.cost || s.Locked != (test.damage > 0) {
				t.Fatalf("distance %d, MP %d: wrong opening: %+v", test.distance, mp, s)
			}
			for range test.ticks - 1 {
				s.Step(w, Command{})
			}
			if s.Close == nil || m.HP != m.Body.MaxHP-test.damage || w.Player.MP != mp-test.cost {
				t.Fatalf("distance %d, MP %d: wrong bite: %+v", test.distance, mp, s.Close)
			}
			if test.damage > 0 && (s.Close.X != m.X || m.push >= 0 || w.Player.Facing != 1) {
				t.Fatal("a rear target should be hit at its centre and pushed left without turning")
			}
		}
	}
}

func TestSnapClosingDistance(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.Player.X, w.Monsters[0].Pause = 250*Unit, 60
	var s SnapTrial
	s.Step(w, Command{Skill: true}) // Throw from 50 px.
	for i := 2; i <= 12; i++ {
		// Run into close range. Another tap cannot speed up or restart the throw.
		s.Step(w, Command{Move: 1, Skill: i == 3})
		if i < 12 && (!s.Flying() || s.Close != nil) {
			t.Fatalf("changed throw on update %d", i)
		}
	}
	if s.Close == nil || w.Monsters[0].HP != 13 || w.Player.MP != w.Body.MaxMP-5 {
		t.Fatal("closing distance changed timing, damage or cost")
	}
}

func TestSnapRecovery(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.Player.X = 220 * Unit
	var s SnapTrial
	for i := 1; i <= 12; i++ {
		s.Step(w, Command{Skill: i == 1, Attack: true})
		if w.Player.Swing.Active || (s.Close != nil) != (i == 12) {
			t.Fatalf("wrong attack on update %d", i)
		}
	}
	for i := 1; i <= 19; i++ {
		s.Step(w, Command{Skill: i >= 18, Attack: true})
		if s.Close != nil || s.Age != 0 || w.Player.Swing.Active != (i == 19) {
			t.Fatalf("duplicate or wrong recovery on %d", i)
		}
	}
}

func TestSnapCancels(t *testing.T) {
	for _, input := range []Command{{Guard: true}, {ZL: true}, {ZR: true, Skill: true}} {
		w := yardWorld(t, level.KindOrdinary)
		w.Player.X = 220 * Unit
		var s SnapTrial
		for i := 1; i < 12; i++ {
			s.Step(w, Command{Skill: i == 1 || input.Skill})
		}
		s.Step(w, input)
		if !s.Recalled || s.Close != nil || s.Age != 0 || w.Player.MP != w.Body.MaxMP-5 {
			t.Fatal("cancel on the last update failed")
		}
		for range 9 {
			s.Step(w, Command{Skill: input.Skill})
			if s.Age != 0 || s.Close != nil {
				t.Fatal("canceled cast restarted")
			}
		}
		if (s.GuardTicks == 1) != input.Guard {
			t.Fatal("wrong guard window")
		}
		s.Step(w, Command{})
		if s.GuardTicks > 0 {
			t.Fatal("guard overran")
		}
	}
}

func TestSnapGuardAndContactOrder(t *testing.T) {
	for _, dir := range []int{1, -1} {
		w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
		w.Player.X = 250 * Unit
		var s SnapTrial
		s.Step(w, Command{Skill: true})
		a, b := &w.Monsters[0], &w.Monsters[1]
		a.X = w.Player.X + dir*6*Unit
		s.Step(w, Command{Guard: true})
		if dir < 0 {
			if s.Blocked || w.Hits != 1 {
				t.Fatal("guard caught rear hit")
			}
			continue
		}
		if !s.Blocked || w.Hits != 0 || s.GuardTicks != 0 {
			t.Fatal("guard missed first blow")
		}
		b.X = w.Player.X + 8*Unit
		s.Step(w, Command{Guard: true})
		if w.HitBy != 1 || s.Blocked {
			t.Fatal("guard caught second blow")
		}
	}
	w := yardWorld(t, level.KindOrdinary)
	w.Player.X = 260 * Unit
	var s SnapTrial
	s.Step(w, Command{Skill: true})
	s.Step(w, Command{Guard: true})
	w.Monsters[0].X = w.Player.X + 4*Unit
	s.Step(w, Command{})
	if w.Hits != 0 || w.Monsters[0].HP != 17 {
		t.Fatal("tap must stagger before contact")
	}
}

func TestSnapLosingReach(t *testing.T) {
	for _, test := range []struct{ reach, ticks int }{{48, 3}, {144, 12}} {
		w := yardWorld(t, level.KindOrdinary)
		w.Player.X = 352 * Unit
		m := &w.Monsters[0]
		m.X, m.Pause = w.Player.X-test.reach*Unit, 60
		var s SnapTrial
		for i := 1; i < test.ticks; i++ {
			s.Step(w, Command{Skill: i == 1})
			if !s.Locked || s.X != m.X || s.Y != m.Y-m.Body.Height/2 {
				t.Fatalf("no preview at %d px behind", test.reach)
			}
		}
		m.X-- // One simulation unit beyond the paid reach on impact.
		s.Step(w, Command{})
		if s.Close == nil || len(s.Close.Hits) != 0 || s.Locked || m.HP != m.Body.MaxHP {
			t.Fatalf("hit beyond %d px: %+v", test.reach, s.Close)
		}
	}
}

func TestSnapTieAndRemoval(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Player.X = 340 * Unit
	a, b := &w.Monsters[0], &w.Monsters[1]
	a.X, b.X, a.Pause, b.Pause = 300*Unit, 380*Unit, 60, 60
	var s SnapTrial
	s.Step(w, Command{Skill: true})
	if !s.Locked || s.X != a.X {
		t.Fatal("lower marker ID should win a tie, even behind")
	}
	w.RemoveMonster(0)
	s.Step(w, Command{})
	s.Step(w, Command{})
	if s.Close == nil || len(s.Close.Hits) != 1 || s.Close.X != b.X || s.Close.Hits[0].Target != 1 {
		t.Fatalf("failed to replace a removed target: %+v", s.Close)
	}
}

func TestSnapWall(t *testing.T) {
	for _, pair := range []bool{false, true} {
		w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
		w.Player.X = 272 * Unit
		w.Map.Solid[9*w.Map.W+19] = true // x = 304..320
		a, b := &w.Monsters[0], &w.Monsters[1]
		a.X, b.X, a.Pause, b.Pause = 190*Unit, 332*Unit, 60, 60
		ticks := 12
		if pair {
			ticks = 3
			w.Player.X = 279 * Unit
			// Two narrow bodies close enough to share a gap across the wall.
			a.Body.Width, b.Body.Width = 12*Unit, 12*Unit
			a.X, b.X = 298*Unit, 326*Unit
		}
		var s SnapTrial
		for i := 1; i < ticks; i++ {
			s.Step(w, Command{Skill: i == 1})
		}
		if !s.Locked || s.X != a.X {
			t.Fatal("failed to choose the clear target")
		}
		s.Step(w, Command{})
		if s.Close == nil || len(s.Close.Hits) != 1 || s.Close.X != a.X || b.HP != b.Body.MaxHP {
			t.Fatalf("blocked shell was hit: %+v", s.Close)
		}
	}
}

func TestSnapLosingLockAtWall(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.Player.X = 272 * Unit
	m := &w.Monsters[0]
	m.X, m.Pause = 332*Unit, 60
	var s SnapTrial
	for i := 1; i < 12; i++ {
		s.Step(w, Command{Skill: i == 1})
	}
	if !s.Locked {
		t.Fatal("missing throw")
	}
	w.Map.Solid[9*w.Map.W+19] = true
	s.Step(w, Command{})
	if s.Locked || s.Close == nil || len(s.Close.Hits) != 0 || m.HP != m.Body.MaxHP {
		t.Fatal("throw penetrated a wall on impact")
	}
}

func TestSnapThroughFloor(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.Map.Solid[7*w.Map.W+18] = true
	for _, from := range []int{300, 284, 308} {
		if snapClear(w, from*Unit, 96*Unit, 300*Unit, 152*Unit) {
			t.Fatalf("saw through a platform from x=%d", from)
		}
	}
}
