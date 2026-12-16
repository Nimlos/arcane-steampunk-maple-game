package main

import (
	"image"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
)

// The V key cycles the player's look: the grey box, which is the default, the
// animated traveller, and the traveller over the collision box. The choice is
// drawing only: the simulation and its commands are the same in each. Setting
// ARCANE_TRAVELLER to 1 starts on the traveller.
const (
	viewKey      = ebiten.KeyV
	travellerEnv = "ARCANE_TRAVELLER"
)

type lookMode int

const (
	lookBox lookMode = iota
	lookTraveller
	lookTravellerBox
	lookCount
)

// traveller holds what drawing the traveller needs: the atlas texture, built
// once, and one animation per room so a room resumes where it paused.
type traveller struct {
	atlas *travellerframes.Atlas
	sheet *ebiten.Image
	anims [playtest.Count]*travellerview.Anim
	mode  lookMode
}

func newTraveller(s *playtest.Session) (*traveller, error) {
	atlas, img, err := travellerframes.Load()
	if err != nil {
		return nil, err
	}
	t := &traveller{atlas: atlas, sheet: ebiten.NewImageFromImage(img)}
	cur := s.Current
	for r := range playtest.Count {
		s.Current = r
		t.anims[r] = travellerview.New(atlas, s.World())
	}
	s.Current = cur
	return t, nil
}

// observe advances the room's animation after its world stepped.
func (t *traveller) observe(room playtest.Room, w *sim.World, c sim.Command) {
	t.anims[room].Observe(w, c)
}

// draw draws the traveller's current frame with its planted sole at the
// player's feet, mirrored around that anchor when facing left. It reads the
// animation and changes nothing. The traveller is drawn fully opaque, also
// while contact protection runs. A flash is drawn for each hit the simulation
// confirmed, its spark on the monster's center, on top of the traveller.
func (t *traveller) draw(dst *ebiten.Image, room playtest.Room, feet, cam image.Point) {
	a := t.anims[room]
	src := t.sheet.SubImage(t.atlas.Rect(a.Frame())).(*ebiten.Image)
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Translate(float64(-t.atlas.AnchorX), float64(-t.atlas.AnchorY))
	if a.Facing() < 0 {
		op.GeoM.Scale(-1, 1)
	}
	op.GeoM.Translate(float64(feet.X), float64(feet.Y))
	dst.DrawImage(src, op)
	for _, f := range a.Flashes() {
		img := t.sheet.SubImage(t.atlas.Rect(f.Frame)).(*ebiten.Image)
		fo := &ebiten.DrawImageOptions{}
		fo.GeoM.Translate(float64(-travellerview.FlashSparkX), float64(-travellerview.FlashSparkY))
		if a.Facing() < 0 {
			fo.GeoM.Scale(-1, 1)
		}
		fo.GeoM.Translate(float64(hud.Pixels(f.X)-cam.X), float64(hud.Pixels(f.Y)-cam.Y))
		dst.DrawImage(img, fo)
	}
}
