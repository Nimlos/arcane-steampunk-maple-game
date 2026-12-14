package sim

import (
	"fmt"

	"arcanesteampunk/internal/level"
)

// Leg is one walk of a crossing: from one area, standing on a second on the
// way, to a third.
type Leg struct {
	From, Via, To string
}

func (l Leg) String() string { return l.From + " to " + l.To }

// ExpeditionLegs are the expedition's crossing both ways: from the yard across
// the pipe to the spring, and back.
var ExpeditionLegs = []Leg{
	{From: level.AreaYard, Via: level.AreaPipe, To: level.AreaSpring},
	{From: level.AreaSpring, Via: level.AreaPipe, To: level.AreaYard},
}

// LegTicks bounds each leg of a crossing: 20 seconds of game time.
const LegTicks = 20 * TicksPerSecond

// LegError reports a leg of a crossing that failed.
type LegError struct {
	Leg Leg
	// Tick is the leg's tick the walk stopped on; 0 means it never started.
	Tick int
	// Last is the player's last position on the leg: before the fall when
	// they fell off the map, and before the jump when they moved too far.
	Last Player
	// Reason says what went wrong.
	Reason string
	// Defeated reports that the walk failed because monsters took all the
	// player's health.
	Defeated bool
}

func (e *LegError) Error() string {
	return fmt.Sprintf("leg %s, tick %d, feet at (%d, %d): %s",
		e.Leg, e.Tick, e.Last.X/Unit, e.Last.Y/Unit, e.Reason)
}

// Feet returns the player's feet in whole pixels.
func (p Player) Feet() level.Point {
	return level.Point{X: floorDiv(p.X, Unit), Y: floorDiv(p.Y, Unit)}
}

// StandsIn reports whether the player stands on the ground with their whole
// body inside the area a: feet in it, and neither side of the body past its
// left or right edge.
func (w *World) StandsIn(a level.Area) bool {
	p, r := w.Player, a.Rect
	left := floorDiv(p.X-w.Body.Width/2, Unit)
	right := -floorDiv(-(p.X + w.Body.Width/2), Unit)
	return p.Grounded && r.Contains(p.Feet()) && left >= r.X && right <= r.X+r.W
}

// Cross walks the player through legs in order, in this world, with Walk.
// It returns the first leg that failed, or nil.
func (w *World) Cross(legs []Leg, ticks int) error {
	for _, l := range legs {
		if err := w.Walk(l, ticks); err != nil {
			return err
		}
	}
	return nil
}

// Walk walks the player from leg.From to leg.To with ordinary commands: it
// holds the direction of leg.To and taps jump when terrain stops the player.
// The leg passes when the player, within ticks ticks, stands in leg.To after
// standing in leg.Via, as StandsIn says. The player must start
// standing in leg.From, and must never fall off the map, lose all their
// health, or move farther in a tick than walking, a contact hit's shove, and
// their speed allow. A failure is a *LegError.
func (w *World) Walk(leg Leg, ticks int) error {
	fail := func(tick int, last Player, format string, args ...any) error {
		return &LegError{Leg: leg, Tick: tick, Last: last, Reason: fmt.Sprintf(format, args...)}
	}
	from, okFrom := w.Map.Area(leg.From)
	via, okVia := w.Map.Area(leg.Via)
	to, okTo := w.Map.Area(leg.To)
	switch {
	case !okFrom:
		return fail(0, w.Player, "the map has no area %q", leg.From)
	case !okVia:
		return fail(0, w.Player, "the map has no area %q", leg.Via)
	case !okTo:
		return fail(0, w.Player, "the map has no area %q", leg.To)
	case !w.StandsIn(from):
		return fail(0, w.Player, "the player doesn't start standing in the %s", leg.From)
	}
	move := 1
	if to.Rect.X+to.Rect.W/2 < from.Rect.X+from.Rect.W/2 {
		move = -1
	}
	onVia, jump := false, false
	respawns, defeats := w.Respawns, w.Defeats
	for tick := 1; tick <= ticks; tick++ {
		last := w.Player
		w.Step(Command{Move: move, Jump: jump})
		p := w.Player
		if w.Respawns != respawns {
			return fail(tick, last, "the player fell off the bottom of the map and respawned")
		}
		if w.Defeats != defeats {
			err := fail(tick, last, "the player lost all their health to monsters and went back to the spawn")
			err.(*LegError).Defeated = true
			return err
		}
		if !w.Explained(last, p) {
			return fail(tick, last, "the player moved (%d, %d) units in one tick, more than walking, a shove, and falling allow", p.X-last.X, p.Y-last.Y)
		}
		jump = !jump && p.Grounded && p.X == last.X
		if w.StandsIn(via) {
			onVia = true
		}
		if onVia && w.StandsIn(to) {
			return nil
		}
	}
	if !onVia {
		return fail(ticks, w.Player, "the player never stood in the %s within %d ticks", leg.Via, ticks)
	}
	return fail(ticks, w.Player, "the player stood in the %s but never reached the %s within %d ticks", leg.Via, leg.To, ticks)
}

func abs(v int) int { return max(v, -v) }

// Explained reports whether one Step can take the player from the state last
// to the state now by walking, a contact hit's shove, and their vertical
// speed. Sideways, a Step moves at most a walk, plus a shove while one is
// still going in last. Any farther move is a teleport, such as a respawn.
func (w *World) Explained(last, now Player) bool {
	maxDX := w.Body.WalkSpeed
	if last.Knockback > 0 {
		maxDX += w.Body.KnockbackSpeed
	}
	return abs(now.X-last.X) <= maxDX && abs(now.Y-last.Y) <= max(abs(last.VY), w.Body.JumpSpeed)
}
