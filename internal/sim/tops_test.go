package sim

import "testing"

// The first Orchard shelf translated up 96 pixels onto the arena floor.
func shelfWorld(t *testing.T) *World {
	t.Helper()
	w := arena(t)
	m := w.Map
	m.Tops = make([]bool, len(m.Solid))
	for x := 224; x < 352; x += m.TileSize {
		m.Tops[112/m.TileSize*m.W+x/m.TileSize] = true
	}
	return w
}

func TestOneWayLanding(t *testing.T) {
	for _, tc := range []struct {
		x, y, tick int
	}{
		{px(288), 112, 33}, // Jump through the middle.
		{px(212), 160, 41}, // Feet touch only the edges.
		{px(364), 160, 41},
		{px(212) + 1, 112, 33}, // One subpixel of overlap.
		{px(364) - 1, 112, 33},
	} {
		w := shelfWorld(t)
		w.Player.X = tc.x
		peak, _, tick := jump(t, w, 1, 0)
		if peak != 18480 || tick != tc.tick || w.Player.Y != px(tc.y) || w.Stuck() {
			t.Errorf("x=%d peak=%d tick=%d y=%d stuck=%v", tc.x, peak, tick, w.Player.Y, w.Stuck())
		}
	}
}

func TestOneWayWalkAcrossAndOff(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := shelfWorld(t)
		w.Player.X = px(288)
		jump(t, w, 1, 0)
		w.Step(Command{})
		for n := 1; n <= 31; n++ {
			w.Step(Command{Move: dir})
			if w.Player.X != px(288)+dir*n*w.Body.WalkSpeed || w.Player.Grounded != (n <= 30) {
				t.Fatalf("dir=%d step=%d x=%d grounded=%v", dir, n, w.Player.X, w.Player.Grounded)
			}
		}
		for range 30 {
			w.Step(Command{})
		}
		if w.Player.Y != px(160) || !w.Player.Grounded {
			t.Fatalf("dir=%d did not return to floor", dir)
		}
	}
}

func TestOneWayFallCrossesOnlyFromAbove(t *testing.T) {
	for _, tc := range []struct {
		y, speed, landing int
	}{
		{px(32), px(160), 112},     // Fast fall across two tops and the floor.
		{px(105), px(7), 112},      // Exact landing.
		{px(112) + 1, px(64), 128}, // Already beneath the upper shelf.
	} {
		w := shelfWorld(t)
		w.Map.Tops[8*w.Map.W+18] = true
		w.Player.X, w.Player.Y = px(288), tc.y
		w.Player.Grounded, w.Player.VY = false, tc.speed
		w.Step(Command{})
		if !w.Player.Grounded || w.Player.Y != px(tc.landing) || w.Player.VY != 0 {
			t.Errorf("start y=%d speed=%d landed at %d", tc.y, tc.speed, w.Player.Y)
		}
	}
}

func TestOneWayHasNoSides(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := shelfWorld(t)
		x := px(288 - 76*dir)
		w.Player.X, w.Player.Y = x, px(112)+1
		w.Player.Grounded = false
		w.Step(Command{Move: dir})
		if w.Player.X != x+dir*w.Body.WalkSpeed || w.Stuck() || w.Player.Grounded {
			t.Errorf("snagged shelf entering from direction %d", dir)
		}
	}
}

func TestOneWayJumpsBetweenShelves(t *testing.T) {
	w := shelfWorld(t)
	// Second shelf is 32 px away and 48 px higher.
	for col := 24; col < 32; col++ {
		w.Map.Tops[4*w.Map.W+col] = true
	}
	for _, tc := range []struct {
		dir, x, y, landing, tick int
	}{
		{1, 328, 112, 64, 33},
		{-1, 408, 64, 112, 47},
	} {
		w.place(px(tc.x), px(tc.y))
		_, _, tick := jump(t, w, 1, tc.dir)
		if tick != tc.tick || w.Player.Y != px(tc.landing) || w.Player.X != px(tc.x)+tc.dir*tick*w.Body.WalkSpeed {
			t.Errorf("dir=%d landed at (%d,%d) on tick %d", tc.dir, w.Player.X, w.Player.Y, tick)
		}
	}
}
