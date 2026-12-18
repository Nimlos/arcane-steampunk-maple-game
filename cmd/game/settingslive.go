package main

import (
	"image"
	"image/draw"
	"reflect"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	ui "arcanesteampunk/internal/uiparts/settings"
	"arcanesteampunk/internal/uiparts/settings/preview"
	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
	"github.com/hajimehoshi/ebiten/v2/text/v2"
)

// Only the preview changes every tick. Cache the measured cabinet between edits.
type settingsScreen struct {
	view                    *menu.SettingsView
	last                    menu.SettingsFrame
	cabinet, window, dialog *ebiten.Image
	pixels                  *image.NRGBA
	slider                  *menu.SettingsHit
	pads                    int
}

func (p *settingsScreen) pointer(b *menu.Buttons) {
	if p.view == nil || p.view.Last() == nil {
		return
	}
	v := p.view
	f := v.Last()
	x, y := ebiten.CursorPosition()
	_, dy := ebiten.Wheel()
	if f.Dialog == nil && dy != 0 && image.Pt(x, y).In(menu.ListClip) {
		if dy > 0 {
			v.Wheel(-1)
		} else {
			v.Wheel(1)
		}
	}
	if !ebiten.IsMouseButtonPressed(ebiten.MouseButtonLeft) {
		v.Release()
		p.slider = nil
	}
	if inpututil.IsMouseButtonJustPressed(ebiten.MouseButtonLeft) {
		if f.Dialog == nil && v.Press(x, y) {
			return
		}
		if hit, ok := f.HitAt(x, y); ok {
			b.Pointer = &hit
			if hit.Kind == menu.HitSlider {
				p.slider = &hit
			}
		}
	} else if f.Dialog == nil && v.Dragging() {
		v.DragTo(y)
	} else if f.Dialog == nil && p.slider != nil {
		b.Pointer = p.slider
	}
	b.PointerX = x
}

func (p *settingsScreen) update(s *settings.Session) error {
	if p.window == nil {
		p.pixels = image.NewNRGBA(image.Rect(0, 0, preview.Width, preview.Height))
		p.window = ebiten.NewImage(preview.Width, preview.Height)
	}
	f := p.view.Layout(s)
	state := *f
	state.Preview.Phase = 0
	if p.cabinet == nil || !reflect.DeepEqual(state, p.last) {
		if err := p.paint(f, s.Profile); err != nil {
			return err
		}
		p.last = state
	}
	v := f.Preview
	in := preview.Inputs{Tick: v.Phase, Paused: s.M.ManualPause, ReduceFlashing: s.M.Value("accessibility.reduce_flashing") == 1, ReduceMotion: s.M.Value("accessibility.reduce_motion") == 1, Self: v.Self, Party: v.Party, Others: v.Others}
	if err := preview.RenderInto(p.pixels, in); err != nil {
		return err
	}
	p.window.WritePixels(p.pixels.Pix)
	return nil
}

func (p *settingsScreen) draw(dst *ebiten.Image) {
	dst.DrawImage(p.cabinet, nil)
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(menu.PreviewRect.Min.X), float64(menu.PreviewRect.Min.Y))
	dst.DrawImage(p.window, &op)
	if p.last.Dialog != nil {
		dst.DrawImage(p.dialog, nil)
	}
}

func drawRun(dst *ebiten.Image, r menu.SettingsRun) {
	if r.Text == "" {
		return
	}
	if !r.Clip.Empty() {
		dst = dst.SubImage(r.Clip).(*ebiten.Image)
	}
	face := mustFace(r.Size)
	var op text.DrawOptions
	op.GeoM.Translate(float64(r.X), float64(r.Baseline)-face.Metrics().HAscent)
	op.ColorScale.ScaleWithColor(menu.Palette[r.Role])
	text.Draw(dst, r.Text, face, &op)
}

