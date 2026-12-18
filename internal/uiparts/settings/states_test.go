package settings_test

import (
	"bytes"
	"errors"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"os"
	"path/filepath"
	"testing"

	"arcanesteampunk/internal/uiparts/settings"
)

var stateNames = []string{"applied", "edited", "retained", "focused", "disabled", "resting"}

func states() map[string]settings.State {
	return map[string]settings.State{
		"resting":  {},
		"retained": {Retained: true},
		"focused":  {Focused: true},
		"disabled": {Disabled: true},
		"edited":   {Draft: settings.Edited},
		"applied":  {Draft: settings.Applied},
	}
}

func sizeOf(k settings.Kind) (int, int) {
	return [...][2]int{{107, 29}, {175, 39}, {70, 21}, {30, 14}, {120, 21}, {200, 100}}[k][0],
		[...][2]int{{107, 29}, {175, 39}, {70, 21}, {30, 14}, {120, 21}, {200, 100}}[k][1]
}

func TestEveryStateLooksDifferentForEveryKind(t *testing.T) {
	for k := settings.Kind(0); k < settings.KindCount; k++ {
		seen := map[settings.Look]string{}
		for name, st := range states() {
			l := settings.LookOf(k, st)
			if other, dup := seen[l]; dup {
				t.Errorf("%v: %s and %s look the same: %+v", k, name, other, l)
			}
			seen[l] = name
		}
	}
}

func TestOnlyFocusedEnabledControlsHaveAnOutline(t *testing.T) {
	for k := settings.Kind(0); k < settings.KindCount; k++ {
		for name, st := range states() {
			want := name == "focused"
			if got := settings.LookOf(k, st).Outline; got != want {
				t.Errorf("%v %s: outline %v", k, name, got)
			}
		}
		st := settings.State{Focused: true, Disabled: true}
		if settings.LookOf(k, st).Outline {
			t.Errorf("%v: a disabled control cannot take the outline", k)
		}
	}
}

// board draws every kind in every state, focusing only the card at the end of
// the row of the given kind. It returns the scene and where each control went.
func board(t *testing.T, focusKind settings.Kind) (*settings.Scene, map[string]image.Rectangle) {
	t.Helper()
	s := settings.NewScene(1000, 700)
	rects := map[string]image.Rectangle{}
	y := 4
	for k := settings.Kind(0); k < settings.KindCount; k++ {
		w, h := sizeOf(k)
		x := 4
		for _, name := range stateNames {
			st := states()[name]
			st.Focused = false
			if name == "focused" {
				st.Focused = k == focusKind
				if !st.Focused {
					st = settings.State{Retained: true}
				}
			}
			if k == settings.Toggle {
				st.On = true
			}
			r := image.Rect(x, y, x+w, y+h)
			if err := s.Control(k, r, st); err != nil {
				t.Fatalf("%v %s: %v", k, name, err)
			}
			rects[fmt.Sprintf("%v/%s", k, name)] = r
			x += w + 5
		}
		y += h + 5
	}
	return s, rects
}

func TestExactlyOneActiveOutlinePerScene(t *testing.T) {
	for k := settings.Kind(0); k < settings.KindCount; k++ {
		s, rects := board(t, k)
		out := s.Outlines()
		if len(out) != 1 || out[0] != rects[fmt.Sprintf("%v/focused", k)] {
			t.Fatalf("%v: outlines %v", k, out)
		}
		gold, _ := settings.Lookup("gold")
		// Count control borders that are gold along their whole top edge.
		n := 0
		for name, r := range rects {
			all := true
			for x := r.Min.X + 1; x < r.Max.X-1; x++ {
				if s.Img.NRGBAAt(x, r.Min.Y) != gold.Color() {
					all = false
					break
				}
			}
			if all && k != settings.Modal {
				n++
				if name != fmt.Sprintf("%v/focused", k) {
					t.Errorf("%s has a gold outline", name)
				}
			}
		}
		if k != settings.Modal && n != 1 {
			t.Errorf("%v: %d gold outlines in pixels", k, n)
		}
	}
}

func TestSecondFocusIsRefusedAndDrawsNothing(t *testing.T) {
	s := settings.NewScene(300, 100)
	if err := s.Control(settings.Card, image.Rect(0, 0, 175, 39), settings.State{Focused: true}); err != nil {
		t.Fatal(err)
	}
	before := append([]uint8(nil), s.Img.Pix...)
	err := s.Control(settings.Action, image.Rect(180, 0, 250, 21), settings.State{Focused: true})
	if !errors.Is(err, settings.ErrSecondOutline) {
		t.Fatalf("got %v", err)
	}
	for i := range before {
		if before[i] != s.Img.Pix[i] {
			t.Fatal("the refused control drew pixels")
		}
	}
	// A modal takes the one outline too; the controls beneath must not hold it.
	if err := s.Control(settings.Modal, image.Rect(0, 40, 200, 100), settings.State{Focused: true}); !errors.Is(err, settings.ErrSecondOutline) {
		t.Fatalf("modal: %v", err)
	}
}

