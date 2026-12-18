package preview

import (
	"fmt"
	"image"
)

// Study is the isolated evidence view of the preview. It holds its own tick
// and inputs, so it shows the compositor without the Settings menu, which
// #119 connects. It counts ticks only through Step and reads no world state.
type Study struct {
	Page   StudyPage
	In     Inputs
	preset int
	note   string
}

// StudyPage is one sheet of the study.
type StudyPage int

const (
	StudyLive     StudyPage = iota // one window at its Settings position
	StudyLanes                     // one lane at a time, then none
	StudyWarning                   // effects off and full, and the warning cut from each
	StudyHeld                      // pause and each reduction, and a held intensity change
	StudyCrossing                  // the brightest crossing at 2x
	StudyPages
)

// BrightestTick is the tick BrightestCrossing finds.
const BrightestTick = 35

// studyPresets are the intensities Levels cycles on the live page, in self,
// party, others order.
var studyPresets = [...][Lanes]int{{100, 70, 30}, {100, 100, 100}, {0, 0, 0}, {30, 100, 70}}

// StudyCommand is one tick of input. Every field is an edge, not a level.
type StudyCommand struct {
	Page                            int // -1, 0 or 1
	Pause, Flashing, Motion, Levels bool
}

// Panel is one native window on the 640 x 360 picture.
type Panel struct {
	In      Inputs
	At      image.Point // top-left corner on the picture
	Scale   int
	Cut     bool // keep only the pixels under the warning's opaque paint
	Caption string
}

// Rect is the panel's area on the picture.
func (p Panel) Rect() image.Rectangle {
	return image.Rectangle{Min: p.At, Max: p.At.Add(image.Pt(Width*p.Scale, Height*p.Scale))}
}

// RenderInto draws the panel's window at native size into dst.
func (p Panel) RenderInto(dst *image.NRGBA) error {
	if err := RenderInto(dst, p.In); err != nil || !p.Cut {
		return err
	}
	a, err := Load()
	if err != nil {
		return err
	}
	for i := 0; i < len(dst.Pix); i += 4 {
		if a.Warning.Pix[i+3] != 255 {
			clear(dst.Pix[i : i+4])
		}
	}
	return nil
}

// NewStudy opens the live page at tick 0 with the default intensities.
func NewStudy() *Study {
	s := &Study{}
	s.setPreset(0)
	return s
}

func (s *Study) setPreset(i int) {
	s.preset = i % len(studyPresets)
	s.In = withLevels(s.In, studyPresets[s.preset])
}

func withLevels(in Inputs, v [Lanes]int) Inputs {
	in.Self, in.Party, in.Others = v[0], v[1], v[2]
	return in
}

// Step advances the study by one tick. The clock runs on the live page only.
// While held it stands at HoldTick, so it resumes from the visible phase.
func (s *Study) Step(c StudyCommand) error {
	if c.Page != 0 {
		s.Page = (s.Page + StudyPage(c.Page) + StudyPages) % StudyPages
		return s.measure()
	}
	if s.Page != StudyLive {
		return nil
	}
	if c.Pause {
		s.In.Paused = !s.In.Paused
	}
	if c.Flashing {
		s.In.ReduceFlashing = !s.In.ReduceFlashing
	}
	if c.Motion {
		s.In.ReduceMotion = !s.In.ReduceMotion
	}
	if c.Levels {
		s.setPreset(s.preset + 1)
	}
	if s.In.Frozen() {
		s.In.Tick = HoldTick
	} else {
		s.In.Tick = (s.In.Tick + 1) % Loop
	}
	return nil
}

// Title names the page.
func (s *Study) Title() string {
	return [StudyPages]string{"LIVE", "ONE LANE AT A TIME", "WARNING AT ZERO AND FULL", "HELD AT TICK 21", "BRIGHTEST CROSSING"}[s.Page]
}

// Note is the page's measurement, taken from the rendered pixels.
func (s *Study) Note() string { return s.note }

