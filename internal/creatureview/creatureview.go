// Package creatureview chooses which Dewclaw frame each monster shows. It
// reads the simulation's state after each Step and never changes it, so the
// grey-box view and the illustrated view play the same game. It imports no
// Ebitengine.
//
// The clip follows the monster's own state, in this order: a removed monster
// plays Defeat once and holds its last pose until it respawns; a staggered one
// plays Hurt, timed by the stagger that is left; one standing at the end of
// its patrol shows Turn in the facing it now has; one that moved this tick
// plays Patrol; the rest show Idle. Patrol advances by the distance walked, so
// the feet match the ground at the roaming speed and at the faster chase speed
// alike. Time is the simulation's: one Observe is one tick.
package creatureview

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/png"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
)

// Sheet layout: 32 frames of 64x64 in a strip, the left-facing 16 first.
const (
	CellW, CellH = 64, 64
	AnchorX      = 32 // foot anchor in a frame
	AnchorY      = 56
	Frames       = 32
	rightOffset  = 16
	patrolFrames = 8
	patrolFirst  = 1
	turnFrame    = 9
	hurtFirst    = 10
	defeatFirst  = 13
	ticksPerPose = 2 // the walk's tick count per patrol pose
)

//go:embed ordinary.png
var ordinaryPNG []byte

//go:embed tough.png
var toughPNG []byte

// Sheet decodes the strip of a monster kind.
func Sheet(kind string) (image.Image, error) {
	var b []byte
	switch kind {
	case level.KindOrdinary:
		b = ordinaryPNG
	case level.KindTough:
		b = toughPNG
	default:
		return nil, fmt.Errorf("creatureview: unknown kind %q", kind)
	}
	img, err := png.Decode(bytes.NewReader(b))
	if err != nil {
		return nil, fmt.Errorf("creatureview: %s sheet: %w", kind, err)
	}
	if r := img.Bounds(); r.Dx() != CellW*Frames || r.Dy() != CellH {
		return nil, fmt.Errorf("creatureview: %s sheet is %dx%d", kind, r.Dx(), r.Dy())
	}
	return img, nil
}

// Rect is the rectangle of strip frame i in a sheet.
func Rect(i int) image.Rectangle {
	return image.Rect(i*CellW, 0, (i+1)*CellW, CellH)
}

// Clip is what a monster is doing.
type Clip int

const (
	Idle Clip = iota
	Patrol
	Turn
	Hurt
	Defeat
)

func (c Clip) String() string {
	return [...]string{"Idle", "Patrol", "Turn", "Hurt", "Defeat"}[c]
}

// Hurt and defeat pose lengths in ticks, from the studies' playback
// contracts. The ordinary hurt lasts as long as its stagger (12 ticks) and the
// tough one as long as its stagger (8).
var (
	hurtTicks = map[string][]int{
		level.KindOrdinary: {4, 4, 4},
		level.KindTough:    {2, 4, 2},
	}
	defeatTicks = []int{4, 8, 30}
)

// Pose is the frame one monster shows.
type Pose struct {
	Clip Clip
	// Facing is -1 for left and 1 for right.
	Facing int
	// Frame is the zero-based frame in the kind's sheet.
	Frame int
	// Ticks counts the ticks the clip has played (zero for Idle and Turn,
	// the pose's index for Patrol).
	Ticks int
}

type state struct {
	started bool
	kind    string
	age     int // elapsed idle or turn ticks
	chase   bool
	prevX   int
	phase   int // distance walked in this patrol, in units
	removed int // ticks spent removed
	respawn int
	pose    Pose
}

// Herd is the animation state of every monster of one world, in the world's
// order.
type Herd struct {
	ms []state
}

// New starts the herd's poses from w as it stands.
func New(w *sim.World) *Herd {
	h := &Herd{ms: make([]state, len(w.Monsters))}
	for i := range h.ms {
		m := &w.Monsters[i]
		s := &h.ms[i]
		s.respawn = m.Respawns
		if m.Removed {
			s.removed = 1 << 20
		}
		h.pick(m, s, false)
	}
	return h
}

// Pose returns monster i's pose. It changes nothing.
func (h *Herd) Pose(i int) Pose { return h.ms[i].pose }

// Observe reads w after one Step and advances every monster by that tick.
func (h *Herd) Observe(w *sim.World) {
	for i := range h.ms {
		m := &w.Monsters[i]
		s := &h.ms[i]
		fresh := w.Restarted || s.respawn != m.Respawns
		s.respawn = m.Respawns
		if fresh {
			s.removed, s.phase = 0, 0
			s.pose = Pose{}
		}
		h.pick(m, s, !fresh)
		s.started = true
	}
}

// pick sets the pose of m. walk says the move since prevX is the monster's own.
func (h *Herd) pick(m *sim.Monster, s *state, walk bool) {
	dx := abs(m.X - s.prevX)
	s.prevX = m.X
	face := m.Dir
	if face == 0 {
		face = 1
	}
	p := Pose{Clip: Idle, Facing: face}
	if m.Removed {
		s.removed++
		s.phase = 0
		p.Clip, p.Ticks = Defeat, s.removed-1
		p.Frame = defeatFirst + pickPose(defeatTicks, p.Ticks)
	} else {
		s.removed = 0
		switch {
		case m.Stagger > 0:
			s.phase = 0
			total := sum(hurtTicks[m.Kind()])
			p.Clip, p.Ticks = Hurt, max(0, total-m.Stagger)
			p.Frame = hurtFirst + pickPose(hurtTicks[m.Kind()], p.Ticks)
		case m.Pause > 0, s.pose.Clip == Turn && dx == 0:
			// The tick that counts the pause down to zero still stands, so
			// Turn holds through it instead of blinking to Idle.
			s.phase = 0
			p.Clip, p.Frame = Turn, turnFrame
		case dx > 0 && walk:
			s.phase += dx
			stride := m.Body.WalkSpeed * ticksPerPose
			n := s.phase / stride % patrolFrames
			p.Clip, p.Ticks, p.Frame = Patrol, n, patrolFirst+n
		default:
			s.phase = 0
		}
	}
	if face > 0 {
		p.Frame += rightOffset
	}
	s.kind, s.chase = m.Kind(), m.Chasing
	if s.started && walk && s.pose.Clip == p.Clip && s.pose.Facing == face {
		s.age++
	} else {
		s.age = 0
	}
	s.pose = p
}

// pickPose returns the index of the pose reached after t ticks of poses that
// last durs ticks each; the last pose holds.
func pickPose(durs []int, t int) int {
	for i, d := range durs {
		if t < d {
			return i
		}
		t -= d
	}
	return len(durs) - 1
}

func sum(a []int) int {
	n := 0
	for _, v := range a {
		n += v
	}
	return n
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}
