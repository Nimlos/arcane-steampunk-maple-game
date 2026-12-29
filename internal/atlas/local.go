package atlas

import (
	"cmp"
	"slices"

	"arcanesteampunk/internal/expedition"
)

type PointKind int

const (
	Landmark PointKind = iota
	NPC
	Portal
)

type Point struct {
	X, Y int
	Name string
	Note LandmarkNote
	Kind PointKind
	// Preview is nil for an unknown connection. Only a visited destination
	// has a regional offset that can be followed in the browser.
	Preview *Stop
	Offset  int
	Follow  bool
}

// Label keeps editable text separate from the route landmark's identity.
func (p Point) Label() string { return cmp.Or(p.Note.Label, p.Name) }

type Local struct {
	Room   *expedition.Map
	Points []Point
	Focus  int
}

func (l *Local) Count() int { return len(l.Points) }
func (l *Local) First() int { return l.Focus }
func (l *Local) Portal(i int) (int, string, bool) {
	p := l.Points[i]
	return p.Offset, l.Room.ID, p.Follow
}

// Local builds the selected page from the character’s discoveries. The
// session stays paused until the menu closes. From is the previous page,
// which determines the ferry direction and the matching return marker.
func (v View) Local(s *expedition.Session, from string) *Local {
	stop := v.chart.Stops[v.Selected]
	if !s.Visited[stop.ID] {
		return nil
	}
	i := slices.IndexFunc(s.Route(), func(m *expedition.Map) bool { return m.ID == stop.ID })
	room := s.Route()[i]
	l := &Local{Room: room}
	for _, mark := range room.Landmarks {
		if mark.Name == "Vein candidate" && !s.Vein {
			continue
		}
		note := stop.Landmarks[mark.Name]
		p := Point{Name: mark.Name, X: mark.X, Y: mark.Y, Note: note}
		if note.NPC {
			p.Kind = NPC
		}
		l.Points = append(l.Points, p)
	}
	for _, e := range room.Exits {
		if !s.VisibleExit(room.ID, e) {
			continue
		}
		p := Point{X: e.X, Y: room.Floor, Name: e.Via, Kind: Portal}
		if stop.Ferry {
			if e.From != cabinOrigin(s, from) {
				continue
			}
			p.Name = "Left door"
		}
		for _, link := range v.Links {
			if link.From != v.Selected && link.To != v.Selected {
				continue
			}
			j := link.To
			if j == v.Selected {
				j = link.From
			}
			dest := &v.chart.Stops[j]
			if dest.ID != e.To {
				continue
			}
			p.Preview = dest
			p.Follow = s.Visited[e.To]
			p.Offset = v.offset(s.Map.ID, e.To)
			break
		}
		if p.Preview == nil {
			p.Name = "West exit"
			if e.X >= room.Width/2 {
				p.Name = "East exit"
			}
		}
		l.Points = append(l.Points, p)
	}
	slices.SortStableFunc(l.Points, func(a, b Point) int { return cmp.Compare(a.X, b.X) })
	if len(l.Points) == 0 {
		return nil
	}
	for i, p := range l.Points {
		if p.Preview != nil && p.Preview.ID == from {
			l.Focus = i
			break
		}
	}
	return l
}

// The live door always faces the actual arrival shore. Off the ferry, show
// the crossing from the selected boarding gate or a known departure.
func cabinOrigin(s *expedition.Session, from string) string {
	if s.Origin != "" {
		return s.Origin
	}
	if from != "" {
		return from
	}
	if s.Map.ID == "landing" || !s.Visited["terminal"] {
		return "landing"
	}
	return "terminal"
}

// Work in visible chart order. Secret stops and undiscovered hunts do
// not consume steps, even when the regional chart wraps.
func (v View) offset(here, to string) int {
	pos, start, end := 0, 0, 0
	for i, visible := range v.Visible {
		if !visible {
			continue
		}
		switch v.chart.Stops[i].ID {
		case here:
			start = pos
		case to:
			end = pos
		}
		pos++
	}
	if here == to {
		return 0
	}
	return end - start
}
