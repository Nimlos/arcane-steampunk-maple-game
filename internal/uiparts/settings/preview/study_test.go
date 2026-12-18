package preview

import (
	"bytes"
	"image"
	"strings"
	"testing"
)

func stepStudy(t *testing.T, s *Study, n int, c StudyCommand) {
	t.Helper()
	for range n {
		if err := s.Step(c); err != nil {
			t.Fatal(err)
		}
	}
}

// Replays the study part of scenarios/hud-contact.json: the live page runs,
// holds at tick 21 = 146/7, redraws intensities while held and resumes there.
func TestStudyLiveRunsHoldsAndRedraws(t *testing.T) {
	s := NewStudy()
	stepStudy(t, s, 21, StudyCommand{})
	if p := s.In.Phase(); p.Tick != 21 || p.Traveller != 146 || p.Wave != 7 {
		t.Fatalf("live tick 21 shows %+v", p)
	}
	at21 := render(t, s.In)
	stepStudy(t, s, 39, StudyCommand{})
	if p := s.In.Phase(); p.Tick != 60 || p.Wave != -1 || p.Traveller >= idleFrames {
		t.Fatalf("live tick 60 shows %+v, want an idle pose with no wave", p)
	}
	stepStudy(t, s, 1, StudyCommand{Pause: true})
	stepStudy(t, s, 30, StudyCommand{})
	held := render(t, s.In)
	if !bytes.Equal(held.Pix, at21.Pix) {
		t.Error("pause does not hold the tick 21 picture")
	}
	stepStudy(t, s, 3, StudyCommand{Levels: true})
	if bytes.Equal(render(t, s.In).Pix, held.Pix) || s.In.VisibleTick() != 21 {
		t.Error("an intensity change while held did not redraw the same phase")
	}
	stepStudy(t, s, 1, StudyCommand{Pause: true})
	if s.In.VisibleTick() != 22 {
		t.Errorf("resumed at tick %d, want 22", s.In.VisibleTick())
	}
	for _, c := range []StudyCommand{{Flashing: true}, {Motion: true}} {
		stepStudy(t, s, 1, c)
		if s.In.VisibleTick() != 21 {
			t.Errorf("%+v does not hold tick 21", c)
		}
		stepStudy(t, s, 1, c)
	}
}

func TestStudyPages(t *testing.T) {
	s := NewStudy()
	for pg := range StudyPages {
		if s.Page != pg {
			t.Fatalf("page %d, want %d", s.Page, pg)
		}
		ps := s.Panels()
		for i, p := range ps {
			// The caption's 16 px line above and the footer stay clear.
			if !p.Rect().In(image.Rect(0, 32, 640, 324)) {
				t.Errorf("%s panel %d at %v", s.Title(), i, p.Rect())
			}
			for _, q := range ps[:i] {
				if p.Rect().Overlaps(q.Rect()) {
					t.Errorf("%s panels overlap", s.Title())
				}
			}
			if w := len(p.Caption) * 6; p.At.X+w > 640 || (len(ps) > 1 && w > Width+20) {
				t.Errorf("caption %q is too wide", p.Caption)
			}
		}
		switch pg {
		case StudyLanes:
			if !strings.HasSuffix(s.Note(), ": 0") {
				t.Error(s.Note())
			}
		case StudyWarning:
			if !strings.Contains(s.Note(), ": 0 of ") || strings.HasSuffix(s.Note(), "of 0") {
				t.Error(s.Note())
			}
			a, b := image.NewNRGBA(image.Rect(0, 0, Width, Height)), image.NewNRGBA(image.Rect(0, 0, Width, Height))
			if err := ps[2].RenderInto(a); err != nil {
				t.Fatal(err)
			}
			if err := ps[3].RenderInto(b); err != nil {
				t.Fatal(err)
			}
			if !bytes.Equal(a.Pix, b.Pix) {
				t.Error("the two warning cuts differ")
			}
		case StudyHeld:
			first := render(t, ps[0].In)
			for i, p := range ps {
				if p.In.VisibleTick() != HoldTick || bytes.Equal(render(t, p.In).Pix, first.Pix) != (i < 3) {
					t.Errorf("held panel %d is wrong", i)
				}
			}
		case StudyCrossing:
			tick, _, err := BrightestCrossing()
			if err != nil || tick != BrightestTick || ps[0].In.Tick != tick {
				t.Errorf("brightest crossing is tick %d (%v), shown %d", tick, err, ps[0].In.Tick)
			}
		}
		stepStudy(t, s, 1, StudyCommand{Page: 1})
	}
	if s.Page != StudyLive {
		t.Error("pages do not wrap")
	}
}
