package sim

import (
	"errors"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// arenaRows is a flat floor, 640 pixels wide, with the spawn on it. The floor's
// top is at y 160.
var arenaRows = []string{
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	".....S..................................",
	"########################################",
}

// px is a length of n pixels in units.
func px(n int) int { return n * Unit }

// arena returns a world on rows, tuned by the game's own tuning, with no
// monsters yet.
func arena(t *testing.T, rows ...string) *World {
	t.Helper()
	if len(rows) == 0 {
		rows = arenaRows
	}
	return gridWorld(t, rows...)
}

// addMonster puts a monster of kind that stands still with its center at x
// and its feet at the player's feet, at full health, and returns its index.
func addMonster(t *testing.T, w *World, kind string, x int) int {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m := Monster{
		Marker: level.Monster{ID: 100 + len(w.Monsters), At: level.Point{X: x / Unit, Y: w.Player.Y / Unit}, Kind: kind},
		Body:   NewMonsterBody(monsterTuning(tu.Monsters, kind)),
		MinX:   x, MaxX: x, X: x, Y: w.Player.Y, Dir: 1, startDir: 1,
	}
	m.HP = m.Body.MaxHP
	w.Monsters = append(w.Monsters, m)
	return len(w.Monsters) - 1
}

// configuredDamage is the contact damage of kind in data/tuning.json.
func configuredDamage(t *testing.T, kind string) int {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return monsterTuning(tu.Monsters, kind).ContactDamage
}

// halfWidths is the distance between the player's and the monster's centers
// at which their bodies touch side to side.
func halfWidths(w *World, i int) int { return w.Body.Width/2 + w.Monsters[i].Body.Width/2 }

// run steps w with the command of each tick, from tick 1, and returns the
// player and the hit counter after each tick, index 0 being the start.
func run(w *World, ticks int, cmd func(tick int) Command) (players []Player, hits []int) {
	players, hits = []Player{w.Player}, []int{w.Hits}
	for tick := 1; tick <= ticks; tick++ {
		w.Step(cmd(tick))
		players, hits = append(players, w.Player), append(hits, w.Hits)
	}
	return players, hits
}

func TestPlayerStartsAtFullHealth(t *testing.T) {
	w := newWorld(t)
	tu, _ := tuning.Default()
	if cur, maxHP := w.HP(); cur != tu.Player.MaxHP || maxHP != tu.Player.MaxHP || cur <= 0 {
		t.Errorf("HP() is %d of %d, want the configured %d of %d", cur, maxHP, tu.Player.MaxHP, tu.Player.MaxHP)
	}
	if w.Player.Protected != 0 || w.Player.Knockback != 0 || w.Hits != 0 || w.HitBy != -1 {
		t.Errorf("the player starts %+v with %d hits, hit by %d; want unprotected, unshoved, unhit", w.Player, w.Hits, w.HitBy)
	}
}

// TestContactCostsConfiguredDamageOnce replays fixed commands against an
// ordinary and a tough monster: a ground contact and a midair clip each cost
// the kind's configured damage once, checked on the tick before, the tick of,
// and the ticks after the contact; a removed monster costs nothing.
func TestContactCostsConfiguredDamageOnce(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		dmg := configuredDamage(t, kind)
		t.Run(kind+"/ground contact", func(t *testing.T) {
			w := arena(t)
			i := addMonster(t, w, kind, px(300))
			// The bodies start 10 pixels apart: walking 2 pixels a tick, they
			// touch edge to edge on tick 5 and overlap on tick 6.
			w.Player.X = px(300) - halfWidths(w, i) - px(10)
			ps, hits := run(w, 200, func(tick int) Command {
				if tick <= 6 {
					return Command{Move: 1}
				}
				return Command{}
			})
			checkOneHit(t, w, ps, hits, 6, dmg)
			if pr := ps[5].X + w.Body.Width/2; pr != w.Monsters[i].X-w.Monsters[i].Body.Width/2 {
				t.Errorf("tick 5: the player's right edge is at %d, want touching the monster's left edge", pr)
			}
			if !ps[6].Grounded {
				t.Error("the ground contact happened in the air")
			}
		})
		t.Run(kind+"/midair clip", func(t *testing.T) {
			w := arena(t)
			i := addMonster(t, w, kind, px(300))
			// The bodies start 3 pixels apart and overlap on tick 2 of a jump
			// toward the monster, 12 pixels up: lower than either kind.
			w.Player.X = px(300) - halfWidths(w, i) - px(3)
			ps, hits := run(w, 200, func(tick int) Command {
				if tick <= 2 {
					return Command{Move: 1, Jump: tick == 1}
				}
				return Command{}
			})
			checkOneHit(t, w, ps, hits, 2, dmg)
			if ps[2].Grounded {
				t.Error("the clip happened on the ground")
			}
		})
		t.Run(kind+"/removed monster", func(t *testing.T) {
			w := arena(t)
			i := addMonster(t, w, kind, px(300))
			w.RemoveMonster(i)
			w.Player.X = px(300) - halfWidths(w, i) - px(10)
			_, hits := run(w, 60, func(int) Command { return Command{Move: 1} })
			if hits[60] != 0 || w.Player.HP != w.Body.MaxHP {
				t.Errorf("walking through a removed monster cost %d hits, HP %d", hits[60], w.Player.HP)
			}
			if w.Player.X < px(300)+halfWidths(w, i) {
				t.Errorf("the player stopped at %d, want past the monster", w.Player.X)
			}
		})
		t.Run(kind+"/removed on the tick of contact", func(t *testing.T) {
			w := arena(t)
			i := addMonster(t, w, kind, px(300))
			w.Player.X = px(300) - halfWidths(w, i) - px(10)
			_, hits := run(w, 6, func(tick int) Command { return Command{Move: 1, RemoveNearest: tick == 6} })
			if !w.Monsters[i].Removed || hits[6] != 0 || w.Player.HP != w.Body.MaxHP {
				t.Errorf("removing the monster on the tick of contact: removed %v, %d hits, HP %d; want removed, no hit",
					w.Monsters[i].Removed, hits[6], w.Player.HP)
			}
		})
	}
	t.Run("ordinary/clean jump", func(t *testing.T) {
		w := arena(t)
		i := addMonster(t, w, level.KindOrdinary, px(300))
		// A jump from 12 pixels before touching reaches the monster high
		// enough and clears its far side before coming down.
		w.Player.X = px(300) - halfWidths(w, i) - px(12)
		_, hits := run(w, 120, func(tick int) Command {
			return Command{Move: boolInt(tick <= jumpLandTick), Jump: tick == 1}
		})
		if hits[120] != 0 || w.Player.HP != w.Body.MaxHP {
			t.Errorf("the clean jump cost %d hits, HP %d", hits[120], w.Player.HP)
		}
		if w.Player.X-w.Body.Width/2 < px(300)+w.Monsters[i].Body.Width/2 || !w.Player.Grounded {
			t.Errorf("the player is at %d, grounded %v; want landed past the monster", w.Player.X, w.Player.Grounded)
		}
	})
}

