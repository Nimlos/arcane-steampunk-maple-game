// Package travellerview chooses which traveller frame to show. It reads the
// simulation's state after each Step and never changes it, so the grey-box
// view and the traveller view play the same game. It imports no Ebitengine.
//
// Time is the simulation's: the animation advances once per Observe, one per
// tick. A walk or run advances by the distance the player actually travelled,
// not by the clock, so the feet match the ground. Frame reads the chosen pose
// and changes nothing, so drawing a tick twice shows the same pose.
//
// Combat is a layer over the movement states. A swing plays its attack pose,
// timed so the art's contact pose lands on the tick the simulation resolved
// the swing. A flash plays for every monster a swing confirmed it hit, and
// never for a miss. A contact hit that does not defeat the player plays Hurt
// once. A restart, a defeat or a respawn clears the layer. It changes no
// simulation state and the traveller stays opaque throughout.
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

// Reaction is the combat pose that plays over the movement states.
type Reaction int

const (
	// ReactNone means no combat pose: the movement pose shows.
	ReactNone Reaction = iota
	// ReactBasic is the basic palm strike.
	ReactBasic
	// ReactHeavy is Heavy Strike's rising uppercut.
	ReactHeavy
	// ReactPalm is the Palm Wave's open palm.
	ReactPalm
	// ReactHurt is the reaction to one contact hit.
	ReactHurt
)

func (r Reaction) String() string {
	return [...]string{"None", "BasicAttack", "HeavyStrike", "PalmWave", "Hurt"}[r]
}

// Flash is one confirmed hit's impact flash: the atlas frame, and the
// target's center in simulation units where the flash is anchored.
type Flash struct {
	Frame int
	X, Y  int
}

// FlashSparkX and FlashSparkY are where the spark sits in an Impact frame.
const FlashSparkX, FlashSparkY = 55, 22

// contactPose is the zero-based pose in each swing's tag that touches the
// target: BasicAttack pose 5, HeavyStrike pose 7 and PalmWave pose 8.
var contactPose = map[Reaction]int{ReactBasic: 4, ReactHeavy: 6, ReactPalm: 7}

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
	motion    motion
	drawing   drawing
	atlas     *travellerframes.Atlas
	tags      [Land + 1]travellerframes.Tag
	startJump travellerframes.Tag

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

	// The combat layer. reactTicks counts ticks since the reaction started, or
	// the swing's tick while the swing is under way.
	react      Reaction
	reactTags  map[Reaction]travellerframes.Tag
	reactTicks int
	reactFrame int
	swingDir   int
	// contactAt is the swing tick the simulation resolved the swing on, or -1.
	contactAt int
	// contactU is each swing's contact time, in ms times TicksPerMs.
	contactU map[Reaction]int
	flashTag travellerframes.Tag
	flashes  []Flash
	// flashTicks is the age of the flashes; flashing says they are showing.
	flashTicks int
	flashing   bool
	// sActive and sTick are the swing as last observed, so a world that
	// didn't step is not read twice.
	sActive bool
	sTick   int
	// fx is the overlay playing over the swing, or nil, and fxPose its
	// zero-based pose. burst says a confirmed hit released Heavy's burst.
	fx     *travellerframes.Effect
	fxPose int
	burst  bool
	// hurts counts Hurt reactions and flashed counts flashes started.
	hurts, flashed int

	prevX      int
	prevVY     int
	stepDelay  int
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
	a.reactTags = map[Reaction]travellerframes.Tag{}
	a.contactU = map[Reaction]int{}
	for r, name := range map[Reaction]string{ReactBasic: "BasicAttack", ReactHeavy: "HeavyStrike", ReactPalm: "PalmWave", ReactHurt: "Hurt"} {
		t, _ := atlas.Tag(name)
		a.reactTags[r] = t
		if r != ReactHurt {
			ms := 0
			for i := t.First; i < t.First+contactPose[r]; i++ {
				ms += atlas.Frames[i].DurationMs
			}
			a.contactU[r] = ms * travellerframes.TicksPerMs
		}
	}
	a.flashTag, _ = atlas.Tag("Impact")
	a.startJump, _ = atlas.Tag("StartJump")
	a.reset(w)
	return a
}

