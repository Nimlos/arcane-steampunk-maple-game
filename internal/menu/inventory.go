package menu

import (
	"fmt"

	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
)

// The Inventory dialog's options.
const (
	OptionFavourite   = "Favourite"
	OptionUnfavourite = "Unfavourite"
)

// InventoryItems lists a category's stacks with their counts and the detail
// pane's lines. Favourites are shown as marked entries.
func InventoryItems(b *inventory.Bag, c inventory.Category, m *Menu) []Item {
	ss := b.Stacks(c)
	out := make([]Item, len(ss))
	for i, s := range ss {
		name := s.Name
		if s.Qty > 1 {
			name = fmt.Sprintf("%s x%d", s.Name, s.Qty)
		}
		out[i] = Item{Name: name, Detail: b.Detail(c, i, m.Sheet, m.Compare), Marked: s.Favourite, MarkLabel: "Favourite"}
	}
	return out
}

// refreshInventory rebuilds the Inventory tab's lists from the bag.
func (m *Menu) refreshInventory() {
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[1] {
			continue
		}
		for i := range m.Tabs[t].Categories {
			if i < int(inventory.CategoryCount) {
				m.Tabs[t].Categories[i].Items = InventoryItems(m.Bag, inventory.Category(i), m)
			}
		}
	}
}

// onInventory reports whether the current tab is the Inventory tab.
func (m *Menu) onInventory() bool {
	return m.Bag != nil && m.Tabs[m.Tab].Name == TabNames[1] && m.Category() < int(inventory.CategoryCount)
}

// openInventory opens the favourite dialog for the selected stack.
func (m *Menu) openInventory() bool {
	if !m.onInventory() {
		return false
	}
	o := OptionFavourite
	if m.Selected().Marked {
		o = OptionUnfavourite
	}
	m.Modal = &Modal{Title: m.Selected().Name, Options: []string{o, OptionClose}, Return: m.FocusNow()}
	return true
}

// reselect puts the selection on row i of the current list, scrolled into
// view.
func (m *Menu) reselect(i int) {
	p, n := m.place(), len(m.Current().Items)
	p.Selected = max(0, min(i, n-1))
	p.Scroll = ScrollFor(p.Selected, p.Scroll, n, VisibleRows)
}

// toggleFavourite flips the selected stack's favourite mark, keeping the
// selection on the same stack.
func (m *Menu) toggleFavourite() {
	c := inventory.Category(m.Category())
	i := m.Bag.Toggle(c, m.place().Selected)
	m.refreshInventory()
	m.reselect(i)
	if m.Modal != nil {
		m.Modal.Return.Row = i
	}
}

// stepInventory handles the sort and compare buttons on the Inventory tab:
// X sorts favourites first and Y switches the ring compared.
func (m *Menu) stepInventory(b, prev Buttons) {
	if !m.onInventory() {
		return
	}
	x := b.SettingsInput.Held&settings.X != 0 && prev.SettingsInput.Held&settings.X == 0
	y := b.SettingsInput.Held&settings.Y != 0 && prev.SettingsInput.Held&settings.Y == 0
	if x {
		c := inventory.Category(m.Category())
		i := m.Bag.ToggleSort(c, m.place().Selected)
		m.refreshInventory()
		m.reselect(i)
	}
	if y {
		m.Compare = 1 - m.Compare
		m.refreshInventory()
	}
}