func boolInt(b bool) int {
	if b {
		return 1
	}
	return 0
}

// checkOneHit checks that the only hit lands on tick hitTick, costing dmg, and
// that health is full before it and stays down by dmg after it.
func checkOneHit(t *testing.T, w *World, ps []Player, hits []int, hitTick, dmg int) {
	t.Helper()
	full := w.Body.MaxHP
	for tick := range ps {
		wantHits, wantHP := 0, full
		if tick >= hitTick {
			wantHits, wantHP = 1, full-dmg
		}
		if hits[tick] != wantHits || ps[tick].HP != wantHP {
			t.Fatalf("tick %d: %d hits, HP %d; want %d hits, HP %d (the hit on tick %d)",
				tick, hits[tick], ps[tick].HP, wantHits, wantHP, hitTick)
		}
	}
	if ps[hitTick].Protected != w.Body.Protection || ps[hitTick].Knockback != w.Body.KnockbackTicks {
		t.Errorf("tick %d: protected %d, knockback %d; want %d and %d", hitTick,
			ps[hitTick].Protected, ps[hitTick].Knockback, w.Body.Protection, w.Body.KnockbackTicks)
	}
}

// clippedJump jumps toward a tough monster from the side approach, -1 from
// the right and 1 from the left, clipping it on tick 2, then holds steer until
// landing. It returns the player after each tick and the tick of landing.
func clippedJump(t *testing.T, w *World, approach, steer int) (ps []Player, land int) {
	t.Helper()
	i := len(w.Monsters) - 1
	mx := w.Monsters[i].X
	w.Player.X = mx - approach*(halfWidths(w, i)+px(3))
	ps = []Player{w.Player}
	for tick := 1; tick <= 300; tick++ {
		c := Command{Move: approach, Jump: tick == 1}
		if tick > 2 {
			c = Command{Move: steer}
		}
		w.Step(c)
		ps = append(ps, w.Player)
		if tick == 2 && w.HitBy != i {
			t.Fatalf("approach %d: tick 2 hit monster %d, want the clip on monster %d", approach, w.HitBy, i)
		}
		if w.Stuck() {
			t.Fatalf("approach %d, steer %d: tick %d: the player is inside terrain at %+v", approach, steer, tick, w.Player)
		}
		if tick > 1 && w.Player.Grounded {
			return ps, tick
		}
	}
	t.Fatalf("approach %d, steer %d: the player never landed", approach, steer)
	return nil, 0
}

