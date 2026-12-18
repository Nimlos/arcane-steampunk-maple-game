package settings_test

import (
	"image"
	"testing"

	"arcanesteampunk/internal/uiparts/settings"
)

func TestFivePixelGuttersBetweenPanels(t *testing.T) {
	if settings.Gutter != 5 {
		t.Fatal("Gutter must be 5")
	}
	p := settings.Panels()
	for i := 0; i < 2; i++ {
		if g := p[i+1].Min.X - p[i].Max.X; g != 5 {
			t.Errorf("gutter %d is %d px", i, g)
		}
	}
	if p[0].Min.X != 4 || 640-p[2].Max.X != 4 {
		t.Errorf("outer margins are %d and %d, want 4", p[0].Min.X, 640-p[2].Max.X)
	}
	for i, w := range []int{129, 214, 279} {
		if p[i].Dx() != w || p[i].Min.Y != 34 || p[i].Dy() != 280 {
			t.Errorf("panel %d is %v", i, p[i])
		}
	}
}

func TestGutterColumnsStayClearOfFramesAndWash(t *testing.T) {
	sh, err := settings.ProofSheet(0)
	if err != nil {
		t.Fatal(err)
	}
	p := settings.Panels()
	field := sh.Img.NRGBAAt(p[0].Max.X+2, 100)
	for i := 0; i < 2; i++ {
		for x := p[i].Max.X; x < p[i+1].Min.X; x++ {
			for y := p[i].Min.Y; y < p[i].Max.Y; y++ {
				if c := sh.Img.NRGBAAt(x, y); c != field {
					t.Fatalf("gutter pixel (%d,%d) is %v, want the backdrop %v", x, y, c, field)
				}
			}
		}
	}
	for i := range p {
		if sh.Img.NRGBAAt(p[i].Min.X, p[i].Min.Y+40) == field {
			t.Errorf("panel %d left rail missing", i)
		}
		if sh.Img.NRGBAAt(p[i].Max.X-1, p[i].Min.Y+40) == field {
			t.Errorf("panel %d right rail missing", i)
		}
	}
}

func TestContentStaysInsideEveryPanelFrame(t *testing.T) {
	for i, r := range settings.Panels() {
		c := settings.FrameContent(r)
		if c.Min.X-r.Min.X != settings.ContentInset || r.Max.X-c.Max.X != settings.ContentInset || c.Empty() {
			t.Errorf("panel %d content %v inside %v", i, c, r)
		}
	}
}

func TestControlSheetsHaveExactlyOneOutline(t *testing.T) {
	for i := 0; i < settings.SheetCount; i++ {
		sh, err := settings.ProofSheet(i)
		if err != nil || sh == nil {
			t.Fatalf("sheet %d: %v", i, err)
		}
		if sh.Img.Bounds() != image.Rect(0, 0, 640, 360) {
			t.Errorf("sheet %d is %v", i, sh.Img.Bounds())
		}
		if len(sh.Labels) == 0 {
			t.Errorf("sheet %d has no captions", i)
		}
		want := 0
		if i >= 1 && i <= int(settings.KindCount) {
			want = 1
		}
		if len(sh.Outlines) != want {
			t.Errorf("sheet %d has outlines %v, want %d", i, sh.Outlines, want)
		}
	}
	if sh, _ := settings.ProofSheet(settings.SheetCount); sh != nil {
		t.Error("a sheet past the last must be nil")
	}
}

// The debug font draws 6 px wide cells whose ink sits in rows 2 to 13 of 16.
// Nothing but the flat backdrop may lie under a caption.
func TestCaptionsStayClearOfArt(t *testing.T) {
	for i := 0; i < settings.SheetCount; i++ {
		sh, err := settings.ProofSheet(i)
		if err != nil {
			t.Fatal(err)
		}
		for _, l := range sh.Labels {
			box := image.Rect(l.X, l.Y+2, l.X+6*len(l.Text)+2, l.Y+14)
			if !box.In(sh.Img.Bounds()) {
				t.Errorf("sheet %d: caption %q at %v leaves the screen", i, l.Text, box)
				continue
			}
			bg := sh.Img.NRGBAAt(box.Min.X, box.Min.Y)
		scan:
			for y := box.Min.Y; y < box.Max.Y; y++ {
				for x := box.Min.X; x < box.Max.X; x++ {
					if c := sh.Img.NRGBAAt(x, y); c != bg {
						t.Errorf("sheet %d: caption %q has art %v under it at (%d,%d)", i, l.Text, c, x, y)
						break scan
					}
				}
			}
		}
	}
}

func TestSliderSheetKeepsEverySliderOnScreen(t *testing.T) {
	sh, err := settings.ProofSheet(settings.SheetCount - 1)
	if err != nil {
		t.Fatal(err)
	}
	bg := sh.Img.NRGBAAt(639, 30)
	for y := 24; y < 174; y++ {
		for x := 632; x < 640; x++ {
			if c := sh.Img.NRGBAAt(x, y); c != bg {
				t.Fatalf("slider art %v at (%d,%d) is inside the right margin", c, x, y)
			}
		}
	}
}
