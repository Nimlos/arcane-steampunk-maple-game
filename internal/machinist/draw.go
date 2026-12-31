package machinist

import (
	"bytes"
	"fmt"
	"image/color"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/text/v2"
	"github.com/hajimehoshi/ebiten/v2/vector"
)

type artwork struct {
	gear     mechanisms
	atlas    *travellerframes.Atlas
	operator operatorArt
	dewclaw  *ebiten.Image
	scene    *scenestudy.Study
	layers   [][]*ebiten.Image
	places   []scenestudy.Placement
	font     *text.GoTextFaceSource
}

func (a *artwork) load() error {
	atlas, _, err := travellerframes.Load()
	if err != nil {
		return err
	}
	a.atlas = atlas
	if err := a.operator.load(); err != nil {
		return err
	}
	crab, err := creatureview.Sheet(level.KindOrdinary)
	if err != nil {
		return err
	}
	a.dewclaw = ebiten.NewImageFromImage(crab)
	a.scene, err = scenestudy.LoadLayers(art.FS, "scenes/expedition-reedbank/scene.json", view.Width, view.Height)
	if err != nil {
		return err
	}
	for i, sp := range a.scene.Sprites {
		var frames []*ebiten.Image
		for _, im := range sp.Frames {
			frames = append(frames, ebiten.NewImageFromImage(im))
		}
		a.layers = append(a.layers, frames)
		a.scene.Sprites[i].Frames = nil
	}
	if err := a.gear.load(); err != nil {
		return err
	}
	a.font, err = text.NewGoTextFaceSource(bytes.NewReader(fonts.Bold()))
	return err
}

const (
	ink   = 0x191b32
	cream = 0xfff6d9
	gold  = 0xffd06a
	mint  = 0x78f4db
	coral = 0xff846e
)

func pigment(c int) color.NRGBA {
	return color.NRGBA{R: byte(c >> 16), G: byte(c >> 8), B: byte(c), A: 255}
}

func rect(d *ebiten.Image, x, y, w, h, c int) {
	vector.FillRect(d, float32(x), float32(y), float32(w), float32(h), pigment(c), false)
}

func (a *artwork) label(d *ebiten.Image, x, y, size, c int, msg string) {
	face := &text.GoTextFace{Source: a.font, Size: float64(size)}
	if x < 0 {
		x += view.Width - int(text.Advance(msg, face))
	}
	var op text.DrawOptions
	op.GeoM.Translate(float64(x), float64(y))
	op.ColorScale.ScaleWithColor(pigment(c))
	text.Draw(d, msg, face, &op)
}

func (g *Game) feedback() {
	s := g.Snap
	k := &g.Kit
	g.fx.observe(g)
	g.noticeTicks = max(0, g.noticeTicks-1)
	var msg string
	switch {
	case s.NeedMP > 0:
		msg = fmt.Sprintf("Need %d MP", s.NeedMP)
	case k.Bubble.Absorbed > 0:
		msg = fmt.Sprintf("Bubble Glass   ·   %d absorbed", k.Bubble.Absorbed)
	case k.PressHit:
		msg = "Caught by the press"
	case k.Wheel.Blocked:
		msg = "Landing blocked"
	case k.Wheel.Shock:
		msg = "Wheel caught the blow"
	case k.Wheel.Swapped:
		msg = "Swapped"
	case k.Wheel.Thrown:
		msg = "Wheel away"
	case k.Assembly.Remote:
		msg = "Wheel spent   ·   Grand Assembly"
	case k.Assembly.Built:
		msg = "Grand Assembly"
	case k.Assembly.Strike:
		msg = "Grand Assembly   ·   Miss"
		if n := len(k.Assembly.Hits); n > 0 {
			msg = fmt.Sprintf("Grand Assembly   ·   %d caught", n)
		}
	case k.Assembly.Rejected:
		msg = "Assembly unavailable"
	case k.Grenade.Blocked:
		msg = "Grenade   ·   No clear landing"
	case k.Grenade.Armed && !k.Grenade.Burst:
		msg = "Gravity Grenade   ·   Armed"
	case k.Grenade.Burst && s.Close == nil:
		msg = fmt.Sprintf("Gravity burst   ·   %d hit", len(k.Grenade.Hits))
	case s.Blocked && k.Full:
		msg = "Bubble Glass   ·   Shield ready"
	case s.Blocked:
		msg = "Blocked"
	case s.Recalled && s.GuardTicks > 0 && k.Full && k.EnhancedGlass:
		msg = "Braced"
	case s.Recalled:
		msg = "Recalled"
	case s.Close != nil:
		switch hits := s.Close.Hits; len(hits) {
		case 0:
			msg = "Miss"
		case 1:
			msg = fmt.Sprintf("Caught  #%d", hits[0].TargetID)
		case 2:
			msg = "Both caught"
		}
	}
	if k.Refunded > 0 {
		msg += fmt.Sprintf("   +%d MP", k.Refunded)
	}
	if msg != "" {
		g.notice, g.noticeTicks = msg, 60
	}
}

func (g *Game) Draw(d *ebiten.Image) {
	cam := g.CameraX()
	g.places = g.scene.Place(g.places, cam, (g.tick%scenestudy.AmbientTicks)*1000/sim.TicksPerSecond)
	for _, p := range g.places {
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(float64(p.X), float64(p.Y))
		op.ColorScale.ScaleAlpha(float32(p.Opacity) / 100)
		d.DrawImage(g.layers[p.Layer][p.Frame], &op)
	}
	g.devices(d, cam)
	// Keep the shell silhouettes and their health bars in front of the
	// closing plates so both victims are visible on the contact tick.
	p := g.World.Player
	x, y := hud.Pixels(p.X)-cam, hud.Pixels(p.Y)
	g.machinist(d, cam, x, y)
	for i, m := range g.World.Monsters {
		x, y := hud.Pixels(m.X)-cam, hud.Pixels(m.Y)
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(float64(x-creatureview.AnchorX), float64(y-creatureview.AnchorY))
		d.DrawImage(g.dewclaw.SubImage(creatureview.Rect(g.herd.Pose(i).Frame)).(*ebiten.Image), &op)
		if !m.Removed {
			rect(d, x-10, y-31, 20, 5, ink)
			rect(d, x-9, y-30, 18*m.HP/m.Body.MaxHP, 3, coral)
		}
	}
	if !g.stacked() {
		g.pod(d, cam)
	}
	g.impacts(d, cam, x, y)
	g.drawCopper(d, cam, x, y)
	g.hud(d)
}