// TestShoveAwayAndSteerAfterImpact repeats the same clipped jump from either
// side with neutral input after the impact, then steering left and right.
func TestShoveAwayAndSteerAfterImpact(t *testing.T) {
	for _, approach := range []int{1, -1} {
		land := map[int]int{}
		for _, steer := range []int{-1, 0, 1} {
			w := arena(t)
			addMonster(t, w, level.KindTough, px(320))
			ps, landTick := clippedJump(t, w, approach, steer)
			hit := ps[2]
			if hit.Grounded || hit.KnockbackDir != -approach {
				t.Fatalf("approach %d: the hit is grounded %v, shoving %d; want midair, shoving away", approach, hit.Grounded, hit.KnockbackDir)
			}
			if landTick != jumpLandTick {
				t.Errorf("approach %d, steer %d: landed on tick %d, want %d: the hit keeps the jump's vertical speed",
					approach, steer, landTick, jumpLandTick)
			}
			if w.Hits != 1 {
				t.Errorf("approach %d, steer %d: %d hits, want 1", approach, steer, w.Hits)
			}
			if steer == 0 {
				shove := w.Body.KnockbackTicks * w.Body.KnockbackSpeed
				end := ps[2+w.Body.KnockbackTicks]
				if got := end.X - hit.X; got != -approach*shove {
					t.Errorf("approach %d: the shove moved the player %d, want %d away from the monster", approach, got, -approach*shove)
				}
				if shove > w.Body.Width {
					t.Errorf("the shove is %d, longer than the player is wide; want a short shove", shove)
				}
				if ps[landTick].X != end.X {
					t.Errorf("approach %d: with neutral input the player drifted from %d to %d after the shove", approach, end.X, ps[landTick].X)
				}
			}
			land[steer] = ps[landTick].X
		}
		if !(land[-1] < land[0] && land[0] < land[1]) {
			t.Errorf("approach %d: landings steering left, neutral, right are %d, %d, %d; want each shifted toward the input",
				approach, land[-1], land[0], land[1])
		}
	}
}

// TestShoveRespectsWallsBoundsAndLedges shoves the player into a wall, into
// the map's side, and off a ledge.
func TestShoveRespectsWallsBoundsAndLedges(t *testing.T) {
	for _, tt := range []struct {
		name string
		rows []string
		// monster is the tough monster's center in pixels, and wall the
		// edge the player stops at.
		monster, wall int
	}{
		{"wall", []string{
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			"..............#.........................",
			".....S........#.........................",
			"########################################",
		}, 300, 240},
		{"map side", arenaRows, 60, 0},
	} {
		t.Run(tt.name, func(t *testing.T) {
			w := arena(t, tt.rows...)
			w.Player.X = px(tt.monster) - px(40)
			addMonster(t, w, level.KindTough, px(tt.monster))
			ps, _ := clippedJump(t, w, 1, -1)
			for tick, p := range ps {
				if p.X-w.Body.Width/2 < px(tt.wall) {
					t.Fatalf("tick %d: the player's left edge is at %d, past the %s at %d", tick, p.X-w.Body.Width/2, tt.name, px(tt.wall))
				}
			}
			if got, want := ps[len(ps)-1].X, px(tt.wall)+w.Body.Width/2; got != want {
				t.Errorf("landed at %d, want against the %s at %d", got, tt.name, want)
			}
		})
	}
	t.Run("ledge", func(t *testing.T) {
		w := arena(t,
			"........................................",
			"........................................",
			"........................................",
			"........................................",
			"........................................",
			"........................................",
			"..........S.............................",
			"..........##############################",
			"........................................",
			"........................................",
			"########################################",
		)
		// The player stands with their left side over the ledge at x 160,
		// and an ordinary monster overlaps their right side.
		w.Player.X = px(166)
		top := w.Player.Y
		addMonster(t, w, level.KindOrdinary, px(166+20))
		w.Step(Command{})
		if w.Hits != 1 || w.Player.KnockbackDir != -1 {
			t.Fatalf("hits %d, shove %d; want a hit shoving left", w.Hits, w.Player.KnockbackDir)
		}
		fell := false
		for range 120 {
			w.Step(Command{})
			fell = fell || !w.Player.Grounded
			if w.Stuck() {
				t.Fatalf("the player is inside terrain at %+v", w.Player)
			}
		}
		if !fell || !w.Player.Grounded || w.Player.Y != top+px(48) {
			t.Errorf("after the shove the player is %+v, fell %v; want fallen off the ledge onto the floor 48 pixels down", w.Player, fell)
		}
	})
}

