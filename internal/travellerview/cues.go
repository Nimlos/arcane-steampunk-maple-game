package travellerview

// Cue is a one-shot tied to a movement transition, independent of drawing.
type Cue int

const (
	Silent Cue = iota
	WalkStep
	RunStep
	Takeoff
	Touchdown
	HardLanding
)

const minStepTicks = 8

func (a *Anim) movementCue(prev State, frame, jumpSpeed int) Cue {
	if a.stepDelay > 0 {
		a.stepDelay--
	}
	switch a.state {
	case Jump:
		if prev != Jump {
			return Takeoff
		}
	case Land:
		if prev != Land {
			// Landing replaces the first footfall. The collision already
			// zeroed VY, so measure the speed entering this tick.
			a.stepDelay = minStepTicks
			if a.prevVY > jumpSpeed*11/10 {
				return HardLanding
			}
			return Touchdown
		}
	case Walk, Run:
		// In both 12-pose gaits a boot plants at poses 1 and 7.
		// Compare half-cycles so we also catch skipped and held poses.
		if a.stepDelay > 0 {
			return Silent
		}
		if prev == Walk || prev == Run {
			if (frame-a.tags[prev].First)/6 == (a.frame-a.tags[a.state].First)/6 {
				return Silent
			}
		}
		// Rapid start/stop taps shouldn't play a contact every other tick.
		a.stepDelay = minStepTicks
		if a.state == Run {
			return RunStep
		}
		return WalkStep
	}
	return Silent
}
