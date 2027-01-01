package menu

import (
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/menu/settings"
)

// LocalPage supplies just the navigation available on a paused local map.
type LocalPage interface {
	Count() int
	First() int
	Portal(point int) (offset int, from string, ok bool)
}

// Offset is relative to the live stop. Keep the selected page ready while
// browsing the region so the footer never needs to construct a map.
type AtlasState struct {
	Offset, Tick int
	World        *continent.Chart
	Region, Site int
	Inspect      bool
	Local        LocalPage
	ready        LocalPage
	Point        int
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

// Follow the live traveller when opening the continent from a regional chart.
func (m *Menu) UseWorldRegion(region func() int) { m.worldRegion = region }

func (m *Menu) UseLocalMap(lookup func(offset int, from string) LocalPage) {
	m.localMap = lookup
	m.resetAtlas()
}

func (m *Menu) resetAtlas() {
	m.atlas = AtlasState{}
	if m.MapActive() && m.localMap != nil {
		m.atlas.ready = m.localMap(0, "")
	}
}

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
		case a.Local != nil:
			a.ready, a.Local, a.Point = a.Local, nil, 0
		case a.Inspect:
			a.Inspect = false
		case a.World == nil && m.continent != nil:
			a.World = m.continent
			a.Region = a.World.Home
			if m.worldRegion != nil {
				a.Region = m.worldRegion()
			}
		default:
			m.switchTab(-m.Tab)
		}
	case b.PrevTab && !prev.PrevTab:
		m.switchTab(-1)
	case b.NextTab && !prev.NextTab:
		m.switchTab(1)
	case b.SettingsInput.Held&^prev.SettingsInput.Held&settings.X != 0:
		tick := a.Tick
		m.resetAtlas()
		a.Tick = tick
	case b.Confirm && !prev.Confirm:
		switch {
		case a.Local != nil:
			if offset, from, ok := a.Local.Portal(a.Point); ok {
				if dest := m.localMap(offset, from); dest != nil {
					a.Local, a.Point, a.Offset = dest, dest.First(), offset
				}
			}
		case a.World == nil && m.localMap != nil:
			a.Local = a.ready
			if a.Local != nil {
				a.Point = a.Local.First()
			}
		case a.World == nil:
			a.Offset = 0
		case !a.Inspect:
			a.Inspect = true
		case a.opensRoute():
			*a = AtlasState{Tick: a.Tick, Offset: a.Offset, ready: a.ready}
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
		case a.Local != nil:
			n := a.Local.Count()
			a.Point = (a.Point + n + dx + dy) % n
		case a.World == nil:
			a.Offset += dx
			if dx != 0 && m.localMap != nil {
				a.ready = m.localMap(a.Offset, "")
			}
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
