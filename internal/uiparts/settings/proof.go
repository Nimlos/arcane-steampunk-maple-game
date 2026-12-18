package settings

import (
	"image"
	"image/color"
)

// Gutter is the clear space between neighbouring panels, in logical pixels. The
// outer screen margins are 4 px; see Panels.
const Gutter = 5

// Panels are the three cabinet panels from the layout contract: top-left at
// (4,34), (138,34) and (357,34), widths 129, 214 and 279, height 280.
func Panels() [3]image.Rectangle {
	return [3]image.Rectangle{
		image.Rect(4, 34, 4+129, 34+280),
		image.Rect(138, 34, 138+214, 34+280),
		image.Rect(357, 34, 357+279, 34+280),
	}
}

// Label is a caption a caller draws as text at (X,Y).
type Label struct {
	Text string
	X, Y int
}

// Sheet is a 640 x 360 CPU frame and the captions that go on it.
type Sheet struct {
	Img    *image.NRGBA
	Labels []Label
	// Outlines are the active outlines drawn on the sheet.
	Outlines []image.Rectangle
}

// SheetCount is how many proof sheets ProofSheet builds: the layout, one per
// control kind, and the slider edges.
const SheetCount = 1 + int(KindCount) + 1

const (
	sheetW, sheetH = 640, 360
	cellPitchX     = 210
)

func backdrop(w, h int, c color.NRGBA) *Scene {
	s := NewScene(w, h)
	fill(s.Img, s.Img.Bounds(), c)
	return s
}

// ProofSheet builds sheet i: 0 is the panel layout with its 5 px gutters,
// 1 through 6 show every state of one control kind with one active outline,
// and 7 shows the slider edge variants at 0, 5, 70 and 100 in colour and grey.
func ProofSheet(i int) (*Sheet, error) {
	switch {
	case i == 0:
		return layoutSheet()
	case i >= 1 && i <= int(KindCount):
		return stateSheet(Kind(i - 1))
	case i == SheetCount-1:
		return sliderSheet(), nil
	}
	return nil, nil
}

func layoutSheet() (*Sheet, error) {
	s := backdrop(sheetW, sheetH, role("field"))
	for _, p := range Panels() {
		Wash(s.Img, p)
		if err := Paint(s.Img, Frame(p)); err != nil {
			return nil, err
		}
	}
	if err := Paint(s.Img, Footer(4, 322, 632)); err != nil {
		return nil, err
	}
	for x := 0; x < 3; x++ {
		p := Panels()[x]
		c := FrameContent(p)
		fill(s.Img, image.Rect(c.Min.X, c.Min.Y, c.Max.X, c.Min.Y+1), role("muted"))
	}
	return &Sheet{Img: s.Img, Labels: []Label{{"panels 129/214/279 with 5 px gutters", 8, 4}}}, nil
}

var stateOrder = []struct {
	name string
	st   State
}{
	{"resting", State{}},
	{"retained", State{Retained: true}},
	{"focused", State{Focused: true}},
	{"disabled", State{Disabled: true}},
	{"edited", State{Draft: Edited}},
	{"applied", State{Draft: Applied}},
}

// kindSizes is the size each control kind is drawn at.
var kindSizes = [KindCount]image.Point{{107, 29}, {175, 39}, {70, 21}, {30, 14}, {120, 21}, {200, 100}}

func stateSheet(k Kind) (*Sheet, error) {
	s := backdrop(sheetW, sheetH, role("field"))
	sh := &Sheet{Labels: []Label{{k.String() + ": one active outline, on focused only", 8, 4}}}
	w, h := kindSizes[k].X, kindSizes[k].Y
	for n, e := range stateOrder {
		x, y := 10+(n%3)*cellPitchX, 40+(n/3)*(h+50)
		r := image.Rect(x, y, x+w, y+h)
		st := e.st
		st.On = k == Toggle
		if err := s.Control(k, r, st); err != nil {
			return nil, err
		}
		sh.Labels = append(sh.Labels, Label{e.name, x, y - 14})
	}
	sh.Img, sh.Outlines = s.Img, s.Outlines()
	return sh, nil
}

func sliderSheet() *Sheet {
	s := backdrop(sheetW, sheetH, role("focus"))
	sh := &Sheet{Labels: []Label{{"slider edges 0 5 70 100: colour, then grey", 8, 4}}}
	// x0 keeps the grip at the 0 stop clear of the longest caption, which ends
	// at x=62.
	const rowH, x0, pitch = 30, 76, 145
	for ei := Edge(0); ei < EdgeCount; ei++ {
		y := 24 + int(ei)*rowH
		for pi, p := range []int{0, 5, 70, 100} {
			s.Slider(x0+pi*pitch, y+10, p, ei, true)
		}
		sh.Labels = append(sh.Labels, Label{ei.String(), 2, y + 8})
	}
	// The grey half is the same picture through Grey.
	top := image.Rect(0, 24, sheetW, 24+int(EdgeCount)*rowH)
	for y := top.Min.Y; y < top.Max.Y; y++ {
		for x := 0; x < sheetW; x++ {
			s.Img.SetNRGBA(x, y+int(EdgeCount)*rowH+4, Grey(s.Img.NRGBAAt(x, y)))
		}
	}
	for ei := Edge(0); ei < EdgeCount; ei++ {
		sh.Labels = append(sh.Labels, Label{ei.String(), 2, 24 + (int(EdgeCount)+int(ei))*rowH + 12})
	}
	sh.Img = s.Img
	return sh
}
