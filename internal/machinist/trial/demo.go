package trial

import "arcanesteampunk/internal/sim"

// PassiveDemo uses the same zero-based input timeline for both versions.
func PassiveDemo(mode Mode, tick int) sim.Command {
	c := sim.Command{Skill: tick == 0}
	switch mode {
	case Copper:
		// Let the MP pulse finish before spending. Without the refund the
		// sixth point would arrive on tick 44, too late for this throw.
		c.Grenade = tick == 41 || tick == 76
	case Glass:
		c.Guard = tick >= 8 && tick < 24
		switch {
		case tick < 16:
			c.Move = 1
		case tick >= 30 && tick < 42:
			c.Move = -1
		}
	}
	return c
}

// Demo uses the same inputs as the Escape replay. The comparison skips
// the step back, so only one shell is within reach.
func Demo(i int, step bool) sim.Command {
	c := sim.Command{Wheel: i == 1 || i == 54, Grenade: i == 30, Drop: i == 30, Skill: i == 114}
	if step && i >= 72 && i <= 81 {
		c.Move = -1
	}
	return c
}
