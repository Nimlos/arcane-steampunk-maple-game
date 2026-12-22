package main

import "arcanesteampunk/internal/sim"

// The station strips share a 100 ms exposure. Only the conductor can
// change phase in response to a traveller. The lift and mechanic stay on
// the same room clock, including through pauses and return journeys.
const poseTicks = sim.TicksPerSecond / 10

type conductorPose struct {
	tick    int
	greeted bool
}

func (c conductorPose) frame() int {
	frame := c.tick / poseTicks
	if !c.greeted && frame >= 55 && frame < 72 {
		// Reserve the cap tip for an arrival. Hold the ready pose for the
		// same duration so the ledger keeps its eight-second cycle.
		return 54
	}
	return frame
}

func (c *conductorPose) listen() {
	// Frame 37 is the ready pose. Frames 37..54 include a breath and blink.
	c.tick, c.greeted = 37*poseTicks, true
}

func (c *conductorPose) step(distance int, grounded bool) {
	c.tick = (c.tick + 1) % (80 * poseTicks)
	// Hysteresis stops a traveller pacing on the edge from replaying the tip.
	if distance > 116 || distance < -116 {
		c.greeted = false
	}
	if !c.greeted && grounded && distance >= -96 && distance <= 96 {
		c.greeted = true
		c.tick = 58 * poseTicks
	} else if c.greeted && (c.frame() >= 72 || c.tick == 55*poseTicks) {
		c.listen()
	}
}
