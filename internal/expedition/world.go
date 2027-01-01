package expedition

import (
	"encoding/json/v2"
	"errors"
	"fmt"
	"io/fs"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

// WorldRoom is an atlas location. A scene can replace the grey layout
// without changing the location ID or any incoming connections.
type WorldRoom struct {
	HuntSite
	ID      string `json:"id"`
	Kind    string `json:"kind"`
	Screens int    `json:"screens,omitempty"`
	Scene   string `json:"scene,omitempty"`
	// Gates lets a junction position each door by its neighbour's atlas ID.
	Gates map[string]int `json:"gates,omitempty"`
	// Authored locations supply their own geometry and art. The atlas
	// remains responsible for all destinations and return links.
	Authored bool `json:"-"`
}

func (m *Map) Grey() bool     { return m.Location != nil && m.Location.Scene == "" }
func (m *Map) Crossing() bool { return m.Location != nil && m.Location.Kind == "Ferry" }
func (m *Map) Public() bool {
	if m.Location == nil {
		return false
	}
	switch m.Location.Kind {
	case "City", "Town", "Road", "Ferry", "Dock":
		return true
	}
	return false
}

// NewWorld starts the connected game, or a fresh walk from a named location.
// Isolated practice sessions still use their original manifests.
func NewWorld(t tuning.Tuning, start string) (*Session, error) {
	r, err := loadRoute(data.FS, t)
	if err != nil {
		return nil, err
	}
	if err = r.addWorld(data.FS, t); err != nil {
		return nil, err
	}
	if start != "" {
		m := r.byID[start]
		if m == nil || m.Crossing() || m.ID == "cabin" {
			return nil, fmt.Errorf("invalid world start %q", start)
		}
		r.start = start
	}
	return r.newSession(t, "", sim.NoSkill)
}

func (r *route) addWorld(files fs.FS, t tuning.Tuning) error {
	b, err := fs.ReadFile(files, worldFile)
	if err != nil {
		return err
	}
	var plan struct {
		Version int         `json:"version"`
		Rooms   []WorldRoom `json:"rooms"`
		Links   [][2]string `json:"links"`
	}
	if err = json.Unmarshal(b, &plan, json.RejectUnknownMembers(true)); err != nil {
		return fmt.Errorf("%s: %w", worldFile, err)
	}
	if plan.Version != 1 || len(plan.Rooms) == 0 {
		return fmt.Errorf("%s: expected version 1 and locations", worldFile)
	}
	// Preserve the planner's order at junctions. Only assign arrival points
	// after both ends are laid out, including the authored Glasswater doors.
	neighbours := map[string][]string{}
	for _, pair := range plan.Links {
		a, b := pair[0], pair[1]
		neighbours[a] = append(neighbours[a], b)
		neighbours[b] = append(neighbours[b], a)
	}
	for i := range plan.Rooms {
		loc := &plan.Rooms[i]
		n := len(neighbours[loc.ID])
		if !fs.ValidPath(loc.ID) || loc.ID == "." || r.byID[loc.ID] != nil || n == 0 || loc.Label == "" || loc.Region == "" || loc.Kind == "" ||
			loc.Screens < 0 || loc.Screens > 100 {
			return fmt.Errorf("%s: invalid or duplicate location %q", worldFile, loc.ID)
		}
		m, err := loadWorldRoom(files, loc, n, t)
		if err != nil {
			return err
		}
		m.Location, m.Site = loc, &loc.HuntSite
		m.Secret = loc.Kind == "Hidden place"
		if (m.Crossing() || loc.Kind == "Road") && n != 2 {
			return fmt.Errorf("%s: expected two endpoints", m.ID)
		}
		r.byID[m.ID] = m
		r.rooms = append(r.rooms, m)
	}
	// Build each pair together so the return gate always determines
	// the arrival position. Existing doors in the opening stay untouched.
	next := map[string]int{}
	for _, pair := range plan.Links {
		var gates [2]int
		for i, id := range pair {
			m := r.byID[id]
			if m == nil {
				return fmt.Errorf("%s: missing endpoint %q", worldFile, id)
			}
			x, err := gateX(m, pair[1-i], next[id], len(neighbours[id]))
			if err != nil {
				return err
			}
			gates[i] = x
			next[id]++
		}
		for i, id := range pair {
			m, dest := r.byID[id], r.byID[pair[1-i]]
			at := gates[1-i] + 48
			if gates[1-i] >= dest.Width/2 {
				at = gates[1-i] - 48
			}
			via := dest.Name
			if id == "plaza" && dest.ID == "caelbridge" {
				via = "City gates"
			}
			if dest.Crossing() || dest.Location != nil && dest.Location.Kind == "Road" {
				for _, other := range neighbours[dest.ID] {
					if other != id && r.byID[other] != nil {
						via = r.byID[other].Name
					}
				}
			}
			m.Exits = append(m.Exits, Exit{X: gates[i], To: dest.ID, At: at, Via: via})
			if dest.Crossing() {
				m.Station = true
			}
		}
	}
	return r.checkLinks()
}

const worldFile = "world/routes.json"

func loadWorldRoom(files fs.FS, loc *WorldRoom, n int, t tuning.Tuning) (*Map, error) {
	var m *Map
	var err error
	// Towns and intermediate rooms can be upgraded independently.
	// An existing but invalid file must never silently become grey.
	custom := "world/" + loc.ID + ".room.json"
	if _, statErr := fs.Stat(files, custom); statErr == nil {
		m, err = loadRoom(files, custom, loc.ID, t)
		if err != nil {
			return nil, err
		}
		if len(m.Exits) > 0 {
			return nil, fmt.Errorf("%s: define connections in the atlas", custom)
		}
		loc.Scene, loc.Authored = loc.ID, true
		m.Name = loc.Label
	} else if !errors.Is(statErr, fs.ErrNotExist) {
		return nil, statErr
	} else if loc.Scene != "" {
		if !fs.ValidPath(loc.Scene) {
			return nil, fmt.Errorf("invalid scene %q", loc.Scene)
		}
		path := "routes/hunts/" + loc.Scene + ".json"
		if loc.Scene == FernPools {
			path = "routes/fern-pools.json"
		}
		m, err = loadRoom(files, path, loc.Scene, t)
		if err != nil {
			return nil, err
		}
		// Replace the study doors, including the temporary Fern Pools passage.
		m.ID, m.Name, m.Exits = loc.ID, loc.Label, nil
	} else {
		// Even at a screen edge, two 152 px signs must not collide.
		minWidth := 192 + (n-1)*240
		width := max(loc.Screens, (minWidth+view.WorldWidth-1)/view.WorldWidth) * view.WorldWidth
		m = &Map{ID: loc.ID, Name: loc.Label, Width: width, Floor: 256, Spawn: [2]int{144, 256}, Safe: [][2]int{{16, width - 16}},
			Landmarks: []Landmark{}, Shelves: [][3]int{}, Patrols: []Patrol{}}
		for x := 0; x < width; x += view.WorldWidth {
			m.CameraStops = append(m.CameraStops, x)
		}
		if err := m.compile(worldFile+"#"+loc.ID, t); err != nil {
			return nil, err
		}
	}
	return m, nil
}

func gateX(m *Map, to string, i, n int) (int, error) {
	switch m.ID {
	case "plaza":
		return 224, nil
	case "landing":
		return 432, nil
	case "sluice":
		// Leave room beyond the ram and before the quest wheel's Up prompt.
		return 992, nil
	}
	if m.Location == nil {
		return 0, fmt.Errorf("%s needs an authored gate", m.ID)
	}
	if gates := m.Location.Gates; gates != nil {
		x, ok := gates[to]
		if !ok || len(gates) != n {
			return 0, fmt.Errorf("%s: expected one gate per neighbour, including %s", m.ID, to)
		}
		return x, nil
	}
	if !m.Grey() && !m.Location.Authored {
		if n == 1 || i == 0 {
			return 48, nil
		}
		if i == 1 {
			return m.Width - 48, nil
		}
		return m.Width - 48 - 320*(i-1), nil
	}
	if n == 1 {
		return 96, nil
	}
	return 96 + (m.Width-192)*i/(n-1), nil
}

// A boarding traveller waits for the next departure, then crosses to
// the opposite shore. These short intervals are for the grey playtest.
const (
	SailingInterval = 10 * sim.TicksPerSecond
	SailingDuration = 3 * sim.TicksPerSecond
)

func (s *Session) DepartureTicks() int { return SailingInterval - s.sailingClock }
func (s *Session) DockingTicks() int   { return max(0, s.departure+SailingDuration-s.Elapsed) }
