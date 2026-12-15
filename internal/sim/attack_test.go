package sim

import (
	"fmt"
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// yardRows is a flat floor, 960 pixels wide, with the spawn on it and a dip
// one tile deep at x 736 to 784. The floor's top is at y 160, the dip's at
// y 176.
var yardRows = []string{
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	"............................................................",
	".....S......................................................",
	"##############################################...###########",
	"############################################################",
}

// Areas of yardWorld, in pixels: the spawn's west area, the yard, and an east
// area past the dip.
const (
	yardLeft  = 160
	yardRight = 800
)

// yardWorld returns a world on yardRows, tuned by the game's own tuning, with
// an area west of x 160 holding the spawn, the yard from x 160 to 800, and
// an east area. Each kind in kinds puts a monster in the yard, with the IDs 1,
// 2, and so on, the first with its feet at x 300 and each next one 300 pixels
// further right. Every monster roams its patrol: the yard's floor from its
// west edge to the dip.
func yardWorld(t *testing.T, kinds ...string) *World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m := gridMap(t, yardRows...)
	m.Areas = []level.Area{
		{Name: "east", Rect: level.Rect{X: yardRight, Y: 0, W: 160, H: 192}},
		{Name: "west", Rect: level.Rect{X: 0, Y: 0, W: yardLeft, H: 192}},
		{Name: "yard", Rect: level.Rect{X: yardLeft, Y: 0, W: yardRight - yardLeft, H: 192}},
	}
	for k, kind := range kinds {
		m.Monsters = append(m.Monsters, level.Monster{ID: k + 1, At: level.Point{X: 300 + 300*k, Y: 160}, Area: "yard", Kind: kind})
	}
	w := New(tu, m)
	for i := range w.Monsters {
		if mo := &w.Monsters[i]; mo.MinX >= mo.MaxX {
			t.Fatalf("monster %d has no patrol", mo.Marker.ID)
		}
	}
	return w
}

// nearEdge is the distance from the player's center to the near side of the
// body of monster i, which stands ahead in the direction dir.
func nearEdge(w *World, i, dir int) int {
	l, _, r, _ := w.Monsters[i].Bounds()
	if dir < 0 {
		return w.Player.X - r
	}
	return l - w.Player.X
}

// boxEdge is the distance from the player's center to the far edge of the
// attack box.
func boxEdge(w *World) int { return w.Body.Width/2 + w.Attack.Reach }

// approach walks the player in the direction dir until the near side of
// monster i is at most 24 pixels from their center: inside the attack box by
// a margin, and not touching. It fails the test when that takes too long.
func approach(t *testing.T, w *World, i, dir int) {
	t.Helper()
	for range 2000 {
		if d := nearEdge(w, i, dir); d <= px(24) {
			if d <= w.Body.Width/2 {
				t.Fatalf("approached monster %d to %d units: touching", w.Monsters[i].Marker.ID, d)
			}
			return
		}
		w.Step(Command{Move: dir})
	}
	t.Fatalf("never came within reach of monster %d", w.Monsters[i].Marker.ID)
}

// dirName names a direction for test names.
func dirName(dir int) string {
	if dir < 0 {
		return "left"
	}
	return "right"
}

// TestSwingReachAtImpact replays a tapped swing for both kinds, facing both
// ways, at a still monster whose near side is a pixel outside the attack box,
// on its edge, or a pixel inside it. Only the last overlaps with a positive
// area: its health is full before the impact tick, down by the attack's
// damage from that tick on, and it is hit once.
func TestSwingReachAtImpact(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		for _, dir := range []int{-1, 1} {
			for _, tt := range []struct {
				name   string
				offset int // the near side's distance outside the box
				hit    bool
			}{
				{"just outside", px(1), false},
				{"on the edge", 0, false},
				{"just inside", -px(1), true},
			} {
				t.Run(fmt.Sprintf("%s/%s/%s", kind, dirName(dir), tt.name), func(t *testing.T) {
					w := arena(t)
					w.Player.X = px(320)
					// Face dir with the last horizontal input.
					w.Step(Command{Move: dir})
					tu, _ := tuning.Default()
					half := NewMonsterBody(monsterTuning(tu.Monsters, kind)).Width / 2
					x := w.Player.X + dir*(boxEdge(w)+tt.offset+half)
					i := addMonster(t, w, kind, x)
					m := &w.Monsters[i]
					full, dmg := m.Body.MaxHP, w.Attack.Damage
					impact := 1 + w.Attack.Impact
					if !tt.hit {
						impact += 3
					}
					for tick := 1; tick <= 40; tick++ {
						w.Step(Command{Attack: tick == 1})
						want := full
						if tt.hit && tick >= impact {
							want = full - dmg
						}
						if m.HP != want {
							t.Fatalf("tick %d: HP %d, want %d (impact on tick %d)", tick, m.HP, want, impact)
						}
						s := w.Player.Swing
						if tick >= impact && (!s.Resolved || s.Hit != tt.hit || s.Dir != dir) {
							t.Fatalf("tick %d: swing %+v, want resolved facing %d, hit %v", tick, s, dir, tt.hit)
						}
						if tick < impact && s.Resolved {
							t.Fatalf("tick %d: the swing resolved before its impact tick %d", tick, impact)
						}
					}
					if s := w.Player.Swing; tt.hit && (s.Target != i || s.TargetID != m.Marker.ID || s.TargetHP != full-dmg || s.Killed) {
						t.Errorf("the swing reports %+v, want monster %d hit, left with %d HP", s, m.Marker.ID, full-dmg)
					}
				})
			}
		}
	}
}

