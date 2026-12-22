package menu

import "arcanesteampunk/internal/menu/settings"

// AtlasState browses relative to the current stop. The expedition chooses
// which stops are known. The menu never changes the traveller's position.
type AtlasState struct {
	Offset, Tick int
}

func (m *Menu) MapActive() bool {
	return m.Open && m.liveJournal && m.Tabs[m.Tab].Name == TabNames[4]
}

func (m *Menu) Atlas() (AtlasState, *settings.Profile) {
	profile := m.profile
	if profile == nil {
		profile = settings.Controller
	}
	return m.atlas, profile
}

func (m *Menu) stepAtlas(b, prev Buttons) {
	if m.MapMotion() {
		m.atlas.Tick = (m.atlas.Tick + 1) % 120
	}
	switch {
	case b.Cancel && !prev.Cancel:
		m.switchTab(-m.Tab)
	case b.PrevTab && !prev.PrevTab:
		m.switchTab(-1)
	case b.NextTab && !prev.NextTab:
		m.switchTab(1)
	case b.Confirm && !prev.Confirm:
		m.atlas.Offset = 0
	case b.Right && !prev.Right && !b.Left:
		m.atlas.Offset++
	case b.Left && !prev.Left && !b.Right:
		m.atlas.Offset--
	}
}
