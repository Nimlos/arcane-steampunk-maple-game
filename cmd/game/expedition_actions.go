package main

import (
	"fmt"
	"image"
	"strconv"
	"strings"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
)

type fieldKey struct{ key, caption string }

// Each frame describes only actions available in this room. The four
// square wells carry ordinary controls. The round wells follow the three
// physical faces of the Skills binding grid, top, left and right.
type fieldActions struct {
	keys                 [4]fieldKey
	left                 string
	talk, journal, point bool
	inspect              bool
	layer                string
	icon                 image.Rectangle
	socket               sim.Face
	skillKey             string
	title, detail        string
	accent               int
}

func (h *fieldHUD) actionLayout(s *expedition.Session, f hud.Frame, tracker bool) fieldActions {
	device := func(key, pad string) string {
		if h.pad {
			return pad
		}
		return key
	}
	w := s.World
	a := fieldActions{accent: gold, layer: h.layer.String()}
	if d := s.Dialogue; d != nil || f.Choice != nil {
		a.keys[2] = fieldKey{device("Ent", "A"), "OK"}
		a.keys[3] = fieldKey{device("Esc", "B"), "Back"}
		if d == nil || len(d.Choices) > 1 {
			a.keys[0] = fieldKey{"←", "Left"}
			a.keys[1] = fieldKey{"→", "Right"}
		}
		if d == nil {
			a.layer = "SKILLS"
			a.title = "1 skill point"
			a.detail = device("Enter", "A") + "   Learn"
		} else {
			a.layer = "TALK"
			a.title = d.Speaker
			a.detail = device("Enter", "A") + "   Continue"
			if q, ok := s.Quests.Quest(d.Contract); ok {
				// The conductor and steward can mention the first job
				// before the Commission clerk has offered it.
				status := s.Quests.Status(q.ID)
				if status == quest.Available && d.Speaker != q.Giver {
					return a
				}
				a.title = q.Title
				a.detail = status.String()
				if s.Quests.Ready(q.ID) {
					a.detail = "Ready to report"
				}
			}
		}
		return a
	}

	a.keys[0].key = "↔"
	a.keys[1].key = device("Space", "A")
	a.keys[3].key = device("Tab", "Back")
	_, _, _, core := s.Core()
	_, _, _, gate := s.SluiceTarget()
	a.inspect = core || gate
	if a.inspect || len(s.Exits()) != 0 {
		a.keys[2].key = "↑"
	}
	hunt := len(s.Map.Patrols) != 0
	name, _, _, near := s.Speaker()
	attack := device("J", "X")
	if h.layer == combathud.Main {
		a.journal = tracker
		if hunt || near {
			a.left = attack
			a.talk = near
		}
	}

	switch {
	case w.CanChoose():
		a.point = true
		a.title = "1 skill point"
		a.detail = device("Enter", "Start") + "   Choose skill"
	case hunt && w.Progress.Skill != sim.NoSkill && f.Skill != nil:
		a.learned(w, f.Skill, h.layer, h.pad)
	case hunt:
		a.title = attack + "   Attack"
		if h.layer != combathud.Main {
			a.title = "Release triggers"
		}
		a.detail = fmt.Sprintf("%d XP to first skill", w.Progression.Level1XP-w.Progress.XP)
		if !fonts.Fits(engineMetrics{}, a.detail, 12, 122) {
			a.detail = "Earn XP to learn"
		}
	case near:
		a.title, a.detail = name, attack+"   Talk"
		if h.layer != combathud.Main {
			a.detail = "Release triggers"
		}
	default:
		a.title = device("Move   Left / Right", "Move   Stick / D-pad")
		a.detail = device("Space", "A") + "   Jump"
	}
	return a
}