// TestTargetMovesOutDuringWindUp starts a swing at a roaming monster a
// pixel inside the attack box, walking away from the player. By the impact
// tick it has left the box, so the swing misses and its health stays full.
func TestTargetMovesOutDuringWindUp(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		for _, dir := range []int{-1, 1} {
			t.Run(kind+"/"+dirName(dir), func(t *testing.T) {
				w := arena(t)
				w.Player.X = px(320)
				w.Step(Command{Move: dir})
				tu, _ := tuning.Default()
				half := NewMonsterBody(monsterTuning(tu.Monsters, kind)).Width / 2
				x := w.Player.X + dir*(boxEdge(w)-px(1)+half)
				i := addMonster(t, w, kind, x)
				m := &w.Monsters[i]
				m.MinX, m.MaxX, m.Dir = x-px(100), x+px(100), dir
				if j, ok := w.SwingTarget(dir); !ok || j != i {
					t.Fatal("the monster is not in reach when the swing starts")
				}
				for tick := 1; tick <= 4+w.Attack.Impact; tick++ {
					w.Step(Command{Attack: tick == 1})
				}
				if s := w.Player.Swing; !s.Resolved || s.Hit || s.Target != -1 {
					t.Errorf("swing %+v, want a resolved miss", s)
				}
				if m.HP != m.Body.MaxHP || m.Chasing {
					t.Errorf("the monster has %d HP, chasing %v; want full health, roaming", m.HP, m.Chasing)
				}
				if d := nearEdge(w, i, dir); d < boxEdge(w) {
					t.Errorf("at impact the monster is %d units from the player, inside the box's %d", d, boxEdge(w))
				}
			})
		}
	}
}

// TestFacingLocksAtSwingStart turns the player around during the wind-up:
// the swing still hits the monster it faced at the start, and leaves the one
// now ahead alone.
func TestFacingLocksAtSwingStart(t *testing.T) {
	w := arena(t)
	w.Player.X = px(320)
	ahead := addMonster(t, w, level.KindOrdinary, w.Player.X+px(26))
	behind := addMonster(t, w, level.KindOrdinary, w.Player.X-px(60))
	for tick := 1; tick <= 1+w.Attack.Impact; tick++ {
		c := Command{Attack: tick == 1}
		if tick > 1 {
			c.Move = -1
		}
		w.Step(c)
	}
	if w.Player.Facing != -1 {
		t.Fatalf("the player faces %d after walking left, want -1", w.Player.Facing)
	}
	if s := w.Player.Swing; s.Dir != 1 || !s.Hit || s.Target != ahead {
		t.Errorf("swing %+v, want facing right and hitting the monster on the right", s)
	}
	if w.Monsters[behind].HP != w.Monsters[behind].Body.MaxHP {
		t.Error("the monster now ahead of the player was hit")
	}
}