func TestTinyControlsAreSkipped(t *testing.T) {
	s := settings.NewScene(20, 20)
	for _, r := range []image.Rectangle{image.Rect(0, 0, 7, 20), image.Rect(0, 0, 20, 7)} {
		if err := s.Control(settings.Card, r, settings.State{Focused: true}); err != nil {
			t.Fatal(err)
		}
	}
	if len(s.Outlines()) != 0 {
		t.Error("a tiny control took the outline")
	}
	if err := s.Control(settings.Modal, image.Rect(0, 0, 23, 40), settings.State{}); err != nil {
		t.Fatal(err)
	}
}

func TestStateColoursAndContrast(t *testing.T) {
	l := func(st settings.State) settings.Look { return settings.LookOf(settings.Card, st) }
	if l(settings.State{}).Edge != role("shade") || l(settings.State{Retained: true}).Edge == role("shade") {
		t.Error("retained keeps a warm keyline, resting a bronze edge")
	}
	if l(settings.State{Draft: settings.Edited}).Value != role("gold") || l(settings.State{Draft: settings.Applied}).Value != role("mint") {
		t.Error("edited is gold, applied is mint")
	}
	if l(settings.State{Focused: true}).Fill != role("focus") {
		t.Error("focus fill is the plum role")
	}
	// Enabled text meets 4.5:1 on its own fill; the outline meets 3:1.
	for name, st := range states() {
		if name == "disabled" {
			continue
		}
		look := l(st)
		if c := settings.Contrast(look.Label, look.Fill); c < 4.5 {
			t.Errorf("%s label %.2f:1", name, c)
		}
		if c := settings.Contrast(look.Value, look.Fill); c < 4.5 {
			t.Errorf("%s value %.2f:1", name, c)
		}
	}
	f := l(settings.State{Focused: true})
	if c := settings.Contrast(role("gold"), f.Fill); c < 3 {
		t.Errorf("outline %.2f:1", c)
	}
	d := l(settings.State{Disabled: true})
	t.Logf("disabled label %.2f:1, edge %.2f:1", settings.Contrast(d.Label, d.Fill), settings.Contrast(d.Edge, d.Fill))
}

func role(k string) color.NRGBA {
	r, ok := settings.Lookup(k)
	if !ok {
		panic(k)
	}
	return r.Color()
}

func TestToggleChoiceAndActionCarryTheirParts(t *testing.T) {
	s := settings.NewScene(200, 100)
	choice := image.Rect(0, 0, 120, 21)
	s.Control(settings.Choice, choice, settings.State{})
	if s.Img.NRGBAAt(5, 10) == (color.NRGBA{}) || s.Img.NRGBAAt(5, 10) == role("mid") {
		t.Error("choice shows no arrow at its left end")
	}
	off, on := settings.NewScene(40, 20), settings.NewScene(40, 20)
	r := image.Rect(2, 2, 32, 16)
	off.Control(settings.Toggle, r, settings.State{})
	on.Control(settings.Toggle, r, settings.State{On: true})
	if off.Img.NRGBAAt(6, 9) == on.Img.NRGBAAt(6, 9) || off.Img.NRGBAAt(27, 9) == on.Img.NRGBAAt(27, 9) {
		t.Error("the toggle knob does not move")
	}
	// The primary action is plum with a bright edge; undo keeps the bronze edge.
	if settings.LookOf(settings.Action, settings.State{Primary: true}).Edge != role("light") {
		t.Error("primary edge")
	}
	if settings.LookOf(settings.Action, settings.State{}).Edge != role("shade") {
		t.Error("secondary edge")
	}
	if !settings.LookOf(settings.Action, settings.State{Disabled: true, Primary: true}).Outline == false {
		t.Error("disabled primary outline")
	}
}

