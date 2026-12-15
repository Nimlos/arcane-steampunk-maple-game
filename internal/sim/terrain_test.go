package sim

import (
	"errors"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// gridMap builds a map of 16-pixel tiles from rows of text: '#' is solid, 'S'
// puts the spawn at the bottom center of its cell, and anything else is air.
func gridMap(t *testing.T, rows ...string) *level.Map {
	t.Helper()
	m := &level.Map{File: "grid", TileSize: 16, W: len(rows[0]), H: len(rows)}
	for ty, row := range rows {
		if len(row) != m.W {
			t.Fatalf("row %d is %d wide, want %d", ty, len(row), m.W)
		}
		for tx, c := range row {
			m.Solid = append(m.Solid, c == '#')
			if c == 'S' {
				m.Spawn = level.Point{X: tx*16 + 8, Y: (ty + 1) * 16}
			}
		}
	}
	return m
}

func gridWorld(t *testing.T, rows ...string) *World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tu, gridMap(t, rows...))
}

func TestPlayerStartsAtTheMapSpawn(t *testing.T) {
	w := newWorld(t)
	if w.Player.X != 136*Unit || w.Player.Y != 288*Unit || !w.Player.Grounded {
		t.Errorf("player starts at (%d, %d) grounded %v, want (%d, %d) on the ground",
			w.Player.X, w.Player.Y, w.Player.Grounded, 136*Unit, 288*Unit)
	}
}

func TestWalkingOffALedgeFallsAndLands(t *testing.T) {
	w := gridWorld(t,
		"#..........#",
		"#..........#",
		"#..........#",
		"#..........#",
		"#.S...#....#",
		"#######....#",
		"#..........#",
		"############",
	)
	for range 200 {
		w.Step(Command{Move: 1})
	}
	// The wall at column 6 stands in rows 4 and 5 only, so the player cannot
	// pass it on the upper floor.
	if w.Player.X != 6*16*Unit-w.Body.Width/2 {
		t.Fatalf("the player is at x %d, want stopped by the wall", w.Player.X)
	}
	w = gridWorld(t,
		"#..........#",
		"#..........#",
		"#..........#",
		"#..........#",
		"#.S........#",
		"#######....#",
		"#..........#",
		"#..........#",
		"############",
	)
	fell := false
	for range 200 {
		w.Step(Command{Move: 1})
		fell = fell || !w.Player.Grounded
	}
	if !fell {
		t.Fatal("the player never left the ledge")
	}
	if !w.Player.Grounded || w.Player.Y != 8*16*Unit {
		t.Errorf("the player is at y %d grounded %v, want on the lower floor at %d", w.Player.Y, w.Player.Grounded, 8*16*Unit)
	}
}

func TestJumpBumpsTheCeiling(t *testing.T) {
	w := gridWorld(t,
		"#####",
		"#...#",
		"#...#",
		"#...#",
		"#.S.#",
		"#####",
	)
	w.Step(Command{Jump: true})
	top := w.Player.Y - w.Body.Height
	for range 60 {
		w.Step(Command{})
		top = min(top, w.Player.Y-w.Body.Height)
	}
	if top != 16*Unit {
		t.Errorf("the player's head rose to %d, want stopped by the ceiling at %d", top, 16*Unit)
	}
	if !w.Player.Grounded || w.Player.Y != 5*16*Unit {
		t.Errorf("the player did not land back on the floor")
	}
}

func TestFallingOffTheMapRespawns(t *testing.T) {
	w := gridWorld(t,
		"#.......#",
		"#.......#",
		"#.......#",
		"#.S.....#",
		"####....#",
	)
	for tick := 1; tick <= 300 && w.Respawns == 0; tick++ {
		w.Step(Command{Move: 1})
	}
	if w.Respawns != 1 {
		t.Fatal("the player never fell off the map")
	}
	x, y := w.SpawnPoint()
	if w.Player.X != x || w.Player.Y != y || !w.Player.Grounded || w.Player.VY != 0 {
		t.Errorf("after the fall the player is %+v, want standing at the spawn (%d, %d)", w.Player, x, y)
	}
}

// TestExpeditionCanBeCrossed walks the expedition map from the spawn in the
// yard, onto the old pipe over the ravine, and down into the spring, jumping
// whenever terrain blocks the way.
func TestExpeditionCanBeCrossed(t *testing.T) {
	w := newWorld(t)
	pipe, _ := w.Map.Area(level.AreaPipe)
	spring, _ := w.Map.Area(level.AreaSpring)
	onPipe := false
	jump := false
	for tick := 1; tick <= 1200; tick++ {
		x := w.Player.X
		w.Step(Command{Move: 1, Jump: jump})
		jump = !jump && w.Player.Grounded && w.Player.X == x
		feet := level.Point{X: w.Player.X / Unit, Y: w.Player.Y / Unit}
		if w.Player.Grounded && pipe.Rect.Contains(feet) && feet.Y == 256 {
			onPipe = true
		}
		if w.Player.Grounded && spring.Rect.Contains(feet) && feet.Y == 288 {
			if !onPipe {
				t.Fatal("reached the spring without walking the pipe")
			}
			if w.Respawns != 0 {
				t.Fatal("fell off the map on the way")
			}
			return
		}
	}
	t.Fatalf("never reached the spring; the player is at %+v", w.Player)
}

