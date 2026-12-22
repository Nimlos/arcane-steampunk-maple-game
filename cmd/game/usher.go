package main

// Welcome is a single strip. Wait on 11–20 with one blink every four
// seconds, sweep and bow on 21–59, then lower the arm on 0–10.
type usherPose struct {
	tick  int
	phase usherPhase
}

type usherPhase int

const (
	usherWaiting usherPhase = iota
	usherInviting
	usherLowering
)

func (u usherPose) frame() int {
	if u.phase == usherWaiting {
		return min(11+u.tick/poseTicks, 20)
	}
	return u.tick / poseTicks
}

func (u *usherPose) step(dx int, grounded bool) {
	// At 150 px/s, 120 px gives eight frames from the first lift to
	// full extension over the plate. A wider release band avoids repeats.
	const approach, release = 120, 156
	switch u.phase {
	case usherWaiting:
		u.tick = (u.tick + 1) % (40 * poseTicks)
		if grounded && dx >= -approach && dx <= approach {
			u.phase, u.tick = usherInviting, 21*poseTicks
		}
	case usherInviting:
		u.tick = min(u.tick+1, 59*poseTicks)
		// Finish the bow even if the traveller turns back early.
		if u.frame() >= 42 && (dx < -release || dx > release) {
			u.phase, u.tick = usherLowering, 0
		}
	case usherLowering:
		u.tick++
		if u.tick == 11*poseTicks {
			*u = usherPose{}
		}
	}
}
