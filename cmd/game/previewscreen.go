package main

import (
	"image"
	"log"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/travellermap"
	"arcanesteampunk/internal/uiparts/settings/preview"
	"arcanesteampunk/internal/view"
)

// The Settings combat preview study is an isolated view. 6 opens it and 1, 2
// or 3 close it. Left and right change page. On the live page P pauses, F and
// M toggle the two reductions and L changes the intensities. It reads no
// world state and the world does not step while it is open. The Settings menu
// does not use it: #119 connects the preview there.
const previewKey = ebiten.KeyDigit6

type previewScreen struct {
	open    bool
	study   *preview.Study
	buf     *image.NRGBA
	windows []*ebiten.Image // one native window per panel
	failure string
}

// update reports whether the study took the tick.
func (p *previewScreen) update() bool {
	if inpututil.IsKeyJustPressed(previewKey) {
		p.open = true
		p.study = preview.NewStudy()
		return true
	}
	if !p.open {
		return false
	}
	for _, k := range []ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if inpututil.IsKeyJustPressed(k) {
			p.open = false
			return false
		}
	}
	c := preview.StudyCommand{
		Pause:    inpututil.IsKeyJustPressed(ebiten.KeyP),
		Flashing: inpututil.IsKeyJustPressed(ebiten.KeyF),
		Motion:   inpututil.IsKeyJustPressed(ebiten.KeyM),
		Levels:   inpututil.IsKeyJustPressed(ebiten.KeyL),
	}
	if inpututil.IsKeyJustPressed(ebiten.KeyArrowRight) {
		c.Page++
	}
	if inpututil.IsKeyJustPressed(ebiten.KeyArrowLeft) {
		c.Page--
	}
	if err := p.study.Step(c); err != nil {
		p.fail(err)
	}
	return true
}

func (p *previewScreen) fail(err error) {
	if p.failure == "" {
		log.Print("combat preview: ", err)
		p.failure = err.Error()
	}
}

func (p *previewScreen) draw(screen *ebiten.Image) {
	screen.Fill(travellermap.Field)
	ebitenutil.DebugPrintAt(screen, "SETTINGS COMBAT PREVIEW  "+p.study.Title(), 4, 2)
	if p.buf == nil {
		p.buf = image.NewNRGBA(image.Rect(0, 0, preview.Width, preview.Height))
	}
	for i, pn := range p.study.Panels() {
		if err := pn.RenderInto(p.buf); err != nil {
			p.fail(err)
			break
		}
		if i == len(p.windows) {
			p.windows = append(p.windows, ebiten.NewImage(preview.Width, preview.Height))
		}
		// Every pixel is opaque or zero, so straight and premultiplied agree.
		p.windows[i].WritePixels(p.buf.Pix)
		blitScaled(screen, p.windows[i], p.buf.Rect, pn.At, pn.Scale)
		ebitenutil.DebugPrintAt(screen, pn.Caption, pn.At.X, pn.At.Y-16)
	}
	if p.failure != "" {
		ebitenutil.DebugPrintAt(screen, "COMBAT PREVIEW FAILED: "+p.failure, 8, 18)
	}
	ebitenutil.DebugPrintAt(screen, p.study.Note(), 64, 324)
	ebitenutil.DebugPrintAt(screen, "LEFT/RIGHT page  live: P pause  F less flashing  M less motion  L levels  1-3 rooms", 4, view.Height-16)
}
