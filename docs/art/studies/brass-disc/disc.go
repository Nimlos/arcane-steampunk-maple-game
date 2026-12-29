// Package disc supplies the combat study's spinning brass projectile.
package disc

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/png"
)

//go:embed disc.png
var strip []byte

const (
	size  = 20
	poses = 8
)

func Load() (image.Image, error) {
	img, err := png.Decode(bytes.NewReader(strip))
	if err != nil {
		return nil, err
	}
	if img.Bounds() != image.Rect(0, 0, (2*poses+4)*size, size) {
		return nil, fmt.Errorf("unexpected disc strip size %v", img.Bounds())
	}
	return img, nil
}

// Frame keeps the light source at the top left even on a leftward throw.
// Reverse the rotor order for left travel. Each pose lasts two ticks.
func Frame(tick, dir int, returning bool) image.Rectangle {
	phase := tick / 2 * dir % poses
	if phase < 0 {
		phase += poses
	}
	if returning {
		phase += poses
	}
	return image.Rect(phase*size, 0, (phase+1)*size, size)
}

// Wake is the fragment left one or two steps behind the spinning rim.
func Wake(age int, returning bool) image.Rectangle {
	phase := 2*poses + age - 1
	if returning {
		phase += 2
	}
	return image.Rect(phase*size, 0, (phase+1)*size, size)
}

// Grip follows the knuckles on the first eight frames of the palm pose.
// The disc leaves the hand at the simulation's release point on tick 8.
func Grip(tick int) image.Point {
	poses := [...]image.Point{
		{12, -28}, {12, -28}, {10, -33}, {8, -31},
		{8, -31}, {8, -31}, {9, -29}, {13, -29},
	}
	return poses[min(tick, len(poses)-1)]
}