// TestOneHitFromSimultaneousOverlaps overlaps two monsters at once: the first
// in map order hits, the second does nothing until the protection ends.
func TestOneHitFromSimultaneousOverlaps(t *testing.T) {
	w := arena(t)
	w.Player.X = px(200)
	first := addMonster(t, w, level.KindOrdinary, px(215))
	addMonster(t, w, level.KindTough, px(180))
	w.Step(Command{})
	if w.Hits != 1 || w.HitBy != first || w.Player.HP != w.Body.MaxHP-configuredDamage(t, level.KindOrdinary) {
		t.Fatalf("hits %d by %d, HP %d; want one hit by the first monster, %d, costing its damage", w.Hits, w.HitBy, w.Player.HP, first)
	}
	if w.Player.KnockbackDir != -1 {
		t.Errorf("shoved %d, want -1, away from the monster that hit", w.Player.KnockbackDir)
	}
	// The shove leaves the player inside the tough monster. It hits once the
	// protection ends, and not before.
	for tick := 2; tick <= w.Body.Protection; tick++ {
		w.Step(Command{})
		if w.Hits != 1 {
			t.Fatalf("tick %d: hit again while protected", tick)
		}
	}
	w.Step(Command{})
	if w.Hits != 2 || w.HitBy != 1 {
		t.Errorf("tick %d: hits %d by %d; want the tough monster's hit as the protection ends", w.Body.Protection+1, w.Hits, w.HitBy)
	}
}

// TestEqualCentersShoveTheWayTheMonsterFaces checks the tie-break of a shove
// when the player's and the monster's centers line up.
func TestEqualCentersShoveTheWayTheMonsterFaces(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := arena(t)
		w.Player.X = px(300)
		i := addMonster(t, w, level.KindOrdinary, px(300))
		w.Monsters[i].Dir = dir
		w.Step(Command{})
		if w.Hits != 1 || w.Player.KnockbackDir != dir {
			t.Errorf("monster facing %d: hits %d, shove %d; want one hit shoving %d", dir, w.Hits, w.Player.KnockbackDir, dir)
		}
	}
}

// TestSecondMonsterDuringRecoveryCostsNothing clips one monster in a jump,
// holds on through a second monster during the protection, lands, and moves
// clear having taken one hit.
func TestSecondMonsterDuringRecoveryCostsNothing(t *testing.T) {
	w := arena(t)
	a := addMonster(t, w, level.KindOrdinary, px(300))
	b := addMonster(t, w, level.KindOrdinary, px(345))
	w.Player.X = px(300) - halfWidths(w, a) - px(3)
	touchedB, landed := false, 0
	for tick := 1; tick <= 240; tick++ {
		w.Step(Command{Move: 1, Jump: tick == 1})
		if tick == 2 && w.HitBy != a {
			t.Fatalf("tick 2 hit %d, want the clip on the first monster", w.HitBy)
		}
		pl, pt, pr, pb := w.Bounds()
		if ml, mt, mr, mb := w.Monsters[b].Bounds(); overlaps(pl, pt, pr, pb, ml, mt, mr, mb) {
			if w.Player.Protected == 0 {
				t.Fatalf("tick %d: overlapping the second monster after the protection ended", tick)
			}
			touchedB = true
			if w.Player.Knockback > 0 && w.Player.KnockbackDir != -1 {
				t.Fatalf("tick %d: the second monster shoved the player", tick)
			}
		}
		if landed == 0 && tick > 1 && w.Player.Grounded {
			landed = tick
		}
	}
	if !touchedB || landed == 0 {
		t.Fatalf("touched the second monster %v, landed on tick %d; want both", touchedB, landed)
	}
	if _, ok := w.Touching(); ok || w.Hits != 1 || w.Player.HP != w.Body.MaxHP-configuredDamage(t, level.KindOrdinary) {
		t.Errorf("after moving on: touching %v, hits %d, HP %d; want clear of both after one hit", ok, w.Hits, w.Player.HP)
	}
}