// TestExpeditionScenarioTiming keeps its own walk across the expedition, with
// no attack and no skill choice: it rests 30 ticks, holds right, and taps jump
// on ticks 113 and 217 of the walk. The yard's first monster hits the player on
// walk tick 92, and its shove slows the walk to the crates. It checks that the
// player stands on the pipe on walk tick 270 and at the spring on walk tick
// 490. No scenario replays this walk any more: card #3's crossing scenario was
// retired, and scenarios/skill-sweep-spring.json crosses the same map with its
// own timing, after the level-1 fights in the yard.
func TestExpeditionScenarioTiming(t *testing.T) {
	w := newWorld(t)
	for range 30 {
		w.Step(Command{})
	}
	feet := func() level.Point { return level.Point{X: w.Player.X / Unit, Y: w.Player.Y / Unit} }
	for tick := 1; tick <= 490; tick++ {
		w.Step(Command{Move: 1, Jump: tick == 113 || tick == 217})
		switch tick {
		case 112:
			if want := (level.Point{X: 340, Y: 288}); feet() != want {
				t.Errorf("tick %d: feet at %+v, want %+v against the crates", tick, feet(), want)
			}
		case 216:
			if want := (level.Point{X: 516, Y: 288}); feet() != want {
				t.Errorf("tick %d: feet at %+v, want %+v against the pipe's support", tick, feet(), want)
			}
		case 270:
			pipe, _ := w.Map.Area(level.AreaPipe)
			if !w.Player.Grounded || feet().Y != 256 || !pipe.Rect.Contains(feet()) {
				t.Errorf("tick %d: feet at %+v, want standing on the pipe", tick, feet())
			}
		case 490:
			spring, _ := w.Map.Area(level.AreaSpring)
			if !w.Player.Grounded || feet().Y != 288 || !spring.Rect.Contains(feet()) {
				t.Errorf("tick %d: feet at %+v, want standing at the spring", tick, feet())
			}
		}
	}
	if w.Respawns != 0 {
		t.Error("the player fell off the map")
	}
}

// TestStuckWhenTheBodyOverlapsTerrain checks Stuck, which gamelint uses to
// find a spawn without room for the player's body.
func TestStuckWhenTheBodyOverlapsTerrain(t *testing.T) {
	tests := []struct {
		name string
		rows []string
		want bool
	}{
		{"open", []string{"....", "....", "....", ".S..", "####"}, false},
		{"low ceiling", []string{"....", ".#..", "....", ".S..", "####"}, true},
		{"through the side wall", []string{"....", "....", "....", "S...", "####"}, true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := gridWorld(t, tt.rows...).Stuck(); got != tt.want {
				t.Errorf("Stuck is %v, want %v", got, tt.want)
			}
		})
	}
	if newWorld(t).Stuck() {
		t.Error("the player is stuck at the expedition's spawn")
	}
}

// TestOverlapNamesTheBlockingTile checks that Overlap names the first tile,
// from the top and the left, that the body at the spawn overlaps, and that
// Bounds gives the body's edges.
func TestOverlapNamesTheBlockingTile(t *testing.T) {
	tests := []struct {
		name   string
		rows   []string
		tx, ty int
		ok     bool
	}{
		{"open", []string{"....", "....", "....", ".S..", "####"}, 0, 0, false},
		{"low ceiling", []string{"....", ".#..", "....", ".S..", "####"}, 1, 1, true},
		{"two tiles, the higher first", []string{"....", "..#.", "#...", ".S..", "####"}, 2, 1, true},
		{"left side wall", []string{"....", "....", "....", "S...", "####"}, -1, 1, true},
		{"right side wall", []string{"....", "....", "....", "...S", "####"}, 4, 1, true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			tx, ty, ok := gridWorld(t, tt.rows...).Overlap()
			if tx != tt.tx || ty != tt.ty || ok != tt.ok {
				t.Errorf("Overlap is (%d, %d, %v), want (%d, %d, %v)", tx, ty, ok, tt.tx, tt.ty, tt.ok)
			}
		})
	}
	w := newWorld(t)
	l, top, r, b := w.Bounds()
	x, y := w.SpawnPoint()
	if l != x-w.Body.Width/2 || r != x+w.Body.Width/2 || top != y-w.Body.Height || b != y {
		t.Errorf("Bounds is (%d, %d, %d, %d) for a body at (%d, %d)", l, top, r, b, x, y)
	}
}

// edited returns a copy of the expedition map with the tiles in columns
// left to right of rows top to bottom set to solid.
func edited(t *testing.T, solid bool, left, right, top, bottom int) *level.Map {
	t.Helper()
	m := *expedition(t)
	m.Solid = append([]bool(nil), m.Solid...)
	for ty := top; ty <= bottom; ty++ {
		for tx := left; tx <= right; tx++ {
			m.Solid[ty*m.W+tx] = solid
		}
	}
	return &m
}

