package combathud

import (
	"image"
	"image/draw"
	"math/bits"
	"sync"
)

const experienceWidth = 282

// Experience rounds the fill in pixels and the label in percent independently.
// Reserve empty and full for the endpoints, including the level 1 playtest cap.
func Experience(current, threshold int) (filled, percent int) {
	return meterFill(current, threshold, experienceWidth), meterFill(current, threshold, 100)
}

// meterFill rounds a meter to its nearest step with empty and full reserved
// for the endpoints. Keep the full product even for large custom pools.
func meterFill(current, maximum, steps int) int {
	if current <= 0 || maximum <= 0 {
		return 0
	}
	if current >= maximum {
		return steps
	}
	hi, lo := bits.Mul(uint(current), uint(steps))
	n, rem := bits.Div(hi, lo, uint(maximum))
	if 2*rem >= uint(maximum) {
		n++
	}
	return max(1, min(int(n), steps-1))
}

// ExperienceStrip returns the shared, read-only 282×15 sheet for HUD 06.
// At (180,351), draw the enamel (y=5..9) then the first filled columns of
// gold (y=0..4). For filled >= 2, draw the glint and plain end cap from
// Rect(0,10,2,15) at x=180+filled-2, keeping ticks off the moving edge.
func ExperienceStrip() *image.RGBA { return experienceStrip() }

var experienceStrip = sync.OnceValue(func() *image.RGBA {
	src := OverlayArt().Console
	dst := image.NewRGBA(image.Rect(0, 0, experienceWidth, 15))
	draw.Draw(dst, image.Rect(0, 10, 2, 15), src, image.Pt(367, 351), draw.Src)
	for x := range experienceWidth {
		// The shine skips the first pixel. Repeat the next complete
		// 12-pixel tick pattern, clear of the study's fixed glint.
		gold := 192 + x%12
		if x == 0 {
			gold = 180
		}
		// Mirror the exposed right bevel at the covered left end.
		enamel := 460
		if x == 0 || x == experienceWidth-1 {
			enamel = 461
		}
		for y := range 5 {
			dst.SetRGBA(x, y, src.RGBAAt(gold, 351+y))
			dst.SetRGBA(x, 5+y, src.RGBAAt(enamel, 351+y))
		}
	}
	return dst
})