// TestSwingHitsOneTargetOnce checks that a swing hits only the closest
// monster in reach, the lower marker ID breaking a tie, that each swing
// damages its target once, and that a monster behind solid terrain or a
// removed one is never hit.
func TestSwingHitsOneTargetOnce(t *testing.T) {
	t.Run("closest", func(t *testing.T) {
		w := arena(t)
		w.Player.X = px(320)
		far := addMonster(t, w, level.KindOrdinary, w.Player.X+px(40))
		near := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
		hp := []int{w.Monsters[far].HP, w.Monsters[near].HP}
		for tick := 1; tick <= 3*w.Attack.HitRecovery; tick++ {
			w.Step(Command{Attack: true})
			if w.AttackPhase() == AttackImpact && w.Player.Swing.Target != near {
				t.Fatalf("tick %d: the swing hit %d, want the nearer monster %d", tick, w.Player.Swing.Target, near)
			}
			got := []int{w.Monsters[far].HP, w.Monsters[near].HP}
			if got[0] != hp[0] {
				t.Fatalf("tick %d: the farther monster lost health", tick)
			}
			if lost := hp[1] - got[1]; lost != 0 && (lost != w.Attack.Damage || w.AttackPhase() != AttackImpact) {
				t.Fatalf("tick %d (%v): the nearer monster lost %d HP, want %d only on an impact tick", tick, w.AttackPhase(), lost, w.Attack.Damage)
			}
			hp = got
		}
		if lost := w.Monsters[near].Body.MaxHP - hp[1]; lost != 3*w.Attack.Damage {
			t.Errorf("three swings took %d HP, want %d", lost, 3*w.Attack.Damage)
		}
	})
	t.Run("tie", func(t *testing.T) {
		w := arena(t)
		w.Player.X = px(320)
		hi := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
		lo := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
		w.Monsters[hi].Marker.ID, w.Monsters[lo].Marker.ID = 9, 3
		for tick := 1; tick <= 1+w.Attack.Impact; tick++ {
			w.Step(Command{Attack: tick == 1})
		}
		if s := w.Player.Swing; s.Target != lo || s.TargetID != 3 {
			t.Errorf("swing %+v, want the lower marker ID 3", s)
		}
		if w.Monsters[hi].HP != w.Monsters[hi].Body.MaxHP {
			t.Error("both tied monsters were hit")
		}
	})
	t.Run("behind a wall", func(t *testing.T) {
		rows := append([]string(nil), arenaRows...)
		rows[9] = ".....S..#..............................."
		w := arena(t, rows...)
		// The wall is the tile from x 128 to 144; the monster stands past it.
		w.Player.X = px(112)
		i := addMonster(t, w, level.KindOrdinary, px(156))
		if nearEdge(w, i, 1) >= boxEdge(w) {
			t.Fatal("the monster is out of reach, so the wall proves nothing")
		}
		for tick := 1; tick <= 1+w.Attack.Impact; tick++ {
			w.Step(Command{Attack: tick == 1})
		}
		if s := w.Player.Swing; s.Hit {
			t.Errorf("swing %+v hit a monster behind a wall", s)
		}
	})
	t.Run("removed", func(t *testing.T) {
		w := arena(t)
		w.Player.X = px(320)
		i := addMonster(t, w, level.KindOrdinary, w.Player.X+px(30))
		w.RemoveMonster(i)
		for tick := 1; tick <= 1+w.Attack.Impact; tick++ {
			w.Step(Command{Attack: tick == 1})
		}
		if s := w.Player.Swing; s.Hit || w.Monsters[i].HP != w.Monsters[i].Body.MaxHP {
			t.Errorf("swing %+v hit a removed monster", s)
		}
	})
	// Two monsters overlap the player: a tough one centered 15 pixels behind
	// them, reaching into the box, and an ordinary one centered 12 pixels
	// ahead. The one ahead is hit, facing either way, whichever has the
	// lower marker ID.
	for _, dir := range []int{-1, 1} {
		for _, lowBehind := range []bool{false, true} {
			t.Run(fmt.Sprintf("overlapping/%s/low ID behind %v", dirName(dir), lowBehind), func(t *testing.T) {
				w := arena(t)
				w.Player.X = px(320)
				w.Step(Command{Move: dir})
				behind := addMonster(t, w, level.KindTough, w.Player.X-dir*px(15))
				ahead := addMonster(t, w, level.KindOrdinary, w.Player.X+dir*px(12))
				w.Monsters[behind].Marker.ID, w.Monsters[ahead].Marker.ID = 7, 3
				if lowBehind {
					w.Monsters[behind].Marker.ID, w.Monsters[ahead].Marker.ID = 3, 7
				}
				al, at, ar, ab := w.AttackBox(dir)
				for _, k := range []int{behind, ahead} {
					ml, mt, mr, mb := w.Monsters[k].Bounds()
					if !overlaps(al, at, ar, ab, ml, mt, mr, mb) {
						t.Fatalf("monster %d is out of the attack box, so the test proves nothing", k)
					}
				}
				if j, ok := w.SwingTarget(dir); !ok || j != ahead {
					t.Fatalf("SwingTarget picked %d (ok %v), want the monster ahead %d", j, ok, ahead)
				}
				for tick := 1; tick <= 1+w.Attack.Impact; tick++ {
					w.Step(Command{Attack: tick == 1})
				}
				if s := w.Player.Swing; !s.Hit || s.Target != ahead {
					t.Errorf("swing %+v, want a hit on the monster ahead %d", s, ahead)
				}
				if m := w.Monsters[behind]; m.HP != m.Body.MaxHP {
					t.Error("the monster mostly behind the player was hit")
				}
			})
		}
	}
}