func (a *Anim) reset(w *sim.World) {
	p := &w.Player
	a.prevX, a.prevGround, a.prevKnock = p.X, p.Grounded, p.Knockback
	a.prevVY, a.stepDelay = p.VY, 0
	a.respawns, a.defeats = w.Respawns, w.Defeats
	a.facing = facing(p.Facing, 1)
	a.motion = motion{arc: vertical}
	a.drawing = drawing{}
	a.state, a.ticks, a.phase = Idle, 0, 0
	a.react, a.reactTicks, a.reactFrame, a.contactAt = ReactNone, 0, 0, -1
	a.flashes, a.flashing, a.flashTicks = nil, false, 0
	a.fx, a.fxPose, a.burst = nil, 0, false
	a.sActive, a.sTick = p.Swing.Active, p.Swing.Tick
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
// by that tick. It returns at most one movement sound for playback.
func (a *Anim) Observe(w *sim.World, c sim.Command) Cue {
	p := &w.Player
	if w.Restarted || w.Respawns != a.respawns || w.Defeats != a.defeats {
		// A restart, a fall off the map or a defeat moves the player without
		// travel. Clear every stale piece of state.
		a.reset(w)
		return Silent
	}
	prev, frame, dir := a.state, a.frame, a.facing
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
	a.combat(w, moved)
	a.motion.observe(a, moved, wasGround, p.VY, w.Body.JumpSpeed)
	a.updateDrawing(prev, frame, dir, p.VY, w.Body.Gravity, moved, c.Move)
	cue := a.movementCue(prev, frame, w.Body.JumpSpeed)
	a.prevVY = p.VY
	return cue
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

// StrideHalf reports Spring's leading foot (0 or 1), or -1 outside a
// ground stride. The drawn sample includes pixel rounding and turns.
func (a *Anim) StrideHalf() int {
	if a.react != ReactNone {
		return -1
	}
	switch a.state {
	case Walk:
		return a.drawing.stride / (walkStridePx / 2)
	case Run:
		return a.drawing.stride / (runStridePx / 2)
	}
	return -1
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
	case Jump:
		// The jump itself starts on the input tick; the anticipation poses
		// are compressed into its first ticks, one tick each, and the rise
		// plays after them, so the crest pose lands near the apex.
		if n := a.startJump.Last - a.startJump.First + 1; a.ticks < n {
			a.frame = a.startJump.First + a.ticks
		} else {
			a.frame, _ = a.atlas.Pose(t, a.ticks-n)
		}
	default:
		a.frame, _ = a.atlas.Pose(t, a.ticks)
	}
}

// Effect is the overlay strip playing over the traveller, nil for none, and
// EffectPose is its zero-based pose. The caller draws it at the foot anchor
// plus the effect's offset, mirrored around the anchor when facing left.
func (a *Anim) Effect() (e *travellerframes.Effect, pose int) { return a.fx, a.fxPose }

// Frame is the atlas frame to draw: the combat pose while one plays, and the
// movement pose otherwise.
func (a *Anim) Frame() int {
	if a.react != ReactNone {
		return a.reactFrame
	}
	return a.frame
}

// Reaction is the combat pose playing now.
func (a *Anim) Reaction() Reaction { return a.react }

// Flashes are the impact flashes showing now: one for each monster the latest
// swing confirmed it hit, empty for a miss. The caller draws each with its
// spark at the Flash's point, mirrored around it when facing left.
func (a *Anim) Flashes() []Flash {
	if !a.flashing {
		return nil
	}
	return a.flashes
}

// Hurts counts the Hurt reactions played: one per contact hit that left the
// player standing.
func (a *Anim) Hurts() int { return a.hurts }

// FlashesStarted counts the impact flashes started: one per confirmed hit.
func (a *Anim) FlashesStarted() int { return a.flashed }

// State is what the traveller is doing.
func (a *Anim) State() State { return a.state }

// Facing is -1 for left and 1 for right: the last horizontal input.
func (a *Anim) Facing() int {
	if a.react != ReactNone && a.react != ReactHurt {
		return a.swingDir
	}
	return a.facing
}

func reactionOf(s sim.Skill) Reaction {
	switch s {
	case sim.HeavyStrike:
		return ReactHeavy
	case sim.Sweep:
		return ReactPalm
	}
	return ReactBasic
}

func (a *Anim) attacking() bool { return a.react != ReactNone && a.react != ReactHurt }

// combat updates the combat layer after the movement states. moved is the
// ground travel the player chose this tick.
func (a *Anim) combat(w *sim.World, moved int) {
	p := &w.Player
	s := &p.Swing

	if a.flashing {
		a.flashTicks++
		if _, done := a.atlas.Pose(a.flashTag, a.flashTicks); done {
			a.flashing, a.flashes = false, nil
		}
	}
	a.reactTicks++
	defer a.flashFrames()

	fresh := s.Active != a.sActive || s.Tick != a.sTick
	a.sActive, a.sTick = s.Active, s.Tick
	if fresh && s.Active {
		if s.Tick == 0 {
			a.react, a.reactTicks = reactionOf(s.Skill), 0
			a.swingDir, a.contactAt = facing(s.Dir, a.facing), -1
			a.burst = false
		}
		if s.Resolved && s.Tick == s.ResolvedAt {
			if a.attacking() && a.contactAt < 0 {
				a.contactAt = s.Tick
			}
			// Only a hit the simulation confirmed shows a flash, once for
			// each monster it hit.
			if s.Hit {
				a.flashes = a.flashes[:0]
				for _, h := range s.Hits {
					a.flashes = append(a.flashes, Flash{Frame: a.flashTag.First, X: h.X, Y: h.Y})
				}
				a.flashing, a.flashTicks = true, 0
				a.burst = a.burst || a.react == ReactHeavy
				a.flashed += len(s.Hits)
			}
		}
	}
	if w.HitBy >= 0 {
		// A contact hit that left the player standing. A defeat reset first.
		a.react, a.reactTicks = ReactHurt, 0
		a.hurts++
	}
	if a.attacking() && s.Active {
		a.reactTicks = s.Tick
	}

	switch {
	case a.react == ReactNone:
	case a.react == ReactHurt && moved > 0 && p.Grounded && p.Knockback == 0,
		a.attacking() && !s.Active && (moved > 0 && p.Grounded || !p.Grounded):
		// Fresh movement ends a reaction, never a swing under way.
		a.react = ReactNone
	}
	if a.react == ReactNone {
		// Movement can cut recovery short. Do not leave the last effect
		// attached to the traveller after the swing has ended.
		a.fx = nil
		return
	}
	if a.react == ReactHeavy && a.contactAt < 0 {
		// The hand and charge share six preparation poses. Sampling the
		// body's uneven durations separately can skip the last wind-up pose.
		a.effect(w)
		a.reactFrame = a.reactTags[ReactHeavy].First + a.fxPose
		return
	}
	var done bool
	if a.react == ReactHurt {
		a.reactFrame, done = a.atlas.Pose(a.reactTags[a.react], a.reactTicks)
	} else {
		a.reactFrame, done = a.atlas.PoseAt(a.reactTags[a.react], a.swingTime(w))
	}
	if done {
		a.react = ReactNone
	}
	a.effect(w)
}

// effect picks the overlay for the swing, on the swing's own clock. Heavy's
// charge plays on poses 1-6 even on a miss, its burst on 7-14 only after the
// simulation confirmed a hit; the Palm Wave plays poses 1-14 hit or miss.
func (a *Anim) effect(w *sim.World) {
	a.fx = nil
	if a.react != ReactHeavy && a.react != ReactPalm {
		return
	}
	e := &travellerframes.Palm
	if a.react == ReactHeavy {
		e = &travellerframes.Heavy
	}
	lead := e.Lead()
	var pose int
	if a.contactAt < 0 {
		// Before the simulation resolves the swing, spread the lead poses
		// over the swing's own wind-up ticks so each one shows.
		impact := max(1, w.Move(w.Player.Swing.Skill).Impact)
		pose = min(lead-1, a.reactTicks*lead/impact)
	} else {
		if a.react == ReactHeavy && !a.burst {
			return // a miss: the charge stops, no burst
		}
		var done bool
		pose, done = e.PoseAt(e.StartAt(lead) + (a.reactTicks-a.contactAt)*1000)
		if done {
			return
		}
	}
	a.fx, a.fxPose = e, pose
}

// swingTime is the art time, in ms times TicksPerMs, of the swing. Before the
// simulation resolves the swing, the wind-up is stretched or squeezed to end
// just before the art's contact pose; from the resolving tick on, the contact
// pose plays and then time runs at the clock's pace.
func (a *Anim) swingTime(w *sim.World) int {
	c := a.contactU[a.react]
	if a.contactAt >= 0 {
		return c + (a.reactTicks-a.contactAt)*1000
	}
	impact := max(1, w.Move(w.Player.Swing.Skill).Impact)
	return min(a.reactTicks*c/impact, c-1)
}

// flashFrames shows the flashes' pose for their age.
func (a *Anim) flashFrames() {
	f, _ := a.atlas.Pose(a.flashTag, a.flashTicks)
	for i := range a.flashes {
		a.flashes[i].Frame = f
	}
}
