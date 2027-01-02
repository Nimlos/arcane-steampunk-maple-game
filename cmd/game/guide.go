package main

// The guide only makes room when spoken to. The post remains the anchor
// for interaction, so a conversation never moves the traveller or camera.
type guidePose struct {
	shift   int // signed distance from the post
	watchAt int // where the traveller looks until moving again
}

func (p *guidePose) listen(post, traveller, spaceRight int) {
	const spacing = 26
	dx := traveller - post
	// Edda has room to point past the traveller. Iven must leave room
	// for the handle to swing past vertical on his right.
	if dx+spacing <= spaceRight {
		p.shift = max(0, dx+spacing)
	} else {
		p.shift = min(0, dx-spacing)
	}
	p.watchAt = post + p.shift
}

func (p *guidePose) step(moved, signalling bool) {
	if moved {
		p.watchAt = 0
	}
	// Hold the signal even if the traveller sets off mid-test. Once the
	// two part, cover at most two pixels per tick back to the post.
	if p.watchAt == 0 && !signalling {
		p.shift -= max(-2, min(2, p.shift))
	}
}
