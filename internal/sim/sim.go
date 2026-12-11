// Package sim is the game simulation. It runs in ticks and depends only on its
// commands, so the same commands always give the same state.
package sim

import "arcanesteampunk/internal/tuning"

// TicksPerSecond is how many times a second the game steps the simulation.
const TicksPerSecond = 60

// Unit is one pixel in the simulation's fixed-point lengths. Integers keep the
// simulation identical on every machine.
const Unit = 256

// Lengths and positions are in units, speeds in units per tick.
const (
	// GroundWidth is the length of the flat ground, which starts at x = 0.
	GroundWidth = 640 * Unit
	// GroundY is the top of the ground. Y grows downward.
	GroundY = 300 * Unit
)

// Body is the player's size and movement in simulation units, made from the
// tuning data. A tuning speed in sub-pixels is already in units.
type Body struct {
	Width, Height int
	// WalkSpeed is how far the player walks in one tick.
	WalkSpeed int
	// JumpSpeed is the player's upward speed when a jump starts.
	JumpSpeed int
	// Gravity is the downward speed an airborne player gains each tick.
	Gravity int
}

// NewBody converts the player's tuning to simulation units.
func NewBody(p tuning.Player) Body {
	return Body{
		Width:     p.WidthPx * Unit,
		Height:    p.HeightPx * Unit,
		WalkSpeed: p.WalkSpeed,
		JumpSpeed: p.JumpSpeed,
		Gravity:   p.Gravity,
	}
}

// Command is the player's input for one tick.
type Command struct {
	// Move is the walking direction: negative is left, positive is right.
	Move int
	// Jump reports whether the jump button is down. A jump starts on the tick
	// it goes down, so holding it changes nothing.
	Jump bool
}

// Player is the state of the player's body.
type Player struct {
	// X is the center of the player, and Y is the bottom of their feet.
	X, Y int
	// VY is the vertical speed. Negative is up.
	VY int
	// Grounded reports whether the player stands on the ground.
	Grounded bool
}

// World is the whole simulation state.
type World struct {
	Player Player
	// Body is the player's size and movement, from the tuning data.
	Body Body

	jumpWasDown bool
}

// New returns a world tuned by t, with the player standing in the middle of the
// ground.
func New(t tuning.Tuning) *World {
	return &World{
		Player: Player{X: GroundWidth / 2, Y: GroundY, Grounded: true},
		Body:   NewBody(t.Player),
	}
}

// Step runs one tick.
func (w *World) Step(c Command) {
	jumpPressed := c.Jump && !w.jumpWasDown
	w.jumpWasDown = c.Jump

	p, b := &w.Player, w.Body
	switch {
	case c.Move < 0:
		p.X = max(p.X-b.WalkSpeed, b.Width/2)
	case c.Move > 0:
		p.X = min(p.X+b.WalkSpeed, GroundWidth-b.Width/2)
	}

	if jumpPressed && p.Grounded {
		p.VY = -b.JumpSpeed
		p.Grounded = false
	}
	if p.Grounded {
		return
	}
	p.Y += p.VY
	p.VY += b.Gravity
	if p.Y >= GroundY {
		p.Y = GroundY
		p.VY = 0
		p.Grounded = true
	}
}
