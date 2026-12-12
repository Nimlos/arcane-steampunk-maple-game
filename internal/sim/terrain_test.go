package sim

import (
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

// TestExpeditionScenarioTiming replays scenarios/expedition-crossing.json: it
// rests 30 ticks, holds right, and taps jump on ticks 104 and 199 of the walk.
// The snapshots fall on walk ticks 270 (on the pipe) and 490 (at the spring).
func TestExpeditionScenarioTiming(t *testing.T) {
	w := newWorld(t)
	for range 30 {
		w.Step(Command{})
	}
	feet := func() level.Point { return level.Point{X: w.Player.X / Unit, Y: w.Player.Y / Unit} }
	for tick := 1; tick <= 490; tick++ {
		w.Step(Command{Move: 1, Jump: tick == 104 || tick == 199})
		switch tick {
		case 103:
			if want := (level.Point{X: 340, Y: 288}); feet() != want {
				t.Errorf("tick %d: feet at %+v, want %+v against the crates", tick, feet(), want)
			}
		case 198:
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
