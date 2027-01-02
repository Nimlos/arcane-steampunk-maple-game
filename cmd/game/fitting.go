package main

import (
	"image"
	"image/draw"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/avatar"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/portrait"
	"arcanesteampunk/internal/travellerframes"

	"github.com/hajimehoshi/ebiten/v2"
)

// The editor owns three small idle strips. Choosing another colour never
// decodes a combat sheet, starts a trial, or advances the player's world.
type fittingRoom struct {
	idle        [3]outfitPreview
	figures     map[string]*ebiten.Image
	portrait    *ebiten.Image
	cameo       *ebiten.Image
	draft       appearance.Look
	tick        int
	sessionOnly bool
}

type outfitPreview struct {
	fit          *avatar.Template
	strip        *image.NRGBA
	img          *ebiten.Image
	cell, foot   image.Point
	frames, hold int
}

func (p *outfitPreview) load(job string) error {
	fit, err := avatar.Load(job)
	if err != nil {
		return err
	}
	var src image.Image
	p.cell, p.foot, p.frames, p.hold = image.Pt(64, 64), image.Pt(32, 56), 24, 6
	cols := 24
	if job == avatar.Field {
		_, src, err = travellerframes.FieldAtlas()
		if err == nil {
			cols = src.Bounds().Dx() / p.cell.X
		}
	} else {
		src, err = avatar.Uniform(job, nil)
		if job == avatar.Vanguard {
			p.cell, p.foot, p.frames, p.hold = image.Pt(144, 96), image.Pt(56, 84), 4, 10
			cols = 4
		}
	}
	if err != nil {
		return err
	}
	p.fit = fit
	r := image.Rect(0, 0, p.cell.X*cols, p.cell.Y*(p.frames/cols))
	p.strip = image.NewNRGBA(r)
	draw.Draw(p.strip, r, src, image.Point{}, draw.Src)
	p.img = ebiten.NewImage(r.Dx(), r.Dy())
	return nil
}

func (p *outfitPreview) draw(dst *ebiten.Image, x, y, scale, tick int) {
	n, cols := tick/p.hold%p.frames, p.img.Bounds().Dx()/p.cell.X
	min := image.Pt(n%cols*p.cell.X, n/cols*p.cell.Y)
	cell := p.img.SubImage(image.Rectangle{Min: min, Max: min.Add(p.cell)}).(*ebiten.Image)
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(-p.foot.X), float64(-p.foot.Y))
	op.GeoM.Scale(float64(scale), float64(scale))
	op.GeoM.Translate(float64(x), float64(y))
	dst.DrawImage(cell, &op)
}

func (g *game) updateFitting() error {
	w, room := &g.gate.Menu.Wardrobe, &g.fitting
	if w.TakeApply() {
		if err := g.look.dress(w.Look); err != nil {
			return err
		}
		room.figures = nil
		room.sessionOnly = !saveAppearance(w.Look)
	}
	if g.gate.Menu.CharacterDeep() && room.figures == nil {
		room.figures = make(map[string]*ebiten.Image, len(charscreen.Figures))
		for i, name := range charscreen.Figures {
			figure, err := portrait.Figure(i, w.Look)
			if err != nil {
				return err
			}
			room.figures[name] = ebiten.NewImageFromImage(figure)
		}
	}
	if !w.Editing {
		room.tick = 0
		return nil
	}
	if !g.gate.Holding() {
		room.tick++
	}
	if room.idle[0].img != nil && room.draft == w.Draft {
		return nil
	}
	for i, job := range []string{avatar.Field, avatar.Machinist, avatar.Vanguard} {
		p := &room.idle[i]
		if p.img == nil {
			if err := p.load(job); err != nil {
				return err
			}
		}
		if err := p.fit.Fit(p.strip, w.Draft); err != nil {
			return err
		}
		p.img.WritePixels(p.strip.Pix)
	}
	figure, err := portrait.Figure(0, w.Draft)
	if err != nil {
		return err
	}
	if room.portrait == nil {
		room.portrait = ebiten.NewImageFromImage(figure)
		room.cameo = ebiten.NewImage(52, 52)
	} else {
		room.portrait.WritePixels(figure.Pix)
	}
	// Trim the high-resolution portrait at the shoulder for the round
	// frame above the lineup. Keep the eye on the same spot for each cut.
	crop := image.NewNRGBA(room.cameo.Bounds())
	for y := range 52 {
		for x := range 52 {
			dx, dy := 2*x-51, 2*y-51
			if dx*dx+dy*dy <= 52*52 {
				crop.SetNRGBA(x, y, figure.NRGBAAt(90+x, 4+y))
			}
		}
	}
	room.cameo.WritePixels(crop.Pix)
	room.draft = w.Draft
	return nil
}

