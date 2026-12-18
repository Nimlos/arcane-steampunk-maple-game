package settings

import (
	"errors"
	"image"
	"image/color"
	"image/draw"
)

// role returns the colour of a palette B key. The keys are fixed, so a miss is
// a programming error.
func role(key string) color.NRGBA {
	r, ok := Lookup(key)
	if !ok {
		panic("settings: unknown role " + key)
	}
	return r.Color()
}

// Mix mixes two roles: num/den of a over the rest of b. It derives an
// intermediate shade without adopting a new solid.
func Mix(a, b string, num, den int) color.NRGBA {
	ca, cb := role(a), role(b)
	mix := func(x, y uint8) uint8 { return uint8((int(x)*num + int(y)*(den-num) + den/2) / den) }
	return color.NRGBA{mix(ca.R, cb.R), mix(ca.G, cb.G), mix(ca.B, cb.B), 255}
}

// Wash fills r with the enamel wash: top, then mid at 55%, then base at the
// foot, one row at a time with integer blending.
func Wash(dst *image.NRGBA, r image.Rectangle) {
	r = r.Intersect(dst.Bounds())
	h := r.Dy()
	for y := r.Min.Y; y < r.Max.Y; y++ {
		t := 0
		if h > 1 {
			t = (y - r.Min.Y) * 1000 / (h - 1)
		}
		var c color.NRGBA
		if t <= 550 {
			c = Mix("mid", "top", t, 550)
		} else {
			c = Mix("base", "mid", t-550, 450)
		}
		draw.Draw(dst, image.Rect(r.Min.X, y, r.Max.X, y+1), image.NewUniform(c), image.Point{}, draw.Src)
	}
}

// Kind is a control family.
type Kind int

// The control families the cabinet draws.
const (
	Category Kind = iota // 107 x 29 navigation plate
	Card                 // 175 x 39 setting row
	Action               // Undo, Apply and dialog buttons
	Toggle               // On or Off switch
	Choice               // value with arrows at both ends
	Modal                // dialog surface
	KindCount
)

func (k Kind) String() string {
	return [...]string{"category", "card", "action", "toggle", "choice", "modal"}[k]
}

// Draft is the draft status a control shows.
type Draft int

// Draft statuses.
const (
	Clean   Draft = iota // nothing to say
	Edited               // differs from the last applied baseline
	Applied              // equals the baseline after an apply
)

// State is everything that changes how a control looks.
type State struct {
	Focused  bool // the one active outline
	Retained bool // the current category while focus is elsewhere
	Disabled bool
	Primary  bool // an enabled Apply or confirm button
	On       bool // toggle position
	Draft    Draft
}

// Look is the colours a state resolves to, so the text layer can match them.
type Look struct {
	Fill, Edge, Label, Value color.NRGBA
	Outline                  bool // a 1 px gold outline around the control
}

// LookOf resolves the colours of a control. Focus wins over retained, and a
// disabled control never shows an outline.
func LookOf(k Kind, s State) Look {
	l := Look{
		Fill:  role("mid"),
		Edge:  role("shade"),
		Label: role("text"),
		Value: role("text"),
	}
	switch {
	case s.Retained:
		l.Fill = Mix("focus", "mid", 1, 2)
		l.Edge = Mix("light", "shade", 1, 2)
	}
	if s.Primary && !s.Disabled {
		l.Fill = role("focus")
		l.Edge = role("light")
	}
	switch s.Draft {
	case Edited:
		l.Value = role("gold")
		l.Edge = role("light")
	case Applied:
		l.Value = role("mint")
		l.Edge = role("mint")
	}
	if s.Focused && !s.Disabled {
		l.Fill = role("focus")
		l.Edge = role("gold")
		l.Label = role("gold")
		l.Outline = true
		if s.Draft == Clean {
			l.Value = role("gold")
		}
	}
	if s.Disabled {
		l.Fill = role("field")
		l.Edge = Mix("muted", "field", 1, 4)
		l.Label = Mix("muted", "field", 3, 5)
		l.Value = l.Label
	}
	if k == Modal && !s.Focused {
		l.Fill = role("mid")
	}
	return l
}

// ErrSecondOutline is returned when a scene would show two active outlines.
var ErrSecondOutline = errors.New("settings: a scene shows one active outline")

