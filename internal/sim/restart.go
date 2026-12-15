package sim

import (
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// RestartHoldTicks is how many consecutive ticks the restart button must be
// down to restart the expedition: one second at 60 ticks a second.
const RestartHoldTicks = TicksPerSecond

// SpringCueTicks is how long the cue for the first arrival at the spring
// shows: two seconds.
const SpringCueTicks = 2 * TicksPerSecond

// stepRestart counts the restart button's hold and reports whether it
// restarted the expedition on this tick. The hold counts up on every tick the
// button is down and starts over when it goes up. On the RestartHoldTicks-th
// tick in a row the world becomes a fresh expedition, as New builds it, with
// the same map and tuning, and the tick ends there: nothing else moves on it.
// The button must then go up before a hold counts again.
func (w *World) stepRestart(c Command) bool {
	if !c.Restart {
		w.RestartHeld, w.restartLatched = 0, false
		return false
	}
	if w.restartLatched {
		return false
	}
	w.RestartHeld++
	if w.RestartHeld < RestartHoldTicks {
		return false
	}
	w.restart(c)
	return true
}

// restart makes the world a fresh expedition, the same as New with the
// world's map and tuning: the player at the spawn at level 0 with full
// health, no XP, no points, no skill, no swing, no cooldown, and no
// protection; every monster at its marker with full health, roaming, with no
// respawn pending; the skill choice closed; the counters at 0; and the spring
// not yet reached. Only the input it was given survives: Step keeps c as the
// last tick's command, so a button held across the restart needs a fresh
// press, and the restart button must go up before it counts again.
func (w *World) restart(c Command) {
	*w = *New(w.tuning, w.Map)
	w.attackHeld = c.Attack
	w.restartLatched = c.Restart
	w.Restarted = true
}

// RestartProgress returns how many ticks the restart button has been held
// toward a restart, and how many a restart takes. It is 0 while the button is
// up and after a restart until it goes up.
func (w *World) RestartProgress() (held, needed int) {
	return w.RestartHeld, RestartHoldTicks
}

// stepSpring shows the spring's cue the first time on this expedition that the
// player stands in the spring, as StandsIn says, and counts the cue down.
func (w *World) stepSpring() {
	if w.SpringCue > 0 {
		w.SpringCue--
	}
	if w.SpringReached {
		return
	}
	if a, ok := w.Map.Area(level.AreaSpring); ok && w.StandsIn(a) {
		w.SpringReached, w.SpringCue = true, SpringCueTicks
	}
}

// Tuning returns the tuning the world was built with, which a restart reuses.
func (w *World) Tuning() tuning.Tuning { return w.tuning }
