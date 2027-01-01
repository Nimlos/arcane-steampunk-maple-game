package main

// Iven only makes room when spoken to. His post remains the anchor for
// interaction, so a conversation never moves the traveller or the camera.
type captainPose struct {
	shift   int // signed distance from his post
	watchAt int // where the traveller looks until moving again
}

func (p *captainPose) listen(post, traveller int) {
	const spacing, maxTowardHandle = 26, 17
	dx := traveller - post
	// Leave room for the handle to swing past vertical. When the two
	// would overlap beside it, use the open quay to the left instead.
	if dx+spacing <= maxTowardHandle {
		p.shift = max(0, dx+spacing)
	} else {
		p.shift = min(0, dx-spacing)
	}
	p.watchAt = post + p.shift
}

func (p *captainPose) step(moved, signalling bool) {
	if moved {
		p.watchAt = 0
	}
	// Hold the signal even if the traveller sets off mid-test. Once the
	// two part, cover at most two pixels per tick back to the post.
	if p.watchAt == 0 && !signalling {
		p.shift -= max(-2, min(2, p.shift))
	}
}
