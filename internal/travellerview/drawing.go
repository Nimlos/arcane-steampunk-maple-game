package travellerview

import "arcanesteampunk/internal/sim"

// The base atlas owns the gait phase, combat clock and landing duration.
// A transition is only a drawing override. A new input can replace it on
// the very next tick, even during the first step out of a landing.
type transition struct {
	sheet string
	cells []int
}

var (
	push        = transition{"stride", []int{0, 0, 1, 1, 2, 2, 2, 3, 3}}
	supportTurn = transition{"stride", []int{4, 4, 5, 5, 5, 6, 6, 7, 7, 7}}
	flightTurn  = transition{"stride", []int{8, 8, 8, 9, 9, 10, 10, 10, 11, 11}}
	flightStop  = transition{"stride", []int{12, 12, 13, 13, 13, 14, 14, 14, 15, 15, 15}}
	plantStop   = transition{"stride", []int{16, 16, 17, 17, 17, 18, 18, 18, 19, 19, 19}}
	faster      = transition{"stride", []int{20, 20, 20, 21, 21}}
	slower      = transition{"stride", []int{22, 23, 23, 23, 24, 24, 24}}
	shortStop   = transition{"stride", []int{25, 28, 26, 26, 26, 27, 27, 27}}
	steer       = transition{"air", []int{45, 46, 47}}
	ceilingStop = transition{"air", []int{48, 48, 49, 49, 49, 50, 50, 50}}
	drop        = transition{"air", []int{51, 51, 52, 52, 52, 53, 53, 53}}
	armCross    = transition{"air", []int{54, 54, 55, 55, 56, 57, 58}}
)

type drawing struct {
	change                                *transition
	age                                   int
	travelling, again, turned, landingRun bool
	lastRise                              bool
	turnOffset                            int // shift of the smooth stride after a direction change, in simulation units
	stride                                int // last smooth gait sample, retained for the release
}

func (d *drawing) start(next *transition) { d.change, d.age = next, 0 }

func (a *Anim) updateDrawing(prev State, frame, dir, vy, gravity, moved, input int) {
	d := &a.drawing
	wasLastRise, wasPushing := d.lastRise, d.change == &push
	d.lastRise = vy < 0 && vy >= -gravity
	if d.change != nil {
		d.age++
		if d.age >= len(d.change.cells) {
			d.start(nil)
		}
	}
	changed := a.facing != dir
	if a.state != Run || prev != Run || a.Facing() != a.facing {
		d.turnOffset = 0
	} else if changed && a.react == ReactNone {
		// Mirroring around the anchor exchanges the start and end of
		// support. Reflect the previous step, then add this tick's travel.
		// Leave the original clock intact for the comparison drawings.
		const stride = runStridePx * sim.Unit
		previous := int(a.phase/int64(a.totalMs60(Run))) - moved
		d.turnOffset = (((supportPx-1)*sim.Unit-2*previous-d.turnOffset)%stride + stride) % stride
	}
	if a.state == Walk || a.state == Run {
		d.stride = a.stridePixel()
	}
	switch a.state {
	case Jump, Fall:
		switch {
		case prev != Jump && prev != Fall:
			d.start(nil)
			d.travelling = moved > 0
			d.again = prev == Land && a.state == Jump
			if a.state == Fall {
				d.start(&drop)
			}
		case prev == Jump && a.state == Fall:
			d.start(nil)
			if vy == 0 && !wasLastRise {
				d.start(&ceilingStop)
			}
		case changed && a.state == Jump && a.frame == a.startJump.First+6:
			d.start(&steer)
		case !d.travelling && a.state == Fall && a.frame >= a.tags[Fall].Last-1 && moved > 0:
			d.travelling = true
			d.start(&armCross)
		}
	case Land:
		d.start(nil)
		if prev != Land {
			d.turned = changed
		}
	case Run, Walk, Idle:
		if a.state != prev || changed {
			d.start(nil)
			d.landingRun = false
		}
		switch {
		case a.state == Run && prev == Land:
			d.landingRun = true
			d.turned = d.turned || changed
		case a.state == Run && prev == Idle:
			d.start(&push)
		case a.state == Run && prev == Run && changed:
			if (frame-a.tags[Run].First)%6 >= 4 {
				d.start(&flightTurn)
			} else {
				d.start(&supportTurn)
			}
		case a.state == Walk && prev == Run:
			d.start(&slower)
		case a.state == Run && prev == Walk:
			d.start(&faster)
		case a.state == Idle && prev == Run:
			switch {
			case input != 0:
				d.stride = 0 // Always brace against a wall.
				d.start(&plantStop)
			case wasPushing:
				d.start(&shortStop)
			case (frame-a.tags[Run].First)%6 >= 4:
				d.start(&flightStop)
			default:
				d.start(&plantStop)
			}
		}
		if a.state == Run && a.frame >= a.tags[Run].First+3 {
			d.landingRun = false
		}
	}
	if a.react != ReactNone {
		d.start(nil)
		d.landingRun = false
	}
}

// Drawing selects an approved sheet and zero-based cell. An empty name
// keeps the shared atlas or the steady relaxed run.
func (a *Anim) Drawing() (string, int) {
	d := &a.drawing
	if a.react != ReactNone {
		return a.combatDrawing()
	}
	if d.change != nil {
		return d.change.sheet, d.change.cells[d.age]
	}
	switch a.state {
	case Walk:
		return "walk", a.frame - a.tags[Walk].First
	case Run:
		if d.landingRun {
			start := 33
			if d.turned {
				start = 37
			}
			return "air", start + a.frame - a.tags[Run].First
		}
	case Jump, Fall, Land:
		i := a.frame - a.startJump.First
		if a.state == Jump && d.lastRise {
			i = 8
		}
		if a.state == Jump && d.again && i < 5 {
			return "air", 40 + i
		}
		if a.state == Land && a.ticks == 0 && d.turned {
			return "air", 36
		}
		if d.travelling && i <= 14 {
			i += 18
		}
		return "air", i
	}
	return "", 0
}

// Combat columns follow the underlying feet while the torso and effects
// retain the direction locked by the swing. Only the standing Palm uses
// the seven overlay preparation poses as its hand clock.
func (a *Anim) combatDrawing() (string, int) {
	col := 0
	if a.state != Idle {
		col = 1 + a.frame - a.tags[Walk].First
		if a.facing != a.Facing() && (a.state == Run || a.state == Walk) {
			col = 43 + a.frame - a.tags[a.state].First
		}
	}
	row := a.reactFrame - a.reactTags[a.react].First
	if col == 0 {
		switch a.react {
		case ReactBasic:
			if row == 0 {
				return "", 0
			}
		case ReactHeavy:
			if row < 7 {
				return "", 0
			}
		case ReactPalm:
			if a.fx == nil || a.fxPose >= 7 {
				return "", 0
			}
			row = a.fxPose
		}
	}
	switch a.react {
	case ReactBasic:
		if row >= 11 {
			return "", 0
		}
	case ReactHeavy:
		if row >= 15 {
			return "", 0
		}
		row += 11
	case ReactPalm:
		if row >= 15 {
			return "", 0
		}
		row += 26
	case ReactHurt:
		if row >= 9 && a.frame < a.startJump.First {
			return "", 0
		}
		row = 41 + min(row, 8)
	}
	return "combat", row*55 + col
}