func (p *settingsScreen) paint(f *menu.SettingsFrame, profile *settings.Profile) error {
	canvas := ui.NewScene(menu.ScreenW, menu.ScreenH)
	img := canvas.Img
	fill := func(r image.Rectangle, key string) {
		role, _ := ui.Lookup(key)
		draw.Draw(img, r, image.NewUniform(role.Color()), image.Point{}, draw.Src)
	}
	fill(img.Bounds(), "base")
	var err error
	paint := func(pieces ...ui.Piece) {
		if err == nil {
			err = ui.PaintPiece(img, pieces...)
		}
	}
	control := func(k ui.Kind, r image.Rectangle, st ui.State) {
		if err == nil {
			err = canvas.Control(k, r, st)
		}
	}
	var runs []menu.SettingsRun
	add := func(labels ...menu.SettingsRun) { runs = append(runs, labels...) }
	for _, r := range f.Panes {
		ui.Wash(img, r)
		paint(ui.Frame(r)...)
	}
	for _, pt := range f.Stars {
		paint(ui.StarAt(pt.X, pt.Y))
	}
	for _, t := range f.TopTabs {
		add(t.Label)
	}
	for _, pt := range f.TopDivs {
		paint(ui.SeparatorAt(pt.X, pt.Y-7))
	}
	paint(ui.UnderlineAt(f.Underline.Min.X, f.Underline.Min.Y, f.Underline.Dx())...)
	paint(ui.GlintAt(f.Glint.X, f.Glint.Y))
	for i, x := range []int{5, 609} {
		paint(ui.ShoulderAt(x, 4, i == 1))
		label := profile.Glyph[[]settings.Buttons{settings.L, settings.R}[i]]
		add(menu.SettingsRun{Text: label, Size: 11, X: x + 13 - int(text.Advance(label, mustFace(11))/2), Baseline: 16, Role: menu.RoleGold})
	}
	for _, r := range f.Rules {
		paint(ui.TitleRuleAt(r.X, r.Y, r.W, r.X+r.W/2)...)
	}
	add(f.Title, f.Heading, f.Status)
	for _, plate := range f.Plates {
		control(ui.Category, plate.Rect, plate.State)
		if plate.Edited {
			paint(ui.DiamondAt(plate.Diamond.X, plate.Diamond.Y))
		}
		add(plate.Label)
	}
	canvas.Img = img.SubImage(f.ListClip).(*image.NRGBA)
	for _, card := range f.Cards {
		if card.Visible.Empty() {
			continue
		}
		control(ui.Card, card.Rect, card.State)
		add(card.Labels...)
		add(card.Value)
		add(card.Reason...)
		if card.Unavailable {
			continue
		}
		if card.Kind == ui.Card {
			origin := card.Slider.Track.Min
			canvas.Slider(origin.X, origin.Y, card.Percent, ui.EdgeOriginal, true)
		} else if err == nil {
			arrows := card.Chevron
			err = ui.Paint(canvas.Img, ui.ChoiceArrows(arrows[0].Min.X, arrows[1].Max.X, arrows[0].Min.Y+3))
		}
	}
	canvas.Img = img
	add(f.EmptyText...)
	fill(f.Scroll.Track, "field")
	if f.Scroll.Active {
		fill(f.Scroll.Thumb, "gold")
	} else {
		fill(f.Scroll.Thumb, "shade")
	}
	b := f.Playback
	control(ui.Action, b.Rect, b.State)
	if !b.Keycap.Empty() {
		paint(ui.Keycap(b.Keycap.Min.X, b.Keycap.Min.Y, b.Keycap.Dx())...)
	}
	add(f.PreviewTitle, b.KeycapRun, b.Label, f.Warning, f.Caption, f.Notice)
	for _, a := range []menu.SettingsAction{f.Undo, f.Apply} {
		control(ui.Action, a.Rect, a.State)
		add(a.Label)
	}
	paint(ui.Footer(4, 324, 632)...)
	for _, g := range f.Footer {
		w := max(ui.StdKeycap, int(g.Glyph.Width)+9)
		paint(ui.Keycap(g.Rect.Min.X+19-w/2, menu.FooterY-8, w)...)
		if g.Glyph.Text == profile.Adjust {
			paint(ui.ChoiceArrows(g.Rect.Min.X+12, g.Rect.Min.X+26, menu.FooterY)...)
			add(g.Label)
		} else {
			add(g.Glyph, g.Label)
		}
	}
	if err != nil {
		return err
	}
	if p.cabinet == nil {
		p.cabinet = ebiten.NewImage(menu.ScreenW, menu.ScreenH)
	}
	p.cabinet.WritePixels(img.Pix)
	for _, r := range runs {
		drawRun(p.cabinet, r)
	}
	if d := f.Dialog; d != nil {
		overlay := ui.NewScene(menu.ScreenW, menu.ScreenH)
		if err := overlay.Control(ui.Modal, d.Rect, ui.State{}); err != nil {
			return err
		}
		for _, o := range d.Options {
			if err := overlay.Control(ui.Action, o.Rect, o.State); err != nil {
				return err
			}
		}
		if p.dialog == nil {
			p.dialog = ebiten.NewImage(menu.ScreenW, menu.ScreenH)
		}
		field, _ := ui.Lookup("field")
		shade := field.Color()
		shade.A = 150
		p.dialog.Fill(shade)
		layer := ebiten.NewImageFromImage(overlay.Img)
		p.dialog.DrawImage(layer, nil)
		layer.Deallocate()
		drawRun(p.dialog, d.Title)
		for _, r := range d.Message {
			drawRun(p.dialog, r)
		}
		for _, o := range d.Options {
			drawRun(p.dialog, o.Label)
		}
	}
	return nil
}
