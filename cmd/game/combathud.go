package main

import (
	"image"
	"image/color"
	"log"
	"math"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
	"github.com/hajimehoshi/ebiten/v2/text/v2"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
)

// hudStudyKey opens the combat overlay study. The study reads the menu's
// buttons, ZL on Z or LT and ZR on C or RT, and assigns nothing outside it.
const hudStudyKey = ebiten.KeyDigit8

type hudStudy struct {
	open   bool
	seeded bool
	state  *combathud.State
	pix    *image.RGBA
	canvas *ebiten.Image
	// fromJournal is set when View HUD opened the study, so B returns to the
	// Journal.
	fromJournal bool
}

// view shows the tracker as the Journal left it, without seeding it.
func (s *hudStudy) view(m *menu.Menu, in combathud.Input) {
	if !s.open {
		s.open, s.state = true, combathud.New(m.SelfEffects())
	}
	s.seeded, s.fromJournal = true, true
	s.state.Hold(in)
}

// input turns this tick's buttons into the study's.
func (s *hudStudy) input(b menu.Buttons, gamepads []ebiten.GamepadID) combathud.Input {
	held := func(k settings.Buttons) bool { return b.SettingsInput.Held&k != 0 }
	in := combathud.Input{
		Up: b.Up, Down: b.Down, Confirm: b.Confirm, Cancel: b.Cancel,
		Busy: held(settings.Y), Effects: held(settings.X),
		ZL: ebiten.IsKeyPressed(ebiten.KeyZ),
		ZR: ebiten.IsKeyPressed(ebiten.KeyC) || held(settings.ZR),
	}
	for _, id := range gamepads {
		in.ZL = in.ZL || ebiten.IsStandardGamepadButtonPressed(id, ebiten.StandardGamepadButtonFrontBottomLeft)
	}
	return in
}

// update handles the study's keys and, while it is open, steps it. play is
// false on ticks the menu takes. It reports whether the study took the tick.
func (s *hudStudy) update(m *menu.Menu, in combathud.Input, play bool) bool {
	if !play {
		if s.open {
			s.state.Hold(in)
		}
		return false
	}
	if !s.open {
		if !inpututil.IsKeyJustPressed(hudStudyKey) {
			return false
		}
		if !s.seeded {
			combathud.Seed(m.Quests)
			s.seeded = true
		}
		s.open, s.state, s.fromJournal = true, combathud.New(m.SelfEffects()), false
		s.state.Hold(in)
	} else if inpututil.IsKeyJustPressed(hudStudyKey) {
		s.open = false
		return true
	}
	for _, k := range []ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if inpututil.IsKeyJustPressed(k) {
			s.open = false
			return false
		}
	}
	r := s.state.Step(in, m.Quests.Tracker())
	switch {
	case r.Close:
		s.open = false
		if s.fromJournal {
			s.fromJournal = false
			m.ReturnFromHUD()
		}
	case r.Open != "" && !m.OpenQuest(r.Open):
		log.Print("combat hud: no journal entry for ", r.Open)
	}
	return true
}

// draw uploads the composed picture and draws its live text over it.
func (s *hudStudy) draw(dst *ebiten.Image, m *menu.Menu) {
	if s.canvas == nil {
		s.pix = image.NewRGBA(combathud.Screen)
		s.canvas = ebiten.NewImage(combathud.Screen.Dx(), combathud.Screen.Dy())
	}
	f := combathud.Compose(s.pix, s.state, m.Quests, m.Skills)
	s.canvas.WritePixels(s.pix.Pix)
	dst.DrawImage(s.canvas, nil)
	for _, l := range f.Labels {
		drawHUDLabel(dst, l)
	}
}

// drawHUDLabel draws l centred on its point, its corner on a whole pixel.
func drawHUDLabel(dst *ebiten.Image, l combathud.Label) {
	face := mustFace(l.Size)
	m := face.Metrics()
	x := math.Round(l.X - text.Advance(l.Text, face)/2)
	y := math.Round(l.Y - (m.HAscent+m.HDescent)/2)
	at := func(dx, dy float64, c color.NRGBA) {
		o := &text.DrawOptions{}
		o.GeoM.Translate(x+dx, y+dy)
		o.ColorScale.ScaleWithColor(c)
		text.Draw(dst, l.Text, face, o)
	}
	if l.Edge.A > 0 {
		for _, d := range [8][2]float64{{-1, -1}, {0, -1}, {1, -1}, {-1, 0}, {1, 0}, {-1, 1}, {0, 1}, {1, 1}} {
			at(d[0], d[1], l.Edge)
		}
	}
	at(0, 0, l.Color)
}
