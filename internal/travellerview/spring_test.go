package travellerview

import (
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

// Cover every pixel of travel, including samples that fall between ticks
// at the usual 2.5 px/tick. The toe stays fixed as the heel peels away.
func TestSpringContacts(t *testing.T) {
	img, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	for _, clip := range []struct{ first, n int }{
		{springRun, runStridePx}, {springLaunch, 18}, {springRecover, 18}, {springTurn, 3 * runStridePx},
	} {
		for i := range clip.n {
			cell := clip.first + i
			r := StudyRect(cell)
			last, toe := -1, -1
			for y := range r.Dy() {
				for x := range r.Dx() {
					if _, _, _, a := img.At(r.Min.X+x, r.Min.Y+y).RGBA(); a != 0 {
						last = y
						if y == travellerframes.AnchorY-1 {
							toe = x
						}
					}
				}
			}
			step := i % (runStridePx / 2)
			want := -1
			if step < supportPx {
				want = 44 - step
			}
			if toe != want || last < 0 || last >= travellerframes.AnchorY {
				t.Errorf("cell %d: bottom y%d, toe x%d, want x%d", cell, last, toe, want)
			}
		}
	}
}

func TestSpringRunJoins(t *testing.T) {
	r := newRig(t, mapOf(floor))
	check := func(start int) {
		t.Helper()
		want := single("study", start+r.a.stridePixel())
		if got := r.a.Body(Spring); got != want {
			t.Fatalf("got %+v, want %+v", got, want)
		}
	}
	r.step(right, 1)
	check(springLaunch)
	r.step(right, 10)
	check(springRun)
	for tick := range 6 {
		r.step(left, 1)
		check(springTurn + tick/2*runStridePx)
	}
	r.step(left, 1)
	check(springRun)
	r.step(sim.Command{Move: -1, Jump: true}, 1)
	for i := range 41 {
		if r.a.Body(Spring) != r.a.Body(Smooth) {
			t.Fatalf("changed airborne drawing on tick %d", i)
		}
		r.step(left, 1)
	}
	check(springRecover)
	r.step(left, 9)
	check(springRun)
	r.step(none, 1)
	if r.a.Body(Spring) != r.a.Body(Smooth) {
		t.Fatal("release lost the shared stop")
	}
}