// TestSwingPace holds and taps the attack button. A swing starting on tick T
// resolves on T + 8; a held button starts the next on T + 24 after a hit and
// T + 21 after a miss, checked on the ticks before, at, and after. A tap, or
// a release during the recovery, swings once.
func TestSwingPace(t *testing.T) {
	w := arena(t)
	if w.Attack.Impact != 8 || w.Attack.HitRecovery != 24 || w.Attack.MissRecovery != 21 {
		t.Fatalf("attack timing %+v, want the proposed 8, 24, and 21", w.Attack)
	}
	for _, tt := range []struct {
		name   string
		target bool
		held   func(tick int) bool
		starts []int
	}{
		{"held hit", true, func(int) bool { return true }, []int{1, 25, 49}},
		{"held miss", false, func(int) bool { return true }, []int{1, 22, 43}},
		{"tap", true, func(tick int) bool { return tick == 1 }, []int{1}},
		{"released in recovery", true, func(tick int) bool { return tick <= 15 }, []int{1}},
	} {
		t.Run(tt.name, func(t *testing.T) {
			w := arena(t)
			w.Player.X = px(320)
			if tt.target {
				// Plenty of health, so every swing hits.
				i := addMonster(t, w, level.KindTough, w.Player.X+px(30))
				w.Monsters[i].HP = 1000
			}
			var starts []int
			for tick := 1; tick <= 60; tick++ {
				w.Step(Command{Attack: tt.held(tick)})
				s := w.Player.Swing
				if s.Active && s.Tick == 0 {
					starts = append(starts, tick)
				}
				if s.Active && s.Tick == w.Attack.Impact && s.Hit != tt.target {
					t.Fatalf("tick %d: hit %v, want %v", tick, s.Hit, tt.target)
				}
			}
			if fmt.Sprint(starts) != fmt.Sprint(tt.starts) {
				t.Errorf("swings started on ticks %v, want %v", starts, tt.starts)
			}
		})
	}
	// The phases of one swing that hits, tick by tick.
	w = arena(t)
	w.Player.X = px(320)
	addMonster(t, w, level.KindTough, w.Player.X+px(30))
	want := map[int]AttackPhase{1: AttackWindUp, 8: AttackWindUp, 9: AttackImpact, 10: AttackRecovery, 24: AttackRecovery, 25: AttackReady}
	for tick := 1; tick <= 25; tick++ {
		w.Step(Command{Attack: tick == 1})
		if p, ok := want[tick]; ok && w.AttackPhase() != p {
			t.Errorf("tick %d: phase %v, want %v", tick, w.AttackPhase(), p)
		}
	}
}

// TestShoveDuringWindUp lets a monster's touch shove the player while a
// swing winds up: the swing stays active and still hits with the game's
// tuning, and a harder shove carries the player out of reach, so it misses.
func TestShoveDuringWindUp(t *testing.T) {
	for _, tt := range []struct {
		name  string
		speed int // the shove's speed, 0 for the tuned one
		hit   bool
	}{
		{"tuned shove", 0, true},
		{"hard shove", px(5), false},
	} {
		t.Run(tt.name, func(t *testing.T) {
			w := arena(t)
			w.Player.X = px(320)
			if tt.speed > 0 {
				w.Body.KnockbackSpeed = tt.speed
			}
			// The monster overlaps the front of the player's damage box by a pixel.
			i := addMonster(t, w, level.KindOrdinary, w.Player.X+w.Body.Width/2-px(3)+px(10))
			x := w.Player.X
			for tick := 1; tick <= basicWindowTicks+w.Attack.Impact; tick++ {
				w.Step(Command{Attack: tick == 1})
				if tick == 1 && (w.HitBy != i || w.Player.Knockback == 0) {
					t.Fatalf("tick 1: hit by %d, knockback %d; want the monster's shove", w.HitBy, w.Player.Knockback)
				}
				if !w.Player.Swing.Active {
					t.Fatalf("tick %d: the shove ended the swing", tick)
				}
			}
			if w.Player.X >= x {
				t.Errorf("the player is at %d, want shoved left of %d", w.Player.X, x)
			}
			if s := w.Player.Swing; !s.Resolved || s.Hit != tt.hit {
				t.Errorf("swing %+v, want hit %v", s, tt.hit)
			}
		})
	}
}