func (s *Study) measure() error {
	s.note = ""
	switch s.Page {
	case StudyLanes:
		n, err := laneSpill()
		s.note = fmt.Sprintf("pixels changed outside the lit lane: %d", n)
		return err
	case StudyWarning:
		ps := s.Panels()
		n, of, err := warningDiff(ps[0].In, ps[1].In)
		s.note = fmt.Sprintf("opaque warning pixels that differ between the two: %d of %d", n, of)
		return err
	}
	return nil
}

// Panels returns the windows of the current page.
func (s *Study) Panels() []Panel {
	still := func(v [Lanes]int) Inputs { return withLevels(Inputs{Tick: HoldTick}, v) }
	off, full, def := still([Lanes]int{}), still([Lanes]int{100, 100, 100}), still(studyPresets[0])
	switch s.Page {
	case StudyLanes:
		return grid(
			Panel{In: still([Lanes]int{100, 0, 0}), Caption: "You only"},
			Panel{In: still([Lanes]int{0, 100, 0}), Caption: "Party only"},
			Panel{In: still([Lanes]int{0, 0, 100}), Caption: "Others only"},
			Panel{In: off, Caption: "None"})
	case StudyWarning:
		return grid(
			Panel{In: off, Caption: "Zero"},
			Panel{In: full, Caption: "Full"},
			Panel{In: off, Cut: true, Caption: "Warning cut, zero"},
			Panel{In: full, Cut: true, Caption: "Warning cut, full"})
	case StudyHeld:
		pause, flash, motion := def, def, def
		pause.Tick, pause.Paused = 77, true
		flash.Tick, flash.ReduceFlashing = 5, true
		motion.Tick, motion.ReduceMotion = 60, true
		return grid(
			Panel{In: pause, Caption: "Pause"},
			Panel{In: flash, Caption: "Less flashing"},
			Panel{In: motion, Caption: "Less motion"},
			Panel{In: withLevels(pause, studyPresets[3]), Caption: "Pause, edited"})
	case StudyCrossing:
		in := full
		in.Tick = BrightestTick
		return []Panel{{In: in, At: image.Pt(74, 48), Scale: 2, Caption: "Full" + describe(in)}}
	}
	return []Panel{{In: s.In, At: image.Pt(ScreenX, ScreenY), Scale: 1, Caption: "Preview" + describe(s.In)}}
}

func describe(in Inputs) string {
	return fmt.Sprintf("  %d/%d/%d  tick %d", in.Self, in.Party, in.Others, in.VisibleTick())
}

// grid places four native windows two by two.
func grid(ps ...Panel) []Panel {
	for i := range ps {
		ps[i].At = image.Pt(64+i%2*(Width+20), 40+i/2*(Height+28))
		ps[i].Scale = 1
		ps[i].Caption += describe(ps[i].In)
	}
	return ps
}

// laneSpill counts the pixels outside lane l that change when only lane l
// goes from zero to full, summed over the lanes and every tick of the loop.
func laneSpill() (int, error) {
	n := 0
	for t := range Loop {
		off, err := Render(Inputs{Tick: t})
		if err != nil {
			return 0, err
		}
		for l := range Lanes {
			var v [Lanes]int
			v[l] = 100
			on, err := Render(withLevels(Inputs{Tick: t}, v))
			if err != nil {
				return 0, err
			}
			for y := range Height {
				for x := range Width {
					if !image.Pt(x, y).In(LaneRegion(l)) && on.NRGBAAt(x, y) != off.NRGBAAt(x, y) {
						n++
					}
				}
			}
		}
	}
	return n, nil
}

// warningDiff counts the opaque warning pixels that a and b render
// differently, and all of them.
func warningDiff(a, b Inputs) (n, of int, err error) {
	art, err := Load()
	if err != nil {
		return 0, 0, err
	}
	ia, err := Render(a)
	if err != nil {
		return 0, 0, err
	}
	ib, err := Render(b)
	if err != nil {
		return 0, 0, err
	}
	for y := range Height {
		for x := range Width {
			if art.Warning.NRGBAAt(x, y).A != 255 {
				continue
			}
			of++
			if ia.NRGBAAt(x, y) != ib.NRGBAAt(x, y) {
				n++
			}
		}
	}
	return n, of, nil
}
