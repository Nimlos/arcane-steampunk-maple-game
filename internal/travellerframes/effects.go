package travellerframes

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/png"
	"sync"
)

// The approved combat overlays, embedded as the approved strips (identical
// PNG bytes to motion/play/heavy and first-crossing-motion/palm-wave). Each strip is 14
// frames side by side; the durations come from the strips' Lua.

//go:embed fx-heavy-aether.png
var heavyPNG []byte

//go:embed fx-palm-wave.png
var palmPNG []byte

// Effect is one overlay strip: its frame size, durations and where its top
// left sits relative to the traveller's foot anchor, for a right-facing
// traveller. A left-facing one mirrors the whole effect around the anchor.
type Effect struct {
	Name        string
	W, H        int
	OffX, OffY  int
	DurationsMs []int
	lead        int
}

// Heavy is Heavy Strike's aether overlay, 96x96 frames placed 16 pixels above
// and left of the 64 px traveller canvas. Charge is poses 1-6 and Burst 7-14.
var Heavy = Effect{
	Name: "HeavyAether", W: 96, H: 96,
	OffX: -16 - AnchorX, OffY: -16 - AnchorY,
	DurationsMs: []int{50, 50, 66, 67, 34, 33, 50, 50, 34, 33, 33, 50, 50, 66},
	lead:        6,
}

// Palm is the Palm Wave overlay, 128x96 frames placed 24 pixels left of and
// 16 above the traveller canvas. It plays poses 1-14, hit or miss.
var Palm = Effect{
	Name: "PalmWave", W: 128, H: 96,
	OffX: -24 - AnchorX, OffY: -16 - AnchorY,
	DurationsMs: []int{50, 50, 50, 50, 33, 34, 33, 50, 50, 50, 50, 50, 50, 50},
	lead:        7,
}

// Frames is the number of poses in the strip.
func (e *Effect) Frames() int { return len(e.DurationsMs) }

// Lead is how many poses play before the swing's contact: Heavy's charge, poses
// 1-6, and the Palm Wave's poses 1-7. The rest follow the resolved contact.
func (e *Effect) Lead() int { return e.lead }

// Rect is the rectangle of pose i (zero-based) in the strip image.
func (e *Effect) Rect(i int) image.Rectangle {
	return image.Rect(i*e.W, 0, (i+1)*e.W, e.H)
}

// StartAt is the ms times TicksPerMs time before pose i (zero-based) starts.
func (e *Effect) StartAt(i int) int {
	t := 0
	for _, d := range e.DurationsMs[:i] {
		t += d
	}
	return t * TicksPerMs
}

// PoseAt is the pose shown at time t (ms times TicksPerMs), and whether the
// strip has finished.
func (e *Effect) PoseAt(t int) (pose int, done bool) {
	for i, d := range e.DurationsMs {
		d *= TicksPerMs
		if t < d {
			return i, false
		}
		t -= d
	}
	return len(e.DurationsMs) - 1, true
}

var (
	fxOnce  sync.Once
	fxHeavy image.Image
	fxPalm  image.Image
	fxErr   error
)

// LoadEffects decodes the two overlay strips once: Heavy's and Palm's.
func LoadEffects() (heavy, palm image.Image, err error) {
	fxOnce.Do(func() {
		for _, s := range []struct {
			e   *Effect
			raw []byte
			dst *image.Image
		}{{&Heavy, heavyPNG, &fxHeavy}, {&Palm, palmPNG, &fxPalm}} {
			img, err := png.Decode(bytes.NewReader(s.raw))
			if err != nil {
				fxErr = fmt.Errorf("travellerframes: %s: %w", s.e.Name, err)
				return
			}
			if b := img.Bounds(); b.Dx() != s.e.W*s.e.Frames() || b.Dy() != s.e.H {
				fxErr = fmt.Errorf("travellerframes: %s strip is %dx%d", s.e.Name, b.Dx(), b.Dy())
				return
			}
			*s.dst = img
		}
	})
	return fxHeavy, fxPalm, fxErr
}
