package settings

import (
	"image"
	"image/color"
	"math"
)

func pow(x, y float64) float64 { return math.Pow(x, y) }

// Slider geometry from Technical 1: a 115 x 4 track and a 6 x 12 grip centred
// on the fill end.
const (
	TrackW = 115
	TrackH = 4
	GripW  = 6
	GripH  = 12
)

// Edge is a treatment that helps the grip and the stops read.
type Edge int

// The four required treatments and the optional fifth.
const (
	EdgeOriginal   Edge = iota // fill, grip, recess track only
	EdgeSeparator              // 1 px recess columns either side of the grip
	EdgeTicks                  // brass end ticks at both stops
	EdgeBoth                   // separator and ticks
	EdgeContinuous             // optional: fine brass edge along the whole track
	EdgeCount
)

func (e Edge) String() string {
	return [...]string{"original", "separator", "ticks", "both", "continuous"}[e]
}

// FillWidth is the filled part of the track for a value of 0 through 100,
// rounded once, half up.
func FillWidth(percent int) int {
	percent = max(0, min(100, percent))
	return (TrackW*percent + 50) / 100
}

// SliderRects are the parts of a slider drawn with its track at (x,y).
type SliderRects struct {
	Track, Fill, Grip image.Rectangle
}

// SliderAt returns where each part of a slider at (x,y) at the given percent
// sits. The grip is centred on the end of the fill and may overhang the track
// by 3 px at either stop.
func SliderAt(x, y, percent int) SliderRects {
	f := FillWidth(percent)
	track := image.Rect(x, y, x+TrackW, y+TrackH)
	cx := x + f
	cy := y + TrackH/2
	return SliderRects{
		Track: track,
		Fill:  image.Rect(x, y, x+f, y+TrackH),
		Grip:  image.Rect(cx-GripW/2, cy-GripH/2, cx-GripW/2+GripW, cy-GripH/2+GripH),
	}
}

// Slider draws a slider with its track at (x,y). active gives the gold grip;
// otherwise it is muted, as on a disabled card.
func (s *Scene) Slider(x, y, percent int, e Edge, active bool) SliderRects {
	r := SliderAt(x, y, percent)
	fillC, gripC := role("light"), role("gold")
	if !active {
		fillC = Mix("muted", "field", 2, 5)
		gripC = Mix("muted", "field", 3, 5)
	}
	if e == EdgeContinuous {
		fill(s.Img, image.Rect(r.Track.Min.X, r.Track.Min.Y-1, r.Track.Max.X, r.Track.Min.Y), role("shade"))
		fill(s.Img, image.Rect(r.Track.Min.X, r.Track.Max.Y, r.Track.Max.X, r.Track.Max.Y+1), role("shade"))
	}
	fill(s.Img, r.Track, role("field"))
	fill(s.Img, r.Fill, fillC)
	if e == EdgeTicks || e == EdgeBoth {
		for _, tx := range []int{r.Track.Min.X, r.Track.Max.X - 1} {
			fill(s.Img, image.Rect(tx, r.Track.Min.Y-2, tx+1, r.Track.Max.Y+2), role("light"))
		}
	}
	g := r.Grip
	if e == EdgeSeparator || e == EdgeBoth {
		for _, sx := range []int{g.Min.X - 1, g.Max.X} {
			fill(s.Img, image.Rect(sx, g.Min.Y, sx+1, g.Max.Y), role("field"))
		}
	}
	fill(s.Img, g, gripC)
	fill(s.Img, image.Rect(g.Min.X, g.Max.Y-1, g.Max.X, g.Max.Y), role("shade"))
	fill(s.Img, image.Rect(g.Max.X-1, g.Min.Y, g.Max.X, g.Max.Y), role("shade"))
	s.Img.SetNRGBA(g.Min.X, g.Min.Y, role("text"))
	return r
}

// EdgePair is the contrast across one edge a player must read.
type EdgePair struct {
	Name     string
	Contrast float64 // full colour
	Grey     float64 // after conversion to greyscale
}

func pair(name string, a, b color.NRGBA) EdgePair {
	return EdgePair{name, Contrast(a, b), Contrast(Grey(a), Grey(b))}
}

// EdgeContrasts measures the two original pairs the review names, the fill
// against the grip and the track against a focused card's plum, plus the
// grip against the recess separator.
func EdgeContrasts() []EdgePair {
	return []EdgePair{
		pair("fill/grip (amber/gold)", role("light"), role("gold")),
		pair("track/focus fill (track/plum)", role("field"), role("focus")),
		pair("grip/separator", role("gold"), role("field")),
		pair("fill/track", role("light"), role("field")),
		pair("tick/focus fill", role("light"), role("focus")),
		pair("brass edge/focus fill", role("shade"), role("focus")),
	}
}
