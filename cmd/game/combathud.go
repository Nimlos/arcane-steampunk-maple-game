package main

import (
	"image/color"
	"log"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts"
)

// hudStudyKey opens the combat overlay study. The study reads the menu's
// buttons, ZL on Z or LT and ZR on C or RT, and assigns nothing outside it.
const hudStudyKey = ebiten.KeyDigit8

// pixel asks icon for one white pixel.
const pixel combathud.Icon = -1

type hudStudy struct {
	open   bool
	seeded bool
	state  *combathud.State
	icons  map[combathud.Icon]*ebiten.Image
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
		effects := 100
		if m.Settings != nil {
			effects = m.Settings.M.AppliedValue("interface.self")
		}
		s.open, s.state = true, combathud.New(effects)
		s.state.Hold(in)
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
	case r.Open != "" && !m.OpenQuest(r.Open):
		log.Print("combat hud: no journal entry for ", r.Open)
	}
	return true
}

func (s *hudStudy) draw(dst *ebiten.Image, m *menu.Menu) {
	for _, op := range combathud.Layout(s.state, m.Quests, m.Skills) {
		r := op.Rect
		switch op.Kind {
		case combathud.OpFill:
			// Fill replaces pixels, so see-through fills are blended.
			if op.Color.A == 255 {
				fillRect(dst, r, op.Color)
				break
			}
			o := &ebiten.DrawImageOptions{}
			o.GeoM.Scale(float64(r.Dx()), float64(r.Dy()))
			o.GeoM.Translate(float64(r.Min.X), float64(r.Min.Y))
			o.ColorScale.ScaleWithColor(op.Color)
			dst.DrawImage(s.icon(pixel), o)
		case combathud.OpOutline:
			if op.Color.A == 255 {
				outline(dst, r, op.Color)
				break
			}
			for _, side := range [4][4]int{{r.Min.X, r.Min.Y, r.Max.X, r.Min.Y + 1}, {r.Min.X, r.Max.Y - 1, r.Max.X, r.Max.Y}, {r.Min.X, r.Min.Y, r.Min.X + 1, r.Max.Y}, {r.Max.X - 1, r.Min.Y, r.Max.X, r.Max.Y}} {
				o := &ebiten.DrawImageOptions{}
				o.GeoM.Scale(float64(side[2]-side[0]), float64(side[3]-side[1]))
				o.GeoM.Translate(float64(side[0]), float64(side[1]))
				o.ColorScale.ScaleWithColor(op.Color)
				dst.DrawImage(s.icon(pixel), o)
			}
		case combathud.OpText:
			printColor(dst, op.Text, r.Min.X, r.Min.Y, op.Color)
		case combathud.OpIcon:
			o := &ebiten.DrawImageOptions{}
			o.GeoM.Scale(float64(r.Dx()/combathud.IconSize), float64(r.Dy()/combathud.IconSize))
			o.GeoM.Translate(float64(r.Min.X), float64(r.Min.Y))
			o.ColorScale.ScaleWithColor(op.Color)
			dst.DrawImage(s.icon(op.Icon), o)
		case combathud.OpGlobe:
			drawPieces(dst, []uiparts.Piece{uiparts.Globe(op.Meter, uiparts.Half, r.Min)})
		}
	}
}

// icon returns the white image of i, built once. A negative icon is one
// white pixel.
func (s *hudStudy) icon(i combathud.Icon) *ebiten.Image {
	if img := s.icons[i]; img != nil {
		return img
	}
	if s.icons == nil {
		s.icons = map[combathud.Icon]*ebiten.Image{}
	}
	var img *ebiten.Image
	if i < 0 {
		img = ebiten.NewImage(1, 1)
		img.Fill(color.White)
	} else {
		img = ebiten.NewImage(combathud.IconSize, combathud.IconSize)
		for y, row := range i.Bitmap() {
			for x, c := range row {
				if c == '#' {
					img.Set(x, y, color.White)
				}
			}
		}
	}
	s.icons[i] = img
	return img
}
