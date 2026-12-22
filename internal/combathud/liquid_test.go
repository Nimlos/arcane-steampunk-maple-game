package combathud

import (
	"image"
	"image/color"
	"math"
	"testing"
)

func TestLiquidSheet(t *testing.T) {
	sheet := LiquidSheet()
	if sheet != LiquidSheet() || sheet.Rect.Dx() > 2048 || sheet.Rect.Dy() > 2048 {
		t.Fatal("expected a single cached sheet fitting a 2048×2048 texture")
	}
	console := OverlayArt().Console
	for _, g := range []struct {
		x, sample int
		mana      bool
		full      uint32
	}{
		{48, 43, false, 0xbf042a}, // y=297
		{592, 35, true, 0x4c21c3}, // y=305
	} {
		study := LiquidCell(g.sample, 58, g.mana)
		empty := LiquidCell(0, 1, false) // Both empty globes must show the same neutral glass.
		prev := -1
		for i := 0; i <= liquidSteps; i++ {
			cell := LiquidCell(i, liquidSteps, g.mana)
			if !cell.In(sheet.Bounds()) || cell.Size() != image.Pt(57, 57) {
				t.Fatalf("invalid cell %v", cell)
			}
			changed := 0
			for y := range 57 {
				for x := range 57 {
					u, v := x-28, y-28
					c := sheet.RGBAAt(cell.Min.X+x, cell.Min.Y+y)
					if u*u+v*v >= 29*29 {
						if c != (color.RGBA{}) {
							t.Fatalf("cell %v covers the bezel at %d,%d", cell, u, v)
						}
						continue
					}
					if c.A != 255 {
						t.Fatalf("cell %v leaks the painted fill at %d,%d", cell, u, v)
					}
					// All heights retain the gem tip and window reflection.
					gem := v == 27 && u == 0 || v == 28 && u >= -1 && u <= 1
					if cell == study || gem || u == -16 && v == -20 {
						if c != console.RGBAAt(g.x+u, 311+v) {
							t.Fatalf("cell %v differs from study at %d,%d", cell, g.x+u, 311+v)
						}
					}
					if c != sheet.RGBAAt(empty.Min.X+x, empty.Min.Y+y) {
						changed++
					}
				}
			}
			if i == 0 && changed != 0 {
				t.Fatalf("drained globe at %d retains %d tinted pixels", g.x, changed)
			}
			if changed <= prev {
				t.Fatalf("cell %v stopped filling at %d pixels after %d", cell, changed, prev)
			}
			prev = changed
		}
		full := LiquidCell(1, 1, g.mana)
		if sheet.RGBAAt(empty.Min.X+28, empty.Min.Y+48) != color.RGBA(rgb(0x252047)) ||
			sheet.RGBAAt(full.Min.X+28, full.Min.Y+28) != color.RGBA(rgb(g.full)) {
			t.Fatalf("globe at %d does not drain or refill", g.x)
		}
	}
}

func TestLiquidCell(t *testing.T) {
	for _, tt := range []struct{ current, maximum, step int }{
		{-1, 100, 0}, {1, 0, 0}, {1, -1, 0}, {0, 80, 0},
		{50, 100, 28}, {74, 80, 52}, {81, 80, 56},
		{1, math.MaxInt, 1}, {math.MaxInt - 1, math.MaxInt, 55},
		{math.MaxInt, math.MaxInt, 56},
	} {
		for _, mana := range []bool{false, true} {
			got := LiquidCell(tt.current, tt.maximum, mana)
			if got != LiquidCell(tt.step, 56, mana) {
				t.Errorf("mana=%t %d/%d selected %v, want step %d", mana, tt.current, tt.maximum, got, tt.step)
			}
		}
	}
}
