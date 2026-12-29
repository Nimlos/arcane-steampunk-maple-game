package continent

import (
	"encoding/json/v2"
	"testing"

	"arcanesteampunk/data"
)

func TestWorldNavigation(t *testing.T) {
	c, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if c.Regions[c.Home].Sites[0].Point != (Point{396, 470}) || c.Landing != (Point{411, 485}) || c.Ferry != [2]int{13, 14} {
		t.Fatal("the inlet or scheduled ferry moved")
	}
	for start := range c.Regions {
		seen := map[int]bool{start: true}
		queue := []int{start}
		for len(queue) > 0 {
			i := queue[0]
			queue = queue[1:]
			for _, d := range [][2]int{{0, -1}, {0, 1}, {-1, 0}, {1, 0}} {
				next := c.Neighbour(i, d[0], d[1])
				if !seen[next] {
					seen[next] = true
					queue = append(queue, next)
				}
			}
		}
		if len(seen) != len(c.Regions) {
			t.Fatalf("reachable from %s: %v", c.Regions[start].ID, seen)
		}
	}
}

func TestWorldValidation(t *testing.T) {
	raw, err := data.FS.ReadFile("world/continent.json")
	if err != nil {
		t.Fatal(err)
	}
	for name, change := range map[string]func(*document){
		"duplicate site":   func(c *document) { c.Regions[0].Sites[0].ID = "caelbridge" },
		"empty label":      func(c *document) { c.Regions[0].Sites[0].Label = "" },
		"duplicate pin":    func(c *document) { c.Regions[0].Sites[0].Point = c.Landing },
		"out of bounds":    func(c *document) { c.Regions[0].Sites[0].Point[0] = 1536 },
		"missing anchor":   func(c *document) { c.Regions[0].Anchor = Point{} },
		"duplicate region": func(c *document) { c.Regions[0].ID = "N02" },
		"wrong ferry":      func(c *document) { c.Service[1] = "N04" },
		"missing gateway":  func(c *document) { c.Regions[1].Sites[0].ID = "gateway" },
		"wrong kind":       func(c *document) { c.Regions[0].Sites[0].Kind = "dock" },
	} {
		var d document
		if err := json.Unmarshal(raw, &d); err != nil {
			t.Fatal(err)
		}
		change(&d)
		b, err := json.Marshal(d)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := compile(b); err == nil {
			t.Errorf("accepted %s", name)
		}
	}
}