// Scene is a CPU canvas for the cabinet parts. It never imports Ebitengine.
type Scene struct {
	Img      *image.NRGBA
	outlines []image.Rectangle
}

// NewScene makes a transparent scene of w x h pixels.
func NewScene(w, h int) *Scene { return &Scene{Img: image.NewNRGBA(image.Rect(0, 0, w, h))} }

// Outlines lists the rectangles drawn with the active outline.
func (s *Scene) Outlines() []image.Rectangle { return append([]image.Rectangle(nil), s.outlines...) }

func fill(img *image.NRGBA, r image.Rectangle, c color.NRGBA) {
	draw.Draw(img, r.Intersect(img.Bounds()), image.NewUniform(c), image.Point{}, draw.Src)
}

// ring draws a 1 px border of r, leaving each corner pixel clear so the
// control reads as rounded.
func ring(img *image.NRGBA, r image.Rectangle, c color.NRGBA) {
	for x := r.Min.X + 1; x < r.Max.X-1; x++ {
		img.SetNRGBA(x, r.Min.Y, c)
		img.SetNRGBA(x, r.Max.Y-1, c)
	}
	for y := r.Min.Y + 1; y < r.Max.Y-1; y++ {
		img.SetNRGBA(r.Min.X, y, c)
		img.SetNRGBA(r.Max.X-1, y, c)
	}
}

// MinControl is the smallest control the scene draws, 8 x 8 for room to round.
const MinControl = 8

// Control draws one control of kind k over r in state st. A second focused
// control returns ErrSecondOutline and draws nothing. A control smaller than
// MinControl on either side is skipped.
func (s *Scene) Control(k Kind, r image.Rectangle, st State) error {
	if r.Dx() < MinControl || r.Dy() < MinControl {
		return nil
	}
	l := LookOf(k, st)
	if l.Outline && len(s.outlines) > 0 {
		return ErrSecondOutline
	}
	if k == Modal {
		if r.Dx() < MinFrame || r.Dy() < MinFrame {
			return nil
		}
		Wash(s.Img, r)
		if err := Paint(s.Img, Frame(r)); err != nil {
			return err
		}
		if st.Draft == Applied && !st.Disabled {
			// The frame art ignores Edge, so applied shows as a mint ring
			// just outside the clear content inset.
			if in := FrameContent(r); !in.Empty() {
				ring(s.Img, in.Inset(-1), l.Edge)
			}
		}
	} else {
		fill(s.Img, r.Inset(1), l.Fill)
		ring(s.Img, r, l.Edge)
	}
	switch k {
	case Choice:
		if !st.Disabled {
			if err := Paint(s.Img, ChoiceArrows(r.Min.X+5, r.Max.X-5, r.Min.Y+r.Dy()/2)); err != nil {
				return err
			}
		}
	case Toggle:
		knob := image.Rect(r.Min.X+3, r.Min.Y+3, r.Min.X+3+r.Dy()-6, r.Max.Y-3)
		c := Mix("muted", "field", 1, 2)
		if st.On {
			knob = knob.Add(image.Pt(r.Dx()-6-knob.Dx(), 0))
			c = l.Value
			if st.Draft == Clean {
				c = role("gold")
			}
		}
		if st.Disabled {
			c = l.Label
		}
		fill(s.Img, knob, c)
	}
	if l.Outline {
		ring(s.Img, r, role("gold"))
		s.outlines = append(s.outlines, r)
	}
	return nil
}

// Luminance is the WCAG relative luminance of c.
func Luminance(c color.NRGBA) float64 {
	lin := func(v uint8) float64 {
		f := float64(v) / 255
		if f <= 0.03928 {
			return f / 12.92
		}
		return pow((f+0.055)/1.055, 2.4)
	}
	return 0.2126*lin(c.R) + 0.7152*lin(c.G) + 0.0722*lin(c.B)
}

// Contrast is the WCAG contrast ratio of two colours, at least 1.
func Contrast(a, b color.NRGBA) float64 {
	la, lb := Luminance(a), Luminance(b)
	if la < lb {
		la, lb = lb, la
	}
	return (la + 0.05) / (lb + 0.05)
}

// Grey returns the colour's luma as a grey, the greyscale test treatment.
func Grey(c color.NRGBA) color.NRGBA {
	y := uint8((2126*int(c.R) + 7152*int(c.G) + 722*int(c.B) + 5000) / 10000)
	return color.NRGBA{y, y, y, 255}
}
