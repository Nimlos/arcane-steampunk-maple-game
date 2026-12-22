package combathud

import (
	"image"
	"image/color"
	"math"
	"sync"
)

const (
	glassRadius   = 29
	liquidEdge    = glassRadius - 1 // largest integer offset inside the glass
	liquidSize    = 2*liquidEdge + 1
	liquidSteps   = liquidSize - 1
	liquidColumns = 10
	liquidRows    = liquidSteps/liquidColumns + 1
)

// LiquidCell selects the current surface to draw, source-over, at (cx-28, 283)
// between the HUD 06 console and its text. Only true empty and full amounts
// use the endpoints.
func LiquidCell(current, maximum int, mana bool) image.Rectangle {
	level := meterFill(current, maximum, liquidSteps)
	row := level / liquidColumns
	if mana {
		row += liquidRows
	}
	x, y := level%liquidColumns*liquidSize, row*liquidSize
	return image.Rect(x, y, x+liquidSize, y+liquidSize)
}

// LiquidSheet returns the shared, read-only sheet. Each frame entirely
// replaces the painted sample inside the glass without touching the brass.
func LiquidSheet() *image.RGBA { return liquidSheet() }

var liquidSheet = sync.OnceValue(func() *image.RGBA {
	dst := image.NewRGBA(image.Rect(0, 0, liquidColumns*liquidSize, 2*liquidRows*liquidSize))
	console := OverlayArt().Console
	// Centres, sample surfaces and tint ramps from the approved console.
	for _, g := range []struct {
		x, surface int
		mana       bool
		ramp       liquidRamp
	}{
		{48, -14, false, liquidRamp{0x560b33, 0x90052b, 0xbf042a, 0xea0d36, 0xff3747, 0xff8276, 0xffddd7}},
		{592, -6, true, liquidRamp{0x210e60, 0x34128a, 0x4c21c3, 0x6150f6, 0x8482ff, 0xb7baff, 0xeae5ff}},
	} {
		var centres [liquidSteps + 1]image.Point
		for i := range centres {
			centres[i] = LiquidCell(i, liquidSteps, g.mana).Min.Add(image.Pt(liquidEdge, liquidEdge))
		}
		for v := -liquidEdge; v <= liquidEdge; v++ {
			for u := -liquidEdge; u <= liquidEdge; u++ {
				if u*u+v*v >= glassRadius*glassRadius {
					continue
				}
				// The paint over the study's plain fill gives us the original
				// window reflections, submerged glints and tip of the gem.
				paint := console.RGBAAt(g.x+u, 311+v)
				detail := paint != color.RGBA(rgb(g.ramp.pixel(u, v, g.surface)))
				for level, centre := range centres {
					surface := liquidEdge - level
					c := paint
					// Submerged glints lie below the window and above the gem.
					dry := v >= 0 && v < 27 && v < surface
					if !detail || dry {
						c = color.RGBA(rgb(g.ramp.pixel(u, v, surface)))
					}
					dst.SetRGBA(centre.X+u, centre.Y+v, c)
				}
			}
		}
	}
	return dst
})

type liquidRamp [7]uint32

// pixel follows globe in docs/art/studies/hud-06-console/console.lua.
// The bright lip moves with the curved surface. Refraction and the caustic
// stay anchored to the glass. At the two extremes there is no visible lip.
func (r liquidRamp) pixel(u, v, surface int) uint32 {
	d := u*u + v*v
	if surface > -liquidEdge && surface < liquidEdge && v >= surface-2 && v <= surface+2 {
		switch {
		case v == surface+2 && u >= -13 && u <= 10,
			v == surface+1 && u >= 14 && u <= 18:
			return r[6]
		case v == surface && u >= -19 && u <= -13:
			return 0xfff7ff
		}
		// Taper the ellipse near either pole so a nearly full globe
		// still shows air above the meniscus.
		depth := min(2.5, (glassRadius-math.Abs(float64(surface)))*0.45)
		height := depth * math.Sqrt(max(0, 1-float64(u*u)/float64(glassRadius*glassRadius-surface*surface)))
		dy := math.Abs(float64(v - surface))
		if dy <= height {
			switch {
			case dy > height-1:
				return r[6]
			case u < -7:
				return r[5]
			default:
				return r[4]
			}
		}
	}
	if v < surface || surface == liquidEdge {
		switch {
		case d > 27*27:
			return 0x735795
		case d > 25*25:
			return 0xb9a2dd
		case d > 22*22:
			return 0x735795
		case v < -13:
			return 0x413368
		default:
			return 0x252047
		}
	}
	foot := (u+2)*(u+2) + (v-18)*(v-18)
	switch {
	case d > 28*28:
		return r[0]
	case d > 26*26:
		return r[4]
	case d > 24*24:
		return r[3]
	case foot < 8*8:
		return r[4]
	case foot < 15*15:
		return r[3]
	case foot < 23*23:
		return r[2]
	default:
		return r[1]
	}
}
