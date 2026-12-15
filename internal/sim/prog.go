package sim

import (
	"fmt"
	"slices"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// TrainingArea is the starting hunting ground: the area of the spawn, where
// PROG-001 trains the level-0 player on ordinary monsters.
const TrainingArea = level.AreaYard

// TrainingMaxDefeats bounds PROG-001's training, so a level-1 threshold far
// out of reach gives a diagnostic and not a long run. It is a safety bound,
// not a tuning target: the kill count itself is left to playtests.
const TrainingMaxDefeats = 100

// TrainingDefeatTicks bounds each training defeat: 30 seconds of game time.
const TrainingDefeatTicks = 30 * TicksPerSecond

// ChoiceTicks bounds the wait for a learned skill to be ready after the choice:
// 2 seconds of game time.
const ChoiceTicks = 2 * TicksPerSecond

// ProgressCause is why PROG-001 failed.
type ProgressCause int

const (
	// NotFresh means a fresh expedition doesn't start at level 0 with no XP
	// and no points.
	NotFresh ProgressCause = iota
	// NoTrainingMonster means the starting hunting ground has no ordinary
	// monster.
	NoTrainingMonster
	// NoTrainingDefeat means no ordinary monster in the starting hunting
	// ground could be defeated with the basic attack.
	NoTrainingDefeat
	// NoLevel1 means the defeats ran out before the player reached level 1.
	NoLevel1
	// ChoiceUnavailable means a level-1 player couldn't choose, learn, or use
	// one of the starting skills.
	ChoiceUnavailable
)

// ProgressError reports a part of PROG-001 that failed.
type ProgressError struct {
	Cause ProgressCause
	// Skill is the starting skill that is unavailable, for ChoiceUnavailable.
	Skill Skill
	// Marker is the training monster the failure is about: the first one
	// tried for NoTrainingDefeat, the last one defeated for NoLevel1. It is
	// the zero value otherwise.
	Marker level.Monster
	// Defeats counts the training defeats before the failure.
	Defeats int
	// Progress is the player's progress when the failure was found.
	Progress Progress
	// Tick is the tick of the failed step: of the defeat for NoTrainingDefeat,
	// of the choice's commands for ChoiceUnavailable. 0 means none ran.
	Tick int
	// Reason says what went wrong.
	Reason string
}

func (e *ProgressError) Error() string { return e.Reason }

// CheckProgression is PROG-001: with the tuning t on the map m, a fresh
// expedition starts at level 0; defeating ordinary monsters in the starting
// hunting ground with the basic attack earns level 1, through the game's own
// Step and XP; and from that level-1 state each of Skills can be chosen with
// the choice's commands, learned, and used. It returns nil when all of that
// holds, the training's failure, or one *ProgressError for each starting
// skill that is unavailable, in the order of Skills.
func CheckProgression(t tuning.Tuning, m *level.Map) []*ProgressError {
	w, err := Train(t, m)
	if err != nil {
		return []*ProgressError{err}
	}
	return CheckChoices(w)
}

// Train trains a level-0 player to level 1 on the ordinary monsters of the
// starting hunting ground and returns the world on the tick they reach it.
// Each defeat runs as COMBAT-001's duel does: in a fresh world, New(t, m),
// with the player standing beside the monster, facing it, and holding the
// basic attack, with every other monster off the map. The player's Progress
// carries from one defeat to the next, as a respawn keeps it. It tries the
// area's ordinary monsters in the map's order, and the player on the left
// then the right of each, and keeps the first that is defeated.
func Train(t tuning.Tuning, m *level.Map) (*World, *ProgressError) {
	w := New(t, m)
	if w.Progress != (Progress{}) {
		return nil, &ProgressError{Cause: NotFresh, Progress: w.Progress,
			Reason: fmt.Sprintf("a fresh expedition starts with %+v, want level 0 with no XP and no points", w.Progress)}
	}
	var targets []int
	for i, mk := range m.Monsters {
		if mk.Kind == level.KindOrdinary && mk.Area == TrainingArea {
			targets = append(targets, i)
		}
	}
	if len(targets) == 0 {
		return nil, &ProgressError{Cause: NoTrainingMonster,
			Reason: fmt.Sprintf("the %s, where the expedition starts, has no ordinary monster to train on", TrainingArea)}
	}
	g := w.Progress
	next := 0
	for defeats := 0; defeats < TrainingMaxDefeats; defeats++ {
		var first *ProgressError
		var won *World
		for k := range targets {
			j := (next + k) % len(targets)
			won, first = trainDefeat(t, m, g, targets[j], first)
			if won != nil {
				next = j
				break
			}
		}
		if won == nil {
			first.Defeats, first.Progress = defeats, g
			if n := len(targets); n > 1 {
				first.Reason += fmt.Sprintf(", and the %s's other %d ordinary monsters failed too", TrainingArea, n-1)
			}
			return nil, first
		}
		g = won.Progress
		if won.LeveledUp {
			return won, nil
		}
		if won.Earned <= 0 {
			mk := won.Monsters[targets[next]].Marker
			return nil, &ProgressError{Cause: NoLevel1, Marker: mk, Defeats: defeats + 1, Progress: g,
				Reason: fmt.Sprintf("defeat %d, of the ordinary monster %d, earned no XP; the player has %d of the %d XP level 1 needs",
					defeats+1, mk.ID, g.XP, won.Progression.Level1XP)}
		}
	}
	mk := m.Monsters[targets[next]]
	return nil, &ProgressError{Cause: NoLevel1, Marker: mk, Defeats: TrainingMaxDefeats, Progress: g,
		Reason: fmt.Sprintf("after %d defeats of ordinary monsters in the %s the player has %d of the %d XP level 1 needs, and is still level %d",
			TrainingMaxDefeats, TrainingArea, g.XP, NewProgressBody(t.Progression).Level1XP, g.Level)}
}

// trainDefeat defeats the monster at index i with the basic attack, in a
// fresh world with the player's progress g, standing on its left then its
// right. It returns the world on the tick of the defeat, or nil and first,
// or the failure of the first side the player could stand on when first is
// nil.
func trainDefeat(t tuning.Tuning, m *level.Map, g Progress, i int, first *ProgressError) (*World, *ProgressError) {
	mk := m.Monsters[i]
	stood := false
	for _, face := range []int{1, -1} {
		w := New(t, m)
		w.Progress = g
		if !w.standBeside(i, face) {
			continue
		}
		w.Monsters[i].Pause = TrainingDefeatTicks + 1
		for j := range w.Monsters {
			if j != i {
				w.Monsters[j].RespawnIn = TrainingDefeatTicks + 1
			}
		}
		stood = true
		for tick := 1; tick <= TrainingDefeatTicks; tick++ {
			w.Step(Command{Attack: true})
			if w.Killed == i {
				return w, first
			}
			if w.Defeats > 0 {
				if first == nil {
					first = &ProgressError{Cause: NoTrainingDefeat, Marker: mk, Tick: tick,
						Reason: fmt.Sprintf("the ordinary monster %d at (%d, %d) defeated the player before the basic attack defeated it",
							mk.ID, mk.At.X, mk.At.Y)}
				}
				break
			}
		}
		if first == nil && w.Defeats == 0 {
			first = &ProgressError{Cause: NoTrainingDefeat, Marker: mk, Tick: TrainingDefeatTicks,
				Reason: fmt.Sprintf("the basic attack didn't defeat the ordinary monster %d at (%d, %d) within %d ticks; it has %d of %d health",
					mk.ID, mk.At.X, mk.At.Y, TrainingDefeatTicks, w.Monsters[i].HP, w.Monsters[i].Body.MaxHP)}
		}
	}
	if !stood && first == nil {
		first = &ProgressError{Cause: NoTrainingDefeat, Marker: mk,
			Reason: fmt.Sprintf("the player has nowhere to stand beside the ordinary monster %d at (%d, %d), "+
				"on its ground within the attack's reach with no terrain between them", mk.ID, mk.At.X, mk.At.Y)}
	}
	return nil, first
}

// CheckChoices exercises each of Skills from a copy of the level-1 world w,
// so every choice starts from the same state. For each it presses the menu
// button, which must open the choice; moves toward the skill's side, which
// must select it; confirms, which must spend one skill point on it and close
// the choice; and presses the skill button once the skill is ready, which
// must start a swing of it. It lets go of every button between presses. It
// returns one *ProgressError for each skill that failed, in the order of
// Skills, or nil. w is not changed.
func CheckChoices(w *World) []*ProgressError {
	var errs []*ProgressError
	for k, sk := range Skills {
		if err := w.clone().choose(k, sk); err != nil {
			errs = append(errs, err)
		}
	}
	return errs
}

// choose runs the choice of sk, the k-th of Skills, on w.
func (w *World) choose(k int, sk Skill) *ProgressError {
	start := w.Progress
	tick := 0
	step := func(c Command) {
		w.Step(c)
		tick++
	}
	fail := func(format string, args ...any) *ProgressError {
		return &ProgressError{Cause: ChoiceUnavailable, Skill: sk, Progress: start, Tick: tick,
			Reason: fmt.Sprintf(format, args...)}
	}
	step(Command{Menu: true})
	if !w.Choice.Open {
		why := "the choice is closed"
		if err := w.CanLearn(sk); err != nil {
			why = err.Error()
		}
		return fail("the menu press didn't open the skill choice at level %d with %d skill points: %s", w.Progress.Level, w.Progress.SkillPoints, why)
	}
	side := 1
	if k == 0 {
		side = -1
	}
	dir := map[int]string{-1: "left", 1: "right"}[side]
	step(Command{})
	step(Command{Move: side})
	step(Command{})
	if w.Choice.Selected != sk {
		return fail("a move %s in the choice selects %v, so %v can't be selected", dir, w.Choice.Selected, sk)
	}
	step(Command{Confirm: true})
	step(Command{})
	switch {
	case w.Choice.Open:
		return fail("confirming %v left the choice open", sk)
	case w.Progress.Skill != sk:
		why := "nothing"
		if w.Progress.Skill != NoSkill {
			why = w.Progress.Skill.String()
		}
		if err := w.CanLearn(sk); err != nil && w.Progress.Skill == NoSkill {
			why += " (" + err.Error() + ")"
		}
		return fail("confirming %v learned %s", sk, why)
	case w.Progress.SkillPoints != start.SkillPoints-1:
		return fail("learning %v left %d skill points from %d, want one spent", sk, w.Progress.SkillPoints, start.SkillPoints)
	}
	for range ChoiceTicks {
		if w.SkillReady() {
			break
		}
		step(Command{})
	}
	if !w.SkillReady() {
		return fail("%v never became ready to use within %d ticks of learning it", sk, ChoiceTicks)
	}
	step(Command{Skill: true})
	if s := w.Player.Swing; !s.Active || s.Skill != sk {
		return fail("a press of the skill button after learning %v didn't start a swing of it", sk)
	}
	return nil
}

// clone returns a copy of w that shares only the map, which Step never
// changes.
func (w *World) clone() *World {
	c := *w
	c.Monsters = slices.Clone(w.Monsters)
	c.KilledAll = slices.Clone(w.KilledAll)
	c.Player.Swing.Hits = slices.Clone(w.Player.Swing.Hits)
	return &c
}