// TestSustainedOverlapHitsAgainAtExpiry pins the player against the map's
// side inside a monster, and checks ticks T+N-1, T+N, and T+N+1 after the
// first hit on tick T.
func TestSustainedOverlapHitsAgainAtExpiry(t *testing.T) {
	w := arena(t)
	x := w.Body.Width / 2
	w.Player.X = x
	addMonster(t, w, level.KindTough, x+px(18))
	dmg, n, kb := configuredDamage(t, level.KindTough), w.Body.Protection, w.Body.KnockbackTicks
	w.Step(Command{}) // Tick T.
	if w.Hits != 1 || w.Player.HP != w.Body.MaxHP-dmg {
		t.Fatalf("tick T: hits %d, HP %d; want the first hit", w.Hits, w.Player.HP)
	}
	for k := 1; k < n; k++ {
		w.Step(Command{})
		p := w.Player
		if w.Hits != 1 || p.HP != w.Body.MaxHP-dmg || p.Protected != n-k || p.Knockback != max(0, kb-k) {
			t.Fatalf("tick T+%d: hits %d, HP %d, protected %d, knockback %d; want 1, %d, %d, %d",
				k, w.Hits, p.HP, p.Protected, p.Knockback, w.Body.MaxHP-dmg, n-k, max(0, kb-k))
		}
		if p.X != x {
			t.Fatalf("tick T+%d: the shove moved the player to %d, through the map's side", k, p.X)
		}
	}
	if w.Player.Protected != 1 {
		t.Fatalf("tick T+N-1: protected %d, want 1", w.Player.Protected)
	}
	w.Step(Command{}) // Tick T+N.
	if p := w.Player; w.Hits != 2 || p.HP != w.Body.MaxHP-2*dmg || p.Knockback != kb || p.KnockbackDir != -1 || p.Protected != n {
		t.Fatalf("tick T+N: hits %d, HP %d, knockback %d dir %d, protected %d; want the second hit and shove",
			w.Hits, p.HP, p.Knockback, p.KnockbackDir, p.Protected)
	}
	w.Step(Command{}) // Tick T+N+1.
	if p := w.Player; w.Hits != 2 || p.HP != w.Body.MaxHP-2*dmg || p.Protected != n-1 || p.Knockback != kb-1 {
		t.Errorf("tick T+N+1: hits %d, HP %d, protected %d, knockback %d; want no further hit", w.Hits, p.HP, p.Protected, p.Knockback)
	}
}

// TestLethalHitReturnsToTheSpawn checks the hit that takes the last of the
// player's health, and the tick after it.
func TestLethalHitReturnsToTheSpawn(t *testing.T) {
	w := arena(t)
	sx, sy := w.SpawnPoint()
	w.Player.X = px(300)
	i := addMonster(t, w, level.KindOrdinary, px(310))
	w.Player.HP = configuredDamage(t, level.KindOrdinary)
	before := w.Monsters[i]
	for tick := 1; tick <= 2; tick++ {
		w.Step(Command{})
		p := w.Player
		if w.Defeats != 1 || w.Hits != 1 || p.HP != w.Body.MaxHP || p.X != sx || p.Y != sy || !p.Grounded ||
			p.VY != 0 || p.Knockback != 0 || p.Protected != w.Body.Protection-(tick-1) {
			t.Errorf("tick %d: defeats %d, hits %d, player %+v; want back at the spawn (%d, %d) with full health and no shove",
				tick, w.Defeats, w.Hits, p, sx, sy)
		}
	}
	if w.Monsters[i] != before {
		t.Errorf("the monster changed from %+v to %+v", before, w.Monsters[i])
	}
}

