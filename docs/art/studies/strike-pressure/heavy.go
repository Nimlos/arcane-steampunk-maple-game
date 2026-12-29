// Package heavy selects Heavy Strike's charge and confirmed hit cels in the
// attack study. The caller mirrors the whole cel around its world anchor.
package heavy

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/png"
)

//go:embed pressure.png
var strip []byte

const (
	width       = 48
	height      = 32
	windupTicks = 8
	burstFrames = 4
)

// Knuckles relative to the Traveller's feet in the six Heavy Strike poses.
// The front arm keeps these positions through a stride or jump.
var fist = [...]image.Point{
	{3, -26}, {1, -26}, {-3, -23}, {-5, -20}, {-2, -18}, {10, -20},
}

// Break in time with the first four poses of the original Impact flash.
var burst = [...]int{0, 0, 0, 1, 1, 2, 2, 2, 3, 3}

// Load decodes the native strip for upload once at startup.
func Load() (image.Image, error) {
	img, err := png.Decode(bytes.NewReader(strip))
	if err != nil {
		return nil, fmt.Errorf("heavy: pressure strip: %w", err)
	}
	if img.Bounds() != image.Rect(0, 0, (len(fist)+burstFrames)*width, height) {
		return nil, fmt.Errorf("heavy: unexpected strip size %v", img.Bounds())
	}
	return img, nil
}

func cel(index int, centre image.Point) (image.Rectangle, image.Point) {
	x := index * width
	return image.Rect(x, 0, x+width, height), centre.Sub(image.Pt(width/2, height/2))
}

// Windup selects the charge by swing tick and gives its offset from the
// moving feet. The charge ends on release, even if the swing misses.
func Windup(tick int) (image.Rectangle, image.Point) {
	if tick < 0 || tick >= windupTicks {
		return image.Rectangle{}, image.Point{}
	}
	i := tick * len(fist) / windupTicks
	return cel(i, fist[i])
}

// Impact starts at age zero on a confirmed hit. The offset is relative to the
// monster's centre at contact, held in world space even on a killing blow.
func Impact(age int) (image.Rectangle, image.Point) {
	if age < 0 || age >= len(burst) {
		return image.Rectangle{}, image.Point{}
	}
	return cel(len(fist)+burst[age], image.Point{})
}
