package main

import (
	"fmt"
	"image"
	"strings"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"

	"github.com/hajimehoshi/ebiten/v2"
)

// The profile shows only jobs the traveller can actually see in the Journal.
// Keep the order of the three contracts even as their categories change.
type profileJob struct {
	title, status string
}

func profileJobs(j *quest.Journal) (jobs []profileJob, filed int) {
	for _, st := range []quest.Status{quest.Completed, quest.Active, quest.Available} {
		for _, e := range j.Flat(st) {
			status := st.String()
			switch {
			case st == quest.Completed:
				filed++
				status = "Filed"
			case j.Ready(e.ID):
				status = "Report due"
			case st == quest.Active:
				status = fmt.Sprintf("Active   %d/%d", j.Progress(e.ID), e.Quest.Goal)
			}
			jobs = append(jobs, profileJob{e.Quest.Title, status})
		}
	}
	return jobs, filed
}

// Match the hunt HUD's controller prompt on the travel menu pages.
func expeditionSkillButton(w *sim.World) string {
	if slot := w.ChordSkillSlot(); slot >= 0 {
		return hud.ChordLabel(slot)
	}
	return hud.SkillButtonLabel
}

func profileSkill(w *sim.World, pad bool) (string, string) {
	switch {
	case w.Progress.Skill != sim.NoSkill:
		key := "L"
		if pad {
			key = expeditionSkillButton(w)
		}
		return expeditionSkillName(w.Progress.Skill), "Use " + key + " in a hunt"
	case w.CanChoose():
		key := "Enter"
		if pad {
			key = "Start"
		}
		return "Spend 1 point in Skills", "or press " + key + " in the field"
	default:
		return "First skill", fmt.Sprintf("Earn %d more XP in hunts", w.Progression.Level1XP-w.Progress.XP)
	}
}

func (g *game) drawExpeditionProfile(screen *ebiten.Image) bool {
	m, s := g.gate.Menu, g.route
	if s == nil || !m.CharacterActive() || !m.LiveJournal() || m.CharacterDeep() {
		return false
	}
	_, device := m.Atlas()
	if m.Wardrobe.Editing {
		g.drawFitting(screen, device)
		return true
	}
	keys := device.Glyph
	pad := device == settings.Controller
	drawOps(screen, invscreen.Bar(menu.TabNames, m.Tab, keys[settings.L], keys[settings.R]))
	for _, r := range []image.Rectangle{
		image.Rect(4, 34, 227, 314), image.Rect(232, 34, 431, 119),
		image.Rect(436, 34, 636, 119), image.Rect(232, 124, 636, 314),
	} {
		drawOps(screen, invscreen.Panel(r))
	}
	drawOps(screen, invscreen.FooterFrame())
	b := blockout{dst: screen}
	w := s.World
	b.label(81, 54, 19, gold, "Traveller")
	b.plaque(148, 43, 64, 22, 5, dialogueEnamel)
	b.label(180, 54, 14, ivory, fmt.Sprintf("Lv  %d", w.Progress.Level))
	b.rect(14, 70, 203, 156, copper)
	g.profilePortrait(screen, image.Rect(15, 71, 216, 225))
	b.plaque(21, 230, 188, 22, 4, dialogueEnamel)
	hintStyle := "Down    Appearance"
	if pad {
		hintStyle = "D-pad down    Appearance"
	}
	b.label(115, 241, 14, mint, hintStyle)
	if g.fitting.sessionOnly {
		b.plaque(22, 194, 187, 20, 4, dialogueShade)
		b.label(115, 204, 13, gold, "Look kept for this session")
	}
	hp, maxHP := w.HP()
	b.profileMeter(264, "HP", hp, maxHP, 0xff8167)
	b.profileMeter(289, "XP", w.Progress.XP, w.Progression.Level1XP, mint)
	if n := w.Progress.AttributePoints; n > 0 {
		b.label(115, 306, 13, mint, fmt.Sprintf("%d attribute %s to spend", n, map[bool]string{true: "point", false: "points"}[n == 1]))
	}

	skill, guide := profileSkill(w, pad)
	b.label(331, 59, 17, gold, skill)
	b.line(253, 76, 410, 76, 1, copper)
	b.atlasGoal(331, 76)
	b.label(331, 94, 14, ivory, guide)

	progress := g.journey.chart.Progress(s.Visited)
	b.label(536, 57, 16, gold, fmt.Sprintf("Areas visited    %d / %d", len(s.Visited), len(progress)))
	if len(progress) > 9 {
		b.rect(465, 76, 142, 4, slate)
		b.rect(465, 76, 142*len(s.Visited)/len(progress), 4, mint)
	} else {
		for i, index := range progress {
			stop := g.journey.chart.Stops[index]
			x := 466 + i*20
			b.dot(x, 78, 6, slate)
			if s.Visited[stop.ID] {
				b.dot(x, 78, 4, mint)
			}
			if s.Map.ID == stop.ID {
				b.atlasGoal(x, 78)
			}
		}
	}
	note := s.Map.Name
	if s.Vein && s.Map.Location == nil {
		note = "Reedbank vein found"
	}
	size := 13
	for size > 10 && !fonts.Fits(engineMetrics{}, note, float64(size), 180) {
		size--
	}
	b.label(536, 98, size, ivory, note)

	jobs, filed := profileJobs(s.Quests)
	b.label(343, 145, 17, gold, "Commission reports")
	b.label(566, 145, 14, mint, fmt.Sprintf("%d / 3  filed", filed))
	b.line(247, 161, 620, 161, 1, copper)
	for i := range 3 {
		y := 181 + i*28
		if i >= len(jobs) {
			b.dot(262, y, 4, slate)
			b.line(280, y, 609, y, 1, slate)
			continue
		}
		job := jobs[i]
		color := gold
		if i < filed {
			color = mint
			b.line(256, y, 260, y+4, 2, mint)
			b.line(260, y+4, 268, y-5, 2, mint)
		} else {
			b.plaque(245, y-12, 378, 24, 4, 0x49304b)
			b.atlasGoal(262, y)
		}
		w := int((engineMetrics{}).Advance(job.title, 15))
		b.label(280+w/2, y, 15, ivory, job.title)
		b.label(564, y, 14, color, job.status)
	}
	b.line(247, 256, 620, 256, 1, copper)
	hint := expeditionGuide(s).direction
	if filed == 3 {
		hint = "All three reports filed. Read the pickers’ note in the Journal."
	}
	lines := fonts.Wrap(engineMetrics{}, hint, 14, 370)
	for i, line := range lines {
		b.label(434, 283+(2*i+1-len(lines))*8, 14, ivory, line)
	}
	if g.gate.Holding() {
		b.label(320, 340, 13, gold, "Reconnect the controller and release every button")
		return true
	}
	toggle, trial := "Tab", "C"
	if pad {
		toggle, trial = "Back", "ZL"
	}
	b.label(61, 340, 14, ivory, keys[settings.A]+"   Journal")
	b.label(146, 340, 14, ivory, keys[settings.X]+"   Map")
	b.label(229, 340, 14, ivory, keys[settings.Y]+"   Attributes")
	b.label(342, 340, 14, mint, trial+"   Machinist trial")
	b.label(477, 340, 14, mint, keys[settings.ZR]+"   Vanguard trial")
	b.label(584, 340, 14, ivory, toggle+"   Close")
	return true
}