func TestWashRunsTopMidBase(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 4, 101))
	settings.Wash(img, img.Bounds())
	if img.NRGBAAt(0, 0) != role("top") || img.NRGBAAt(0, 100) != role("base") {
		t.Error("wash ends")
	}
	if got := img.NRGBAAt(0, 55); got != role("mid") {
		t.Errorf("55%% row %v, want the mid role", got)
	}
	last := 1e9
	for y := 0; y <= 55; y++ { // brighter to darker, never back up
		l := settings.Luminance(img.NRGBAAt(0, y))
		if l > last+1e-9 {
			t.Fatalf("wash brightens at row %d", y)
		}
		last = l
	}
}

func TestSliderGeometryAtTheFourStops(t *testing.T) {
	want := map[int]int{0: 0, 5: 6, 70: 81, 100: 115}
	for p, fill := range want {
		if got := settings.FillWidth(p); got != fill {
			t.Errorf("%d%%: fill %d, want %d", p, got, fill)
		}
		r := settings.SliderAt(159, 100, p)
		if r.Track.Dx() != 115 || r.Track.Dy() != 4 || r.Grip.Dx() != 6 || r.Grip.Dy() != 12 {
			t.Errorf("%d%%: track %v grip %v", p, r.Track, r.Grip)
		}
		if r.Fill.Dx() != fill {
			t.Errorf("%d%%: fill rect %v", p, r.Fill)
		}
		if r.Grip.Min.X != 159+fill-3 || r.Grip.Min.Y != 100+2-6 {
			t.Errorf("%d%%: grip %v is not centred on the fill end", p, r.Grip)
		}
	}
	if settings.FillWidth(-3) != 0 || settings.FillWidth(140) != 115 {
		t.Error("percent clamps")
	}
}

// sliderPixels renders one slider on a plum card and returns its parts.
func sliderPixels(p int, e settings.Edge) (*image.NRGBA, settings.SliderRects) {
	s := settings.NewScene(190, 24)
	fill := image.NewUniform(role("focus"))
	for y := 0; y < 24; y++ {
		for x := 0; x < 190; x++ {
			s.Img.Set(x, y, fill.C)
		}
	}
	return s.Img, s.Slider(30, 10, p, e, true)
}

func TestSliderEdgeVariantsAtZeroFiveSeventyHundred(t *testing.T) {
	const need = 3.0
	field, light := role("field"), role("light")
	for _, p := range []int{0, 5, 70, 100} {
		for e := settings.Edge(0); e < settings.EdgeCount; e++ {
			img, r := sliderPixels(p, e)
			g := r.Grip
			cy := g.Min.Y + 6
			if img.NRGBAAt(g.Min.X+2, cy) != role("gold") {
				t.Errorf("%d%% %v: grip body", p, e)
			}
			sepL, sepR := img.NRGBAAt(g.Min.X-1, cy), img.NRGBAAt(g.Max.X, cy)
			hasSep := e == settings.EdgeSeparator || e == settings.EdgeBoth
			if hasSep && (sepL != field || sepR != field) {
				t.Errorf("%d%% %v: separator pixels %v %v", p, e, sepL, sepR)
			}
			if !hasSep && sepL == field && p > 0 && p < 100 && sepR == field {
				t.Errorf("%d%% %v: unexpected separator", p, e)
			}
			tickL, tickR := img.NRGBAAt(30, 10-2), img.NRGBAAt(30+114, 10-2)
			hasTick := e == settings.EdgeTicks || e == settings.EdgeBoth
			// The grip covers the tick at the stop it sits on, so check the other.
			if hasTick && ((p != 0 && tickL != light) || (p != 100 && tickR != light)) {
				t.Errorf("%d%% %v: end ticks %v %v", p, e, tickL, tickR)
			}
			if !hasTick && (tickL == light || tickR == light) {
				t.Errorf("%d%% %v: unexpected ticks", p, e)
			}
			// Track body and fill are exact.
			if p > 0 && p < 100 {
				if img.NRGBAAt(30+r.Fill.Dx()+10, 11) != field && p < 90 {
					t.Errorf("%d%% %v: empty span is not the recess", p, e)
				}
			}
			// Greyscale: the grip against its neighbour on the fill side.
			if p == 5 || p == 70 {
				nb := img.NRGBAAt(g.Min.X-1, cy)
				if !hasSep {
					nb = img.NRGBAAt(g.Min.X-1, g.Min.Y+5)
				}
				grip := img.NRGBAAt(g.Min.X+2, cy)
				col, gr := settings.Contrast(grip, nb), settings.Contrast(settings.Grey(grip), settings.Grey(nb))
				if hasSep && (col < need || gr < need) {
					t.Errorf("%d%% %v: grip edge %.2f colour %.2f grey", p, e, col, gr)
				}
				// Beside the 4 px track, the grip reaches 4 px above and below it, where it sits on plum.
				if !hasSep && (e == settings.EdgeOriginal || e == settings.EdgeTicks) && col >= need {
					t.Errorf("%d%% %v: original edge %.2f:1 passes unexpectedly", p, e, col)
				}
			}
		}
	}
}

