package scenestudy

import "math"

// TicksPerSecond is the logic rate. Scene time is derived from ticks only.
const TicksPerSecond = 60

// AmbientTicks wraps the expedition clock on a shared loop boundary.
// This covers 48s crossings, 3.6s koi poses, the 2.56s trunk and water loops.
// The ferry's panorama and door follow the voyage clock separately.
const AmbientTicks = 576 * TicksPerSecond

// PanSpeed is the camera's speed in scene pixels per tick while a pan input
// is held: two pixels per tick crosses the full 128 px range in a second.
const PanSpeed = 2

// Command is one tick of input: Pan is -1 (left), 0 or 1 (right).
type Command struct{ Pan int }

// State is the study's logic: the camera and the tick count.
type State struct {
	Tick int
	CamX int
}

// Step advances one tick. A positive Pan moves the camera right, which
// shifts layers left by their parallax share.
func (s *State) Step(c Command) {
	s.Tick++
	s.CamX = max(-CamLimit, min(s.CamX+max(-1, min(c.Pan, 1))*PanSpeed, CamLimit))
}

// Ms is scene time in whole milliseconds, floor(tick * 1000 / 60).
func (s *State) Ms() int { return s.Tick * 1000 / TicksPerSecond }

// Placement is one layer ready to draw.
type Placement struct {
	Layer   int // index into Scene.Layers and Sprites
	X, Y    int // top-left in scene pixels
	Frame   int // index into the sprite's Frames
	Opacity int // percent
}

// Place appends every layer's placement, back to front, to dst[:0] and
// returns it. With enough capacity it does not allocate.
func (st *Study) Place(dst []Placement, camX, ms int) []Placement {
	dst = dst[:0]
	for i := range st.Scene.Layers {
		dst = append(dst, st.PlaceLayer(i, camX, ms))
	}
	return dst
}

// PlaceLayer lets a signal replay one layer's authored motion on its own
// clock while the rest of the scene continues at ambient time.
func (st *Study) PlaceLayer(i, camX, ms int) Placement {
	l := &st.Scene.Layers[i]
	sp := &st.Sprites[i]
	p := Placement{Layer: i, X: l.X - parallaxShift(camX, l.ParallaxPct()), Y: l.Y, Opacity: l.OpacityPct()}
	if a := l.Animation; a != nil {
		p.Frame = frameAt(sp.Clip, a, ms)
		p.X = crossing(p.X, st.Scene.Width, sp.W, a.TravelMs, ms)
	}
	if m := l.Motion; m != nil {
		dx, dy, alpha := m.at(ms)
		p.X += dx
		p.Y += dy
		p.Opacity = (p.Opacity*alpha + 50) / 100
	}
	return p
}

// parallaxShift is the rounded product of camera X and the layer's fraction,
// rounding halves up as Math.round does.
func parallaxShift(camX, pct int) int {
	return floorDiv(2*camX*pct+100, 200)
}

func floorDiv(a, b int) int {
	q := a / b
	if a%b != 0 && (a < 0) != (b < 0) {
		q--
	}
	return q
}

func mod(a, b int) int { return ((a % b) + b) % b }

// frameAt is the clip frame for scene time ms. Frames last Clip.FrameMs.
func frameAt(c Clip, a *Animation, ms int) int {
	if c.Frames == 0 {
		return 0
	}
	speed := orDefault(a.Speed, 100)
	return mod(ms*speed/100+a.OffsetMs, c.Duration()) / c.FrameMs
}

// crossing moves an animated layer rightwards over travelMs, wrapping
// after it has fully left the scene. Zero holds the origin.
func crossing(origin, viewport, width, travelMs, ms int) int {
	if travelMs == 0 {
		return origin
	}
	distance := viewport + width
	shift := (ms % travelMs) * distance / travelMs
	return mod(origin+width+shift, distance) - width
}

// at closes the loop with a copy of the first key at the period boundary.
func (m *Motion) at(ms int) (dx, dy, alpha int) {
	t := mod(ms%m.PeriodMs+m.OffsetMs, m.PeriodMs)
	a, b := m.Keys[0], m.Keys[0]
	b.Ms = m.PeriodMs
	for _, key := range m.Keys[1:] {
		if key.Ms > t {
			b = key
			break
		}
		a = key
	}
	// Divide once after weighting to preserve exact half-pixels. As in
	// Math.round, negative ties round towards positive infinity.
	lerp := func(x, y int) int {
		sum := float64(x)*float64(b.Ms-t) + float64(y)*float64(t-a.Ms)
		return int(math.Floor(sum/float64(b.Ms-a.Ms) + 0.5))
	}
	return lerp(a.DX, b.DX), lerp(a.DY, b.DY), lerp(a.Alpha, b.Alpha)
}