func (g *game) drawFitting(screen *ebiten.Image, device *settings.Profile) {
	w := &g.gate.Menu.Wardrobe
	b := blockout{dst: screen}
	screen.Fill(pigment(dialogueShade))
	drawOps(screen, invscreen.Panel(image.Rect(4, 4, 271, 314)))
	drawOps(screen, invscreen.Panel(image.Rect(275, 4, 636, 314)))
	drawOps(screen, invscreen.FooterFrame())
	b.label(137, 27, 19, gold, "Appearance")
	b.line(20, 43, 254, 43, 1, copper)
	b.atlasGoal(137, 43)
	for f := range appearance.Count {
		b.feature(w, f)
	}
	keys := device.Glyph
	b.label(455, 27, 18, gold, menu.OutfitViews[w.Preview])
	for i, button := range []settings.Buttons{settings.L, settings.R} {
		x := 310 + 290*i
		b.plaque(x-18, 16, 36, 22, 4, dialogueEnamel)
		b.label(x, 27, 14, ivory, keys[button])
		b.chevron(x+(1-2*i)*30, 27, 2*i-1, gold)
	}
	r := image.Rect(287, 41, 624, 280)
	b.rect(r.Min.X-1, r.Min.Y-1, r.Dx()+2, r.Dy()+2, copper)
	dst := screen.SubImage(r).(*ebiten.Image)
	// Use the same terrace as Attributes. Its lit stone keeps dark hair and
	// the job outlines legible even when the expedition is in a dim room.
	terrace := characterSheet("character-caelbridge/caelbridge.png")
	var scene ebiten.DrawImageOptions
	scene.GeoM.Scale(2, 2)
	scene.GeoM.Translate(223, -160)
	scene.ColorScale.Scale(.80, .79, .86, 1)
	dst.DrawImage(terrace, &scene)
	feet := r.Max.Y - 6
	if w.Preview == 0 {
		b.cameo(g.fitting.cameo)
		for i, x := range []int{335, 418, 494} {
			g.fitting.idle[i].draw(dst, x, feet, 2, g.fitting.tick)
			b.label([]int{333, 420, 554}[i], 295, 14, ivory, menu.OutfitViews[i+1])
		}
	} else if w.Preview == len(menu.OutfitViews)-1 {
		var op ebiten.DrawImageOptions
		op.GeoM.Scale(2, 2)
		op.GeoM.Translate(238, 46)
		dst.DrawImage(g.fitting.portrait, &op)
		b.label(455, 295, 14, ivory, "Character portrait")
	} else {
		x, scale := 455, 4
		if w.Preview == 3 {
			x, scale = 395, 3
		}
		g.fitting.idle[w.Preview-1].draw(dst, x, feet, scale, g.fitting.tick)
		b.label(455, 295, 14, ivory, "Outfit preview")
	}
	if g.gate.Holding() {
		b.label(320, 340, 13, gold, "Reconnect the controller and release every button")
		return
	}
	b.label(71, 340, 14, ivory, "Up / Down   Select")
	b.label(207, 340, 14, ivory, "Left / Right   Change")
	b.label(340, 340, 14, ivory, keys[settings.X]+"   Reset")
	b.label(460, 340, 14, mint, keys[settings.A]+"   Apply")
	b.label(576, 340, 14, ivory, keys[settings.B]+"   Cancel")
}

func (b blockout) cameo(face *ebiten.Image) {
	const x, y = 455, 105
	for _, d := range []int{-1, 1} {
		for j := range 3 {
			b.line(x+d*48, y+4*j-5, x+d*(96-j*13), y+4*j-5, 3, dialogueShade)
			b.line(x+d*48, y+4*j-5, x+d*(96-j*13), y+4*j-5, 1, gold)
		}
		b.atlasGoal(x+d*98, y-5)
	}
	b.dot(x, y, 58, dialogueShade)
	b.dot(x, y, 56, copper)
	b.dot(x, y-1, 55, gold)
	b.dot(x, y, 54, dialogueNavy)
	b.dot(x, y, 52, 0xa7a0ce)
	var op ebiten.DrawImageOptions
	op.GeoM.Scale(2, 2)
	op.GeoM.Translate(x-52, y-52)
	b.dst.DrawImage(face, &op)
	b.atlasGoal(x, y+55)
}

func (b blockout) feature(w *menu.Wardrobe, f appearance.Feature) {
	r := menu.FeatureRow(f)
	y := r.Min.Y + 18
	label, value := ivory, gold
	if f == w.Focus {
		b.plaque(r.Min.X, r.Min.Y, r.Dx(), r.Dy(), 5, gold)
		b.plaque(r.Min.X+1, r.Min.Y+1, r.Dx()-2, r.Dy()-2, 5, 0x52304b)
		label, value = gold, ivory
	} else {
		b.plaque(r.Min.X, r.Min.Y, r.Dx(), r.Dy(), 4, 0x261e3a)
	}
	b.label(64, y, 15, label, f.Label())
	b.chevron(118, y, -1, value)
	b.chevron(244, y, 1, value)
	yText := y
	if ramp := w.Draft.Colors(f); ramp != (appearance.Ramp{}) {
		yText -= 4
		b.rect(150, y+7, 62, 7, dialogueShade)
		for i, ink := range ramp {
			b.rect(151+i*15, y+8, 15, 5, int(ink))
		}
	}
	b.label(181, yText, 15, value, w.Draft.Label(f))
}

func (b blockout) chevron(x, y, dir, ink int) {
	for n := -4; n <= 4; n++ {
		b.rect(x+dir*(2-max(n, -n)), y+n, 2, 1, ink)
	}
}
