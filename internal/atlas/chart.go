// Package atlas builds a regional chart from marker data and playable exits.
// It has no authority to discover areas or move the traveller.
package atlas

import (
	"encoding/json/v2"
	"fmt"
	"slices"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/view"
)

type Stop struct {
	ID       string `json:"id"`
	Label    string `json:"label"`
	Detail   string `json:"detail"`
	Charted  bool   `json:"charted"`
	Ferry    bool   `json:"ferry"`
	X        int    `json:"x"`
	Y        int    `json:"y"`
	LabelDY  int    `json:"labelDY"`
	Glyph    int    `json:"glyph"`
	Camera   int    `json:"camera"`
	Guidance []struct {
		Targets []string `json:"targets"`
		Text    string   `json:"text"`
	} `json:"guidance"`
}

func (s Stop) Known(visited map[string]bool) bool {
	return s.Charted || visited[s.ID]
}

func (s Stop) Description(visited map[string]bool, target string) string {
	if !s.Known(visited) {
		return "Visit this area to add its landscape to the chart."
	}
	for _, hint := range s.Guidance {
		if slices.Contains(hint.Targets, target) {
			return hint.Text
		}
	}
	return s.Detail
}

// A Link joins two stop indices. A return exit shares the same line.
type Link struct{ From, To int }

type Chart struct {
	Region     string `json:"region"`
	Title      string `json:"title"`
	Start      string `json:"start"`
	Stops      []Stop `json:"stops"` // browsing and profile order only
	Links      []Link `json:"-"`
	neighbours [][]int
	parent     []int
	traversal  []int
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

func compile(b []byte, route []*expedition.Map) (*Chart, error) {
	var c struct {
		Version int `json:"version"`
		Chart
	}
	if err := json.Unmarshal(b, &c, json.RejectUnknownMembers(true)); err != nil {
		return nil, err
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
	c.neighbours = make([][]int, len(route))
	for _, room := range route {
		i, ok := index[room.ID]
		if !ok {
			return nil, fmt.Errorf("missing stop for %q", room.ID)
		}
		stop := c.Stops[i]
		// Aboard the ferry the camera pans the scenery beyond the cabin.
		limit := room.Width - view.WorldWidth
		if stop.Ferry {
			limit = view.WorldWidth
		}
		if stop.Camera < 0 || stop.Camera > limit {
			return nil, fmt.Errorf("%s: invalid preview camera %d", room.ID, stop.Camera)
		}
		seen := map[string]bool{}
		for _, hint := range stop.Guidance {
			if len(hint.Targets) == 0 || hint.Text == "" {
				return nil, fmt.Errorf("%s: empty guidance", room.ID)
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
			if slices.Contains(c.neighbours[i], j) {
				continue
			}
			c.neighbours[i] = append(c.neighbours[i], j)
			c.neighbours[j] = append(c.neighbours[j], i)
		}
	}

	// A shortest path from the start keeps practice starts and distant
	// contract targets connected without showing unrelated branches.
	c.parent = make([]int, len(route))
	for i := range c.parent {
		c.parent[i] = -1
	}
	c.parent[start] = start
	drawn := make([]bool, len(route))
	queue := []int{start}
	for head := 0; head < len(queue); head++ {
		i := queue[head]
		drawn[i] = true
		for _, j := range c.neighbours[i] {
			// Keep both sides of loops, oriented away from the start.
			if !drawn[j] {
				c.Links = append(c.Links, Link{i, j})
			}
			if c.parent[j] == -1 {
				c.parent[j] = i
				queue = append(queue, j)
			}
		}
	}
	if len(queue) != len(route) {
		return nil, fmt.Errorf("disconnected chart from %s", c.Start)
	}
	c.traversal = queue
	return &c.Chart, nil
}
