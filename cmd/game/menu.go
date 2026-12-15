package main

import (
	"image/color"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/menu"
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
)

// menuColors are the menu's colours by role, from the UI style guide.
var menuColors = map[menu.Role]color.RGBA{
	menu.RolePanel:     {0x10, 0x10, 0x29, 0xff},
	menu.RoleEdge:      {0xb0, 0x8a, 0x4a, 0xff},
	menu.RoleText:      {0xff, 0xf1, 0xd2, 0xff},
	menu.RoleSecondary: {0xcc, 0xbe, 0xdf, 0xff},
	menu.RoleGold:      {0xff, 0xda, 0x87, 0xff},
	menu.RolePlum:      {0x49, 0x30, 0x4b, 0xff},
	menu.RoleMint:      {0x84, 0xe7, 0xd0, 0xff},
	menu.RoleTrack:     {0x26, 0x24, 0x3f, 0xff},
	menu.RoleGrey:      {0x7a, 0x76, 0x88, 0xff},
}

// readMenu reads the menu's buttons from the devices.
func readMenu(gamepads []ebiten.GamepadID) menu.Buttons {
	key := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || inpututil.IsKeyJustPressed(k) }
	b := menu.Buttons{
		Toggle:  key(menuToggleKey),
		Up:      key(ebiten.KeyArrowUp),
		Down:    key(ebiten.KeyArrowDown),
		Left:    key(ebiten.KeyArrowLeft),
		Right:   key(ebiten.KeyArrowRight),
		PrevTab: key(prevTabKey),
		NextTab: key(nextTabKey),
		Confirm: key(menuKey),
		Cancel:  key(cancelKey) || key(ebiten.KeyBackspace),
	}
	for _, id := range gamepads {
		button := func(bt ebiten.StandardGamepadButton) bool {
			return ebiten.IsStandardGamepadButtonPressed(id, bt) || inpututil.IsStandardGamepadButtonJustPressed(id, bt)
		}
		x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal)
		y := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical)
		b.Toggle = b.Toggle || button(menuToggleButton)
		b.Up = b.Up || button(ebiten.StandardGamepadButtonLeftTop) || y <= -stickDeadZone
		b.Down = b.Down || button(ebiten.StandardGamepadButtonLeftBottom) || y >= stickDeadZone
		b.Left = b.Left || button(ebiten.StandardGamepadButtonLeftLeft) || x <= -stickDeadZone
		b.Right = b.Right || button(ebiten.StandardGamepadButtonLeftRight) || x >= stickDeadZone
		b.PrevTab = b.PrevTab || button(prevTabButton)
		b.NextTab = b.NextTab || button(nextTabButton)
		b.Confirm = b.Confirm || button(confirmButton)
		b.Cancel = b.Cancel || button(cancelButton)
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

// drawMenu draws the open menu over the whole picture.
func drawMenu(dst *ebiten.Image, m *menu.Menu) {
	for _, op := range menu.Layout(m).Ops {
		c := menuColors[op.Role]
		switch op.Kind {
		case menu.OpFill:
			fillRect(dst, op.Rect, c)
		case menu.OpOutline:
			outline(dst, op.Rect, c)
		case menu.OpText:
			printColor(dst, op.Text, op.At.X, op.At.Y, c)
		}
	}
}
