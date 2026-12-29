package atlas

import "arcanesteampunk/internal/expedition"

// View holds temporary browser state. Visible includes unnamed question
// marks. Links includes only published or personally travelled connections.
type View struct {
	Visible  []bool
	Links    []Link
	Selected int
	Hunt     *Hunt // selected and visited grounds only
	homeward []int
	chart    *Chart
}

// KnownDestination resolves a visible entrance for the field and Local.
// Visiting both rooms leaves an unpublished connection unknown until used.
// Callers filter secret entrances first, including untravelled return doors.
func (c *Chart) KnownDestination(d expedition.Discovery, from, to string) *Stop {
	for _, link := range c.Links {
		a, b := &c.Stops[link.From], &c.Stops[link.To]
		if a.ID == to {
			a, b = b, a
		}
		if a.ID == from && b.ID == to && (link.Charted || d.Travelled(from, to)) {
			return b
		}
	}
	return nil
}

// Browse never fills in the route to a contract or practice start. A public
// exit gives one unnamed marker beyond a visited area, without a line.
func (c *Chart) Browse(d expedition.Discovery, here, target string, offset int) View {
	n := len(c.Stops)
	v := View{
		chart: c, Visible: make([]bool, n),
		homeward: make([]int, n), Links: make([]Link, 0, len(c.Links)),
	}
	for i, stop := range c.Stops {
		if d.Visited[stop.ID] {
			for _, j := range c.ordinary[i] {
				if !c.Stops[j].Secret {
					v.Visible[j] = true
				}
			}
		}
	}
	order := make([]int, 0, n)
	current, hereIndex, start := 0, 0, 0
	for i, stop := range c.Stops {
		v.homeward[i] = -1
		if stop.ID == c.Start {
			start = i
		}
		if stop.ID == here {
			current, hereIndex = len(order), i
		}
		if v.Visible[i] || stop.Knowledge(d.Visited) != Unknown || (stop.ID == target && !stop.Secret) {
			v.Visible[i] = true
			order = append(order, i)
		}
	}
	v.Selected = order[((current+offset)%len(order)+len(order))%len(order)]

	if id := c.Stops[v.Selected].ID; d.Visited[id] {
		v.Hunt = c.hunts[id]
	}

	// Homeward animation follows only the visible network. A practice
	// start may have no known path back to Central Station yet.
	known := make([]bool, len(c.Links))
	for k, link := range c.Links {
		i, j := link.From, link.To
		if link.Charted || d.Travelled(c.Stops[i].ID, c.Stops[j].ID) {
			v.Links = append(v.Links, link)
			known[k] = true
		}
	}
	parent := make([]int, n)
	for i := range parent {
		parent[i] = -1
	}
	queue := append(order[:0], start)
	parent[start] = start
	for head := 0; head < len(queue); head++ {
		i := queue[head]
		for _, k := range c.incident[i] {
			if !known[k] {
				continue
			}
			link := c.Links[k]
			j := link.To
			if i == j {
				j = link.From
			}
			if parent[j] == -1 {
				parent[j] = i
				queue = append(queue, j)
			}
		}
	}
	if parent[hereIndex] != -1 {
		for i := hereIndex; i != start; i = parent[i] {
			v.homeward[i] = parent[i]
		}
	}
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
	return v.homeward[link.To] == link.From
}