func worldOn(t *testing.T, m *level.Map) *World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tu, m)
}

// TestExpeditionCrossedBothWays drives the level-0 player, with the shipped
// tuning, from the spawn in the yard across the pipe to the spring and back
// in one world, and checks each arrival stands on the ground in its area.
func TestExpeditionCrossedBothWays(t *testing.T) {
	w := newWorld(t)
	for _, leg := range ExpeditionLegs {
		if err := w.Walk(leg, LegTicks); err != nil {
			t.Fatal(err)
		}
		to, _ := w.Map.Area(leg.To)
		if !w.Player.Grounded || !to.Rect.Contains(w.Player.Feet()) || !w.StandsIn(to) {
			t.Fatalf("after leg %s the player is %+v, want standing in the %s", leg, w.Player, leg.To)
		}
		if w.Respawns != 0 {
			t.Fatalf("after leg %s the player respawned %d times", leg, w.Respawns)
		}
	}
	if err := newWorld(t).Cross(ExpeditionLegs, LegTicks); err != nil {
		t.Errorf("Cross: %v", err)
	}
}

// TestCrossingReportsABlockedOutwardPath walls off the yard with terrain
// higher than a jump, so the outward leg never reaches the pipe.
func TestCrossingReportsABlockedOutwardPath(t *testing.T) {
	// Column 29 of the yard, from row 12 down to the floor: 96 pixels.
	w := worldOn(t, edited(t, true, 29, 29, 12, 17))
	err := w.Cross(ExpeditionLegs, LegTicks)
	var le *LegError
	if !errors.As(err, &le) {
		t.Fatalf("Cross returned %v, want a *LegError", err)
	}
	if le.Leg != ExpeditionLegs[0] || le.Tick != LegTicks || !strings.Contains(le.Reason, "never stood in the pipe") {
		t.Errorf("got %+v, want the outward leg timed out before the pipe", le)
	}
	// The walk stops mid-hop, with the player's right side against the wall.
	if feet := le.Last.Feet(); feet.X != 29*16-12 || feet.Y > 288 {
		t.Errorf("last position is %+v, want against the wall at x 452", feet)
	}
	if !strings.Contains(err.Error(), "leg yard to spring") || !strings.Contains(err.Error(), "feet at (452, ") {
		t.Errorf("message %q lacks the leg or the last position", err)
	}
}

// TestCrossingReportsAFailedReturn lowers the spring's floor three tiles and
// trims the pipe's right support to column 55, so it stands 80 pixels over
// the spring, higher than a 72-pixel jump: the outward leg drops into the
// spring, and the return can't climb back.
func TestCrossingReportsAFailedReturn(t *testing.T) {
	w := worldOn(t, edited(t, false, 56, 78, 16, 20))
	if err := w.Walk(ExpeditionLegs[0], LegTicks); err != nil {
		t.Fatalf("the outward leg failed: %v", err)
	}
	err := w.Walk(ExpeditionLegs[1], LegTicks)
	var le *LegError
	if !errors.As(err, &le) {
		t.Fatalf("Walk returned %v, want a *LegError", err)
	}
	if le.Leg != ExpeditionLegs[1] || !strings.Contains(le.Reason, "never stood in the pipe") {
		t.Errorf("got %+v, want the return leg stopped below the pipe", le)
	}
	if feet := le.Last.Feet(); feet.X != 56*16+12 || feet.Y > 336 {
		t.Errorf("last position is %+v, want against the support at x 908", feet)
	}
}

// TestCrossingReportsAFallOffTheMap opens a hole in the yard's floor, so the
// outward leg falls off the bottom of the map.
func TestCrossingReportsAFallOffTheMap(t *testing.T) {
	w := worldOn(t, edited(t, false, 12, 15, 18, 22))
	err := w.Cross(ExpeditionLegs, LegTicks)
	var le *LegError
	if !errors.As(err, &le) {
		t.Fatalf("Cross returned %v, want a *LegError", err)
	}
	if le.Leg != ExpeditionLegs[0] || !strings.Contains(le.Reason, "respawned") {
		t.Errorf("got %+v, want the outward leg stopped by a fall below the map", le)
	}
	if w.Respawns != 1 {
		t.Errorf("respawns are %d, want 1", w.Respawns)
	}
}

// TestCrossingRejectsAStartOutsideTheArea starts the return leg in the yard.
func TestCrossingRejectsAStartOutsideTheArea(t *testing.T) {
	w := newWorld(t)
	err := w.Walk(ExpeditionLegs[1], LegTicks)
	var le *LegError
	if !errors.As(err, &le) || le.Tick != 0 || !strings.Contains(le.Reason, "doesn't start standing in the spring") {
		t.Errorf("Walk returned %v, want a failure at tick 0", err)
	}
}
