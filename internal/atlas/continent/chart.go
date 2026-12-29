// Package continent reads the Commission's public geography. Its pins and
// regional ferry are illustrations, independent of playable maps and exits.
package continent

import (
	"encoding/json/v2"
	"fmt"
	"image"
	"slices"

	"arcanesteampunk/data"
)

const Width, Height = 468, 268

// Point uses the north-up 1536 by 1024 study, before projection to the sheet.
type Point [2]int

func (p Point) valid() bool {
	return p[0] > 0 && p[0] < 1536 && p[1] > 0 && p[1] < 1024
}

func (p Point) Project() image.Point {
	return image.Pt((p[0]*Width+768)/1536, (p[1]*Height+512)/1024)
}

type Site struct {
	ID     string `json:"id"`
	Kind   string `json:"kind"`
	Point  Point  `json:"point"`
	Label  string `json:"label"`
	Detail string `json:"detail"`
}

type Region struct {
	ID          string    `json:"id"`
	Label       string    `json:"label"`
	Anchor      Point     `json:"anchor"`
	LabelOffset [2]int    `json:"labelOffset"` // native pixels
	Detail      string    `json:"detail"`
	Sites       []Site    `json:"sites"`
	Outline     [][]Point `json:"-"` // closed chain of coast and shared boundary curves
}

func (r Region) Caption() image.Point {
	return r.Anchor.Project().Add(image.Pt(r.LabelOffset[0], r.LabelOffset[1]))
}

type Chart struct {
	Regions []Region `json:"regions"`
	Landing Point    `json:"landing"`
	Home    int      `json:"-"`
	Ferry   [2]int   `json:"-"` // region indices, never settlement pins
}

func Load() (*Chart, error) {
	const file = "world/continent.json"
	b, err := data.FS.ReadFile(file)
	if err != nil {
		return nil, err
	}
	c, err := compile(b)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", file, err)
	}
	return c, nil
}

type document struct {
	Version int       `json:"version"`
	Service [2]string `json:"ferry"`
	Edges   []struct {
		Regions []string `json:"regions"`
		Points  []Point  `json:"points"`
	} `json:"edges"`
	Chart
}

func compile(b []byte) (*Chart, error) {
	var c document
	if err := json.Unmarshal(b, &c, json.RejectUnknownMembers(true)); err != nil {
		return nil, err
	}
	if c.Version != 1 || len(c.Regions) != 15 || !c.Landing.valid() || c.Service != [2]string{"N14", "N15"} {
		return nil, fmt.Errorf("expected version 1 with 15 regions, the inlet landing and Basalt to Reef ferry")
	}
	ids := map[string]bool{}
	pins := map[Point]bool{c.Landing: true}
	cities, towns := 0, 0
	for i, r := range c.Regions {
		if r.ID != fmt.Sprintf("N%02d", i+1) || r.Label == "" || r.Detail == "" || !r.Anchor.valid() || !r.Caption().In(image.Rect(0, 0, Width, Height)) {
			return nil, fmt.Errorf("invalid region %d (%q)", i+1, r.ID)
		}
		for end, id := range c.Service {
			if r.ID == id {
				c.Ferry[end] = i
			}
		}
		if (len(r.Sites) == 0) != (r.ID == "N15") || len(r.Sites) > 2 {
			return nil, fmt.Errorf("%s: invalid site count", r.ID)
		}
		for _, s := range r.Sites {
			if s.ID == "" || ids[s.ID] || s.Label == "" || s.Detail == "" || !s.Point.valid() || pins[s.Point] {
				return nil, fmt.Errorf("%s: duplicate or invalid site %q", r.ID, s.ID)
			}
			ids[s.ID], pins[s.Point] = true, true
			switch s.Kind {
			case "city":
				cities++
			case "town":
				towns++
			default:
				return nil, fmt.Errorf("%s: invalid settlement kind %q", s.ID, s.Kind)
			}
		}
		if r.ID == "N02" {
			c.Home = i
			if len(r.Sites) != 2 || r.Sites[0].ID != "caelbridge" || r.Sites[0].Kind != "city" || r.Sites[1].Kind != "town" {
				return nil, fmt.Errorf("expected Caelbridge and a town in the delta")
			}
		}
	}
	if cities != 8 || towns != 16 {
		return nil, fmt.Errorf("expected eight cities and sixteen towns")
	}
	if err := c.outlines(); err != nil {
		return nil, err
	}
	return &c.Chart, nil
}

// Each coast belongs to one region. Inland boundaries share the same
// control points, even when the two outlines trace them in reverse.
func (c *document) outlines() error {
	parts := make(map[string][][]Point)
	for _, r := range c.Regions {
		parts[r.ID] = nil
	}
	for i, edge := range c.Edges {
		ids := edge.Regions
		if len(ids) < 1 || len(ids) > 2 || len(ids) == 2 && ids[0] == ids[1] || len(edge.Points) < 2 {
			return fmt.Errorf("invalid boundary edge %d", i)
		}
		for _, p := range edge.Points {
			if !p.valid() {
				return fmt.Errorf("edge %d outside the continent", i)
			}
		}
		for _, id := range ids {
			if _, ok := parts[id]; !ok {
				return fmt.Errorf("edge %d has unknown region %q", i, id)
			}
			parts[id] = append(parts[id], edge.Points)
		}
	}
	for i := range c.Regions {
		r := &c.Regions[i]
		edges := parts[r.ID]
		if len(edges) == 0 {
			return fmt.Errorf("missing outline for %s", r.ID)
		}
		start := edges[0][0]
		end := start
		for len(edges) > 0 {
			j := slices.IndexFunc(edges, func(e []Point) bool { return e[0] == end || e[len(e)-1] == end })
			if j < 0 {
				return fmt.Errorf("disconnected outline for %s at %v", r.ID, end)
			}
			e := edges[j]
			edges = slices.Delete(edges, j, j+1)
			if e[0] != end {
				e = slices.Clone(e)
				slices.Reverse(e)
			}
			r.Outline = append(r.Outline, e)
			end = e[len(e)-1]
			if end == start && len(edges) > 0 {
				return fmt.Errorf("multiple outlines for %s", r.ID)
			}
		}
		if end != start {
			return fmt.Errorf("open outline for %s", r.ID)
		}
	}
	return nil
}

// Neighbour ranks labels in the pressed direction. Prefer a straight move
// over a diagonal, stay put at the coast, and never imply a travel link.
func (c *Chart) Neighbour(from, dx, dy int) int {
	origin := c.Regions[from].Caption()
	next, best := from, 0
	for i, r := range c.Regions {
		p := r.Caption().Sub(origin)
		forward, side := dx*p.X+dy*p.Y, dx*p.Y-dy*p.X
		cost := forward*forward + 3*side*side
		if forward > 0 && 4*forward >= 3*max(side, -side) && (best == 0 || cost < best) {
			next, best = i, cost
		}
	}
	return next
}
