package menu

import (
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/menu/settings"
)

// A nil World shows the playable chart, with Offset relative to the live
// stop. The other views only select public regions or settlement notes.
type AtlasState struct {
	Offset, Tick int
	World        *continent.Chart
	Region, Site int
	Inspect      bool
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

func (m *Menu) UseWorldMap(chart *continent.Chart) { m.continent = chart }

func (a AtlasState) opensRoute() bool {
	return a.Inspect && a.Region == a.World.Home && a.Site == 0
}

func (m *Menu) stepAtlas(b, prev Buttons) {
	a := &m.atlas
	if m.MapMotion() {
		a.Tick = (a.Tick + 1) % 120
	}
	switch {
	case b.Cancel && !prev.Cancel:
		switch {
		case a.Inspect:
			a.Inspect = false
		case a.World == nil && m.continent != nil:
			a.World = m.continent
			a.Region = a.World.Home
		default:
			m.switchTab(-m.Tab)
		}
	case b.PrevTab && !prev.PrevTab:
		m.switchTab(-1)
	case b.NextTab && !prev.NextTab:
		m.switchTab(1)
	case b.SettingsInput.Held&^prev.SettingsInput.Held&settings.X != 0:
		*a = AtlasState{Tick: a.Tick}
	case b.Confirm && !prev.Confirm:
		switch {
		case a.World == nil:
			a.Offset = 0
		case !a.Inspect:
			a.Inspect = true
		case a.opensRoute():
			*a = AtlasState{Tick: a.Tick, Offset: a.Offset}
		}
	default:
		dx, dy := 0, 0
		switch {
		case b.Right && !prev.Right && !b.Left:
			dx = 1
		case b.Left && !prev.Left && !b.Right:
			dx = -1
		case b.Down && !prev.Down && !b.Up:
			dy = 1
		case b.Up && !prev.Up && !b.Down:
			dy = -1
		default:
			return
		}
		switch {
		case a.World == nil:
			a.Offset += dx
		case a.Inspect:
			if n := len(a.World.Regions[a.Region].Sites); n > 0 {
				a.Site = (a.Site + n + dx + dy) % n
			}
		default:
			if i := a.World.Neighbour(a.Region, dx, dy); i != a.Region {
				a.Region, a.Site = i, 0
			}
		}
	}
}
