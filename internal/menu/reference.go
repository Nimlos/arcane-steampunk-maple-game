package menu

import "arcanesteampunk/internal/menu/settings"

// Expedition preferences last until the game closes. Neither HUD toggle
// changes the Journal or the route map.
func (m *Menu) MinimapVisible() bool { return !m.hideMinimap }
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
	case 1, 5, 6, 7: // Inventory, Professions, Social, Settings
		return true
	}
	return false
}

func (m *Menu) stepReference(b, prev Buttons) {
	pressed := b.SettingsInput.Held &^ prev.SettingsInput.Held
	switch {
	case b.Cancel && !prev.Cancel:
		m.switchTab(-m.Tab)
	case b.PrevTab && !prev.PrevTab:
		m.switchTab(-1)
	case b.NextTab && !prev.NextTab:
		m.switchTab(1)
	case m.Tab != 7:
		return
	case b.Confirm && !prev.Confirm:
		m.hideTracker = !m.hideTracker
	case pressed&settings.X != 0:
		m.stillMap = !m.stillMap
	case pressed&settings.Y != 0:
		m.stationSound = !m.stationSound
	case b.ZL && !prev.ZL:
		m.hideMinimap = !m.hideMinimap
	case pressed&settings.ZR != 0:
		m.tripEffectStep = (m.tripEffectStep + 1) % len(tripEffects)
	case b.Left && !prev.Left && !b.Right:
		m.tripMusic = max(0, m.tripMusic-10)
	case b.Right && !prev.Right && !b.Left:
		m.tripMusic = min(100, m.tripMusic+10)
	case b.Down && !prev.Down && !b.Up:
		m.tripSFX = max(0, m.tripSFX-10)
	case b.Up && !prev.Up && !b.Down:
		m.tripSFX = min(100, m.tripSFX+10)
	}
}
