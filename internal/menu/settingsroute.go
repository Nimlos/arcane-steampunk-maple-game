package menu

import "arcanesteampunk/internal/menu/settings"

// SettingsActive leaves custom menus and every other tab on the normal route.
func (m *Menu) SettingsActive() bool {
	return m.Open && !m.liveJournal && m.Tab == 7 && m.Tab < len(m.Tabs) && m.Tabs[m.Tab].Name == "Settings"
}

func (m *Menu) stepSettings(b Buttons) {
	s := m.Settings
	if b.Device != nil {
		s.Profile = b.Device
	}
	in := b.SettingsInput
	for _, pair := range [...]struct {
		down bool
		key  settings.Buttons
	}{
		{b.Up, settings.Up}, {b.Down, settings.Down}, {b.Left, settings.Left}, {b.Right, settings.Right},
		{b.Confirm, settings.A}, {b.Cancel, settings.B}, {b.PrevTab, settings.L}, {b.NextTab, settings.R}, {b.Toggle, settings.Close},
	} {
		if pair.down {
			in.Held |= pair.key
		}
	}
	dest := s.Step(in)
	if b.Pointer != nil && !in.Disconnected && in.Held == 0 && dest == settings.DestNone {
		dest = m.pressSetting(*b.Pointer, b.PointerX)
	}
	switch dest {
	case settings.DestBack, settings.DestClose:
		m.Open = false
	case settings.DestPrevTab:
		m.switchTab(-1)
	case settings.DestNextTab:
		if m.pointerTab >= 0 {
			m.Tab = m.pointerTab
			m.Focus = Categories
		} else {
			m.switchTab(1)
		}
	}
	if s.Pending() == settings.DestNone {
		m.pointerTab = -1
	}
}

func (m *Menu) pressSetting(h SettingsHit, x int) settings.Dest {
	s := m.Settings
	switch h.Kind {
	case HitTopTab:
		if h.Index != m.Tab && h.Index >= 0 && h.Index < len(m.Tabs) {
			m.pointerTab = h.Index
			return s.Click(settings.R)
		}
	case HitCategory:
		s.SelectCategory(h.Index)
	case HitAdjust, HitSlider, HitCard:
		if s.SelectRow(h.ID) {
			if h.Kind == HitSlider {
				s.M.Set(h.ID, SliderValueAt(x))
			}
			if h.Kind == HitAdjust {
				s.AdjustRow(h.Dir)
			}
		}
	case HitPlayback:
		return s.Click(settings.ZR)
	case HitUndo:
		return s.Click(settings.X)
	case HitApply:
		return s.ClickApply()
	case HitModalOption:
		return s.ChooseOption(h.Index)
	case HitFooter:
		if s.Modal().Kind != settings.ModalNone {
			if h.Index == 0 {
				return s.Click(settings.B)
			}
			return s.Click(settings.A)
		}
		if h.Index == 1 && s.Level() == settings.LevelRow {
			return settings.DestNone
		}
		if h.Index >= 0 && h.Index < 5 {
			return s.Click([5]settings.Buttons{settings.B, settings.A, settings.Y, settings.A, settings.X}[h.Index])
		}
	}
	return settings.DestNone
}
