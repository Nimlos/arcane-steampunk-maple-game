package preview

// Window geometry and clock constants, from Technical 1 and the #197-#200
// studies. Everything is in native pixels and 60 Hz ticks.
const (
	Width, Height = 246, 122 // the preview window, drawn at (371,80) on screen
	ScreenX       = 371
	ScreenY       = 80
	Radius        = 5 // rounded corner clip radius

	Lanes    = 3  // self, party, others
	LaneStep = 81 // distance between lanes
	LaneX    = 1  // first actor origin x in the window
	LaneY    = 50 // actor origin y in the window

	Loop     = 108 // ticks in the 1800 ms loop
	HoldTick = 21  // 350 ms: the pose held for Pause and either reduction

	waveFrames  = 14
	orbitFrames = 12
	idleFrames  = 24
	waveFirst   = 139 // atlas index of PalmWave pose 0
	idleFirst   = 0   // atlas index of Idle pose 0
)

// Inputs is everything the preview reads. It is a read-only snapshot: the
// preview never advances a model or the simulation and reads no clock.
type Inputs struct {
	Tick                int // any tick; reduced modulo Loop
	Paused              bool
	ReduceFlashing      bool
	ReduceMotion        bool
	Self, Party, Others int // intensity percentages, clamped to 0..100
}

// Frozen reports whether every moving layer holds tick HoldTick.
func (in Inputs) Frozen() bool { return in.Paused || in.ReduceFlashing || in.ReduceMotion }

// VisibleTick is the tick whose phase is drawn: HoldTick while frozen.
func (in Inputs) VisibleTick() int {
	if in.Frozen() {
		return HoldTick
	}
	return ((in.Tick % Loop) + Loop) % Loop
}

// Intensity returns the clamped percentage of lane 0 (self), 1 or 2.
func (in Inputs) Intensity(lane int) int {
	v := [Lanes]int{in.Self, in.Party, in.Others}[lane]
	return min(max(v, 0), 100)
}

// Pose is what every lane shows at one tick. All lanes share it.
type Pose struct {
	Tick      int // visible tick, 0..Loop-1
	Traveller int // atlas frame of the actor
	Wave      int // wave frame 0..13, or -1 when hidden
	Orbit     int // orbit frame 0..11
}

// PoseAt returns the pose of a visible tick. Phase units are tick*1000, so
// the study's 48 ms gesture steps, 95 ms idle steps and 600 ms orbit growth
// divide exactly by 60 with no rounding per tick.
func PoseAt(tick int) Pose {
	tick = ((tick % Loop) + Loop) % Loop
	phase := tick * 1000
	g := phase / (48 * 60)
	p := Pose{Tick: tick, Wave: -1}
	if g <= waveFrames { // gesture steps 0..14 show PalmWave poses
		p.Traveller = waveFirst + g
	} else {
		p.Traveller = idleFirst + phase/(95*60)%idleFrames
	}
	if g < waveFrames {
		p.Wave = g
	}
	// round(11 * min(t/600 ms, 1)) with t/600 = tick/36.
	p.Orbit = (22*min(tick, 36) + 36) / 72
	return p
}

// Phase returns the pose the inputs show.
func (in Inputs) Phase() Pose { return PoseAt(in.VisibleTick()) }
