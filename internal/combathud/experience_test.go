package combathud

import (
	"image"
	"image/draw"
	"math"
	"testing"
)

func TestExperience(t *testing.T) {
	for _, tt := range []struct {
		current, threshold, filled, percent int
	}{
		{0, 30, 0, 0},
		{-1, 30, 0, 0},
		{1, 0, 0, 0},
		{1, -1, 0, 0},
		{10, 30, 94, 33},
		{20, 30, 188, 67},
		{30, 30, 282, 100},
		{31, 30, 282, 100},
		{1, 4, 71, 25},
		{1, 8, 35, 13},
		{1, math.MaxInt, 1, 1},
		{math.MaxInt / 8, math.MaxInt, 35, 12},
		{math.MaxInt - 1, math.MaxInt, 281, 99},
		{math.MaxInt, math.MaxInt, 282, 100},
	} {
		w, pct := Experience(tt.current, tt.threshold)
		if w != tt.filled || pct != tt.percent {
			t.Errorf("%d/%d got %d pixels and %d%%, want %d and %d%%", tt.current, tt.threshold, w, pct, tt.filled, tt.percent)
		}
	}
}

func TestExperienceStrip(t *testing.T) {
	sheet := ExperienceStrip()
	if sheet != ExperienceStrip() || sheet.Bounds() != image.Rect(0, 0, 282, 15) {
		t.Fatal("expected a single cached 282×15 sheet")
	}
	src := art().console
	// Reassemble the approved 67% study, including the moving glint.
	w, pct := Experience(67, 100)
	if w != 189 || pct != 67 {
		t.Fatalf("study fill is %d pixels, %d%%", w, pct)
	}
	dst := image.NewRGBA(image.Rect(0, 0, 282, 5))
	draw.Draw(dst, dst.Rect, sheet, image.Pt(0, 5), draw.Src)
	draw.Draw(dst, image.Rect(0, 0, w, 5), sheet, image.Point{}, draw.Src)
	draw.Draw(dst, image.Rect(w-2, 0, w, 5), sheet, image.Pt(0, 10), draw.Src)
	for y := range 5 {
		for x := range 282 {
			if dst.RGBAAt(x, y) != src.RGBAAt(180+x, 351+y) {
				t.Fatalf("study mismatch at (%d,%d)", 180+x, 351+y)
			}
			empty := src.RGBAAt(460, 353)
			if (x == 0 || x == 281) && (y == 0 || y == 4) {
				empty = src.RGBAAt(461, 351)
			}
			if sheet.RGBAAt(x, y+5) != empty {
				t.Fatalf("empty track mismatch at (%d,%d)", x, y)
			}
			if sheet.RGBAAt(x, y) == src.RGBAAt(367, 351) {
				t.Fatalf("fixed glint leaked into full track at (%d,%d)", x, y)
			}
		}
	}
	for x := range 282 {
		tick := sheet.RGBAAt(x, 3) == src.RGBAAt(188, 354)
		if tick != (x%12 == 8) {
			t.Errorf("missing or misplaced tick at x=%d", x)
		}
	}
}
