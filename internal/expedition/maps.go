// Package expedition runs the Caelbridge round trip.
package expedition

import (
	"encoding/json/v2"
	"fmt"
	"io/fs"
	"slices"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

const (
	routeTile = 16
	// ExitHalfWidth is the inclusive activation distance in world pixels.
	ExitHalfWidth = 16
)

// Map holds the reviewed coordinates in world pixels and the terrain used by sim.
// A shelf spans [left,right) at y. Safe intervals include both endpoints.
type Map struct {
	ID          string     `json:"id"`
	Name        string     `json:"name"`
	Secret      bool       `json:"secret,omitempty"`
	Station     bool       `json:"station,omitempty"`
	Width       int        `json:"width"`
	Floor       int        `json:"floor"`
	CameraStops []int      `json:"cameraStops"`
	Spawn       [2]int     `json:"spawn"`
	Exits       []Exit     `json:"exits"`
	Landmarks   []Landmark `json:"landmarks"`
	Shelves     [][3]int   `json:"shelves"`
	Patrols     []Patrol   `json:"patrols"`
	Safe        [][2]int   `json:"safe"`
	Level       *level.Map `json:"-"`
}

// Exit places the player at At on the destination floor. From selects the
// departure shore when both directions share the same cabin door.
type Exit struct {
	X      int    `json:"x"`
	To     string `json:"to"`
	At     int    `json:"at"`
	Via    string `json:"via"`
	From   string `json:"from,omitempty"`
	Secret bool   `json:"secret,omitempty"`
}

func (e Exit) contains(x int) bool {
	return x >= e.X-ExitHalfWidth && x <= e.X+ExitHalfWidth
}

type Landmark struct {
	Name string `json:"name"`
	X    int    `json:"x"`
	Y    int    `json:"y"`
}

// Patrol limits are inclusive centre coordinates. Preserve marker order for
// the simulation's deterministic starting direction and attack tie-break.
type Patrol struct {
	Name string `json:"name"`
	Kind string `json:"kind"`
	X    int    `json:"x"`
	Min  int    `json:"min"`
	Max  int    `json:"max"`
}

// Load reads the embedded Caelbridge route with the game's default tuning.
func Load() ([]*Map, error) {
	t, err := tuning.Default()
	if err != nil {
		return nil, err
	}
	return LoadWithTuning(t)
}

// LoadWithTuning returns the maps in outward travel order. Use the same
// tuning when constructing the simulation so patrol bounds agree.
func LoadWithTuning(t tuning.Tuning) ([]*Map, error) {
	return loadRoute(data.FS, t)
}

func loadRoute(fsys fs.FS, t tuning.Tuning) ([]*Map, error) {
	ids := []string{"station", "plaza", "terminal", "cabin", "landing", "reedbank", "orchard", "sluice"}
	maps := make([]*Map, len(ids))
	for i, id := range ids {
		file := "routes/caelbridge/" + id + ".json"
		b, err := fs.ReadFile(fsys, file)
		if err != nil {
			return nil, err
		}
		var raw struct {
			Version int `json:"version"`
			Map
		}
		if err := json.Unmarshal(b, &raw, json.RejectUnknownMembers(true)); err != nil {
			return nil, fmt.Errorf("%s: %w", file, err)
		}
		if raw.Version != 1 || raw.ID != id {
			return nil, fmt.Errorf("%s: expected version 1 and id %q, got %d and %q", file, id, raw.Version, raw.ID)
		}
		if err := raw.compile(file, t); err != nil {
			return nil, fmt.Errorf("%s: %w", file, err)
		}
		maps[i] = &raw.Map
	}
	if err := checkLinks(maps); err != nil {
		return nil, err
	}
	return maps, nil
}

func (m *Map) clear(x, radius int) bool {
	for _, span := range m.Safe {
		if span[0]+radius <= x && x <= span[1]-radius {
			return true
		}
	}
	return false
}

func (m *Map) compile(file string, t tuning.Tuning) error {
	const tile = routeTile
	// Keep malformed data from requesting an unbounded allocation.
	if m.Name == "" || m.Width < view.WorldWidth || m.Width > 65536 || m.Width%tile != 0 ||
		m.Floor < t.Player.HeightPx || m.Floor >= view.WorldHeight || m.Floor%tile != 0 {
		return fmt.Errorf("invalid map name, width %d or floor y%d", m.Width, m.Floor)
	}
	if len(m.CameraStops) == 0 || m.CameraStops[0] != 0 || m.CameraStops[len(m.CameraStops)-1] != m.Width-view.WorldWidth || !slices.IsSorted(m.CameraStops) {
		return fmt.Errorf("camera stops must span 0 to %d in order", m.Width-view.WorldWidth)
	}
	if m.Landmarks == nil || m.Shelves == nil || m.Patrols == nil {
		return fmt.Errorf("landmarks, shelves and patrols must be arrays")
	}
	for i, p := range m.Landmarks {
		if p.Name == "" || p.X < 0 || p.X >= m.Width || p.Y < 0 || p.Y > m.Floor {
			return fmt.Errorf("invalid landmark %d at (%d,%d)", i, p.X, p.Y)
		}
	}
	half := (t.Player.WidthPx + 1) / 2
	for i, s := range m.Safe {
		if s[0] < half || s[0] > s[1] || s[1] > m.Width-half || (i > 0 && m.Safe[i-1][1] >= s[0]) {
			return fmt.Errorf("invalid safe interval %d: %v", i, s)
		}
	}
	if m.ID == "plaza" && !m.clear(320, 0) {
		return fmt.Errorf("unsafe plaza recovery x320")
	}
	if !m.clear(m.Spawn[0], 0) || m.Spawn[1] != m.Floor {
		return fmt.Errorf("unsafe spawn %v", m.Spawn)
	}
	l := &level.Map{
		File: file, TileSize: tile, W: m.Width / tile, H: (view.Height + tile - 1) / tile,
		Spawn: level.Point{X: m.Spawn[0], Y: m.Floor},
	}
	l.Solid = make([]bool, l.W*l.H)
	for i := m.Floor / tile * l.W; i < len(l.Solid); i++ {
		l.Solid[i] = true
	}
	l.Tops = make([]bool, len(l.Solid))
	for i, s := range m.Shelves {
		left, right, y := s[0], s[1], s[2]
		if left < 0 || right > m.Width || left >= right || y < t.Player.HeightPx || y >= m.Floor || left%tile != 0 || right%tile != 0 || y%tile != 0 {
			return fmt.Errorf("invalid shelf %d: %v", i, s)
		}
		for x := left / tile; x < right/tile; x++ {
			idx := y/tile*l.W + x
			if l.Tops[idx] {
				return fmt.Errorf("overlapping shelf %d: %v", i, s)
			}
			l.Tops[idx] = true
		}
	}
	for i, p := range m.Patrols {
		var body tuning.Monster
		switch p.Kind {
		case level.KindOrdinary:
			body = t.Monsters.Ordinary
		case level.KindTough:
			body = t.Monsters.Tough
		default:
			return fmt.Errorf("patrol %d: unknown kind %q", i, p.Kind)
		}
		// sim insets area boundaries by half the body. Identical areas
		// share an ID so the pair in the orchard pursue in the same lane.
		radius := body.WidthPx / 2
		if p.Name == "" || body.WidthPx%2 != 0 || body.HeightPx > m.Floor || p.Min < radius || p.Max > m.Width-radius || p.Min > p.X || p.X > p.Max {
			return fmt.Errorf("invalid patrol %d at x%d in [%d,%d] for %dx%d body", i, p.X, p.Min, p.Max, body.WidthPx, body.HeightPx)
		}
		left, right := p.Min-radius, p.Max+radius
		for _, s := range m.Safe {
			if s[0]-half < right && s[1]+half > left {
				return fmt.Errorf("patrol %d [%d,%d) overlaps safe interval %v", i, left, right, s)
			}
		}
		area := fmt.Sprintf("%s-%05d-%05d", m.ID, left, right)
		if _, found := l.Area(area); !found {
			l.Areas = append(l.Areas, level.Area{Name: area, Rect: level.Rect{X: left, W: right - left, H: l.PixelH()}})
		}
		l.Monsters = append(l.Monsters, level.Monster{ID: i + 1, Kind: p.Kind, Area: area, At: level.Point{X: p.X, Y: m.Floor}})
	}
	m.Level = l
	return nil
}

// checkLinks enforces one connection in each direction between neighbouring
// stops. Each arrival must be clear of patrols and every exit band.
func checkLinks(maps []*Map) error {
	for i, m := range maps {
		neighbours := map[string]*Map{}
		if i > 0 {
			neighbours[maps[i-1].ID] = maps[i-1]
		}
		if i+1 < len(maps) {
			neighbours[maps[i+1].ID] = maps[i+1]
		}
		if len(m.Exits) != len(neighbours) {
			return fmt.Errorf("%s: expected %d exits", m.Level.File, len(neighbours))
		}
		for j, e := range m.Exits {
			dest := neighbours[e.To]
			if dest == nil || e.Via == "" || !m.clear(e.X, ExitHalfWidth) || !dest.clear(e.At, 0) {
				return fmt.Errorf("%s: invalid exit %d at x%d to %s x%d", m.Level.File, j, e.X, e.To, e.At)
			}
			if e.To == "cabin" && !m.Station {
				return fmt.Errorf("%s: boarding requires a departure station", m.Level.File)
			}
			delete(neighbours, e.To)
			if e.contains(m.Spawn[0]) || (m.ID == "plaza" && e.contains(320)) {
				return fmt.Errorf("%s: spawn or recovery inside exit %d", m.Level.File, j)
			}
			if m.ID == "cabin" {
				if e.From == e.To || (e.From != "terminal" && e.From != "landing") || e.X != m.Exits[0].X {
					return fmt.Errorf("%s: invalid shared cabin door from %q to %q", m.Level.File, e.From, e.To)
				}
			} else if e.From != "" {
				return fmt.Errorf("%s: departure shore outside cabin", m.Level.File)
			}
			for _, prev := range m.Exits[:j] {
				if prev.From == e.From && prev.X >= e.X-2*ExitHalfWidth && prev.X <= e.X+2*ExitHalfWidth {
					return fmt.Errorf("%s: ambiguous exits at x%d and x%d", m.Level.File, prev.X, e.X)
				}
			}
			for _, door := range dest.Exits {
				if door.contains(e.At) {
					return fmt.Errorf("%s: arrival at %s x%d inside exit", m.Level.File, e.To, e.At)
				}
			}
		}
	}
	return nil
}
