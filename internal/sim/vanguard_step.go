package sim

import "slices"

const (
	LiftStepEnd   = 15 // First tick after the thrust. Walking resumes.
	LiftStepPlant = 5  // Ballast trades the stride for a single impact.
	LiftStepReach = 64 // Pixels from the player's center.
)

func (v *Vanguard) striding() bool {
	return !v.Heavy && v.Age >= LiftStep.Timing().Impact && v.Age < LiftStepEnd
}

// Apply the stride before ordinary movement. Jump, gravity and contact
// shoves still run through stepPlayer, including on the landing tick.
func (v *Vanguard) stride(w *World) {
	if !v.striding() {
		return
	}
	dx := v.Dir * 6 * Unit
	p := &w.Player
	if p.Grounded {
		// Keep the leading foot on continuous ground. A single missing
		// tile can be narrower than the body and still pass supported().
		front := p.X + v.Dir*(w.Body.Width/2-1)
		for dx != 0 && !clearFloor(w, front, front+dx, p.Y) {
			dx -= v.Dir * Unit
		}
	}
	w.moveX(dx)
}

func (v *Vanguard) stepImpact(w *World) int {
	const limit = 2
	if v.Heavy && v.Age == LiftStepPlant && w.Player.Grounded {
		return v.hit(w, v.ahead(w, LiftStepReach, limit), v.Dir, 15)
	}
	if !v.striding() || len(v.stepHits) == limit {
		return 0
	}
	// A staggered target can stay in reach across several ticks. Only the
	// new contacts this tick deal damage, nearest first.
	previous := len(v.stepHits)
	for _, i := range v.ahead(w, LiftStepReach, limit) {
		if !slices.Contains(v.stepHits, i) {
			v.stepHits = append(v.stepHits, i)
			if len(v.stepHits) == limit {
				break
			}
		}
	}
	return v.hit(w, v.stepHits[previous:], v.Dir, 11)
}
