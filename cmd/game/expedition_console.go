package main

import (
	"fmt"
	"image"
	"strings"

	"github.com/hajimehoshi/ebiten/v2"
	"golang.org/x/image/draw"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"
)

// fieldHUD draws the same brass fittings as the HUD 06 study. Only the
// sheets and the last input device survive a change of room. All values
// come from the expedition's current world and journal on this frame.
type fieldHUD struct {
	console, liquids, xp                        *ebiten.Image
	actions, marks, warning                     *ebiten.Image
	boots, wing, portal, menuGlyph, attackGlyph *ebiten.Image
	layer                                       combathud.Layer
	pad                                         bool
}

func newFieldHUD(gangway image.Image) (fieldHUD, error) {
	gear, err := decodeStudySheet("character-icons/equipment", 364, 28)
	if err != nil {
		return fieldHUD{}, err
	}
	badges, err := decodeStudySheet("character-icons/insignia", 100, 20)
	if err != nil {
		return fieldHUD{}, err
	}
	// Reuse the Character boots, gold wing and fist, the arch on the
	// boarding sign, and the Journal book. Sample once at socket size.
	symbol := func(sheet image.Image, r image.Rectangle) *ebiten.Image {
		icon := image.NewRGBA(image.Rect(0, 0, 18, 18))
		draw.NearestNeighbor.Scale(icon, icon.Bounds(), sheet, r, draw.Src, nil)
		return ebiten.NewImageFromImage(icon)
	}
	art := combathud.OverlayArt()
	return fieldHUD{
		boots:       symbol(gear, image.Rect(224, 0, 252, 28)),
		wing:        symbol(badges, image.Rect(20, 0, 40, 20)),
		portal:      symbol(gangway, image.Rect(10, 2, 30, 22)),
		menuGlyph:   symbol(art.Marks, image.Rect(220, 0, 240, 20)),
		attackGlyph: symbol(badges, image.Rect(0, 0, 20, 20)),
		console:     ebiten.NewImageFromImage(art.Console),
		liquids:     ebiten.NewImageFromImage(combathud.LiquidSheet()),
		xp:          ebiten.NewImageFromImage(combathud.ExperienceStrip()),
		actions:     ebiten.NewImageFromImage(art.Actions),
		marks:       ebiten.NewImageFromImage(art.Marks),
		warning:     ebiten.NewImageFromImage(art.Warning),
	}, nil
}

// Use the same gated triggers as the simulation. A held face button or
// trigger during a menu transition must not light a different skill.
func (h *fieldHUD) controls(c sim.Command, device *settings.Profile) {
	switch {
	case c.ZL && c.ZR:
		h.layer = combathud.Both
	case c.ZL:
		h.layer = combathud.ZL
	case c.ZR:
		h.layer = combathud.ZR
	default:
		h.layer = combathud.Main
	}
	switch {
	case device != nil:
		h.pad = device == settings.Controller
	case c.Attack || c.Skill || c.Restart:
		// J, L and R have no corresponding action in readMenu. Both
		// gamepad paths supply a device when those actions are held.
		h.pad = false
	}
}

func (b blockout) hudText(x, y, size, c int, name string) {
	drawHUDLabel(b.dst, combathud.Label{
		Text: name, X: float64(b.x + x), Y: float64(b.y + y), Size: float64(size),
		Color: pigment(c), Edge: pigment(dialogueShade),
	})
}

// Stamp one native cell. The source rectangle can start anywhere in an atlas.
func (b blockout) stamp(src *ebiten.Image, cell image.Rectangle, x, y int) {
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(b.x+x), float64(b.y+y))
	b.dst.DrawImage(src.SubImage(cell).(*ebiten.Image), &op)
}

// Back the open spaces between the instruments with dark enamel. Leave the
// camera and every walkable pixel above y306 alone. The console crowns and
// glass extend into the world behind actors, including at the ferry doors.
func (h *fieldHUD) instruments(b blockout, w *sim.World) {
	b.rect(0, view.StripTop, view.Width, view.Height-view.StripTop, dialogueNavy)
	b.rect(0, view.StripTop, view.Width, 3, dialogueShade)
	b.rect(0, view.StripTop+1, view.Width, 1, copper)
	b.rect(0, 346, view.Width, 14, dialogueShade)
	b.rect(0, 346, view.Width, 1, dialogueEnamel)
	b.stamp(h.console, image.Rect(0, 268, 640, 360), 0, 268)

	hp, maxHP := w.HP()
	mp, maxMP := w.MP()
	h.globe(b, 48, hp, maxHP, false)
	h.globe(b, 592, mp, maxMP, true)
	filled, percent := combathud.Experience(w.Progress.XP, w.Progression.Level1XP)
	b.stamp(h.xp, image.Rect(0, 5, 282, 10), 180, 351)
	if filled > 0 {
		b.stamp(h.xp, image.Rect(0, 0, filled, 5), 180, 351)
	}
	if filled >= 2 {
		b.stamp(h.xp, image.Rect(0, 10, 2, 15), 180+filled-2, 351)
	}
	b.hudText(154, 353, 10, ivory, fmt.Sprintf("Lv. %d", w.Progress.Level))
	b.hudText(486, 353, 10, ivory, fmt.Sprintf("%d%%", percent))
}

// Preserve both figures at the playtest scale. For exceptionally large
// tuning values keep the current amount legible inside the glass.
func globeReading(current, maximum int) (string, int) {
	compact := hud.HPText(current, maximum)
	left, _, _ := strings.Cut(compact, "/")
	if spaced := strings.Replace(compact, "/", " / ", 1); fonts.Fits(engineMetrics{}, spaced, 12, 51) {
		return spaced, 12
	}
	if fonts.Fits(engineMetrics{}, compact, 11, 51) {
		return compact, 11
	}
	return left, 12
}

func (h *fieldHUD) globe(b blockout, x, current, maximum int, mana bool) {
	cell := combathud.LiquidCell(current, maximum, mana)
	b.stamp(h.liquids, cell, x-28, 283)
	title := "HP"
	if mana {
		title = "MP"
	}
	value, size := globeReading(current, maximum)
	b.hudText(x, 304, 10, ivory, title)
	b.hudText(x, 318, size, ivory, value)
}
