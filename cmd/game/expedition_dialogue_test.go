package main

import (
	"image"
	"image/png"
	"os"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"
)

// Exercise the actual lines with the embedded font, including the longer
// replies on the return trip. A word count can't predict the pixel width.
func TestContractDialogueFits(t *testing.T) {
	for _, file := range []string{"contract.json", "rind.json", "current.json"} {
		t.Run(file, func(t *testing.T) { checkDialogueFits(t, file) })
	}
}

func checkDialogueFits(t *testing.T, file string) {
	script, err := replay.Load(os.DirFS("../../internal/expedition/testdata"), file)
	if err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	start := expedition.New
	if file == "rind.json" {
		start = expedition.NewLanding
	} else if file == "current.json" {
		start = expedition.NewCurrent
		home, err := replay.Load(os.DirFS("../../internal/expedition/testdata"), "current-return.json")
		if err != nil {
			t.Fatal(err)
		}
		script.Commands = append(script.Commands, home.Commands...)
	}
	s, err := start(tu)
	if err != nil {
		t.Fatal(err)
	}
	m := engineMetrics{}
	pages := 0
	for _, cmd := range script.Commands {
		before := s.Dialogue
		s.Step(cmd)
		if d := s.Dialogue; d != nil && d != before {
			pages++
			top, inset := exchangePosition(s.Map.ID, d.Speaker)
			if top < 0 || top+inset+exchangeHeight > view.StripTop {
				t.Errorf("%s extends outside the world viewport", d.Speaker)
			}
			if d.PickersNote {
				if !fonts.Fits(m, d.Text, 20, 410) {
					t.Errorf("letter too wide for paper: %q", d.Text)
				}
				continue
			}
			if !fonts.Fits(m, d.Speaker, 20, 200) {
				t.Errorf("speaker too wide for nameplate: %q", d.Speaker)
			}
			if !fonts.Fits(m, replyLegend(d.Choices), 14, speechWidth) {
				t.Errorf("legend too wide for footer: %q", d.Choices)
			}
			lines, size := speechLines(d.Text)
			if len(lines) > 2 {
				t.Errorf("%s has %d lines, want at most two: %q", d.Speaker, len(lines), d.Text)
			}
			for _, line := range lines {
				if !fonts.Fits(m, line, float64(size), speechWidth) {
					t.Errorf("text exceeds dialogue panel: %q", line)
				}
			}
			// Leave room for the pointer and, at the gates, a 24 px seal.
			available := 120.0
			if s.Map.ID == "sluice" && len(d.Choices) == 2 {
				available = 96
			}
			for _, choice := range d.Choices {
				if !fonts.Fits(m, choice, 16, available) {
					t.Errorf("choice overlaps pointer or seal: %q", choice)
				}
			}
		}
	}
	if pages == 0 {
		t.Fatal("contract replay opened no dialogue")
	}
}

// A tall insert stretches only the enamel bed, never a highlight or seam.
func TestDispatchExtension(t *testing.T) {
	f, err := art.FS.Open("studies/caelbridge-dispatch/dispatch.png")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	im, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	if im.Bounds() != image.Rect(0, 0, exchangeWidth, exchangeHeight) {
		t.Fatal(im.Bounds())
	}
	for x := range exchangeWidth {
		if im.At(x, 35) != im.At(x, 36) || im.At(x, 37) != im.At(x, 36) {
			t.Fatalf("dispatch seam crosses trim at x%d", x)
		}
	}
}

func TestFerrySignsClearTravellerAndClock(t *testing.T) {
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, m := range maps {
		if !compactSigns(m.ID) {
			continue
		}
		for _, e := range m.Exits {
			y := m.Floor - signHeight(m.ID, e.To)
			r := image.Rect(e.X-20, y-12, e.X+20, y+12)
			if !r.In(image.Rect(0, 0, m.Width, m.Floor-48)) {
				t.Errorf("%s to %s sign at %v crosses head or edge", m.ID, e.To, r)
			}
			if m.ID == "terminal" && r.Overlaps(image.Rect(48, 192, 80, 224)) {
				t.Error("canopy sign covers ticket clock")
			}
			if m.ID == "landing" && r.Overlaps(image.Rect(154, 164, 293, 191)) {
				t.Error("boarding sign covers the steward prompt")
			}
		}
	}
}
