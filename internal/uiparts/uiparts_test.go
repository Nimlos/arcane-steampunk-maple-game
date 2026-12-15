package uiparts

import (
	"bytes"
	"image"
	"os"
	"testing"
)

// Criterion 1: the embedded sheet is the approved study, unchanged.
func TestSheetIsTheApprovedStudy(t *testing.T) {
	want, err := os.ReadFile("../../docs/art/studies/brass-ui/ui.png")
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(sheetPNG, want) {
		t.Error("brass-ui.png differs from docs/art/studies/brass-ui/ui.png")
	}
	img, err := Sheet()
	if err != nil {
		t.Fatal(err)
	}
	if got := img.Bounds(); got != image.Rect(0, 0, 1280, 360) {
		t.Errorf("sheet is %v, want 1280x360", got)
	}
	for _, r := range []image.Rectangle{PanelSrc, RowSrc, TrackSrc, GoldThumbSrc, GreyThumbSrc,
		GlobeSrc(HP, Empty), GlobeSrc(HP, Full), GlobeSrc(MP, Empty), GlobeSrc(MP, Full)} {
		if !r.In(img.Bounds()) {
			t.Errorf("source %v is outside the sheet", r)
		}
	}
}

// covered reports whether the pieces tile dst exactly, with no overlap.
func covered(ps []Piece, dst image.Rectangle) bool {
	area := 0
	for _, p := range ps {
		if !p.Dst.In(dst) || p.Src.Dx() != p.Dst.Dx() || p.Src.Dy() != p.Dst.Dy() {
			return false
		}
		area += p.Dst.Dx() * p.Dst.Dy()
	}
	return area == dst.Dx()*dst.Dy()
}

// Criterion 1: panels at native and integer scales keep 20x20 corners and
// draw each pixel of the frame once (corners plus thin rules), whatever the size.
func TestPanelKeepsCornersAtEverySize(t *testing.T) {
	for _, scale := range []int{1, 2, 3} {
		for _, r := range []image.Rectangle{
			image.Rect(8, 36, 140, 314), image.Rect(146, 36, 402, 314), image.Rect(0, 0, 40*scale, 40*scale),
			image.Rect(180, 118, 460, 222),
		} {
			ps := Panel(r)
			frame := 0
			for _, p := range ps {
				frame += p.Dst.Dx() * p.Dst.Dy()
			}
			want := 4*panelCorner*panelCorner + 2*panelEdge*(r.Dx()-2*panelCorner) + 2*panelEdge*(r.Dy()-2*panelCorner)
			if frame != want {
				t.Errorf("panel %v: %d pixels, want %d (centre stays clear)", r, frame, want)
			}
			corner := image.Rect(r.Min.X, r.Min.Y, r.Min.X+20, r.Min.Y+20)
			found := false
			for _, p := range ps {
				if p.Dst == corner && p.Src == image.Rect(PanelSrc.Min.X, PanelSrc.Min.Y, PanelSrc.Min.X+20, PanelSrc.Min.Y+20) {
					found = true
				}
			}
			if !found {
				t.Errorf("panel %v has no fixed top-left corner", r)
			}
		}
	}
	if Panel(image.Rect(0, 0, 39, 100)) != nil {
		t.Error("a panel narrower than the minimum drew pieces")
	}
}

// Criterion 1: the track and both thumbs fill their rectangles exactly.
func TestScrollbarPartsFillTheirRectangles(t *testing.T) {
	tr := image.Rect(100, 62, 107, 296)
	if !covered(Track(tr), tr) {
		t.Error("track pieces do not tile the track")
	}
	for _, h := range []int{MinThumbHeight, 40, 232} {
		th := image.Rect(101, 63, 106, 63+h)
		for _, active := range []bool{true, false} {
			ps := Thumb(th, active)
			if active && h >= gripRows+2 {
				ps = ps[:len(ps)-1] // the grip draws over the body
			}
			if !covered(ps, th) {
				t.Errorf("thumb height %d active %v does not tile", h, active)
			}
		}
	}
	// The gold thumb carries a grip; the grey one is plain.
	th := image.Rect(101, 63, 106, 63+40)
	if len(Thumb(th, true)) <= len(Thumb(th, false)) {
		t.Error("the gold thumb has no grip")
	}
}

// Criterion 2: both meters have the three states, each a different part of
// the sheet, and the value plate sits inside the globe.
func TestMeterFrames(t *testing.T) {
	seen := map[image.Rectangle]bool{}
	for _, k := range []Kind{HP, MP} {
		for _, l := range []Level{Empty, Half, Full} {
			s := GlobeSrc(k, l)
			if seen[s] || s.Dx() != 72 || s.Dy() != 80 {
				t.Errorf("globe %v %v: %v duplicates or is the wrong size", k, l, s)
			}
			seen[s] = true
		}
	}
	at := image.Pt(10, 20)
	if p := Globe(MP, Half, at); p.Dst != image.Rect(10, 20, 82, 100) {
		t.Errorf("globe drawn at %v", p.Dst)
	}
	if pt := PlateText(at); !pt.In(image.Rect(10, 20, 82, 100)) || pt.Dx() != 49 || pt.Dy() != 11 {
		t.Errorf("plate text %v", pt)
	}
	for _, c := range []struct {
		cur, max int
		want     Level
	}{{0, 120, Empty}, {-4, 120, Empty}, {1, 120, Half}, {60, 120, Half}, {119, 120, Half}, {120, 120, Full}, {130, 120, Full}, {0, 0, Empty}} {
		if got := LevelOf(c.cur, c.max); got != c.want {
			t.Errorf("LevelOf(%d,%d) = %v, want %v", c.cur, c.max, got, c.want)
		}
	}
}

// Criterion 1: the repeated rules come only from the outer band of the sheet's
// panel, so no list row or scrollbar baked into it shows inside a panel.
func TestPanelRulesStayInOuterBand(t *testing.T) {
	for _, p := range Panel(image.Rect(0, 0, 300, 200)) {
		if p.Dst.Dx() == panelCorner && p.Dst.Dy() == panelCorner {
			continue
		}
		s := PanelSrc
		inBand := p.Src.Max.X <= s.Min.X+panelEdge || p.Src.Min.X >= s.Max.X-panelEdge ||
			p.Src.Max.Y <= s.Min.Y+panelEdge || p.Src.Min.Y >= s.Max.Y-panelEdge
		if !inBand {
			t.Errorf("rule piece %v reaches into the panel body", p.Src)
		}
	}
}
