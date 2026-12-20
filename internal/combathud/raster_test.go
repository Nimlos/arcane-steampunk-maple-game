package combathud

import (
	"image"
	"image/color"
	"testing"
)

// Criterion 4: scaled icon cells sample as the assembly's canvas does, where a
// pixel centre on a source pixel boundary takes the lower pixel.
func TestScaledCellsSampleLikeTheAssembly(t *testing.T) {
	src := image.NewRGBA(image.Rect(0, 0, 24, 24))
	for y := range 24 {
		for x := range 24 {
			src.SetRGBA(x, y, color.RGBA{uint8(x), uint8(y), 0, 255})
		}
	}
	dst := image.NewRGBA(image.Rect(0, 0, 18, 18))
	blit(dst, src, src.Rect, dst.Rect, 100, nil)
	// (1+0.5)*24/18 is exactly 2, and (2+0.5)*24/18 is 3.33.
	for d, want := range map[int]uint8{0: 0, 1: 1, 2: 3, 17: 23} {
		if got := dst.RGBAAt(d, d); got.R != want || got.G != want {
			t.Errorf("pixel %d samples (%d, %d), want %d", d, got.R, got.G, want)
		}
	}
}