// TestKillingBlowPreventsSameTickContact touches an unprotected player with a
// monster on a swing's impact tick. A killing blow removes it before its
// touch. A survivor is staggered until recovery.
func TestKillingBlowPreventsSameTickContact(t *testing.T) {
	for _, lethal := range []bool{true, false} {
		w := arena(t)
		w.Player.X = px(320)
		i := addMonster(t, w, level.KindOrdinary, w.Player.X+px(15))
		if lethal {
			w.Monsters[i].HP = w.Attack.Damage
		}
		impact := 1 + w.Attack.Impact
		// Protection that ends on the impact tick keeps the touch away
		// until then.
		w.Player.Protected = impact
		for tick := 1; tick <= impact; tick++ {
			w.Step(Command{Attack: tick == 1})
			if tick < impact && w.Hits != 0 {
				t.Fatalf("lethal %v: tick %d: hit before the impact tick", lethal, tick)
			}
		}
		if lethal && (w.Hits != 0 || w.Player.HP != w.Body.MaxHP || !w.Monsters[i].Removed || w.Killed != i) {
			t.Errorf("killing blow: %d hits, HP %d, removed %v, killed %d; want the monster gone without touching",
				w.Hits, w.Player.HP, w.Monsters[i].Removed, w.Killed)
		}
		if !lethal && (w.Hits != 0 || w.Monsters[i].Stagger == 0) {
			t.Errorf("surviving blow: %d hits by %d; want stagger to prevent contact", w.Hits, w.HitBy)
		}
	}
}

// TestMissedMonsterRoamsAndHitMonsterChases walks the player past a roaming
// monster, brushing against it, and swings at the air: it and its neighbor
// roam exactly as they do with no player. Then a hit that leaves it health
// makes it chase after stagger; it follows the player who turns away,
// stops at the edge of its area when the player leaves it, and roams again,
// keeping its health, even after the player comes back. The untouched
// neighbor roams throughout.
func TestMissedMonsterRoamsAndHitMonsterChases(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	ref := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	// Keep the control patrol separate so spacing cannot change its path.
	w.Monsters[1].MinX, ref.Monsters[1].MinX = px(570), px(570)
	w.Monsters[0].MaxX, ref.Monsters[0].MaxX = px(560), px(560)
	m, n := &w.Monsters[0], &w.Monsters[1]
	tick := 0
	roams := func(i int) bool {
		a, b := w.Monsters[i], ref.Monsters[i]
		return a.X == b.X && a.Dir == b.Dir && a.Pause == b.Pause && !a.Chasing
	}
	step := func(c Command) {
		t.Helper()
		tick++
		w.Step(c)
		ref.Step(Command{})
		if !roams(1) {
			t.Fatalf("tick %d: the untouched neighbor %+v left its roaming path %+v", tick, *n, ref.Monsters[1])
		}
	}

	// A swing at the air from the spawn misses.
	for i := 1; i <= w.Attack.MissRecovery; i++ {
		step(Command{Attack: i == 1})
		if !roams(0) {
			t.Fatalf("tick %d: the monster stopped roaming after a miss", tick)
		}
	}
	if s := w.Player.Swing; !s.Resolved || s.Hit {
		t.Fatalf("the swing at the air: %+v, want a miss", s)
	}

	// Walk through the monster to 40 pixels past it.
	for w.Player.X <= m.X+px(40) {
		step(Command{Move: 1})
		if !roams(0) {
			t.Fatalf("tick %d: walking past changed the monster's patrol", tick)
		}
		if tick > 1000 {
			t.Fatal("never walked past the monster")
		}
	}
	if w.Hits == 0 {
		t.Fatal("walking past never brushed against the monster")
	}

	// Turn back and hit it.
	for nearEdge(w, 0, -1) > px(24) {
		step(Command{Move: -1})
	}
	for i := 1; i <= w.Attack.Impact; i++ {
		step(Command{Attack: i == 1})
		if !roams(0) {
			t.Fatalf("tick %d: the monster left its patrol during the wind-up", tick)
		}
	}
	step(Command{})
	if s := w.Player.Swing; !s.Hit || s.Target != 0 || s.Killed {
		t.Fatalf("swing %+v, want a hit that the monster survives", s)
	}
	if m.X != ref.Monsters[0].X || !m.Chasing {
		t.Fatalf("impact tick: the monster %+v, want it moved by its roam and chasing from now", *m)
	}
	hp := m.HP
	if hp != m.Body.MaxHP-w.Attack.Damage {
		t.Fatalf("the monster has %d HP after one hit", hp)
	}

	// Turn away during stagger. Pursuit starts when the stagger expires.
	for m.Stagger > 1 {
		step(Command{Move: 1})
	}
	for i := 1; i <= 40; i++ {
		x := m.X
		step(Command{Move: 1})
		if !m.Chasing || m.X-x != m.Body.ChaseSpeed || m.Dir != 1 {
			t.Fatalf("tick %d: the monster moved %d facing %d, chasing %v; want following right at %d",
				tick, m.X-x, m.Dir, m.Chasing, m.Body.ChaseSpeed)
		}
	}

	// Leave the yard to the west: it chases until the player's feet leave the
	// yard, then roams from where it stands.
	left := false
	for range 400 {
		wasIn := w.Player.Feet().X >= yardLeft
		x := m.X
		step(Command{Move: -1})
		in := w.Player.Feet().X >= yardLeft
		if m.X < m.MinX || m.X > m.MaxX {
			t.Fatalf("tick %d: the chasing monster left its patrol at %d", tick, m.X)
		}
		if in && !m.Chasing {
			t.Fatalf("tick %d: the monster stopped chasing with the player in its yard", tick)
		}
		if wasIn && !in {
			if m.Chasing || abs(m.X-x) > m.Body.WalkSpeed {
				t.Fatalf("tick %d: the player left the yard; the monster moved %d, chasing %v; want roaming", tick, m.X-x, m.Chasing)
			}
			left = true
		}
		if left && w.Player.Feet().X < yardLeft-40 {
			break
		}
	}
	if !left {
		t.Fatal("the player never left the yard")
	}

	// Come back: no chase until another hit, and the health stays.
	for range 120 {
		step(Command{Move: 1})
		if m.Chasing || m.HP != hp {
			t.Fatalf("tick %d: back in the yard, the monster chases %v with %d HP; want roaming with %d", tick, m.Chasing, m.HP, hp)
		}
	}
}

