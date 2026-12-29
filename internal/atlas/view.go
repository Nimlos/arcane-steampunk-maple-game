package atlas

import "slices"

// View holds temporary browser state. Visible includes unnamed question
// marks. Only Known stops may show their description and landscape.
type View struct {
	Visible  []bool
	Selected int
	homeward []bool
	chart    *Chart
}

// Browse preserves the Commission's chart, reveals one step beyond visited
// stops, and lets a contract point at a destination before the first visit.
func (c *Chart) Browse(visited map[string]bool, here, target string, offset int) View {
	n := len(c.Stops)
	v := View{chart: c, Visible: make([]bool, n), homeward: make([]bool, n)}
	// Propagate paths back to the start in one pass. Add the adjacent
	// question marks afterwards so they never open another path.
	for _, i := range slices.Backward(c.traversal) {
		id := c.Stops[i].ID
		v.homeward[i] = v.homeward[i] || id == here
		v.Visible[i] = v.Visible[i] || visited[id] || id == target || id == here
		parent := c.parent[i]
		if v.Visible[i] {
			v.Visible[parent] = true
		}
		if v.homeward[i] {
			v.homeward[parent] = true
		}
	}
	for i, stop := range c.Stops {
		if stop.Charted {
			v.Visible[i] = true
		}
		if visited[stop.ID] {
			for _, j := range c.neighbours[i] {
				v.Visible[j] = true
			}
		}
	}
	order := make([]int, 0, n)
	current := 0
	for i, stop := range c.Stops {
		if stop.ID == here {
			current = len(order)
		}
		if v.Visible[i] {
			order = append(order, i)
		}
	}
	v.Selected = order[((current+offset)%len(order)+len(order))%len(order)]
	return v
}

// Reverse animates the path home towards the start. On board, both legs
// of the crossing follow the boat from its actual departure shore.
func (v View) Reverse(link Link, origin string) bool {
	if origin != "" {
		from, to := v.chart.Stops[link.From], v.chart.Stops[link.To]
		if from.Ferry {
			return to.ID == origin
		}
		if to.Ferry {
			return from.ID != origin
		}
	}
	return v.homeward[link.To] && v.homeward[link.From]
}
