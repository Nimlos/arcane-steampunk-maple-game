package main

import (
	"log"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/uiparts/settings"
)

// The Settings cabinet proof is an isolated view of the pieces in
// internal/uiparts/settings. 7 opens it and steps to the next sheet: the panel
// layout, the states of each control kind, then the slider edges. 1, 2 or 3
// close it. It reads no world state, the world does not step while it is open,
// and it is not the live Settings menu.
const settingsProofKey = ebiten.KeyDigit7

type settingsProof struct {
	open    bool
	page    int // the sheet shown
	img     *ebiten.Image
	labels  []settings.Label
	failure string
}

func (p *settingsProof) show(i int) {
	sh, err := settings.ProofSheet(i)
	if err != nil || sh == nil {
		if err == nil {
			err = errNoSheet
		}
		log.Print("settings proof: ", err)
		p.failure = err.Error()
		return
	}
	p.img, p.labels = ebiten.NewImageFromImage(sh.Img), sh.Labels
}

type proofError string

func (e proofError) Error() string { return string(e) }

const errNoSheet = proofError("no such sheet")

// update reports whether the proof took the tick.
func (p *settingsProof) update() bool {
	if inpututil.IsKeyJustPressed(settingsProofKey) {
		if p.open {
			p.page = (p.page + 1) % settings.SheetCount
		}
		p.open = true
		p.show(p.page)
		return true
	}
	for _, k := range []ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if p.open && inpututil.IsKeyJustPressed(k) {
			p.open = false
			return false
		}
	}
	return p.open
}

func (p *settingsProof) draw(screen *ebiten.Image) {
	if p.failure != "" || p.img == nil {
		ebitenutil.DebugPrintAt(screen, "SETTINGS PROOF FAILED: "+p.failure, 8, 8)
		return
	}
	screen.DrawImage(p.img, nil)
	for _, l := range p.labels {
		ebitenutil.DebugPrintAt(screen, l.Text, l.X, l.Y)
	}
}