// TestChaseStaysInPatrol hits a monster and walks into the dip past the end
// of its patrol: it chases to the ledge and stops there.
func TestChaseStaysInPatrol(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	m := &w.Monsters[0]
	approach(t, w, 0, 1)
	w.Step(Command{Attack: true})
	for range w.Attack.Impact {
		w.Step(Command{})
	}
	if !m.Chasing {
		t.Fatal("the hit monster doesn't chase")
	}
	y := m.Y
	for range 600 {
		w.Step(Command{Move: 1})
		if m.X > m.MaxX || m.Y != y {
			t.Fatalf("the chasing monster is at (%d, %d), past its patrol's end %d", m.X, m.Y, m.MaxX)
		}
	}
	if w.Player.X <= m.MaxX+m.Body.Width/2 || w.Player.Y <= y {
		t.Fatalf("the player is at (%d, %d), want down in the dip", w.Player.X, w.Player.Y)
	}
	if !m.Chasing || m.X != m.MaxX {
		t.Errorf("the monster stands at %d, chasing %v; want chasing at the ledge %d", m.X, m.Chasing, m.MaxX)
	}
}

// TestDefeatEachKind defeats each kind with normal attacks: three for an
// ordinary monster and eight for a tough one. The defeat is reported once;
// while the monster is away nothing hits it and it never touches the player;
// and it comes back on its scheduled tick, not a tick sooner, with full
// health, roaming exactly like a newly placed monster.
func TestDefeatEachKind(t *testing.T) {
	for _, tt := range []struct {
		kind string
		hits int
	}{
		{level.KindOrdinary, 3},
		{level.KindTough, 8},
	} {
		t.Run(tt.kind, func(t *testing.T) {
			w := yardWorld(t, tt.kind)
			m := &w.Monsters[0]
			approach(t, w, 0, 1)
			hits, killedAt := 0, 0
			for tick := 1; killedAt == 0; tick++ {
				if tick > 60*TicksPerSecond {
					t.Fatalf("not defeated after %d hits", hits)
				}
				w.Step(Command{Attack: true})
				s := w.Player.Swing
				if w.AttackPhase() == AttackImpact {
					if !s.Hit || s.Target != 0 {
						t.Fatalf("tick %d: swing %d missed: %+v", tick, hits+1, s)
					}
					hits++
					if want := max(0, m.Body.MaxHP-hits*w.Attack.Damage); s.TargetHP != want || m.HP != want {
						t.Fatalf("tick %d: hit %d left %d HP (reported %d), want %d", tick, hits, m.HP, s.TargetHP, want)
					}
				}
				if w.Killed == 0 {
					killedAt = tick
				} else if w.Killed != -1 {
					t.Fatalf("tick %d: Killed is %d", tick, w.Killed)
				}
			}
			if hits != tt.hits || !m.Removed || w.Kills != 1 || !w.Player.Swing.Killed {
				t.Fatalf("defeated after %d hits, removed %v, %d kills; want %d hits, removed, 1 kill", hits, m.Removed, w.Kills, tt.hits)
			}
			// Away: hold the attack to swing through where it was, until
			// shortly before it comes back.
			respawn := killedAt + m.Body.RespawnDelay
			for tick := killedAt + 1; tick < respawn; tick++ {
				w.Step(Command{Attack: tick < respawn-w.Attack.HitRecovery})
				if !m.Removed || w.Killed != -1 || w.Kills != 1 {
					t.Fatalf("tick %d: removed %v, killed %d, kills %d; want away, no new defeat", tick, m.Removed, w.Killed, w.Kills)
				}
				if w.AttackPhase() == AttackImpact && w.Player.Swing.Hit || w.HitBy == 0 {
					t.Fatalf("tick %d: the absent monster was hit or touched the player", tick)
				}
			}
			if !m.Removed {
				t.Fatal("back before its scheduled tick")
			}
			fresh := yardWorld(t, tt.kind)
			f := &fresh.Monsters[0]
			w.Step(Command{})
			if m.Removed || m.HP != m.Body.MaxHP || m.Chasing || m.X != f.X || m.Dir != f.Dir || m.Pause != f.Pause {
				t.Fatalf("respawn tick %d: monster %+v, want at full health like a new one %+v", respawn, *m, *f)
			}
			for tick := respawn + 1; tick <= respawn+120; tick++ {
				w.Step(Command{})
				fresh.Step(Command{})
				if m.X != f.X || m.Dir != f.Dir || m.Pause != f.Pause || m.Chasing {
					t.Fatalf("tick %d: the respawned monster %+v doesn't roam like a new one %+v", tick, *m, *f)
				}
			}
			if w.Kills != 1 {
				t.Errorf("%d kills, want 1", w.Kills)
			}
		})
	}
}

