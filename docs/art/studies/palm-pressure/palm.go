// Package palm selects Palm Wave study cels for a right-facing Traveller.
package palm

import (
	"bytes"
	_ "embed"
	"image"
	"image/png"
)

//go:embed pressure.png
var strip []byte

// Load decodes the strip for a single texture upload at startup.
func Load() (image.Image, error) {
	return png.Decode(bytes.NewReader(strip))
}

// Each cel has two transparent pixels around the 76 × 48 sweep.
func cel(index int) (image.Rectangle, image.Point) {
	return image.Rect(index*80, 0, (index+1)*80, 52), image.Pt(-2, -50)
}

// Windup follows the Traveller's feet from the accepted press through tick 7.
// The first of the seven hand poses lasts two ticks.
func Windup(tick int) (image.Rectangle, image.Point) {
	if tick < 0 || tick >= 8 {
		return image.Rectangle{}, image.Point{}
	}
	return cel(max(0, tick-1))
}

// Wave stays at the Traveller's impact feet, even on a miss. Age zero is the
// resolution tick. Hold the four fading drawings for two ticks each.
func Wave(age int) (image.Rectangle, image.Point) {
	if age < 0 || age >= 10 {
		return image.Rectangle{}, image.Point{}
	}
	if age == 0 {
		return cel(7)
	}
	return cel(8 + age/2)
}