// TestFallingOffTheMapKeepsHealth checks that only a defeat restores health.
func TestFallingOffTheMapKeepsHealth(t *testing.T) {
	w := worldOn(t, edited(t, false, 12, 15, 18, 22))
	w.Monsters = nil
	w.Player.HP = 35
	for range 300 {
		w.Step(Command{Move: 1})
		if w.Respawns > 0 {
			break
		}
	}
	if w.Respawns != 1 || w.Player.HP != 35 || w.Defeats != 0 {
		t.Errorf("respawns %d, HP %d, defeats %d; want one fall that keeps HP 35", w.Respawns, w.Player.HP, w.Defeats)
	}
}

// TestContactLeavesPatrolsUnchanged runs the expedition twice, once walking
// into its monsters and once standing still, and checks the monsters roam the
// same.
func TestContactLeavesPatrolsUnchanged(t *testing.T) {
	walk, still := newWorld(t), newWorld(t)
	for tick := 1; tick <= 600; tick++ {
		walk.Step(Command{Move: 1})
		still.Step(Command{})
		for i := range walk.Monsters {
			if walk.Monsters[i] != still.Monsters[i] {
				t.Fatalf("tick %d: monster %d is %+v after contact, %+v without", tick, walk.Monsters[i].Marker.ID, walk.Monsters[i], still.Monsters[i])
			}
		}
	}
	if walk.Hits == 0 {
		t.Error("the walk never touched a monster")
	}
}

// TestEdgeOnlyContactIsIgnored checks that bodies touching along an edge or at
// a corner don't hit.
func TestEdgeOnlyContactIsIgnored(t *testing.T) {
	if overlaps(0, 0, 10, 10, 10, 0, 20, 10) || overlaps(0, 0, 10, 10, 0, 10, 10, 20) || overlaps(0, 0, 10, 10, 10, 10, 20, 20) {
		t.Error("an edge or a corner counts as an overlap")
	}
	if !overlaps(0, 0, 10, 10, 9, 9, 20, 20) {
		t.Error("a one-unit overlap doesn't count")
	}
	w := arena(t)
	i := addMonster(t, w, level.KindOrdinary, px(300))
	m := &w.Monsters[i]
	for _, pos := range []struct{ x, y int }{
		{m.X - halfWidths(w, i), w.Player.Y},              // side by side, left
		{m.X + halfWidths(w, i), w.Player.Y},              // side by side, right
		{m.X, m.Y - m.Body.Height},                        // standing on its top
		{m.X + halfWidths(w, i), m.Y - m.Body.Height},     // corner to corner
		{m.X - halfWidths(w, i) + 1, m.Y - m.Body.Height}, // on its top edge
	} {
		w.Player.X, w.Player.Y = pos.x, pos.y
		if j, ok := w.Touching(); ok {
			t.Errorf("player at (%d, %d) touches monster %d with no overlap", pos.x, pos.y, j)
		}
	}
}

// TestCrossingAllowsKnockback walks the shipped expedition both ways: the
// monsters hit and shove the player on the way, and the crossing still
// passes.
func TestCrossingAllowsKnockback(t *testing.T) {
	w := newWorld(t)
	if err := w.Cross(ExpeditionLegs, LegTicks); err != nil {
		t.Fatal(err)
	}
	if w.Hits == 0 || w.Defeats != 0 || w.Player.HP <= 0 {
		t.Errorf("the crossing took %d hits, %d defeats, ending at HP %d; want shoves without a defeat", w.Hits, w.Defeats, w.Player.HP)
	}
}

// TestCrossingRejectsADefeat makes ordinary monsters lethal in one hit, so the
// outward walk ends back at the spawn.
func TestCrossingRejectsADefeat(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	tu.Monsters.Ordinary.ContactDamage = tu.Player.MaxHP
	w := New(tu, expedition(t))
	err = w.Cross(ExpeditionLegs, LegTicks)
	var le *LegError
	if !errors.As(err, &le) || le.Leg != ExpeditionLegs[0] || !strings.Contains(le.Reason, "lost all their health") {
		t.Errorf("Cross returned %v, want the outward leg stopped by a defeat", err)
	}
}