// TestDebugRemovalIsNoKill removes monsters with the debug command: none
// counts as a defeat.
func TestDebugRemovalIsNoKill(t *testing.T) {
	w := newWorld(t)
	for range 3 {
		w.Step(Command{RemoveNearest: true})
		if w.Killed != -1 {
			t.Fatalf("a debug removal reported monster %d defeated", w.Killed)
		}
	}
	if w.Kills != 0 {
		t.Errorf("debug removals counted %d kills", w.Kills)
	}
}

// TestPlayerRespawnClearsSwingAndPursuit defeats the player while a swing is
// under way and a hit monster chases them: the respawn clears the swing and
// ends the chase, and the monster keeps its health.
func TestPlayerRespawnClearsSwingAndPursuit(t *testing.T) {
	w := yardWorld(t, level.KindTough)
	m := &w.Monsters[0]
	approach(t, w, 0, 1)
	w.Attack.Damage = 1
	for range 100 {
		if m.Chasing {
			break
		}
		w.Step(Command{Attack: true})
	}
	w.Player.HP = 1
	for range 600 {
		w.Step(Command{Attack: true})
		if w.Defeats == 1 {
			break
		}
		if !w.Player.Swing.Active {
			t.Fatal("a held attack left no swing under way")
		}
	}
	if w.Defeats != 1 {
		t.Fatal("the chasing monster never defeated the player")
	}
	if !reflect.DeepEqual(w.Player.Swing, Swing{}) || w.AttackPhase() != AttackReady || w.Player.Facing != 1 {
		t.Errorf("after the respawn the swing is %+v, facing %d; want cleared, facing right", w.Player.Swing, w.Player.Facing)
	}
	if m.Chasing || m.HP == m.Body.MaxHP || m.HP <= 0 {
		t.Errorf("after the respawn the monster chases %v with %d HP; want roaming, still hurt", m.Chasing, m.HP)
	}
}

// TestAttackWhileMovingAndAirborne swings, holding the attack button, while
// walking and through a jump: the swings start on the ground and in the air,
// and the player moves exactly as with the same walk and jump and no attack.
func TestAttackWhileMovingAndAirborne(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w, plain := arena(t), arena(t)
		w.Player.X, plain.Player.X = px(320), px(320)
		cmd := func(tick int) Command { return Command{Move: dir, Jump: tick == 5} }
		var ground, air int
		for tick := 1; tick <= 60; tick++ {
			c := cmd(tick)
			plain.Step(c)
			c.Attack = true
			w.Step(c)
			a, b := w.Player, plain.Player
			if a.X != b.X || a.Y != b.Y || a.VY != b.VY || a.Grounded != b.Grounded {
				t.Fatalf("%s: tick %d: attacking moved the player to %+v, want %+v", dirName(dir), tick, a, b)
			}
			if s := a.Swing; s.Active && s.Tick == 0 {
				if s.Dir != dir {
					t.Fatalf("%s: tick %d: a swing faces %d", dirName(dir), tick, s.Dir)
				}
				if a.Grounded {
					ground++
				} else {
					air++
				}
			}
		}
		if ground == 0 || air == 0 {
			t.Errorf("%s: %d swings started on the ground and %d in the air, want both", dirName(dir), ground, air)
		}
	}
}

