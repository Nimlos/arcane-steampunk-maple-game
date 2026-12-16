package scenestudy

import "image"

// Mode selects how the 336x189 scene reaches the display picture.
type Mode int

const (
	// Whole shows the entire scene at the largest whole-number scale that
	// fits. In a 640x360 picture that is 1x with a border: 2x would need
	// 672x378.
	Whole Mode = iota
	// Crop shows the scene at 2x and crops it to the picture's size, so
	// 16 columns and 9 rows are off screen.
	Crop
	// Reference shows the approved target resampled to 336x189, placed as
	// Whole is, for flicker comparison.
	Reference
	// Split shows the reference left of the divider and the live scene right
	// of it, placed as Whole is.
	Split
	ModeCount
)

var modeNames = [ModeCount]string{"WHOLE 1X", "CROP 2X", "REFERENCE", "SPLIT"}

func (m Mode) String() string { return modeNames[m] }

// Mapping places a rectangle of the scene in the picture. Scene pixel
// (x, y) of Src lands at (Dst.Min.X + (x-Src.Min.X)*Scale, ...). There is no
// fractional scale and no stretching.
type Mapping struct {
	Scale int
	Src   image.Rectangle // part of the scene shown
	Dst   image.Rectangle // where it lands in the picture
}

// Map returns the placement of the scene in a w by h picture.
func Map(mode Mode, w, h int) Mapping {
	if mode == Crop {
		const s = 2
		vw, vh := min(SceneW, (w+s-1)/s), min(SceneH, (h+s-1)/s)
		x0, y0 := (SceneW-vw)/2, (SceneH-vh)/2
		return Mapping{Scale: s, Src: image.Rect(x0, y0, x0+vw, y0+vh), Dst: image.Rect(0, 0, vw*s, vh*s).Add(image.Pt((w-vw*s)/2, (h-vh*s)/2))}
	}
	s := max(1, min(w/SceneW, h/SceneH))
	return Mapping{Scale: s, Src: image.Rect(0, 0, SceneW, SceneH),
		Dst: image.Rect(0, 0, SceneW*s, SceneH*s).Add(image.Pt((w-SceneW*s)/2, (h-SceneH*s)/2))}
}
