package travellerview

import "arcanesteampunk/internal/sim"

// smooth.lua draws one sample per pixel of ground travel and one per
// airborne tick. The original D keys occur every six pixels of the run.
const (
	supportPx    = 20 // the heel-to-toe portion of each 36 px running step
	smoothRun    = studyCells
	smoothWalk   = smoothRun + runStridePx
	drive        = smoothWalk + walkStridePx
	recoverRun   = drive + 18
	turn         = recoverRun + 18
	rise         = turn + 3*runStridePx
	forward      = rise + 40
	touch        = forward + 40
	forwardTouch = touch + 15
	catch        = forwardTouch + 15
	block        = catch + 11
	tap          = block + 11
	smoothCells  = tap + 8 - studyCells
)

// Snap the gait to the very same pixel as the foot anchor. At 2.5 px/tick
// a leftward half pixel rounds in the opposite direction to a rightward
// one. Keep the fractional remainder in phase for the next update.
func (a *Anim) stridePixel() int {
	units := int(a.phase/int64(a.totalMs60(a.state))) + a.drawing.turnOffset
	rounding := sim.Unit/2 - (a.prevX+sim.Unit/2)%sim.Unit
	return ((units + rounding*a.facing + sim.Unit/2) / sim.Unit) % (int(a.strideUnits(a.state)) / sim.Unit)
}

func (a *Anim) smoothCell() (int, bool) {
	if a.react != ReactNone {
		return 0, false
	}
	d := &a.drawing
	switch d.change {
	case &shortStop:
		return tap + d.age, true
	case &flightStop, &plantStop:
		// After a turn the old run clock may be half a step away.
		if d.stride%(runStridePx/2) >= supportPx {
			return catch + d.age, true
		}
		return block + d.age, true
	case nil, &push, &flightTurn, &supportTurn:
	default:
		// Keep the specialised gait change and airborne interruptions.
		return 0, false
	}
	switch a.state {
	case Walk:
		return smoothWalk + d.stride, true
	case Run:
		x := d.stride
		switch {
		case d.change == &flightTurn || d.change == &supportTurn:
			if d.age < 6 {
				return turn + (d.age/2)*runStridePx + x, true
			}
		case d.change == &push && x < 18:
			return drive + x, true
		case d.landingRun && d.turned:
			return 0, false // Keep the landing turn through its first stride.
		case d.landingRun && x < 18:
			return recoverRun + x, true
		}
		return smoothRun + x, true
	case Jump, Fall:
		if a.state == Jump && d.again && a.frame < a.startJump.First+5 {
			return 0, false
		}
		start := rise
		if d.travelling {
			start = forward
		}
		if a.state == Fall {
			return start + 19 + min(a.ticks, 20), true
		}
		if d.lastRise {
			return start + 18, true
		}
		return start + min(a.ticks, 17), true
	case Land:
		if d.turned && a.ticks == 0 {
			return 0, false
		}
		if d.travelling {
			return forwardTouch + min(a.ticks, 14), true
		}
		return touch + min(a.ticks, 14), true
	}
	return 0, false
}

// Body is drawn back to front at a single foot anchor. The empty sheet is
// the original atlas. Moving strikes share their gesture with the approved
// combat drawings, sandwiching a distance-sampled stride between the layers.
type Body struct {
	Sheet string
	Cells [3]int
	Count int
}

func single(sheet string, cell int) Body {
	return Body{Sheet: sheet, Cells: [3]int{cell}, Count: 1}
}

// Body selects the live drawings or one of the historical comparisons.
// D replays the previous live set, including its transitions. A, B, C and E
// remain the isolated studies.
func (a *Anim) Body(s Study) Body {
	if s == Relaxed {
		if name, cell := a.Drawing(); name != "" {
			return single(name, cell)
		}
	}
	if cell, ok := a.StudyCell(s); ok {
		return single("study", cell)
	}
	if s == Smooth {
		name, cell := a.Drawing()
		if name == "combat" && (a.state == Walk || a.state == Run) && a.Facing() == a.facing {
			return a.movingBody(cell / 55)
		}
		if name != "" {
			return single(name, cell)
		}
	}
	return single("", a.Frame())
}

// LayerColumns and LayerRows describe the packed moving combat sheet.
const (
	LayerColumns = 12
	LayerRows    = 61
)

func (a *Anim) movingBody(row int) Body {
	x := a.drawing.stride
	// The rear arm and cape have six run phases. The torso repeats
	// at each belt height. Layout follows docs/art/motion/render.py.
	step := (x + 3) / 6 % 12
	back := row*LayerColumns + step%6
	height := [6]int{0, 1, 1, 0, 2, 2}[step%6]
	legs := x
	if a.state == Walk {
		height = [6]int{0, 1, 0, 0, 2, 2}[(x+1)/3%6]
		back = row*LayerColumns + 6 + height
		legs += runStridePx
	} else if row >= 34 && row < 41 && step >= 6 && step < 9 {
		// Palm Wave recovery has a different fold on the second step.
		back = 59*LayerColumns + (row-34)*3 + step - 6
	}
	front := row*LayerColumns + 9 + height
	return Body{Sheet: "combat-layers", Cells: [3]int{back, 50*LayerColumns + legs, front}, Count: 3}
}
