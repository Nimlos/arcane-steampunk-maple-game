// Package atlas builds a regional chart from marker data and playable exits.
// It has no authority to discover areas or move the traveller.
package atlas

import (
	"encoding/json/v2"
	"errors"
	"fmt"
	"io/fs"
	"slices"
	"strings"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/view"
)

type LandmarkNote struct {
	Label    string `json:"label"`
	NPC      bool   `json:"npc"`
	Panorama bool   `json:"panorama,omitempty"`
	Heading  string `json:"heading"`
	Detail   string `json:"detail"`
}

type Stop struct {
	Landmarks map[string]LandmarkNote `json:"landmarks"`
	ID        string                  `json:"id"`
	Label     string                  `json:"label"`
	Detail    string                  `json:"detail"`
	Charted   bool                    `json:"charted"`
	Secret    bool                    `json:"-"` // from the playable area
	Station   bool                    `json:"-"`
	Ferry     bool                    `json:"ferry"`
	X         int                     `json:"x"`
	Y         int                     `json:"y"`
	LabelDY   int                     `json:"labelDY"`
	Glyph     int                     `json:"glyph"`
	Camera    int                     `json:"camera"`
	Guidance  []struct {
		Targets []string `json:"targets"`
		Text    string   `json:"text"`
		Via     string   `json:"via"`
		secret  bool
	} `json:"guidance"`
}

type Knowledge int

const (
	Unknown Knowledge = iota
	Charted
	Visited
)

func (s Stop) Knowledge(visited map[string]bool) Knowledge {
	if visited[s.ID] {
		return Visited
	}
	if s.Charted {
		return Charted
	}
	return Unknown
}

// Progress omits undiscovered secrets even from totals and profile dots.
func (c *Chart) Progress(visited map[string]bool) []int {
	stops := make([]int, 0, len(c.Stops))
	for i, stop := range c.Stops {
		if !stop.Secret || visited[stop.ID] {
			stops = append(stops, i)
		}
	}
	return stops
}

func (s Stop) Description(d expedition.Discovery, target string) string {
	if s.Knowledge(d.Visited) == Unknown {
		return "Visit this area to add its landscape to the chart."
	}
	for _, hint := range s.Guidance {
		if !slices.Contains(hint.Targets, target) {
			continue
		}
		if hint.Via == "" || d.UsedExit(s.ID, hint.Via) || (!hint.secret && d.UsedExit(hint.Via, s.ID)) {
			return hint.Text
		}
	}
	return s.Detail
}

// A Link joins two stop indices. A return exit shares the same line.
type Link struct {
	From, To int
	Charted  bool
}

// Hunt suggests hunter levels. The route supplies the species and ranks.
type Hunt struct {
	Min, Max          int
	Encounter, Advice string
}

type huntSpec struct {
	Min    *int   `json:"min"`
	Max    *int   `json:"max"`
	Advice string `json:"advice"`
}

func (h huntSpec) compile(room *expedition.Map) (*Hunt, error) {
	if h.Min == nil || h.Max == nil || *h.Min < 0 || *h.Max > 200 ||
		*h.Min > *h.Max || strings.TrimSpace(h.Advice) == "" || strings.ContainsAny(h.Advice, "\r\n") {
		return nil, fmt.Errorf("%s: expected hunter levels 0 to 200 in order and one line of hunting advice", room.ID)
	}
	// One encounter fits the card. Prefer the first tough patrol on a
	// mixed ground so a nearby ordinary monster cannot mask the danger.
	pick := room.Patrols[0]
	for _, p := range room.Patrols {
		if p.Kind == level.KindTough {
			pick = p
			break
		}
	}
	return &Hunt{
		Min: *h.Min, Max: *h.Max, Advice: h.Advice,
		Encounter: pick.Name + " · " + pick.Kind,
	}, nil
}

type Chart struct {
	hunts    map[string]*Hunt
	Region   string  `json:"region"`
	Title    string  `json:"title"`
	Start    string  `json:"start"`
	Stops    []Stop  `json:"stops"` // browsing and profile order only
	Links    []Link  `json:"-"`
	ordinary [][]int // destinations of ordinary outgoing exits
	incident [][]int // link indices at each stop
}

func Load(route []*expedition.Map) (*Chart, error) {
	const file = "world/caelbridge.json"
	b, err := data.FS.ReadFile(file)
	if err != nil {
		return nil, err
	}
	chart, err := compile(b, route)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", file, err)
	}
	return chart, nil
}

