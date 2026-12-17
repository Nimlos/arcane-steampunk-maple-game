package main

import (
	"image"
	"log"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellermap"
	"arcanesteampunk/internal/view"
)

// The traveller mapping proof is an isolated view. 5 opens it and 1, 2 or 3
// close it. It compares the original and the world-palette mapped pose 146
// (collar, profile, palm, cape and boots) on a subdued field. It reads no
// world state, the world does not step while it is open, and it changes no
// atlas: the mapped pose is built in memory from the shared atlas.
const proofKey = ebiten.KeyDigit5

const (
	proofZoom  = 5 // region close-ups
	proofPose  = 146
	proofPoseZ = 2
)

type proofScreen struct {
	open    bool
	loaded  bool
	failure string
	orig    *ebiten.Image
	mapped  *ebiten.Image
}

func (p *proofScreen) load() {
	if p.loaded {
		return
	}
	p.loaded = true
	a, img, err := travellerframes.Load()
	if err == nil {
		var m *image.NRGBA
		o := travellermap.Frame(a, img, proofPose)
		if m, err = travellermap.Map(o); err == nil {
			err = travellermap.Check(o, m)
			p.orig, p.mapped = ebiten.NewImageFromImage(o), ebiten.NewImageFromImage(m)
		}
	}
	if err != nil {
		log.Print("traveller proof: ", err)
		p.failure = err.Error()
	}
}

// update reports whether the proof took the tick.
func (p *proofScreen) update() bool {
	if inpututil.IsKeyJustPressed(proofKey) {
		p.open = true
		p.load()
	}
	for _, k := range []ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if p.open && inpututil.IsKeyJustPressed(k) {
			p.open = false
			return false
		}
	}
	return p.open
}

func blitScaled(dst, src *ebiten.Image, from image.Rectangle, at image.Point, z int) {
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Scale(float64(z), float64(z))
	op.GeoM.Translate(float64(at.X), float64(at.Y))
	dst.DrawImage(src.SubImage(from).(*ebiten.Image), op)
}

func (p *proofScreen) draw(screen *ebiten.Image) {
	screen.Fill(travellermap.Field)
	if p.failure != "" {
		ebitenutil.DebugPrintAt(screen, "TRAVELLER PROOF FAILED: "+p.failure, 8, 8)
		return
	}
	ebitenutil.DebugPrintAt(screen, "TRAVELLER MAPPING PROOF  pose 146  original above, world palette below", 4, 2)
	x := 8
	for _, r := range travellermap.Regions {
		ebitenutil.DebugPrintAt(screen, r.Name, x, 18)
		blitScaled(screen, p.orig, r.Box, image.Pt(x, 32), proofZoom)
		blitScaled(screen, p.mapped, r.Box, image.Pt(x, 32+16*proofZoom+8), proofZoom)
		x += r.Box.Dx()*proofZoom + 8
	}
	full := p.orig.Bounds()
	y := 32 + 2*16*proofZoom + 24
	ebitenutil.DebugPrintAt(screen, "pose 146 at 2x: original, mapped; 1x pair right", 8, y-14)
	blitScaled(screen, p.orig, full, image.Pt(8, y), proofPoseZ)
	blitScaled(screen, p.mapped, full, image.Pt(8+travellermap.Size*proofPoseZ+8, y), proofPoseZ)
	blitScaled(screen, p.orig, full, image.Pt(8+2*travellermap.Size*proofPoseZ+40, y), 1)
	blitScaled(screen, p.mapped, full, image.Pt(8+2*travellermap.Size*proofPoseZ+40+travellermap.Size, y), 1)
	ebitenutil.DebugPrintAt(screen, "1-3 rooms", 4, view.Height-14)
}
