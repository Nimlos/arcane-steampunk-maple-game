package palm

import (
	"image"
	"testing"

	"arcanesteampunk/internal/tuning"
)

func TestPoseTiming(t *testing.T) {
	sheet, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if got := sheet.Bounds(); got != image.Rect(0, 0, 13*80, 52) {
		t.Fatalf("unexpected strip dimensions %v", got)
	}
	for _, sequence := range []struct {
		name string
		pose func(int) (image.Rectangle, image.Point)
		cels []int
	}{
		{"windup", Windup, []int{0, 0, 1, 2, 3, 4, 5, 6}},
		{"wave", Wave, []int{7, 8, 9, 9, 10, 10, 11, 11, 12, 12}},
	} {
		for tick, index := range sequence.cels {
			rect, offset := sequence.pose(tick)
			if rect != image.Rect(index*80, 0, (index+1)*80, 52) || offset != image.Pt(-2, -50) {
				t.Errorf("%s tick %d gave %v at %v, want cel %d at (-2,-50)", sequence.name, tick, rect, offset, index)
			}
		}
		for _, tick := range []int{-1, len(sequence.cels), 100} {
			if rect, _ := sequence.pose(tick); !rect.Empty() {
				t.Errorf("%s still draws at tick %d", sequence.name, tick)
			}
		}
	}
}

// Inspect the embedded pixels in foot coordinates. Blank cel margins do
// not count toward range, nor does the independent target flash.
func TestPulseReachesLowTargetsThenCollapses(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	sheet, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	reach := tune.Player.WidthPx/2 + tune.Skills.Sweep.ReachPx
	box := image.Rect(0, -tune.Player.HeightPx, reach, 0)
	previous := make([]int, box.Dy())
	var prevAlpha int
	for age := range 10 {
		rect, offset := Wave(age)
		if age == 0 {
			// A facing Dewclaw one pixel inside the sweep presents a
			// low claw here in hurt cell 16 (38 when mirrored).
			tip := rect.Min.Add(image.Pt(reach-1, -2).Sub(offset))
			if _, _, _, a := sheet.At(tip.X, tip.Y).RGBA(); a != 0xffff {
				t.Error("impact misses the low claw at the last reachable column")
			}
		}
		var ink image.Rectangle
		edge, alpha := 0, 0
		for q := range rect.Dy() {
			y := offset.Y + q
			end := 0
			for p := range rect.Dx() {
				_, _, _, a := sheet.At(rect.Min.X+p, rect.Min.Y+q).RGBA()
				if a == 0 {
					continue
				}
				x := offset.X + p
				end = x + 1
				ink = ink.Union(image.Rect(x, y, x+1, y+1))
				alpha += int(a)
				if x == reach-1 && y >= -tune.Monsters.Ordinary.HeightPx && a == 0xffff {
					edge++
				}
			}
			if y >= box.Min.Y && y < box.Max.Y {
				row := y - box.Min.Y
				if age > 0 && end > previous[row] {
					t.Errorf("age %d, y=%d advanced from %d to %d", age, y, previous[row], end)
				}
				previous[row] = end
			}
		}
		if age == 0 && (ink != box || edge == 0) {
			t.Fatalf("impact covers %v, want %v with a visible rim at Dewclaw height", ink, box)
		}
		if ink.Empty() || !ink.In(box) {
			t.Errorf("age %d painted %v, want visible wisps inside %v", age, ink, box)
		}
		if age > 0 && (alpha > prevAlpha || edge != 0) {
			t.Errorf("age %d changed summed alpha %d to %d with %d opaque pixels at the low edge", age, prevAlpha, alpha, edge)
		}
		prevAlpha = alpha
	}
}
