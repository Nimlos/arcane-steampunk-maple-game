package menu

import "arcanesteampunk/internal/character"

// The Attributes dialog's options.
const (
	OptionAdd    = "Add point"
	OptionRemove = "Remove point"
	OptionApply  = "Apply"
	OptionCancel = "Cancel changes"
)

// EquipmentItems lists the twelve slots, labelled, with the inspect pane.
func EquipmentItems(s *character.Sheet) []Item {
	out := make([]Item, character.SlotCount)
	for i := range out {
		out[i] = Item{Name: s.Label(character.Slot(i)), Detail: s.Detail(character.Slot(i))}
	}
	return out
}

// AttributeItems lists the five attributes with the draft's preview.
func AttributeItems(s *character.Sheet) []Item {
	out := make([]Item, character.AttrCount)
	for i := range out {
		out[i] = Item{Name: s.AttrLabel(character.Attr(i)), Detail: s.AttrDetail(character.Attr(i))}
	}
	return out
}

// EffectItems lists the effects, each with the draft's change.
func EffectItems(s *character.Sheet) []Item {
	lines := s.EffectLines()
	out := make([]Item, len(lines))
	for i, l := range lines {
		out[i] = Item{Name: l, Detail: append([]string{l}, s.Preview()[i].Name+" is derived from attributes and worn gear.", "Sample formulas, not game rules.")}
	}
	return out
}

// charCategory returns the current category's name on the Character tab, or "".
func (m *Menu) charCategory() string {
	if m.Tab != 0 || m.Tabs[0].Name != TabNames[0] || m.Sheet == nil {
		return ""
	}
	return m.Current().Name
}

// refreshCharacter rebuilds the Character tab's lists from the sheet.
func (m *Menu) refreshCharacter() {
	if len(m.Tabs) == 0 || m.Tabs[0].Name != TabNames[0] {
		return
	}
	for i := range m.Tabs[0].Categories {
		c := &m.Tabs[0].Categories[i]
		switch c.Name {
		case "Equipment":
			c.Items = EquipmentItems(m.Sheet)
		case "Attributes":
			c.Items = AttributeItems(m.Sheet)
		case "Effects":
			c.Items = EffectItems(m.Sheet)
		}
	}
}

// openCharacter handles Select on the Character tab and reports whether it
// took the press. On a hand slot it tries the next hand combination; on an
// attribute it opens the point dialog.
func (m *Menu) openCharacter() bool {
	switch m.charCategory() {
	case "Equipment":
		sl := character.Slot(m.place().Selected)
		if sl == character.MainHand || sl == character.OffHand {
			if m.Bag != nil {
				_ = m.Bag.EquipPreset(m.Sheet, m.Sheet.Preset+1)
				m.syncLoadout()
			} else {
				m.Sheet.NextPreset()
				m.refreshCharacter()
			}
			return true
		}
	case "Attributes":
		m.Modal = &Modal{Title: m.Selected().Name,
			Options: []string{OptionAdd, OptionRemove, OptionApply, OptionCancel, OptionClose},
			Return:  m.FocusNow()}
		return true
	}
	return false
}

// charModal reports whether the open dialog is the attribute one.
func (m *Menu) charModal() bool {
	return m.charCategory() == "Attributes" && m.Modal != nil && len(m.Modal.Options) > 2
}

// stepCharacterModal runs the focused attribute option. It reports whether
// the dialog stays open.
func (m *Menu) stepCharacterModal() bool {
	d, a := m.Modal, character.Attr(m.place().Selected)
	stay := false
	switch d.Options[d.Selected] {
	case OptionAdd:
		m.Sheet.Add(a)
		stay = true
	case OptionRemove:
		m.Sheet.Remove(a)
		stay = true
	case OptionApply:
		m.Sheet.Apply()
	case OptionCancel:
		m.Sheet.Cancel()
	}
	m.refreshCharacter()
	d.Title = m.Selected().Name
	return stay
}
