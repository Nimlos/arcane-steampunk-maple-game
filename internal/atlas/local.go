package atlas

import (
	"cmp"
	"slices"
	"strconv"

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

// ExitPosition identifies a visible entrance without naming the far side.
// Count from left to right on each half of the map. A known door keeps
// its place so that crossing it doesn't renumber its neighbours.
func ExitPosition(s *expedition.Session, room *expedition.Map, door expedition.Exit) string {
	return exitPosition(s, room, door, "")
}

// ExitLabel gives signs and Local the full form of the compass cue.
func ExitLabel(s *expedition.Session, room *expedition.Map, door expedition.Exit) string {
	return exitPosition(s, room, door, " exit")
}

func exitPosition(s *expedition.Session, room *expedition.Map, door expedition.Exit, suffix string) string {
	east := door.X >= room.Width/2
	side := "West"
	if east {
		side = "East"
	}
	rank, count := 1, 1
	for _, other := range room.Exits {
		if other.X == door.X || (other.X >= room.Width/2) != east || !s.VisibleExit(room.ID, other) {
			continue
		}
		count++
		if other.X < door.X {
			rank++
		}
	}
	if count > 1 {
		return side + suffix + " " + strconv.Itoa(rank)
	}
	return side + suffix
}

// Local builds the selected page from the character’s discoveries. The
// session stays paused until the menu closes. From is the previous page,
// which determines the ferry direction and the matching return marker.
func (v View) Local(s *expedition.Session, from string) *Local {
	stop := v.chart.Stops[v.Selected]
	if !s.Visited[stop.ID] {
		return nil
	}
	room := s.Room(stop.ID)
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
		p.Preview = v.chart.KnownDestination(s.Discovery, room.ID, e.To)
		if p.Preview == nil {
			p.Name = ExitLabel(s, room, e)
		} else {
			p.Follow = s.Visited[e.To]
			p.Offset = v.offset(s.Map.ID, e.To)
		}
		l.Points = append(l.Points, p)
	}
	slices.SortStableFunc(l.Points, func(a, b Point) int { return cmp.Compare(a.X, b.X) })
	if len(l.Points) == 0 {
		return nil
	}
	// A long city street can start in the middle. Show where the
	// traveller is standing before they browse to either end.
	if from == "" && room == s.Map && room.Location != nil && room.Location.Authored {
		x := s.World.Player.Feet().X
		best := room.Width + 1
		for i, p := range l.Points {
			if d := max(x-p.X, p.X-x); d < best {
				best, l.Focus = d, i
			}
		}
		return l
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
