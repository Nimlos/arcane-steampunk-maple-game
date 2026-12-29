//go:build combatstudy

// Package combat runs repeatable attack comparisons on the Glasswater map.
// The expedition never imports it. Each round owns its world and clock.
package combat

import (
	"image"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

type Move int

const (
	Heavy Move = iota
	Palm
	Disc
	Moves
)

func (m Move) String() string {
	return [...]string{"Heavy Strike", "Palm Wave", "Brass Disc"}[m]
}

type Setup int

const (
	Lineup Setup = iota
	Duel
	Crossing
	LowPair
	JustIn
	JustOut
	Hunt
	Setups
)

func (s Setup) String() string {
	return [...]string{"Lineup", "Duel", "Crossing", "Low pair", "Just in", "Just out", "Free hunt"}[s]
}

// The demonstration repeats one tap. The two boundary trials also run
// forward through the end of the published 21-tick approach.
func (s Setup) Demo(tick int) sim.Command {
	c := sim.Command{Skill: tick == 0}
	if (s == JustIn || s == JustOut) && tick <= 20 {
		c.Move = 1
	}
	if (s == Crossing || s == LowPair) && tick >= 14 && tick < 56 {
		// Keep the same jump in both rooms. The return passes above
		// the smaller shell. Try jumping closer to release instead.
		c.Jump, c.Move = tick == 14, -1
	}
	return c
}

// Cast records the most recent skill. A basic attack can land while the
// disc flies, so the two must never share a hit counter or an anchor.
type Cast struct {
	Tick, Dir  int
	Released   bool
	Release    int
	Origin     image.Point // world pixels at release
	Struck     image.Point // first target's centre at impact
	Hits, Back int         // total hits and the subset on the return
	Blocked    bool        // a solid cut off the return
}

type Round struct {
	World    *sim.World
	Move     Move
	Setup    Setup
	Disc     sim.Disc
	Cast     Cast
	Ticks    int
	Held     bool
	Rejected int // ticks left to explain a refused tap, never buffers an input
}

func New(t tuning.Tuning, ground *level.Map, move Move, setup Setup) *Round {
	// Copy the map header. The original terrain stays shared and read-only.
	room := *ground
	if setup != Hunt {
		// The long pipe has room for a full throw against open water.
		room.Spawn = level.Point{X: 660, Y: 256}
		room.Monsters = nil
		place := func(kind string, offset int) {
			at := room.Spawn
			at.X += offset
			room.Monsters = append(room.Monsters, level.Monster{
				ID: 1 + len(room.Monsters), Kind: kind, Area: level.AreaPipe, At: at,
			})
		}
		switch setup {
		case Lineup:
			// A nearest target, two more inside Palm Wave, one beyond.
			for _, dx := range []int{30, 54, 78, 126} {
				place(level.KindOrdinary, dx)
			}
		case Duel:
			place(level.KindTough, 48)
		case Crossing, LowPair:
			kind := level.KindTough
			if setup == LowPair {
				kind = level.KindOrdinary
			}
			place(kind, -60)
			place(level.KindOrdinary, 106)
		case JustIn, JustOut:
			place(level.KindOrdinary, 106)
		}
	}
	w := sim.New(t, &room)
	w.Progress.Level, w.Progress.XP = 1, w.Progression.Level1XP
	w.Progress.Skill = [...]sim.Skill{sim.HeavyStrike, sim.Sweep, sim.NoSkill}[move]
	if setup != Hunt {
		for i := range w.Monsters {
			m := &w.Monsters[i]
			if m.X > w.Player.X {
				m.Dir = -1
			} else {
				m.Dir = 1
			}
		}
	}
	if setup == JustIn || setup == JustOut {
		// In the hit trial the leading edge overlaps by one walking step.
		// In the miss trial the two edges meet exactly. The disc is
		// measured at its turn, relative to the original release point.
		body := w.Move(w.Progress.Skill)
		limit := w.Body.Width/2 + body.Reach
		if move == Disc {
			limit = sim.DiscReach
			body = w.Move(sim.Sweep)
		}
		m := &w.Monsters[0]
		steps := body.Impact
		if setup == JustOut {
			steps++
		}
		m.X = w.Player.X + limit + m.Body.Width/2 + steps*w.Body.WalkSpeed
		m.MinX, m.MaxX = m.X, m.X
	}
	return &Round{World: w, Move: move, Setup: setup}
}

func (r *Round) Cost() int {
	if r.Move == Disc {
		return r.Disc.Cost(r.World)
	}
	return r.World.SkillBody(r.World.Progress.Skill).MPCost
}

// Ready and Affordable both refer to the next tick, including mana recovery.
func (r *Round) Ready() bool {
	if r.Move == Disc {
		return r.Disc.Ready(r.World)
	}
	return r.World.SkillReady()
}

func (r *Round) Affordable() bool {
	if r.Move == Disc {
		return r.Disc.Affordable(r.World)
	}
	return r.World.SkillAffordable()
}

func (r *Round) Step(c sim.Command) {
	w := r.World
	if c.Skill && !r.Held {
		r.Rejected = 0
		if !r.Ready() {
			r.Rejected = 18
		}
	} else if r.Rejected > 0 {
		r.Rejected--
	}
	r.Held = c.Skill
	if r.Setup != Hunt {
		// Hold only the patrol step. Stagger, separation and chase keep
		// their normal speeds, including the stride used by the animator.
		for i := range w.Monsters {
			if m := &w.Monsters[i]; !m.Chasing && !m.Removed {
				m.Pause = 1
			}
		}
	}
	r.Ticks++
	before := w.Defeats + w.Respawns
	if r.Move == Disc {
		r.Disc.Step(w, c)
	} else {
		w.Step(c)
	}
	if before != w.Defeats+w.Respawns {
		r.Cast = Cast{}
		return
	}
	s := &w.Player.Swing
	if s.Active && s.Skill != sim.NoSkill && s.Tick == 0 {
		r.Cast = Cast{Dir: s.Dir}
	} else if r.Cast.Dir != 0 {
		r.Cast.Tick++
	}
	if s.Skill != sim.NoSkill && w.AttackPhase() == sim.AttackImpact {
		r.Cast.Released, r.Cast.Release = true, s.Tick
		r.Cast.Origin = image.Pt(hud.Pixels(w.Player.X), hud.Pixels(w.Player.Y))
		if s.Hit {
			r.Cast.Struck = image.Pt(hud.Pixels(s.ImpactX), hud.Pixels(s.ImpactY))
			r.Cast.Hits = len(s.Hits)
		}
	}
	r.Cast.Hits += len(r.Disc.Hits)
	if r.Disc.Returning {
		r.Cast.Back += len(r.Disc.Hits)
		r.Cast.Blocked = r.Cast.Blocked || r.Disc.Blocked
	}
}
