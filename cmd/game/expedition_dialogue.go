package main

import (
	"image"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

// The marker belongs to the painted speaker. The exchange itself stays in
// screen space, clear of the HUD, exit markers and both standing figures.
func (b blockout) conversation(s *expedition.Session, art *expeditionArt) {
	if s.World.Choice.Open {
		return
	}
	if d := s.Dialogue; d != nil {
		panel := blockout{dst: b.dst}
		if d.PickersNote {
			panel.pickersNote(d, art)
			return
		}
		panel.exchange(d, art, s.Map.ID)
		return
	}
	if s.AtTeaLift() {
		b.fieldMarker(expedition.TeaX, s.Map.Floor-8, "", "Ride lift", true)
		return
	}
	name, x, floor, nearby := s.Speaker()
	if name == "" || x+b.x < 0 || x+b.x >= view.Width {
		return
	}
	// Avoid painting over the traveller's face when jumping past the desk.
	p := &s.World.Player
	if dx := pixels(p.X) - x; !p.Grounded && dx > -60 && dx < 60 {
		return
	}
	action := ""
	switch {
	case s.Map.ID == "plaza" && s.Quests.Status(expedition.ContractID) == quest.Available:
		action = "Contract"
	case s.Map.ID == "landing":
		first, second, third := s.Quests.Status(expedition.ContractID), s.Quests.Status(expedition.OrchardContractID), s.Quests.Status(expedition.SluiceContractID)
		switch {
		case s.Quests.Ready(expedition.ContractID) || s.Quests.Ready(expedition.OrchardContractID) || s.Quests.Ready(expedition.SluiceContractID):
			action = "Report"
		case first == quest.Completed && second == quest.Available, second == quest.Completed && third == quest.Available:
			action = "Contract"
		case nearby:
			action = "Talk"
		}
	case nearby:
		action = "Talk"
	}
	// Fit below the keel or the courier bridge. Leave the guide's face clear.
	y := floor - 79
	if s.Map.ID == expedition.Keelward || s.Map.ID == expedition.Veyra {
		x += art.areas[s.Map.ID].guide.shift
		y = floor - 71
		if !nearby {
			b.plaque(x-10, y-6, 20, 13, 3, gold)
			b.plaque(x-9, y-5, 18, 11, 3, dialogueNavy)
			for i := range 3 {
				b.rect(x-6+i*5, y-1, 3, 3, gold)
			}
			return
		}
	}
	// Leave a gap beside the gangway even with the longest prompt.
	minLeft := 0
	if s.Map.ID == "landing" {
		minLeft = 156
	}
	b.speechMarker(x, y, action, nearby, minLeft)
}

const (
	dialogueNavy   = 0x171c35
	dialogueShade  = 0x100f22
	dialogueEnamel = 0x263552
	dialogueJade   = 0x21535b
)

// A clipped corner echoes the brass fittings on the passenger carriage.
func (b blockout) plaque(x, y, w, h, cut, col int) {
	b.shape(col, x+cut, y, x+w-cut, y, x+w, y+cut, x+w, y+h-cut,
		x+w-cut, y+h, x+cut, y+h, x, y+h-cut, x, y+cut)
}

func (b blockout) speechMarker(x, y int, action string, nearby bool, minLeft int) {
	accent := gold
	if nearby {
		accent = mint
	}
	// Only the two quest actions need a caption from across the room.
	width := 28
	if action != "" {
		width += 6 + int((engineMetrics{}).Advance(action, 14))
	}
	if nearby {
		width += 44
	}
	left := max(minLeft, x-width/2)
	b.plaque(left-2, y-13, width+4, 26, 6, dialogueShade)
	b.shape(dialogueShade, x-8, y+11, x+8, y+11, x, y+19)
	b.shape(accent, x-6, y+10, x+6, y+10, x, y+16)
	b.plaque(left, y-11, width, 22, 5, accent)
	b.plaque(left+1, y-10, width-2, 20, 4, dialogueNavy)
	for i := 0; i < 3; i++ {
		b.rect(left+7+i*5, y-1, 3, 3, accent)
	}
	if action != "" {
		right := left + width - 9
		if nearby {
			right -= 44
			b.plaque(right+8, y-8, 40, 16, 3, dialogueJade)
			b.label(right+28, y, 13, ivory, "J / X")
		}
		b.label((left+25+right)/2, y, 14, ivory, action)
	}
}

func (b blockout) fieldMarker(x, y int, label, action string, near bool) {
	if x+b.x < 0 || x+b.x >= view.Width {
		return
	}
	accent := gold
	if near {
		label, accent = "UP   "+action, mint
	}
	// Keep the leaf on the west spillway visible behind the Watch ledge.
	if action == "Watch" {
		y -= 36
	}
	// Keep the patrol and the traveller visible below the prompt.
	cx := min(max(x, 54-b.x), view.Width-54-b.x)
	b.plaque(cx-49, y-84, 98, 23, 5, accent)
	b.plaque(cx-48, y-83, 96, 21, 4, dialogueNavy)
	b.label(cx, y-73, 14, ivory, label)
	b.shape(dialogueNavy, x-8, y-57, x+8, y-57, x, y-46)
	b.shape(accent, x-6, y-56, x+6, y-56, x, y-48)
}

// Compare the three actual orchard sprites at 3x while the hunt is paused.
func (b blockout) fruitDetail(area *landscape, top int) {
	for i, id := range []string{"Fresh fruit", "Forked rind", "Bitten core"} {
		x := view.Width/2 + (i-1)*106
		b.plaque(x-32, top, 64, 52, 7, dialogueEnamel)
		for j, layer := range area.study.Scene.Layers {
			if layer.ID != id {
				continue
			}
			var op ebiten.DrawImageOptions
			op.GeoM.Scale(3, 3)
			op.GeoM.Translate(float64(x-24), float64(top+2))
			b.dst.DrawImage(area.textures[j][0], &op)
			break
		}
		if i < 2 {
			b.line(x+44, top+26, x+59, top+26, 1, copper)
			b.shape(gold, x+56, top+22, x+62, top+26, x+56, top+30)
		}
	}
}

const (
	exchangeWidth  = 568
	exchangeHeight = 140
	fruitInset     = 56
	speechWidth    = exchangeWidth - 64
)

func exchangePosition(room, speaker string) (top, inset int) {
	switch {
	case room == "orchard":
		return 4, fruitInset
	case room == "sluice" && speaker == "Watch ledge":
		// Keep the player on the ledge and both spillways in view.
		return 162, 0
	default:
		return 12, 0
	}
}

// Leave the brass fittings at native size. Only the quiet row below the
// heading repeats to make room for the enlarged fruit.
func (b blockout) dispatchFrame(sheet *ebiten.Image, top, inset int) {
	const left = (view.Width - exchangeWidth) / 2
	draw := func(src *ebiten.Image, y, scale int) {
		var op ebiten.DrawImageOptions
		op.GeoM.Scale(1, float64(scale))
		op.GeoM.Translate(left, float64(y))
		b.dst.DrawImage(src, &op)
	}
	if inset == 0 {
		draw(sheet, top, 1)
		return
	}
	const seam = 36
	draw(sheet.SubImage(image.Rect(0, 0, exchangeWidth, seam)).(*ebiten.Image), top, 1)
	draw(sheet.SubImage(image.Rect(0, seam, exchangeWidth, seam+1)).(*ebiten.Image), top+seam, inset)
	draw(sheet.SubImage(image.Rect(0, seam, exchangeWidth, exchangeHeight)).(*ebiten.Image), top+seam+inset, 1)
}

func speechLines(text string) ([]string, int) {
	size := 17
	lines := fonts.Wrap(engineMetrics{}, text, float64(size), speechWidth)
	if len(lines) > 2 {
		// The conductor's opening directions need a little more room.
		size = 16
		lines = fonts.Wrap(engineMetrics{}, text, float64(size), speechWidth)
	}
	return lines, size
}

func replyLegend(choices []string) string {
	switch {
	case len(choices) > 1:
		return "Left / Right   Select        Enter / A   Confirm        Esc / B   Leave"
	case len(choices) == 1 && choices[0] == "Close":
		return "Enter / A     or     Esc / B"
	default:
		return "Enter / A   Continue        Esc / B   Leave"
	}
}

func (b blockout) exchange(d *expedition.Dialogue, art *expeditionArt, room string) {
	const mid = view.Width / 2
	top, inset := exchangePosition(room, d.Speaker)
	b.dispatchFrame(art.dispatch, top, inset)
	b.label(mid, top+19, 20, gold, d.Speaker)
	if inset != 0 {
		b.fruitDetail(art.areas[room], top+34)
	}
	lines, size := speechLines(d.Text)
	for i, line := range lines {
		y := top + inset + 56 + (2*i+1-len(lines))*10
		b.label(mid, y, size, ivory, line)
	}
	const stride = 188
	y := top + inset + 94
	for i, choice := range d.Choices {
		x := mid + stride*i - (len(d.Choices)-1)*stride/2
		b.replyButton(x, y, i == d.Selected)
		if room == "sluice" && len(d.Choices) == 2 {
			// Pair the very same seals seen above the falls with their gates.
			src := image.Rect(156, 4, 180, 28).Add(image.Pt(0, i*32))
			art.feederCell(b.dst, src, x-62, y-12)
			x += 14
		}
		b.label(x, y, 16, ivory, choice)
	}
	b.label(mid, top+inset+122, 14, mint, replyLegend(d.Choices))
}

func (b blockout) replyButton(x, y int, focused bool) {
	const plum = 0x49304b
	if !focused {
		b.plaque(x-88, y-14, 176, 28, 6, fern)
		b.plaque(x-87, y-13, 174, 26, 5, dialogueEnamel)
		return
	}
	b.plaque(x-88, y-14, 176, 28, 6, gold)
	b.plaque(x-87, y-13, 174, 26, 5, dialogueShade)
	b.plaque(x-85, y-11, 170, 22, 4, gold)
	b.plaque(x-84, y-10, 168, 20, 3, plum)
	b.shape(gold, x-77, y-6, x-69, y, x-77, y+6)
}

// The last report leaves a letter that can also be read under Completed.
func (b blockout) pickersNote(d *expedition.Dialogue, art *expeditionArt) {
	const paper, ochre, rust = 0xffedc4, 0xd7a864, 0x793f31
	const top = 12
	b.dispatchFrame(art.dispatch, top, 0)
	b.label(320, top+19, 20, gold, "Bellfruit Orchard")
	b.plaque(71, top+36, 498, 70, 9, ochre)
	b.plaque(73, top+38, 494, 66, 8, paper)
	for _, x := range []int{90, 550} {
		b.line(x, top+51, x, top+91, 1, ochre)
		for _, y := range []int{top + 50, top + 92} {
			b.shape(rust, x, y-4, x+4, y, x, y+4, x-4, y)
		}
	}
	b.label(320, top+58, 20, ink, d.Text)
	b.line(140, top+73, 500, top+73, 1, ochre)
	b.label(320, top+88, 15, rust, "The orchard pickers")
	art.feederCell(b.dst, image.Rect(156, 4, 180, 28), 480, top+76)
	b.label(320, top+122, 14, ivory, "Saved in Journal     ·     Enter / A   Close")
}