// The main skill key remains usable after binding. On a modified layer
// only the assigned face is filled, exactly as on the Bindings page.
func (a *fieldActions) learned(w *sim.World, p *hud.Prompt, layer combathud.Layer, pad bool) {
	skill := w.Progress.Skill
	name, short, cell := skill.String(), "Heavy", 1
	if skill == sim.Sweep {
		name, short, cell = "Palm Wave", "Palm", 0
	}
	a.icon = image.Rect(24*cell, 0, 24*cell+24, 24)
	// Match the numeric limit used by the HP and MP readings. Shorten
	// the skill name before giving up any digits in the tuned cost.
	cost := w.SkillBody(skill).MPCost
	amount := strconv.Itoa(cost)
	if cost > 99999 {
		amount = "99999+"
	}
	a.title = name + "  ·  " + amount + " MP"
	if !fonts.Fits(engineMetrics{}, a.title, 12, 122) {
		a.title = short + "  ·  " + amount + " MP"
	}
	key := "L"
	a.skillKey = "L"
	if pad {
		key = p.Button
		a.skillKey = hud.SkillButtonLabel
	}
	slot := w.ChordSkillSlot()
	if layer == combathud.Main {
		a.socket = sim.FaceTop
	} else if slot >= 0 && slot/3 == int(layer)-1 {
		a.socket = sim.FaceTop + sim.Face(slot%3)
		a.skillKey = p.Button[strings.LastIndexByte(p.Button, '+')+1:]
	} else if pad {
		// Held modifiers consume the plain face press.
		a.detail = "Release triggers"
		if slot >= 0 {
			a.detail = "Bound to " + p.Button
		}
		return
	}
	status := p.Status
	if p.Ready {
		a.accent = mint
	} else if !w.SkillAffordable() {
		a.accent = 0xffad9b
		status = "Low MP"
	}
	a.detail = key + "  " + status
	if pad && layer == combathud.Main && slot >= 0 {
		both := hud.SkillButtonLabel + " / " + a.detail
		if !fonts.Fits(engineMetrics{}, both, 12, 122) {
			both = hud.SkillButtonLabel + "/" + key + " " + status
		}
		a.detail = both
	}
}

func (h *fieldHUD) drawActions(b blockout, s *expedition.Session, f hud.Frame, tracker bool) {
	a := h.actionLayout(s, f, tracker)
	icons := [4]*ebiten.Image{h.boots, h.wing, h.portal, h.menuGlyph}
	for i, k := range a.keys {
		if k.key == "" {
			continue
		}
		x := combathud.GoodsAt[i].X
		if k.caption != "" {
			// A choice takes over the field controls, including jump.
			size := 14
			if k.key == "Ent" || k.key == "Esc" {
				size = 10
			}
			b.hudText(x, 320, size, ivory, k.key)
			b.label(x, 339, 10, ivory, k.caption)
			continue
		}
		if i == 2 && a.inspect {
			b.stamp(h.marks, image.Rect(140, 0, 160, 20), x-10, 310)
		} else {
			b.stamp(icons[i], image.Rect(0, 0, 18, 18), x-9, 311)
		}
		size := 11
		switch k.key {
		case "↔", "↑":
			size = 15
		case "Space", "Back":
			size = 10
		}
		b.hudText(x, 339, size, ivory, k.key)
	}
	if a.left != "" {
		if a.talk {
			b.stamp(h.marks, image.Rect(160, 0, 180, 20), 294, 309)
		} else {
			b.stamp(h.attackGlyph, image.Rect(0, 0, 18, 18), 295, 310)
		}
		b.hudText(282, 319, 12, ivory, a.left)
	}
	if a.journal {
		b.stamp(h.marks, image.Rect(80, 0, 100, 20), 324, 309)
		b.hudText(356, 319, 16, mint, "↓")
	}
	if a.point {
		b.hudText(320, 306, 16, gold, "!")
	}
	if a.socket != sim.FaceNone {
		at := combathud.SocketAt[a.socket-sim.FaceTop]
		var op ebiten.DrawImageOptions
		op.GeoM.Scale(0.75, 0.75)
		op.GeoM.Translate(float64(at.X-9), float64(at.Y-9))
		if !f.Skill.Ready {
			op.ColorScale.ScaleAlpha(.55)
		}
		b.dst.DrawImage(h.actions.SubImage(a.icon).(*ebiten.Image), &op)
		x, y := 338, 303
		if a.socket == sim.FaceLeft {
			x, y = 282, 319
		} else if a.socket == sim.FaceRight {
			x, y = 356, 319
		} else {
			b.plaque(x-6, y-6, 12, 12, 3, dialogueShade)
		}
		b.hudText(x, y, 12, gold, a.skillKey)
	}
	b.plaque(296, 333, 48, 12, 5, dialogueEnamel)
	b.hudText(320, 339, 10, gold, a.layer)
	for i, t := range [...]string{a.title, a.detail} {
		size := 13
		if !fonts.Fits(engineMetrics{}, t, 13, 122) {
			size = 12
		}
		b.label(483, 318+17*i, size, [2]int{ivory, a.accent}[i], t)
	}
}
