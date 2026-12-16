// Package travellerview chooses which traveller frame to show. It reads the
// simulation's state after each Step and never changes it, so the grey-box
// view and the traveller view play the same game. It imports no Ebitengine.
//
// Time is the simulation's: the animation advances once per Observe, one per
// tick. A walk or run advances by the distance the player actually travelled,
// not by the clock, so the feet match the ground. Frame reads the chosen pose
// and changes nothing, so drawing a tick twice shows the same pose.
package travellerview

import (
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

// State is what the traveller is doing.
type State int

const (
	Idle State = iota
	Walk
	Run
	Jump
	Fall
	Land
)

func (s State) String() string {
	return [...]string{"Idle", "Walk", "Run", "Jump", "Fall", "Land"}[s]
}

// RunMin is the slowest ground travel, in simulation units per tick, that
// plays Run: 120 px/s at 60 ticks/s and 256 units/px. Slower travel plays
// Walk, and no travel plays Idle.
const RunMin = 120 * sim.Unit / sim.TicksPerSecond

// Stride length in pixels of one loop of Walk and Run.
const (
	walkStridePx = 36
	runStridePx  = 72
)

// Anim is the traveller's animation state for one world.
type Anim struct {
	atlas *travellerframes.Atlas
	tags  [Land + 1]travellerframes.Tag

	state State
	// ticks counts the ticks spent in the state, for Idle and the airborne
	// and landing poses.
	ticks int
	// phase is the distance travelled in this gait, in simulation units times
	// the gait's cycle time in ms*TicksPerMs. Dividing by the stride in
	// units gives the exact time the distance stands for.
	phase  int64
	facing int
	frame  int

	prevX      int
	prevGround bool
	prevKnock  int
	respawns   int
	defeats    int
}

// New starts an animation for w as it stands now.
func New(atlas *travellerframes.Atlas, w *sim.World) *Anim {
	a := &Anim{atlas: atlas}
	for s, name := range map[State]string{Idle: "Idle", Walk: "Walk", Run: "Run", Jump: "Jump", Fall: "Fall", Land: "Land"} {
		a.tags[s], _ = atlas.Tag(name)
	}
	a.reset(w)
	return a
}

func (a *Anim) reset(w *sim.World) {
	p := &w.Player
	a.prevX, a.prevGround, a.prevKnock = p.X, p.Grounded, p.Knockback
	a.respawns, a.defeats = w.Respawns, w.Defeats
	a.facing = facing(p.Facing, 1)
	a.state, a.ticks, a.phase = Idle, 0, 0
	if !p.Grounded {
		a.state = Fall
	}
	a.pick()
}

func facing(f, old int) int {
	if f == 0 {
		return old
	}
	return f
}

// Observe reads w after one Step with command c, and advances the animation
// by that tick.
func (a *Anim) Observe(w *sim.World, c sim.Command) {
	p := &w.Player
	if w.Restarted || w.Respawns != a.respawns || w.Defeats != a.defeats {
		// A restart, a fall off the map or a defeat moves the player without
		// travel. Clear every stale piece of state.
		a.reset(w)
		return
	}
	a.facing = facing(p.Facing, a.facing)

	// Distance the player chose to travel this tick. A contact shove adds to
	// the walk, so take it out, and ignore travel against the command.
	dx := p.X - a.prevX
	if a.prevKnock > 0 {
		dx -= p.KnockbackDir * w.Body.KnockbackSpeed
	}
	moved := 0
	if c.Move != 0 {
		moved = max(0, dx*c.Move/abs(c.Move))
	}
	wasGround := a.prevGround
	a.prevX, a.prevGround, a.prevKnock = p.X, p.Grounded, p.Knockback

	switch {
	case !p.Grounded:
		switch {
		case wasGround && p.VY < 0:
			// The jump starts on the input tick.
			a.enter(Jump)
		case wasGround, a.state == Jump && p.VY >= 0:
			// A ledge drop starts in Fall, and so does the descent. A ceiling
			// hit zeroes VY and also falls; it never lands.
			a.enter(Fall)
		case a.state == Jump || a.state == Fall:
			a.ticks++
		default:
			a.enter(Fall)
		}
	case !wasGround:
		// The first tick back on the ground, even on a higher platform.
		a.enter(Land)
	case a.state == Land:
		a.ticks++
		if f, _ := a.atlas.Pose(a.tags[Land], a.ticks); f == a.tags[Land].Last || moved > 0 {
			// Omit the last frame's long hold, and let movement interrupt.
			a.ground(moved)
		}
	default:
		a.ground(moved)
	}
	a.pick()
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

func (a *Anim) enter(s State) {
	a.state, a.ticks, a.phase = s, 0, 0
}

// ground plays Idle, Walk or Run for moved units of travel this tick.
func (a *Anim) ground(moved int) {
	if moved == 0 {
		if a.state != Idle {
			a.enter(Idle)
		} else {
			a.ticks++
		}
		return
	}
	gait := Walk
	if moved >= RunMin {
		gait = Run
	}
	if gait != a.state {
		// Keep the place in the cycle when changing gait, so the feet don't
		// jump; start at the first pose when coming from anything else.
		frac := int64(0)
		if a.state == Walk || a.state == Run {
			frac = a.phase * a.cycle(gait) / a.cycle(a.state)
		}
		a.enter(gait)
		a.phase = frac
	}
	a.phase += int64(moved) * int64(a.totalMs60(gait))
	a.phase %= a.cycle(gait)
}

func (a *Anim) strideUnits(s State) int64 {
	if s == Run {
		return runStridePx * sim.Unit
	}
	return walkStridePx * sim.Unit
}

// totalMs60 is the gait's loop duration in ms times TicksPerMs.
func (a *Anim) totalMs60(s State) int {
	t := a.tags[s]
	ms := 0
	for i := t.First; i <= t.Last; i++ {
		ms += a.atlas.Frames[i].DurationMs
	}
	return ms * travellerframes.TicksPerMs
}

// cycle is the phase one full stride adds up to.
func (a *Anim) cycle(s State) int64 { return a.strideUnits(s) * int64(a.totalMs60(s)) }

func (a *Anim) pick() {
	t := a.tags[a.state]
	switch a.state {
	case Walk, Run:
		// The distance travelled, over the stride, is the share of the loop
		// played; phase over stride units is the time it stands for.
		a.frame, _ = a.atlas.PoseAt(t, int(a.phase/a.strideUnits(a.state)))
	default:
		a.frame, _ = a.atlas.Pose(t, a.ticks)
	}
}

// Frame is the atlas frame to draw.
func (a *Anim) Frame() int { return a.frame }

// State is what the traveller is doing.
func (a *Anim) State() State { return a.state }

// Facing is -1 for left and 1 for right: the last horizontal input.
func (a *Anim) Facing() int { return a.facing }