// Scenario timing for scenarios/melee-defeat.json: after resting meleeRest
// ticks, the player walks right meleeWalk ticks to the yard's first monster,
// then holds the attack. Counted from the first attack tick, the swings hit on
// the ticks in meleeImpacts, the monster chases on meleeChase, the last hit
// defeats the monster, the player lets go
// of the attack on the next tick, and the monster comes back on
// meleeRespawn.
const (
	meleeRest    = 30
	meleeWalk    = 84
	meleeChase   = 19
	meleeRespawn = 57 + 300
)

var meleeImpacts = []int{9, 33, 57}

// TestMeleeDefeatScenarioTiming replays scenarios/melee-defeat.json and checks
// the ticks it snapshots.
func TestMeleeDefeatScenarioTiming(t *testing.T) {
	w := newWorld(t)
	m := &w.Monsters[0]
	for range meleeRest {
		w.Step(Command{})
	}
	for range meleeWalk {
		w.Step(Command{Move: 1})
	}
	kill := meleeImpacts[len(meleeImpacts)-1]
	impacts := 0
	for tick := 1; tick <= meleeRespawn; tick++ {
		w.Step(Command{Attack: tick <= kill})
		if w.AttackPhase() == AttackImpact && w.Player.Swing.Hit {
			if impacts >= len(meleeImpacts) || tick != meleeImpacts[impacts] {
				t.Fatalf("attack tick %d: a hit, want hits on %v", tick, meleeImpacts)
			}
			if w.Player.Swing.Target != 0 {
				t.Fatalf("attack tick %d: hit monster %d, want the yard's first", tick, w.Player.Swing.Target)
			}
			impacts++
		}
		switch {
		case tick == meleeChase && !m.Chasing:
			t.Errorf("attack tick %d: the hit monster doesn't chase", tick)
		case tick == kill && (w.Killed != 0 || !m.Removed):
			t.Errorf("attack tick %d: killed %d, removed %v; want the defeat", tick, w.Killed, m.Removed)
		case tick == meleeRespawn-1 && !m.Removed:
			t.Errorf("attack tick %d: the monster is back early", tick)
		case tick == meleeRespawn && (m.Removed || m.HP != m.Body.MaxHP):
			t.Errorf("attack tick %d: removed %v with %d HP, want back at full health", tick, m.Removed, m.HP)
		}
	}
	if impacts != len(meleeImpacts) || w.Kills != 1 {
		t.Errorf("%d hits and %d kills, want %d hits and 1 kill", impacts, w.Kills, len(meleeImpacts))
	}
}

// Scenario timing for scenarios/melee-moving.json: after resting meleeRest
// ticks, the player walks right holding the attack, and taps jump on walk
// tick meleeJump. The first swing hits the air on the ground on walk tick 12;
// the second starts with the jump and resolves in the air on meleeAirImpact.
// The player then rests meleeLand ticks, lands, and repeats walking left.
const (
	meleeJump      = 22
	meleeAirImpact = meleeJump + 11
	meleeLand      = 45
)

// TestMeleeMovingScenarioTiming replays scenarios/melee-moving.json and
// checks the ticks they snapshot.
func TestMeleeMovingScenarioTiming(t *testing.T) {
	w := newWorld(t)
	for range meleeRest {
		w.Step(Command{})
	}
	// scenarios/melee-moving.json runs the keyboard half walking right, lands
	// for meleeLand ticks, then runs the gamepad half walking left.
	for _, move := range []int{1, -1} {
		for tick := 1; tick <= meleeAirImpact; tick++ {
			w.Step(Command{Move: move, Attack: true, Jump: tick == meleeJump})
			p, s := w.Player, w.Player.Swing
			switch tick {
			case 1:
				if !s.Active || s.Dir != move {
					t.Errorf("move %d tick 1: swing %+v; want a new swing facing %d", move, s, move)
				}
			case 12:
				if w.AttackPhase() != AttackImpact || !p.Grounded {
					t.Errorf("move %d tick 12: phase %v, grounded %v; want an impact on the ground", move, w.AttackPhase(), p.Grounded)
				}
			case meleeJump:
				if !s.Active || s.Tick != 0 || p.Grounded {
					t.Errorf("move %d tick %d: swing %+v, grounded %v; want a new swing as the jump starts", move, tick, s, p.Grounded)
				}
			case meleeAirImpact:
				if w.AttackPhase() != AttackImpact || p.Grounded {
					t.Errorf("move %d tick %d: phase %v, grounded %v; want an impact in the air", move, tick, w.AttackPhase(), p.Grounded)
				}
			}
		}
		for range meleeLand {
			w.Step(Command{})
		}
		if !w.Player.Grounded || w.AttackPhase() != AttackReady {
			t.Errorf("move %d: after %d ticks at rest grounded %v, phase %v; want landed and ready", move, meleeLand, w.Player.Grounded, w.AttackPhase())
		}
	}
}
