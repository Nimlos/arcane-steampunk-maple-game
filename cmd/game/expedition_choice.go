package main

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skillscreen"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

const (
	fieldChoiceInset = 34
	fieldChoiceTitle = "Spend 1 skill point"
	fieldChoiceHint  = "Left / Right   Select        Enter / A   Learn        Esc / B   Cancel"
)

// Leave space for the restart meter above the ground-level panel. On
// intermediate ledges use the unextended frame to keep the Traveller in view.
func fieldChoicePosition(w *sim.World) (top, inset int) {
	const high = view.WorldHeight - exchangeHeight - fieldChoiceInset - 4
	head, feet := hud.Pixels(w.Player.Y-w.Body.Height), hud.Pixels(w.Player.Y)
	switch {
	case head >= 28+exchangeHeight+fieldChoiceInset:
		return 28, fieldChoiceInset
	case feet <= high:
		return high, fieldChoiceInset
	case head < exchangeHeight:
		return view.WorldHeight - exchangeHeight, 0
	default:
		return min(28, head-exchangeHeight), 0
	}
}

type fieldOption struct {
	name, damage, cost string
	icon               image.Rectangle
}

// The Skills tab calls Sweep "Palm Wave". Show both names so players can
// also recognise the shorter prompt in the hunt HUD.
func expeditionSkillName(skill sim.Skill) string {
	if skill == sim.Sweep {
		return "Palm Wave (Sweep)"
	}
	return skill.String()
}

// The action strip starts with Palm Wave. The field choice starts with
// Heavy Strike.
func fieldSkill(w *sim.World, skill sim.Skill) fieldOption {
	body := w.SkillBody(skill)
	targets, cell := "one foe", 1
	if skill == sim.Sweep {
		targets, cell = "each foe", 0
	}
	return fieldOption{
		name:   expeditionSkillName(skill),
		damage: fmt.Sprintf("%d damage to %s", body.Damage, targets),
		cost:   fmt.Sprintf("%d px reach    ·    %d MP per use", hud.Pixels(body.Reach), body.MPCost),
		icon:   image.Rect(cell*24, 0, cell*24+24, 24),
	}
}

func basicComparison(w *sim.World) string {
	return fmt.Sprintf("Basic attack     ·     %d damage     ·     %d px reach     ·     Free", w.SkillBody(sim.NoSkill).Damage, hud.Pixels(w.Attack.Reach))
}

func (b blockout) fieldChoice(w *sim.World, p *hud.ChoicePanel, sheet *ebiten.Image) {
	const mid = view.Width / 2
	top, inset := fieldChoicePosition(w)
	b.dispatchFrame(sheet, top, inset)
	b.label(mid, top+19, 19, gold, fieldChoiceTitle)
	cardY, comparison := 40, 129
	if inset == 0 {
		cardY, comparison = 34, 102
	}
	for i, o := range p.Options {
		b.skillCard(mid-130+i*260, top+cardY, fieldSkill(w, o.Skill), o.Selected, inset == 0)
	}
	b.label(mid, top+comparison, 14, ivory, basicComparison(w))
	b.label(mid, top+inset+122, 14, mint, fieldChoiceHint)
}

func (b blockout) skillCard(x, y int, sk fieldOption, selected, compact bool) {
	const width = 248
	height, title, damage, cost := 74, 20, 43, 60
	if compact {
		height, title, damage, cost = 60, 16, 34, 48
	}
	left := x - width/2
	cx, cy := left+37, y+max(20, title+1)
	if selected {
		b.plaque(left, y, width, height, 7, gold)
		b.plaque(left+1, y+1, width-2, height-2, 6, dialogueShade)
		b.plaque(left+3, y+3, width-6, height-6, 5, gold)
		b.plaque(left+4, y+4, width-8, height-8, 4, 0x49304b)
		b.shape(gold, left+11, cy-6, left+18, cy, left+11, cy+6)
	} else {
		b.plaque(left, y, width, height, 7, fern)
		b.plaque(left+1, y+1, width-2, height-2, 6, dialogueNavy)
	}
	b.dot(cx, cy, 15, gold)
	b.dot(cx, cy, 14, ink)
	drawOps(b.dst, []charscreen.Op{{
		Kind: charscreen.Sprite, Sheet: skillscreen.Actions, Src: sk.icon,
		At: image.Rect(cx-12, cy-12, cx+12, cy+12),
	}})
	b.label(x+17, y+title, 17, gold, sk.name)
	b.label(x, y+damage, 14, ivory, sk.damage)
	b.label(x, y+cost, 13, mint, sk.cost)
}
