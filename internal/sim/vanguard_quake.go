package sim

import "sort"

const (
	quakeRange  = 112 // pixels from the feet
	quakeLimit  = 4   // per side
	quakeDamage = 26
)

// QuakeReach returns the distance in pixels to the last clear point in dir.
// Like floorTargets it tests the whole path, including the floor at both ends.
func (v *Vanguard) QuakeReach(w *World, dir int) int {
	p := &w.Player
	if !p.Grounded {
		return 0
	}
	return sort.Search(quakeRange, func(i int) bool {
		return !clearFloor(w, p.X, p.X+dir*(i+1)*Unit, p.Y)
	})
}

func (v *Vanguard) quake(w *World) int {
	p := &w.Player
	// Keep one nearest-first impact for hit events, defeats and XP. A shell
	// directly under the boots spends a front slot, even on a heavy cast.
	all := floorTargets(w, p.X, p.Y, quakeRange*Unit, len(w.Monsters))
	targets := all[:0]
	front, rear := 0, 0
	for _, i := range all {
		if (w.Monsters[i].X-p.X)*v.Dir < 0 {
			if !v.Heavy || rear == quakeLimit {
				continue
			}
			rear++
		} else {
			if front == quakeLimit {
				continue
			}
			front++
		}
		targets = append(targets, i)
	}

	xp := v.hit(w, targets, v.Dir, quakeDamage)
	for _, i := range targets {
		m := &w.Monsters[i]
		if (m.X-p.X)*v.Dir < 0 {
			m.push = -m.push
		}
	}
	return xp
}