// A settlement can ship short local notes alongside its room. Without
// notes, the room's generated labels remain useful during layout work.
func (s *Stop) loadNotes(files fs.FS) error {
	path := "world/" + s.ID + ".notes.json"
	b, err := fs.ReadFile(files, path)
	if errors.Is(err, fs.ErrNotExist) {
		return nil
	}
	if err != nil {
		return err
	}
	var notes struct {
		Detail    string                  `json:"detail"`
		Landmarks map[string]LandmarkNote `json:"landmarks"`
	}
	if err := json.Unmarshal(b, &notes, json.RejectUnknownMembers(true)); err != nil {
		return fmt.Errorf("%s: %w", path, err)
	}
	// The same checks below validate the names and text for every stop.
	s.Detail, s.Landmarks = notes.Detail, notes.Landmarks
	return nil
}

func compile(b []byte, route []*expedition.Map) (*Chart, error) {
	var c struct {
		Version      int                 `json:"version"`
		ChartedLinks [][2]string         `json:"chartedLinks"`
		Hunts        map[string]huntSpec `json:"hunts"`
		Chart
	}
	if err := json.Unmarshal(b, &c, json.RejectUnknownMembers(true)); err != nil {
		return nil, err
	}
	// The private playtest borrows a marker on the Glasswater sheet. The
	// continental map still locates the traveller at the planned site.
	for _, room := range route {
		if loc := room.Location; loc != nil {
			stop := Stop{ID: room.ID, Label: room.Name, Charted: room.Public(), Detail: loc.Title,
				X: 240, Y: 160, Glyph: 5, Landmarks: make(map[string]LandmarkNote)}
			for _, mark := range room.Landmarks {
				stop.Landmarks[mark.Name] = LandmarkNote{Heading: room.Name, Detail: mark.Name}
			}
			if loc.Authored {
				stop.Camera = max(0, min(room.Width-view.WorldWidth, room.Spawn[0]-view.WorldWidth/2))
				if err := stop.loadNotes(data.FS); err != nil {
					return nil, err
				}
			}
			c.Stops = append(c.Stops, stop)
			continue
		}
		if site := room.Site; site != nil {
			stop := Stop{
				ID: room.ID, Label: "Fern pools", Charted: true,
				Detail: "Test passage from Glasswater. Walk east to the falls or climb the branches.",
				X:      425, Y: 222, LabelDY: 24, Glyph: 5, Camera: 1280,
				Landmarks: make(map[string]LandmarkNote),
			}
			heading := "Waterfall forest"
			if room.ID != expedition.FernPools {
				stop.Label = site.Code + " test"
				stop.Detail = site.Title + ". Test passage from Glasswater."
				heading = room.Name
			}
			for _, mark := range room.Landmarks {
				stop.Landmarks[mark.Name] = LandmarkNote{Heading: heading, Detail: mark.Name}
			}
			c.Stops = append(c.Stops, stop)
			c.ChartedLinks = append(c.ChartedLinks, [2]string{"landing", room.ID})
		}
	}
	// Only public links between charted stops belong on a fresh chart.
	// Trails and secret entrances still depend on personal discovery.
	public := map[string]bool{}
	for _, room := range route {
		public[room.ID] = room.Public()
	}
	for _, room := range route {
		if !room.Public() {
			continue
		}
		for _, e := range room.Exits {
			if e.To == "plaza" || room.ID < e.To && public[e.To] {
				c.ChartedLinks = append(c.ChartedLinks, [2]string{room.ID, e.To})
			}
		}
	}
	if c.Version != 1 || c.Region == "" || c.Title == "" || len(c.Stops) != len(route) {
		return nil, fmt.Errorf("expected a version 1 regional chart with %d stops", len(route))
	}
	index := make(map[string]int, len(route))
	for i, stop := range c.Stops {
		if _, exists := index[stop.ID]; exists || stop.ID == "" || stop.Label == "" || stop.Detail == "" {
			return nil, fmt.Errorf("duplicate or incomplete stop %q", stop.ID)
		}
		// Map 01 uses seven 20 px glyphs on a 468 x 268 sheet at (10,40).
		if stop.Glyph < 0 || stop.Glyph >= 7 || stop.X < 26 || stop.X > 462 ||
			stop.Y < 56 || stop.Y > 292 || stop.LabelDY < 50-stop.Y || stop.LabelDY > 298-stop.Y {
			return nil, fmt.Errorf("%s: invalid marker or label position", stop.ID)
		}
		index[stop.ID] = i
	}
	start, ok := index[c.Start]
	if !ok || !c.Stops[start].Charted {
		return nil, fmt.Errorf("invalid starting stop %q", c.Start)
	}
	// Commission lines must correspond to real, public connections.
	charted := make(map[[2]int]bool)
	for _, pair := range c.ChartedLinks {
		i, okA := index[pair[0]]
		j, okB := index[pair[1]]
		key := [2]int{min(i, j), max(i, j)}
		if !okA || !okB || !c.Stops[i].Charted || !c.Stops[j].Charted || charted[key] {
			return nil, fmt.Errorf("invalid charted connection %v", pair)
		}
		charted[key] = true
	}
	c.hunts = make(map[string]*Hunt, len(c.Hunts))
	c.ordinary = make([][]int, len(route))
	neighbours := make([][]int, len(route))
	for _, room := range route {
		i, ok := index[room.ID]
		if !ok {
			return nil, fmt.Errorf("missing stop for %q", room.ID)
		}
		c.Stops[i].Secret = room.Secret
		c.Stops[i].Station = room.Station
		stop := c.Stops[i]
		if len(room.Patrols) > 0 {
			hunt, err := c.Hunts[room.ID].compile(room)
			if err != nil {
				return nil, err
			}
			c.hunts[room.ID] = hunt
			delete(c.Hunts, room.ID)
		}
		if len(stop.Landmarks) != len(room.Landmarks) {
			return nil, fmt.Errorf("%s: expected one note per landmark", room.ID)
		}
		for _, mark := range room.Landmarks {
			if note := stop.Landmarks[mark.Name]; note.Heading == "" || note.Detail == "" {
				return nil, fmt.Errorf("%s: missing note for %s", room.ID, mark.Name)
			}
		}
		if stop.Secret && stop.Charted {
			return nil, fmt.Errorf("%s: secret area cannot be charted", room.ID)
		}
		// Aboard the ferry the camera pans the scenery beyond the cabin.
		limit := room.Width - view.WorldWidth
		if stop.Ferry {
			limit = view.WorldWidth
		}
		if stop.Camera < 0 || stop.Camera > limit {
			return nil, fmt.Errorf("%s: invalid preview camera %d", room.ID, stop.Camera)
		}
		seen := map[string]bool{}
		for k, hint := range stop.Guidance {
			if len(hint.Targets) == 0 || hint.Text == "" {
				return nil, fmt.Errorf("%s: empty guidance", room.ID)
			}
			if hint.Via != "" {
				exit := slices.IndexFunc(room.Exits, func(e expedition.Exit) bool { return e.To == hint.Via })
				if exit < 0 {
					return nil, fmt.Errorf("%s: guidance via missing exit %q", room.ID, hint.Via)
				}
				stop.Guidance[k].secret = room.Exits[exit].Secret
			}
			for _, target := range hint.Targets {
				if _, ok := index[target]; !ok || seen[target] {
					return nil, fmt.Errorf("%s: unknown or repeated guidance target %q", room.ID, target)
				}
				seen[target] = true
			}
		}
		for _, exit := range room.Exits {
			j, ok := index[exit.To]
			if !ok || i == j {
				return nil, fmt.Errorf("%s: invalid exit to %q", room.ID, exit.To)
			}
			if !exit.Secret {
				c.ordinary[i] = append(c.ordinary[i], j)
			} else if charted[[2]int{min(i, j), max(i, j)}] {
				return nil, fmt.Errorf("%s: secret exit to %s cannot be charted", room.ID, exit.To)
			}
			if slices.Contains(neighbours[i], j) {
				continue
			}
			neighbours[i] = append(neighbours[i], j)
			neighbours[j] = append(neighbours[j], i)
		}
	}

	for id := range c.Hunts {
		return nil, fmt.Errorf("%s: hunt without a patrol", id)
	}

	// Orient lines outwards for animation and check connectivity.
	c.incident = make([][]int, len(route))
	queued := make([]bool, len(route))
	queued[start] = true
	drawn := make([]bool, len(route))
	queue := []int{start}
	for head := 0; head < len(queue); head++ {
		i := queue[head]
		drawn[i] = true
		for _, j := range neighbours[i] {
			// Keep both sides of loops, oriented away from the start.
			if !drawn[j] {
				key := [2]int{min(i, j), max(i, j)}
				c.incident[i] = append(c.incident[i], len(c.Links))
				c.incident[j] = append(c.incident[j], len(c.Links))
				c.Links = append(c.Links, Link{i, j, charted[key]})
				delete(charted, key)
			}
			if !queued[j] {
				queued[j] = true
				queue = append(queue, j)
			}
		}
	}
	if len(queue) != len(route) {
		return nil, fmt.Errorf("disconnected chart from %s", c.Start)
	}
	if len(charted) != 0 {
		return nil, fmt.Errorf("charted connection has no playable exit")
	}
	return &c.Chart, nil
}
