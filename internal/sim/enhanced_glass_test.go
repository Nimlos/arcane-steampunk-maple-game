package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

func TestGlassGuardWindow(t *testing.T) {
	for _, test := range []struct {
		name              string
		full, enhanced    bool
		release, duration int
	}{
		{"starter held", false, true, 0, 10},
		{"original held", true, false, 0, 10},
		{"tap", true, true, 2, 10},
		{"release on tenth", true, true, 10, 10},
		{"release on eleventh", true, true, 11, 10},
		{"release during extension", true, true, 14, 13},
		{"held", true, true, 0, 16},
	} {
		t.Run(test.name, func(t *testing.T) {
			w := yardWorld(t, level.KindOrdinary)
			w.Player.X, w.Monsters[0].Pause = 220*Unit, 60
			s := SnapTrial{Kit: &Machinist{Full: test.full, EnhancedGlass: test.enhanced, Tuning: bubbleTuning}}
			s.Step(w, Command{Skill: true})
			for tick := 1; tick <= 18; tick++ {
				// Re-press after the release. Neither the guard nor its tail can rearm.
				s.Step(w, Command{Guard: tick != test.release, Attack: true})
				active := tick <= test.duration
				if (s.GuardTicks > 0) != active || s.Recalled != (tick == 1) || w.Player.Swing.Active == active {
					t.Fatalf("tick %d: guard %d, recall %v, swing %v", tick, s.GuardTicks, s.Recalled, w.Player.Swing.Active)
				}
				wantMP := w.Body.MaxMP - 5 + tick/w.Body.MPRecoveryTicks
				if s.Age != 0 || s.Close != nil || w.Player.MP != wantMP || s.Kit.Bubble.HP != 0 {
					t.Fatalf("tick %d: empty guard changed the throw, payment or shield", tick)
				}
			}
		})
	}
}

func TestGlassLateContact(t *testing.T) {
	for _, test := range []struct {
		name                      string
		contact, dir, facing      int
		release, protected, block bool
	}{
		{"left", 16, -1, -1, false, false, true},
		{"right", 16, 1, 1, false, false, true},
		{"rear", 16, -1, 1, false, false, false},
		{"expired", 17, 1, 1, false, false, false},
		{"released", 15, 1, 1, true, false, false},
		{"protected", 15, 1, 1, false, true, false},
	} {
		t.Run(test.name, func(t *testing.T) {
			w := yardWorld(t, level.KindOrdinary)
			m := &w.Monsters[0]
			w.Player.X, m.Pause = 220*Unit, 60
			w.Player.Facing = test.facing
			k := Machinist{Full: true, EnhancedGlass: true, Tuning: bubbleTuning}
			s := SnapTrial{Kit: &k}
			s.Step(w, Command{Skill: true})
			for tick := 1; tick < test.contact; tick++ {
				s.Step(w, Command{Guard: true})
			}
			if test.protected {
				w.Player.Protected = 2
			}
			start := w.Player.X + test.dir*6*Unit
			m.X = start
			s.Step(w, Command{Guard: !test.release})
			if !test.block {
				if s.Blocked || m.Stagger != 0 || m.pushTicks != 0 || k.Bubble.HP != 0 || (w.Hits == 0) != test.protected {
					t.Fatalf("unexpected block %v or hits %d", s.Blocked, w.Hits)
				}
				return
			}
			if !s.Blocked || s.GuardTicks != 0 || k.Bubble != (Bubble{HP: 5, Ticks: 120}) || m.Stagger != 10 {
				t.Fatalf("missing block or shield: %+v, %+v", s, k.Bubble)
			}
			for i, halfPixels := range []int{21, 36, 45, 48} {
				s.Step(w, Command{Guard: true})
				if m.X != start+test.dir*halfPixels*Unit/2 || s.GuardTicks != 0 || s.Blocked {
					t.Fatalf("recoil update %d: displacement %d, guard %d", i+1, m.X-start, s.GuardTicks)
				}
			}
			if m.HP != m.Body.MaxHP || m.Chasing || m.lastHit != 0 || w.Progress.XP != 0 || w.Hits != 0 || w.Player.Protected != 0 {
				t.Fatal("block counted as an attack or a player hit")
			}
		})
	}
}

// Replay TestBubbleMovingGuard with the optional push. Stop walking after contact.
func TestGlassEscapeStop(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Player.X = 264 * Unit
	w.Monsters[0].X, w.Monsters[1].X = 210*Unit, 318*Unit
	k := Machinist{Full: true, Escape: true, EnhancedGlass: true, Tuning: bubbleTuning}
	s := SnapTrial{Kit: &k}
	for tick := 1; tick <= 12; tick++ {
		s.Step(w, Command{Skill: tick == 1, Move: 1, Guard: tick == 8})
		if s.Blocked != (tick == 12) || w.Hits != 0 {
			t.Fatalf("tick %d, block %v, hits %d", tick, s.Blocked, w.Hits)
		}
	}
	for range 10 {
		s.Step(w, Command{})
	}
	if w.Player.HP != w.Body.MaxHP || k.Bubble != (Bubble{HP: 5, Ticks: 110}) {
		t.Fatalf("recoil failed to clear shell: HP %d, bubble %+v", w.Player.HP, k.Bubble)
	}
}

func TestGlassPushYieldsToNextAttack(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	m := &w.Monsters[0]
	w.Player.X, m.Pause = 220*Unit, 60
	s := SnapTrial{Kit: &Machinist{Full: true, EnhancedGlass: true, Tuning: bubbleTuning}}
	s.Step(w, Command{Skill: true})
	m.X = w.Player.X + 6*Unit
	s.Step(w, Command{Guard: true})
	if !s.Blocked || m.pushTicks != 4 {
		t.Fatal("missing recoil")
	}
	// A close snap lands on the third recoil update and takes over the slide.
	s.Step(w, Command{Skill: true})
	s.Step(w, Command{})
	s.Step(w, Command{})
	if s.Close == nil || m.HP != m.Body.MaxHP-13 || !m.Chasing || m.pushTicks != 4 || m.push != 8*Unit {
		t.Fatalf("close snap failed to replace guard recoil: %+v", m)
	}
}

func TestGlassPatrolLimitAndSecondContact(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Player.X = 220 * Unit
	k := Machinist{Full: true, EnhancedGlass: true, Tuning: bubbleTuning}
	s := SnapTrial{Kit: &k}
	s.Step(w, Command{Skill: true})
	a, b := &w.Monsters[0], &w.Monsters[1]
	a.X, a.MaxX, a.Pause = w.Player.X+8*Unit, w.Player.X+12*Unit, 60
	b.X, b.Pause = w.Player.X-8*Unit, 60
	s.Step(w, Command{Guard: true})
	if !s.Blocked || w.HitBy != 1 || b.Stagger != 0 || b.pushTicks != 0 || k.Bubble.Absorbed != 5 || w.Player.HP != w.Body.MaxHP-5 {
		t.Fatalf("second contact: hit by %d, bubble %+v, HP %d", w.HitBy, k.Bubble, w.Player.HP)
	}
	for range 4 {
		s.Step(w, Command{})
		if a.X != a.MaxX {
			t.Fatalf("recoil at %d, patrol ends at %d", a.X, a.MaxX)
		}
	}
}
