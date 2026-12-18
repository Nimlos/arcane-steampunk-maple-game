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

func TestProofSheetsHaveOneOutlineOnTheirKind(t *testing.T) {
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
	}
	if sh, _ := settings.ProofSheet(settings.SheetCount); sh != nil {
		t.Error("a sheet past the last must be nil")
	}
}
