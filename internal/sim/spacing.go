package sim

// Keep groups compact, but leave a little air between bodies. Stagger and
// knockback own the hit monster's position until its recovery tick.
func (w *World) spaceMonsters() {
	// Limit each monster's total correction across all neighbors this tick.
	remaining := make([]int, len(w.Monsters))
	for i := range w.Monsters {
		if w.Monsters[i].Stagger == 0 {
			remaining[i] = 3 * Unit / 2
		}
	}
	for i := range w.Monsters {
		a := &w.Monsters[i]
		if a.Removed {
			continue
		}
		for j := i + 1; j < len(w.Monsters); j++ {
			b := &w.Monsters[j]
			if b.Removed || a.Y != b.Y || a.MinX > b.MaxX || b.MinX > a.MaxX {
				continue
			}
			li, ri := i, j
			l, r := a, b
			if l.X > r.X || l.X == r.X && l.Marker.ID > r.Marker.ID {
				li, ri = j, i
				l, r = r, l
			}
			gap := (l.Body.Width+r.Body.Width)/2 + 4*Unit
			need := gap - (r.X - l.X)
			if need <= 0 {
				continue
			}
			// Split the correction evenly. A blocked or staggered monster yields its share.
			left := min(l.X-l.MinX, remaining[li])
			right := min(r.MaxX-r.X, remaining[ri])
			dx := min(left, max(need/2, need-right))
			dy := min(right, need-dx)
			l.X -= dx
			r.X += dy
			remaining[li] -= dx
			remaining[ri] -= dy
			// Two patrols meeting head-on turn apart instead of walking in place.
			if !l.Chasing && !r.Chasing && l.Stagger == 0 && r.Stagger == 0 && l.Dir > 0 && r.Dir < 0 {
				l.Dir, r.Dir = -1, 1
			}
		}
	}
}
