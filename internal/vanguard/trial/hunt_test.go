package trial

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
)

const huntTicks = 10 * 60 * sim.TicksPerSecond

type lane struct {
	name              string
	first, end, spawn int
}

// Fight one existing stretch at a time. A defeat restarts at that same
// stretch. No changes to the monsters, costs, input windows or respawns.
func hunt(t *testing.T, route lane, plan string, pace int) (Tally, int, int) {
	r := setup(t, Hunt)
	r.Kit.Opening = plan == "opening"
	dir, empty, fallback := 1, 0, 0
	for tick := range huntTicks {
		w, k := r.World, &r.Kit
		if r.Tick == 0 {
			w.Player.X = route.spawn * sim.Unit
			dir = 1
		}
		p := w.Player
		nearest, distance, front, back := -1, 10000, 0, 0
		for i := route.first; i < route.end; i++ {
			m := &w.Monsters[i]
			if m.Removed {
				continue
			}
			dx := (m.X - p.X) / sim.Unit
			if d := max(dx, -dx); d < distance {
				nearest, distance = i, d
			}
			if dx >= 0 && dx <= 105 {
				front++
			}
			if dx < 0 && dx >= -105 {
				back++
			}
		}
		if nearest < 0 {
			empty++
			r.Step(sim.VanguardInput{})
			continue
		}
		if w.Monsters[nearest].X > p.X {
			dir = 1
		} else if w.Monsters[nearest].X < p.X {
			dir = -1
		}
		in := sim.VanguardInput{}
		if distance > 50 || p.Facing != dir {
			in.Move = dir
		}
		// Opening and full wait for each pursuer's visible cue. The
		// last two plans hold free swings, guard only the Tough and
		// release or keep holding the free attack after a catch.
		c := r.Claws[nearest]
		counter := plan == "release" || plan == "hold"
		in.Attack = plan == "hold" && distance <= 72
		brace := c.Catchable() && tick%6 == 0 && k.GuardReady()
		switch {
		case plan == "basic":
			in.Attack = distance <= 72
		case counter && k.Weight == 0:
			in.Attack = distance <= 72
			in.Guard = w.Monsters[nearest].Kind() == level.KindTough && brace
		case plan != "cut" && c.Warning() && k.Weight == 0:
			in.Guard = brace
		case tick%pace == 0 && (w.SwingRecovered() || k.Weight > 1) && (k.Action == 0 || k.Age+1 >= k.Recovery):
			switch {
			case (plan == "full" || counter) && k.Weight > 1 && front*back != 0 && k.Cooldown[sim.Deadweight] == 0 && p.MP >= sim.Deadweight.Timing().Cost:
				in.Skill, in.Down = sim.Deadweight, true
			case plan != "cut" && !counter && distance >= 96 && distance <= 140 && k.Cooldown[sim.LiftStep] == 0 && p.MP >= 12:
				in.Skill = sim.LiftStep
			case distance <= 72:
				if p.MP >= sim.KeelCut.Timing().Cost {
					in.Skill, in.Down = sim.KeelCut, k.Weight > 1
				} else {
					in.Attack = true
					fallback++
				}
			}
		}
		r.Step(in)
	}
	return r.Stats, empty, fallback
}

// Each row uses the same two patrols and 10 minutes per cadence. These
// are deterministic input policies, not estimates of player performance.
func TestHuntPacing(t *testing.T) {
	for _, route := range []lane{{"pier", 0, 3, 166}, {"bridge", 5, 9, 1420}} {
		for _, plan := range []string{"basic", "cut", "opening", "full", "release", "hold"} {
			var kills, catches, damage, defeats, empty, fallback, denied int
			for _, pace := range []int{24, 30, 36} {
				s, wait, free := hunt(t, route, plan, pace)
				if s.Ticks != huntTicks || s.Kills == 0 || s.Blocks < s.Catches || plan == "opening" && s.Refunds != 0 {
					t.Fatalf("%s %s pace %d: %+v", route.name, plan, pace, s)
				}
				kills += s.Kills
				catches += s.Catches
				empty += wait
				damage += s.Damage
				defeats += s.Defeats
				fallback += free
				denied += s.Denials
			}
			t.Logf("%s %s kills %d, catches %d, damage %d, deaths %d, empty %.1f%%, basic fallback %d, MP denials %d", route.name, plan, kills, catches, damage, defeats, 100*float64(empty)/(3*huntTicks), fallback, denied)
		}
	}
}
