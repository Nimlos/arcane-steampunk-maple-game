package sim

import "sort"

// A ground effect can cross neither a wall nor a break in the floor.
// Coordinates, including the radius, are in simulation units.
func clearFloor(w *World, x, endX, y int) bool {
	t := w.tile()
	if y%t != 0 {
		return false
	}
	row := y / t
	for col := floorDiv(min(x, endX), t); col <= floorDiv(max(x, endX), t); col++ {
		if w.solid(col, row-1) || !w.rowBlocks(row, col, col, true) {
			return false
		}
	}
	return true
}

func floorTargets(w *World, x, y, radius, limit int) []int {
	var targets []int
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if !m.Removed && m.HP > 0 && m.Y == y && abs(m.X-x) <= radius && clearFloor(w, x, m.X, y) {
			targets = append(targets, i)
		}
	}
	sort.Slice(targets, func(i, j int) bool {
		a, b := &w.Monsters[targets[i]], &w.Monsters[targets[j]]
		da, db := abs(a.X-x), abs(b.X-x)
		if da == db {
			return a.Marker.ID < b.Marker.ID
		}
		return da < db
	})
	return targets[:min(limit, len(targets))]
}
