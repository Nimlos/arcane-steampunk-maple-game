package main

import (
	"image/color"
	"log"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/skillscreen"
	"arcanesteampunk/internal/uiparts"
)

// The menu's buttons. Tab or Back opens and closes it; the arrows, the d-pad
// or the left stick move; Enter or A confirms; Escape, Backspace or B backs
// out; Q and E, or LB and RB, change tabs.
const (
	menuToggleKey    = ebiten.KeyTab
	menuToggleButton = ebiten.StandardGamepadButtonCenterLeft
	prevTabKey       = ebiten.KeyQ
	nextTabKey       = ebiten.KeyE
	prevTabButton    = ebiten.StandardGamepadButtonFrontTopLeft
	nextTabButton    = ebiten.StandardGamepadButtonFrontTopRight
	// The Inventory category buttons: C and Space, or ZL and ZR.
	prevCategoryKey    = ebiten.KeyC
	prevCategoryButton = ebiten.StandardGamepadButtonFrontBottomLeft
)

// readMenu reads the menu's buttons from the devices.
func readMenu(gamepads []ebiten.GamepadID, inSettings bool) menu.Buttons {
	key := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || inpututil.IsKeyJustPressed(k) }
	b := menu.Buttons{
		Toggle:  inpututil.IsKeyJustPressed(menuToggleKey),
		Up:      key(ebiten.KeyArrowUp),
		Down:    key(ebiten.KeyArrowDown),
		Left:    key(ebiten.KeyArrowLeft),
		Right:   key(ebiten.KeyArrowRight),
		PrevTab: key(prevTabKey),
		NextTab: key(nextTabKey),
		Confirm: key(menuKey),
		Cancel:  key(cancelKey) || key(ebiten.KeyBackspace),
		ZL:      key(prevCategoryKey),
	}
	if inSettings && b.Toggle {
		b.Toggle = false
		b.NextTab = true
	}
	if key(ebiten.KeyX) {
		b.SettingsInput.Held |= settings.X
	}
	if key(ebiten.KeyY) {
		b.SettingsInput.Held |= settings.Y
	}
	if key(ebiten.KeySpace) {
		b.SettingsInput.Held |= settings.ZR
	}
	if key(ebiten.KeyF1) {
		b.SettingsInput.Held |= settings.Close
	}
	if b != (menu.Buttons{}) {
		b.Device = settings.Keyboard
	}
	for _, id := range gamepads {
		prior := b
		button := func(bt ebiten.StandardGamepadButton) bool {
			return ebiten.IsStandardGamepadButtonPressed(id, bt) || inpututil.IsStandardGamepadButtonJustPressed(id, bt)
		}
		x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal)
		y := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical)
		if inSettings && (x >= settings.StickThreshold || x <= -settings.StickThreshold || y >= settings.StickThreshold || y <= -settings.StickThreshold) {
			b.SettingsInput.StickX, b.SettingsInput.StickY = x, y
			x, y = 0, 0
		}
		b.Toggle = b.Toggle || button(menuToggleButton)
		b.Up = b.Up || button(ebiten.StandardGamepadButtonLeftTop) || y <= -stickDeadZone
		b.Down = b.Down || button(ebiten.StandardGamepadButtonLeftBottom) || y >= stickDeadZone
		b.Left = b.Left || button(ebiten.StandardGamepadButtonLeftLeft) || x <= -stickDeadZone
		b.Right = b.Right || button(ebiten.StandardGamepadButtonLeftRight) || x >= stickDeadZone
		b.PrevTab = b.PrevTab || button(prevTabButton)
		b.NextTab = b.NextTab || button(nextTabButton)
		b.Confirm = b.Confirm || button(confirmButton)
		b.Cancel = b.Cancel || button(cancelButton)
		b.ZL = b.ZL || button(prevCategoryButton)
		if button(attackButton) {
			b.SettingsInput.Held |= settings.X
		}
		if button(skillButton) {
			b.SettingsInput.Held |= settings.Y
		}
		if button(ebiten.StandardGamepadButtonFrontBottomRight) {
			b.SettingsInput.Held |= settings.ZR
		}
		if button(menuButton) {
			b.SettingsInput.Held |= settings.Close
		}
		if b != prior {
			b.Device = settings.Controller
		}
	}
	return b
}

// textCache keeps each string's white debug-font image, so drawing the menu
// allocates nothing once its texts have been seen.
var textCache = map[string]*ebiten.Image{}

// printColor draws s with its top-left corner at (x, y) in c.
func printColor(dst *ebiten.Image, s string, x, y int, c color.Color) {
	img, ok := textCache[s]
	if !ok {
		img = ebiten.NewImage(max(1, len(s)*menu.GlyphW), menu.GlyphH)
		ebitenutil.DebugPrint(img, s)
		textCache[s] = img
	}
	op := &ebiten.DrawImageOptions{}
	op.ColorScale.ScaleWithColor(c)
	op.GeoM.Translate(float64(x), float64(y))
	dst.DrawImage(img, op)
}

// brassSheet is the shared brass interface sheet, loaded on first use.
var brassSheet *ebiten.Image

// brass returns the shared brass interface sheet.
func brass() *ebiten.Image {
	if brassSheet == nil {
		img, err := uiparts.Sheet()
		if err != nil {
			log.Fatalf("brass interface sheet: %v", err)
		}
		brassSheet = ebiten.NewImageFromImage(img)
	}
	return brassSheet
}

// drawPieces draws the pieces of the brass sheet, each unscaled.
func drawPieces(dst *ebiten.Image, ps []uiparts.Piece) {
	sheet := brass()
	for _, p := range ps {
		op := &ebiten.DrawImageOptions{}
		op.GeoM.Translate(float64(p.Dst.Min.X), float64(p.Dst.Min.Y))
		dst.DrawImage(sheet.SubImage(p.Src).(*ebiten.Image), op)
	}
}

// drawMenu draws the open menu over the whole picture.
func (g *game) drawMenu(dst *ebiten.Image, router *menu.Router) {
	m := router.Menu
	if m.CharacterActive() {
		drawPlayerOps(dst, m.CharacterOps(), g.fitting.figures)
		return
	}
	if m.InventoryActive() {
		drawOps(dst, m.InventoryOps(engineMetrics{}))
		return
	}
	if m.JournalActive() {
		drawOps(dst, m.JournalOps(engineMetrics{}))
		return
	}
	if m.SkillsActive() {
		ops, err := router.SkillsOps()
		if err != nil {
			log.Fatalf("skills screen: %v", err)
		}
		if g.route != nil && g.look != nil {
			drawPlayerOps(dst, ops, map[string]*ebiten.Image{skillscreen.Traveller: g.look.sheet})
		} else {
			drawOps(dst, ops)
		}
		return
	}
	for _, op := range menu.Layout(m).Ops {
		c := menu.Palette[op.Role]
		switch op.Kind {
		case menu.OpFill:
			fillRect(dst, op.Rect, c)
		case menu.OpOutline:
			outline(dst, op.Rect, c)
		case menu.OpText:
			printColor(dst, op.Text, op.At.X, op.At.Y, c)
		case menu.OpPanel:
			drawPieces(dst, uiparts.Panel(op.Rect))
		case menu.OpTrack:
			drawPieces(dst, uiparts.Track(op.Rect))
		case menu.OpThumb:
			drawPieces(dst, uiparts.Thumb(op.Rect, op.Role == menu.RoleGold))
		case menu.OpMeter:
			drawPieces(dst, []uiparts.Piece{uiparts.Globe(op.Meter, op.Level, op.At)})
		}
	}
}
