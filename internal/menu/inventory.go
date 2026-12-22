package menu

import (
	"fmt"
	"strings"

	"arcanesteampunk/internal/character"

	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
)

// The Inventory dialog's options.
const (
	OptionFavourite   = "Favourite"
	OptionUnfavourite = "Unfavourite"
	// OptionEquip starts the equip options, "Equip" or "Equip to Ring 1".
	OptionEquip = "Equip"
)

// equipOptions are the equip choices for the selected stack: one per slot it
// fits, named when there is more than one.
func (m *Menu) equipOptions() []string {
	if m.Category() != int(inventory.Gear) {
		return nil
	}
	ss := m.Bag.Stacks(inventory.Gear)
	if i := m.place().Selected; i < 0 || i >= len(ss) {
		return nil
	} else if ts := inventory.Targets(ss[i]); len(ts) == 1 {
		return []string{OptionEquip}
	} else {
		var out []string
		for _, t := range ts {
			out = append(out, OptionEquip+" to "+t.String())
		}
		return out
	}
}

// equipSlot is the slot an equip option names.
func (m *Menu) equipSlot(option string) (character.Slot, bool) {
	ss := m.Bag.Stacks(inventory.Gear)
	i := m.place().Selected
	if i < 0 || i >= len(ss) {
		return 0, false
	}
	ts := inventory.Targets(ss[i])
	if option == OptionEquip && len(ts) == 1 {
		return ts[0], true
	}
	for _, t := range ts {
		if option == OptionEquip+" to "+t.String() {
			return t, true
		}
	}
	return 0, false
}

// syncLoadout rebuilds every list that shows the loadout, so the Character
// and Inventory tabs agree.
func (m *Menu) syncLoadout() {
	m.refreshInventory()
	m.refreshCharacter()
	if m.Char != nil {
		m.Char.Attach(m.Sheet, m.Bag)
	}
}

// refreshLoadout rebuilds the loadout's lists when the Inventory tab could be
// out of date, such as after the Character screen removed an item.
func (m *Menu) refreshLoadout() {
	if m.Bag != nil && m.Sheet != nil {
		m.syncLoadout()
	}
}

// equipSelected wears the selected stack in the option's slot. It reports
// whether the dialog may close; a refusal keeps it open with the reason.
func (m *Menu) equipSelected(option string) bool {
	slot, ok := m.equipSlot(option)
	if !ok {
		return true
	}
	i := m.place().Selected
	if err := m.Bag.Equip(m.Sheet, i, slot); err != nil {
		m.Modal.Lines = []string{err.Error()}
		return false
	}
	m.syncLoadout()
	m.reselect(i)
	m.Modal.Return.Row = m.place().Selected
	return true
}

// isEquipOption reports whether a dialog option is an equip choice.
func isEquipOption(o string) bool { return strings.HasPrefix(o, OptionEquip) }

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
	opts := append([]string{o}, m.equipOptions()...)
	if m.Category() == int(inventory.Gear) {
		opts = append(opts, m.ringOptions()...)
	}
	opts = append(opts, OptionClose)
	m.Modal = &Modal{Title: m.Selected().Name, Options: opts, Return: m.FocusNow()}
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
