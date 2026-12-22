package main

// Mooring has a single wave and nod on frames 5–28. Skip that part
// on each idle loop, keeping the pauses, blink and haul on the line.
type stewardPose struct {
	tick    int
	greeted bool
}

const (
	stewardWave = 5 * poseTicks
	stewardRest = 29 * poseTicks
)

func (p stewardPose) frame() int {
	return p.tick / poseTicks
}

func (p *stewardPose) listen() {
	// Settle with the line down. Work resumes on frame 34 after talk.
	p.tick, p.greeted = stewardRest, true
}

func (p *stewardPose) step(dx int, grounded bool) {
	const approach, release = 96, 116
	p.tick = (p.tick + 1) % (60 * poseTicks)
	if p.tick == stewardWave {
		p.tick = stewardRest
	}
	if dx < -release || dx > release {
		p.greeted = false
		if p.tick >= stewardWave && p.tick < stewardRest {
			p.tick = stewardRest
		}
	} else if !p.greeted && grounded && dx >= -approach && dx <= approach {
		p.tick, p.greeted = stewardWave, true
	}
}