// TestExplainedDisplacement checks the crossing's bound on a tick's movement:
// a shove going on allows a walk plus a shove, and nothing allows more.
func TestExplainedDisplacement(t *testing.T) {
	w := newWorld(t)
	b := w.Body
	last := Player{X: px(200), Y: px(288), Grounded: true}
	shoved := last
	shoved.Knockback, shoved.KnockbackDir = 3, 1
	moved := func(from Player, dx int) Player {
		p := from
		p.X += dx
		return p
	}
	for _, tt := range []struct {
		name     string
		from, to Player
		want     bool
	}{
		{"a walk", last, moved(last, b.WalkSpeed), true},
		{"more than a walk without a shove", last, moved(last, b.WalkSpeed+1), false},
		{"a shove without a walk", shoved, moved(shoved, b.KnockbackSpeed), true},
		{"a walk with a shove", shoved, moved(shoved, b.WalkSpeed+b.KnockbackSpeed), true},
		{"more than a walk and a shove", shoved, moved(shoved, -(b.WalkSpeed + b.KnockbackSpeed + 1)), false},
		{"a jump back to the spawn", shoved, moved(shoved, -px(64)), false},
	} {
		if got := w.Explained(tt.from, tt.to); got != tt.want {
			t.Errorf("%s: Explained is %v, want %v", tt.name, got, tt.want)
		}
	}
}

// Scenario timing for scenarios/contact-clip.json, which replays the same
// clip three times with a restart between: neutral, steering left, and
// steering right. Each time, after resting clipRest ticks, the player holds
// right and taps jump on walk tick clipJump, clips the yard's first monster
// on walk tick clipHit, then holds the steer from the next tick until walk
// tick clipSettled.
const (
	clipRest    = 30
	clipJump    = 56
	clipHit     = 94
	clipSettled = 140
)

// replayClip replays one run of the contact-clip scenario with steer after the hit and
// returns the player after each walk tick, index 0 being the start of the
// walk.
func replayClip(t *testing.T, steer int) (w *World, ps []Player) {
	t.Helper()
	w = newWorld(t)
	for range clipRest {
		w.Step(Command{})
	}
	ps = []Player{w.Player}
	for tick := 1; tick <= clipSettled; tick++ {
		c := Command{Move: 1, Jump: tick == clipJump}
		if tick > clipHit {
			c = Command{Move: steer}
		}
		w.Step(c)
		ps = append(ps, w.Player)
		if tick == clipHit && (w.HitBy != 0 || w.Hits != 1) {
			t.Fatalf("steer %d: walk tick %d: %d hits, the last by %d; want the yard's first monster's hit", steer, tick, w.Hits, w.HitBy)
		}
	}
	return w, ps
}

// TestContactClipScenarioTiming checks the ticks each run of the contact-clip
// scenario snapshots: before the clip, on it, after the shove, and settled.
func TestContactClipScenarioTiming(t *testing.T) {
	settled := map[int]int{}
	for _, steer := range []int{-1, 0, 1} {
		w, ps := replayClip(t, steer)
		before, hit := ps[clipHit-1], ps[clipHit]
		if before.HP != w.Body.MaxHP || before.Protected != 0 {
			t.Errorf("steer %d: before the clip HP %d, protected %d; want full and unprotected", steer, before.HP, before.Protected)
		}
		if hit.Grounded || hit.HP != w.Body.MaxHP-configuredDamage(t, level.KindOrdinary) || hit.KnockbackDir != -1 {
			t.Errorf("steer %d: the clip is %+v; want midair, costing the ordinary damage, shoving left", steer, hit)
		}
		end := ps[clipSettled]
		if !end.Grounded || w.Hits != 1 || end.Protected == 0 {
			t.Errorf("steer %d: settled %+v with %d hits; want on the ground, still protected, after one hit", steer, end, w.Hits)
		}
		settled[steer] = end.X
		if steer == 0 && end.X >= hit.X {
			t.Errorf("neutral: settled at %d, want left of the clip at %d", end.X, hit.X)
		}
	}
	if !(settled[-1] < settled[0] && settled[0] < settled[1]) {
		t.Errorf("settled left, neutral, right at %d, %d, %d; want each shifted toward the input", settled[-1], settled[0], settled[1])
	}
}
