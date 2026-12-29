package combathud_test

import (
	"bytes"
	"image"
	"image/color"
	"testing"

	"arcanesteampunk/internal/combathud"
	gameview "arcanesteampunk/internal/view"
)

// Card #323: the enemy warning keeps every opaque pixel with player effects
// at 100%, 50% and 0%, while the player effects themselves change.
func TestEnemyWarningsHoldAtFullHalfAndZeroEffects(t *testing.T) {
	m, s := setup()
	warning := sheet(t, "settings-01-warning/warning.png")
	var frames []view
	for i, want := range []int{100, 50, 0} {
		if i > 0 {
			tap(m, s, combathud.Input{Effects: true})
		}
		if s.Effects != want {
			t.Fatalf("effects %d%%, want %d%%", s.Effects, want)
		}
		s.Elapsed = 0
		frames = append(frames, compose(m, s))
	}
	opaque := 0
	for y := range warning.Bounds().Dy() {
		for x := range warning.Bounds().Dx() {
			if color.RGBAModel.Convert(warning.At(x, y)).(color.RGBA).A != 255 {
				continue
			}
			opaque++
			at := image.Pt(x, y).Add(combathud.WarningAt)
			full := frames[0].pix.RGBAAt(at.X, at.Y)
			for i, f := range frames[1:] {
				if got := f.pix.RGBAAt(at.X, at.Y); got != full {
					t.Fatalf("warning pixel %v at %d%%: %v, at 100%%: %v", at, []int{50, 0}[i], got, full)
				}
			}
		}
	}
	if opaque == 0 {
		t.Fatal("warning has no opaque pixels")
	}
	if bytes.Equal(frames[0].pix.Pix, frames[1].pix.Pix) || bytes.Equal(frames[1].pix.Pix, frames[2].pix.Pix) {
		t.Fatal("50% effects look the same as 100% or 0%")
	}
}

// Card #323: at native size and at the whole-number scales the game uses for
// 1280x720 and 1920x1080, the HUD picture fills the display without an offset,
// every native pixel becomes a solid k-by-k block, and every label stays on
// screen with an edge that differs from its ink.
func TestHUDReadableAtNativeAndIntegerScales(t *testing.T) {
	m, s := setup()
	v := compose(m, s)
	if len(v.Labels) == 0 {
		t.Fatal("HUD has no labels")
	}
	for _, d := range []struct{ w, h, k int }{{640, 360, 1}, {1280, 720, 2}, {1920, 1080, 3}} {
		k, ox, oy := gameview.Fit(d.w, d.h)
		if k != d.k || ox != 0 || oy != 0 {
			t.Fatalf("%dx%d: scale %d offset %d,%d", d.w, d.h, k, ox, oy)
		}
		big := scaleUp(v.pix, k)
		if big.Bounds().Dx() != d.w || big.Bounds().Dy() != d.h {
			t.Fatalf("%dx%d: scaled to %v", d.w, d.h, big.Bounds())
		}
		for y := 0; y < d.h; y++ {
			for x := 0; x < d.w; x++ {
				if big.RGBAAt(x, y) != v.pix.RGBAAt(x/k, y/k) {
					t.Fatalf("%dx%d: pixel %d,%d blurred", d.w, d.h, x, y)
				}
			}
		}
		for _, l := range v.Labels {
			if l.Text == "" || l.Size < 8 {
				t.Fatalf("label %q size %v", l.Text, l.Size)
			}
			x, y := l.X*float64(k), l.Y*float64(k)
			if x < 0 || y < 0 || x >= float64(d.w) || y >= float64(d.h) {
				t.Fatalf("%dx%d: label %q at %v,%v off screen", d.w, d.h, l.Text, x, y)
			}
			if l.Edge.A > 0 && l.Edge == l.Color {
				t.Fatalf("label %q edge matches its ink", l.Text)
			}
		}
	}
}

func scaleUp(src *image.RGBA, k int) *image.RGBA {
	b := src.Bounds()
	dst := image.NewRGBA(image.Rect(0, 0, b.Dx()*k, b.Dy()*k))
	for y := range dst.Bounds().Dy() {
		for x := range dst.Bounds().Dx() {
			dst.SetRGBA(x, y, src.RGBAAt(b.Min.X+x/k, b.Min.Y+y/k))
		}
	}
	return dst
}
