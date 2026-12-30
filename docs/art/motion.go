package art

import (
	"fmt"
	"image"
	"image/png"
)

// MotionSheet loads a native grid once at startup. The combat atlas is
// already tiled so neither dimension exceeds 4096 pixels.
func MotionSheet(name string, cols, rows int) (image.Image, error) {
	return motionGrid("play", name, cols, rows)
}

// TravellerSheet loads the matching live drawing for a Spring movement grid.
func TravellerSheet(name string, cols, rows int) (image.Image, error) {
	return motionGrid("refinish", name, cols, rows)
}

func motionGrid(folder, name string, cols, rows int) (image.Image, error) {
	f, err := FS.Open("motion/" + folder + "/" + name + ".png")
	if err != nil {
		return nil, err
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		return nil, err
	}
	if img.Bounds() != image.Rect(0, 0, cols*64, rows*64) {
		return nil, fmt.Errorf("motion: unexpected %s bounds %v", name, img.Bounds())
	}
	return img, nil
}
