package creatureview

import "arcanesteampunk/internal/level"

// Drawing returns the zero-based cell of the approved strip for the
// monster's kind. Ordinary patrol keeps its original sheet and gait.
func (h *Herd) Drawing(i int) (int, bool) {
	s := &h.ms[i]
	p := s.pose
	cell, width := 0, 22
	if s.kind == level.KindTough {
		width = 32
		switch p.Clip {
		case Idle:
			cell = pickPose([]int{22, 8, 23, 7, 9, 16, 35}, s.age%120) % 6
		case Turn:
			cell = 6 + pickPose([]int{5, 20, 14, 1}, s.age)
		case Patrol:
			cell = 10 + p.Ticks
			if s.chase {
				cell += 8
			}
		case Hurt, Defeat:
			cell = 26 + p.Frame%rightOffset - hurtFirst
		}
	} else {
		switch p.Clip {
		case Idle:
			cell = pickPose([]int{34, 4, 14, 6, 38}, s.age%96) % 4
		case Turn:
			cell = 4 + pickPose([]int{6, 15, 7, 1}, s.age)
		case Patrol:
			if !s.chase {
				return 0, false
			}
			cell = 8 + p.Ticks
		case Hurt, Defeat:
			cell = 16 + p.Frame%rightOffset - hurtFirst
		}
	}
	if p.Facing > 0 {
		cell += width
	}
	return cell, true
}