func TestEdgeContrastNumbersMatchTheDocument(t *testing.T) {
	got := map[string]settings.EdgePair{}
	for _, p := range settings.EdgeContrasts() {
		got[p.Name] = p
	}
	check := func(name string, lo, hi float64) {
		p, ok := got[name]
		if !ok || p.Contrast < lo || p.Contrast > hi || p.Grey < lo-0.2 || p.Grey > hi+0.2 {
			t.Errorf("%s: %+v outside %.2f..%.2f", name, p, lo, hi)
		}
	}
	check("fill/grip (amber/gold)", 1.40, 1.50)
	check("track/focus fill (track/plum)", 1.55, 1.65)
	check("grip/separator", 13, 14.5)
	check("tick/focus fill", 5.9, 6.2)
	// Both original pairs fail the 3:1 essential-edge target in colour and grey.
	for _, n := range []string{"fill/grip (amber/gold)", "track/focus fill (track/plum)"} {
		if got[n].Contrast >= 3 || got[n].Grey >= 3 {
			t.Errorf("%s should fail 3:1", n)
		}
	}
}

// TestWriteReviewSheets writes comparison PNGs when SETTINGS_SHEETS names a
// directory; otherwise it is skipped.
func TestWriteReviewSheets(t *testing.T) {
	dir := os.Getenv("SETTINGS_SHEETS")
	if dir == "" {
		t.Skip("set SETTINGS_SHEETS to write the review sheets")
	}
	save := func(name string, img image.Image) {
		f, err := os.Create(filepath.Join(dir, name))
		if err != nil {
			t.Fatal(err)
		}
		defer f.Close()
		if err := png.Encode(f, img); err != nil {
			t.Fatal(err)
		}
	}
	// Slider sheet: rows are edge variants, columns are 0/5/70/100, colour then grey.
	const cw, ch = 150, 26
	sheet := image.NewNRGBA(image.Rect(0, 0, cw*4, ch*int(settings.EdgeCount)*2))
	for ei := settings.Edge(0); ei < settings.EdgeCount; ei++ {
		for pi, p := range []int{0, 5, 70, 100} {
			img, _ := sliderPixelsAt(p, ei, 24, 11)
			for y := 0; y < ch; y++ {
				for x := 0; x < cw; x++ {
					c := img.NRGBAAt(x, y)
					sheet.SetNRGBA(pi*cw+x, int(ei)*ch+y, c)
					sheet.SetNRGBA(pi*cw+x, (int(settings.EdgeCount)+int(ei))*ch+y, settings.Grey(c))
				}
			}
		}
	}
	save("slider-edges.png", sheet)
	b, _ := board(t, settings.Card)
	save("control-states.png", b.Img.SubImage(image.Rect(0, 0, 1000, 330)))
}

func sliderPixelsAt(p int, e settings.Edge, x, y int) (*image.NRGBA, settings.SliderRects) {
	s := settings.NewScene(150, 26)
	for i := 0; i < len(s.Img.Pix); i += 4 {
		c := role("focus")
		s.Img.Pix[i], s.Img.Pix[i+1], s.Img.Pix[i+2], s.Img.Pix[i+3] = c.R, c.G, c.B, 255
	}
	return s.Img, s.Slider(x, y, p, e, true)
}

func TestAppliedShowsMintEdgeOnEveryKind(t *testing.T) {
	for k := settings.Category; k <= settings.Modal; k++ {
		a := settings.LookOf(k, settings.State{Draft: settings.Applied})
		c := settings.LookOf(k, settings.State{})
		if a.Edge != role("mint") || a.Edge == c.Edge {
			t.Errorf("%v: applied edge %v, clean %v", k, a.Edge, c.Edge)
		}
	}
}

func TestAppliedModalDrawsMintRing(t *testing.T) {
	r := image.Rect(10, 10, 210, 110)
	a, b := settings.NewScene(220, 120), settings.NewScene(220, 120)
	if err := a.Control(settings.Modal, r, settings.State{Draft: settings.Applied}); err != nil {
		t.Fatal(err)
	}
	if err := b.Control(settings.Modal, r, settings.State{}); err != nil {
		t.Fatal(err)
	}
	if bytes.Equal(a.Img.Pix, b.Img.Pix) {
		t.Fatal("applied modal looks the same as clean")
	}
}