func (b blockout) profileMeter(y int, label string, current, limit, tint int) {
	b.label(29, y, 13, ivory, label)
	b.rect(47, y-4, 89, 8, slate)
	if fill := hud.Fill(current, limit, 89); fill > 0 {
		b.rect(47, y-4, fill, 8, tint)
	}
	b.label(176, y, 13, ivory, fmt.Sprintf("%d / %d", current, limit))
}

// The idle portrait sits over the current landscape. Crop at
// the traveller's position but keep the inset inside the map at both ends.
// Reading a portrait never advances combat, animations or the ferry clock.
func (g *game) profileLandscape(screen *ebiten.Image, r image.Rectangle) {
	s := g.route
	a := g.journey.areas[s.Map.ID]
	if a == nil {
		screen.SubImage(r).(*ebiten.Image).Fill(pigment(greySky))
		return
	}
	dst := screen.SubImage(r).(*ebiten.Image)
	cam := s.CameraX()
	const scale = 2
	width := (r.Dx() + scale - 1) / scale
	left := min(max(0, pixels(s.World.Player.X)-cam-width/2), 640-width)
	feet := r.Max.Y - 6
	for _, p := range a.place(nil, s.Map.ID, cam, s) {
		// Isolate the traveller from other people on the platform.
		if strings.HasPrefix(a.study.Scene.Layers[p.Layer].ID, "NPC ") {
			continue
		}
		img, x := a.layer(s.Map.ID, s.GateClosed(), p)
		if img == nil {
			continue
		}
		var op ebiten.DrawImageOptions
		op.GeoM.Scale(scale, scale)
		op.GeoM.Translate(float64(r.Min.X+scale*(x-left)), float64(feet+scale*(p.Y-s.Map.Floor)))
		op.ColorScale.Scale(.60, .63, .73, 1)
		op.ColorScale.ScaleAlpha(float32(p.Opacity) / 100)
		dst.DrawImage(img, &op)
	}
}

func (g *game) profilePortrait(screen *ebiten.Image, r image.Rectangle) {
	g.profileLandscape(screen, r)
	const scale = 3
	dst := screen.SubImage(r).(*ebiten.Image)
	feet := r.Max.Y - 6
	look := g.look
	idle, _ := look.atlas.Tag("Idle")
	src := look.sheet.SubImage(look.atlas.Rect(idle.First)).(*ebiten.Image)
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(-look.atlas.AnchorX), float64(-look.atlas.AnchorY))
	op.GeoM.Scale(scale, scale)
	op.GeoM.Translate(float64(r.Min.X+r.Dx()/2), float64(feet))
	dst.DrawImage(src, &op)
}
