package menu

import "arcanesteampunk/internal/menu/settings"

// Expedition preferences last until the game closes. Hiding the tracker
// leaves the contract and its marker on the route map intact.
func (m *Menu) TrackerVisible() bool { return !m.hideTracker }
func (m *Menu) StationSound() bool   { return m.stationSound }
func (m *Menu) MapMotion() bool      { return !m.stillMap }

// ReferenceActive limits the travel pages to expeditions. The standalone
// menu studies keep their interactive grids, previews and sample entries.
func (m *Menu) ReferenceActive() bool {
	if !m.Open || !m.liveJournal {
		return false
	}
	switch m.Tab {
	case 1, 2, 5, 6, 7: // Inventory, Skills, Professions, Social, Settings
		return true
	}
	return false
}

func (m *Menu) stepReference(b, prev Buttons) {
	switch {
	case b.Cancel && !prev.Cancel:
		m.switchTab(-m.Tab)
	case b.PrevTab && !prev.PrevTab:
		m.switchTab(-1)
	case b.NextTab && !prev.NextTab:
		m.switchTab(1)
	case m.Tab == 7 && b.Confirm && !prev.Confirm:
		m.hideTracker = !m.hideTracker
	case m.Tab == 7 && (b.SettingsInput.Held&^prev.SettingsInput.Held)&settings.X != 0:
		m.stillMap = !m.stillMap
	case m.Tab == 7 && (b.SettingsInput.Held&^prev.SettingsInput.Held)&settings.Y != 0:
		m.stationSound = !m.stationSound
	}
}
