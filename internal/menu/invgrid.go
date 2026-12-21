package menu

import (
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/fonts"
)

// UseInventoryGrid replaces the Inventory tab's lists with the Inventory 02
// screen. The game turns it on. The bag, each category's selection and the
// compared ring stay the menu's own.
func (m *Menu) UseInventoryGrid() { m.Grid = true }

// gridTab reports whether the current tab is shown as the slot grid.
func (m *Menu) gridTab() bool { return m.Grid && m.onInventory() }

// InventoryActive reports whether the Inventory 02 screen has the menu.
func (m *Menu) InventoryActive() bool { return m.Open && m.gridTab() }

// stepGrid moves over the slot grid, which always has the focus: the arrows
// move by one stack or one row, ZL and ZR change category, A opens the
// favourite dialog, B returns to the Character screen and L and R change tab.
func (m *Menu) stepGrid(b, prev Buttons, dir int) {
	pressed := func(now, before bool) bool { return now && !before }
	zr := func(x Buttons) bool { return x.SettingsInput.Held&settings.ZR != 0 }
	m.Focus = List
	p, n := m.place(), len(m.Current().Items)
	switch {
	case pressed(b.Cancel, prev.Cancel):
		m.switchTab(-m.Tab)
	case pressed(b.PrevTab, prev.PrevTab):
		m.switchTab(-1)
	case pressed(b.NextTab, prev.NextTab):
		m.switchTab(1)
	case pressed(b.ZL, prev.ZL):
		m.switchCategory(-1)
	case pressed(zr(b), zr(prev)):
		m.switchCategory(1)
	case pressed(b.Confirm, prev.Confirm):
		m.openModal()
	case n == 0:
	case pressed(b.Left, prev.Left):
		p.Selected = max(0, p.Selected-1)
	case pressed(b.Right, prev.Right):
		p.Selected = min(n-1, p.Selected+1)
	case dir < 0 && p.Selected >= invscreen.Columns:
		p.Selected -= invscreen.Columns
	case dir > 0 && p.Selected/invscreen.Columns < (n-1)/invscreen.Columns:
		p.Selected = min(n-1, p.Selected+invscreen.Columns)
	}
}

// switchCategory moves to the next category in direction dir, wrapping.
func (m *Menu) switchCategory(dir int) {
	n := int(inventory.CategoryCount)
	m.category[m.Tab] = (m.Category() + dir + n) % n
}

// zlGlyph is the device's prompt for the previous category.
func zlGlyph(p *settings.Profile) string {
	if p == settings.Keyboard {
		return "C"
	}
	return "ZL"
}

// InventoryOps is the Inventory 02 screen's display list, measured with fm,
// with the prompts of the device last used.
func (m *Menu) InventoryOps(fm fonts.Metrics) []charscreen.Op {
	profile := m.profile
	if profile == nil {
		profile = settings.Controller
	}
	g := profile.Glyph
	v := invscreen.View{
		Bag: m.Bag, Sheet: m.Sheet, Category: inventory.Category(m.Category()),
		Selected: m.place().Selected, Ring: m.Compare, Tabs: TabNames,
		Prompts: invscreen.Prompts{
			A: g[settings.A], B: g[settings.B], X: g[settings.X], Y: g[settings.Y], L: g[settings.L], R: g[settings.R],
			ZL: zlGlyph(profile), ZR: g[settings.ZR],
		},
	}
	if d := m.Modal; d != nil {
		title := v.Bag.Stacks(v.Category)[v.Selected].Name
		v.Dialog = &invscreen.Dialog{Title: title, Options: d.Options, Selected: d.Selected}
		if len(d.Lines) > 0 {
			v.Dialog.Note = d.Lines[0]
		}
	}
	return invscreen.Layout(v, fm)
}
