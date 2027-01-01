package main

import (
	"cmp"
	"fmt"
	"slices"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

const greySky = 0x42464b
const greyFloor = 0x26292d

func secondsLeft(ticks int) int { return (ticks + sim.TicksPerSecond - 1) / sim.TicksPerSecond }

func sailingCue(s *expedition.Session) string {
	if d := s.DockingTicks() - expedition.SailingDuration; d > 0 {
		return fmt.Sprintf("Departure in %d s", secondsLeft(d))
	}
	if s.DockingTicks() > 0 {
		return fmt.Sprintf("Docking in %d s", secondsLeft(s.DockingTicks()))
	}
	return "Docked"
}

// The bare room uses the same player, camera and exit markers as a finished scene.
func (b blockout) greyRoom(s *expedition.Session) {
	m := s.Map
	loc := m.Location
	b.dst.Fill(pigment(greySky))
	b.rect(0, m.Floor, m.Width, view.WorldHeight-m.Floor, greyFloor)
	b.rect(0, m.Floor, m.Width, 2, 0xa7aaad)
	for x := 0; x < m.Width; x += 64 {
		b.rect(x, m.Floor+5, 1, 6, 0x67696e)
	}
	mid := view.WorldWidth/2 - b.x
	subtitle := loc.Region + "    /    " + loc.Kind + "    " + loc.Code
	if loc.Region == loc.Code {
		subtitle = loc.Region + "    /    " + loc.Kind
	}
	if m.Crossing() {
		subtitle = sailingCue(s)
	}
	b.label(mid, 77, 13, 0xcacdd1, subtitle)
	b.label(mid, 102, 21, 0xffffff, loc.Title)
	if m.Crossing() {
		for _, e := range m.Exits {
			if e.To != s.Origin {
				b.label(mid, 130, 14, mint, "To "+s.Name(e.To))
			}
		}
	}
}

func (b blockout) greySign(s *expedition.Session, chart *atlas.Chart, e expedition.Exit, c int) {
	x, y := e.X, s.Map.Floor
	dest := s.Room(e.To)
	title := exitName(s, chart, e, false)
	hint := "↑  Travel"
	if dest.Crossing() {
		title = e.Via
		hint = fmt.Sprintf("Ferry · %d s", secondsLeft(s.DepartureTicks()))
	} else if dest.Location != nil && dest.Location.Kind == "Road" {
		hint = dest.Name
	}
	// A complete sign remains readable as the camera passes the door.
	cx := min(max(x, 79-b.x), view.Width-79-b.x)
	b.rect(cx-76, y-104, 152, 45, greyFloor)
	b.rect(cx-76, y-61, 152, 2, c)
	b.label(cx, y-90, 14, ivory, title)
	b.label(cx, y-72, 12, c, hint)
	b.line(x, y-48, x, y-6, 1, c)
	b.line(x-6, y-42, x, y-48, 2, c)
	b.line(x+6, y-42, x, y-48, 2, c)
}

// The original painted regional sheet only has positions for Glasswater.
// Give other locations a legible junction diagram, in walking order.
func (b blockout) connections(s *expedition.Session, chart *atlas.Chart, v atlas.View) {
	stop := chart.Stops[v.Selected]
	m := s.Room(stop.ID)
	b.rect(10, 40, 468, 268, dialogueNavy)
	b.label(86, 61, 14, ivory, "World routes")
	b.label(379, 61, 13, mint, fmt.Sprintf("%d / %d visited", len(s.Visited), len(chart.Progress(s.Visited))))
	if stop.Knowledge(s.Visited) == atlas.Unknown {
		b.label(244, 164, 18, ivory, "Uncharted trail")
		return
	}
	b.label(115, 146, 16, gold, m.Name)
	b.label(115, 167, 12, ivory, m.Location.Region+"   /   "+m.Location.Kind)
	if m == s.Map {
		b.label(115, 190, 12, mint, "You are here")
	}
	exits := []expedition.Exit{}
	for _, e := range m.Exits {
		if s.VisibleExit(m.ID, e) && (s.Visited[m.ID] || chart.KnownDestination(s.Discovery, m.ID, e.To) != nil) {
			exits = append(exits, e)
		}
	}
	slices.SortFunc(exits, func(a, b expedition.Exit) int { return cmp.Compare(a.X, b.X) })
	for i, e := range exits {
		y := 173 + ((2*i+1)-len(exits))*14
		ink := 0xa6b5c7
		name := atlas.ExitLabel(s, m, e)
		if known := chart.KnownDestination(s.Discovery, m.ID, e.To); known != nil {
			name = e.Via
			if s.Visited[e.To] {
				ink = mint
			}
		}
		b.line(194, 164, 240, y, 1, ink)
		b.dot(240, y, 3, ink)
		b.label(348, y, 14, ink, name)
	}
	b.label(244, 291, 12, ivory, "←  Browse routes  →")
}

// Draw the connections from the playable graph. A road has a room of
// its own, while a trail appears only after the traveller uses it.
func (b blockout) worldRoutes(l worldLens, a menu.AtlasState, s *expedition.Session) {
	for _, m := range s.Route() {
		if m.Location == nil {
			continue
		}
		for _, e := range m.Exits {
			other := s.Room(e.To)
			// The Glasswater expedition shares the landing pin at this scale.
			if (other.ID == "landing" || other.ID == "sluice") && s.Travelled(m.ID, other.ID) && (!a.Inspect || a.Region == a.World.Home) {
				from, to := l.pin(m.Site.Point), l.pin(a.World.Landing)
				b.line(from.X, from.Y, to.X, to.Y, 1, mint)
			}
			if other.Location == nil || m.ID >= other.ID {
				continue
			}
			if a.Inspect && m.Site.Region != a.World.Regions[a.Region].ID && other.Site.Region != a.World.Regions[a.Region].ID {
				continue
			}
			// The continental sheet draws the whole Reef sailing as one arc.
			if m.ID == "ferry-n14-n15" || other.ID == "ferry-n14-n15" {
				continue
			}
			used := s.Travelled(m.ID, other.ID)
			if !used && (!m.Public() || !other.Public()) {
				continue
			}
			from, to := l.pin(m.Site.Point), l.pin(other.Site.Point)
			c := 0xdbc38b
			if used {
				c = mint
			}
			if m.Crossing() || other.Crossing() {
				b.atlasPath(atlas.Stop{X: from.X, Y: from.Y}, atlas.Stop{X: to.X, Y: to.Y}, a.Tick, true)
			} else {
				b.line(from.X, from.Y, to.X, to.Y, 1, c)
			}
		}
	}
}
