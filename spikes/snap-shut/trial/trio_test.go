package trial_test

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestTrioAndPair(t *testing.T) {
	r := setup(t, trial.Pair)
	original := r.World.Monsters
	for _, mode := range []trial.Mode{trial.Trio, trial.Pair} {
		r.Reset(mode, sim.Command{})
		ms := r.World.Monsters
		if len(ms) < len(original) || !slices.Equal(ms[:len(original)], original) || r.Ready || !r.Kit.Hunt || r.Stats != (trial.HuntStats{}) {
			t.Fatal("original patrol or fresh hunt changed")
		}
		want := 1
		if mode == trial.Trio {
			want = 2
			if len(ms) != 4 {
				t.Fatal("missing extra shell")
			}
			extra := ms[3]
			if extra.Marker.At.X != 265 || extra.MinX != ms[0].MinX || extra.MaxX != ms[0].MaxX {
				t.Fatal("extra shell outside shared patrol")
			}
			for _, m := range original {
				if m.Marker.ID == extra.Marker.ID {
					t.Fatal("duplicate target ID")
				}
			}
		} else if len(ms) != 3 {
			t.Fatal("extra shell leaked into Pair")
		}
		// Same walk, lob, short step, manual burst and ranged catch.
		for tick := -40; tick <= 59; tick++ {
			c := sim.Command{Grenade: tick == 0 || tick == 30, Skill: tick == 48}
			if tick < 12 {
				c.Move = 1
			}
			r.Step(c)
			if tick == 30 && len(r.Kit.Grenade.Hits) != want {
				t.Fatal("unexpected opening pull")
			}
		}
		if r.Stats != (trial.HuntStats{Ticks: 100, Kills: want, DoubleCatches: want - 1}) || r.World.Progress.XP != 10*want {
			t.Fatalf("mode %d: %+v", mode, r.Stats)
		}
	}
}

func TestHuntStatsReset(t *testing.T) {
	r := setup(t, trial.Trio)
	w := r.World
	w.Player.MP = 0
	r.Step(sim.Command{Skill: true})
	r.Interrupt(sim.Command{})
	if r.Stats != (trial.HuntStats{Ticks: 1, DeniedMP: 1}) {
		t.Fatal("lost denied cast on pause")
	}
	w.Player.HP = 1
	w.Player.X = w.Monsters[0].X
	r.Step(sim.Command{})
	if r.World == w || r.Stats != (trial.HuntStats{Ticks: 2, DeniedMP: 1, Defeats: 1}) {
		t.Fatalf("defeat lost stats: %+v", r.Stats)
	}
	r.Reset(trial.Trio, sim.Command{})
	if r.Stats != (trial.HuntStats{}) {
		t.Fatal("manual retry retained stats")
	}
}

const huntTicks = 10 * 60 * sim.TicksPerSecond

type huntTotals struct {
	empty, swaps, bursts, crabs int
}

func (totals *huntTotals) play(r *trial.Trial, pace, offset int) {
	const noTarget = 10000
	dir, burst, hold, release := 1, -100, 0, false
	for i := range huntTicks {
		w, k := r.World, &r.Kit
		p := w.Player
		if p.X >= 640*sim.Unit {
			dir = -1
		} else if p.X <= 220*sim.Unit {
			dir = 1
		}
		nearest, arc := noTarget, false
		for _, m := range w.Monsters {
			if m.Removed || m.X > 800*sim.Unit {
				continue
			}
			dx := (m.X - p.X) * dir / sim.Unit
			arc = arc || dx >= 67 && dx <= 218
			nearest = min(nearest, max(dx, -dx))
		}
		if nearest == noTarget {
			totals.empty++
		}
		// Stop at throwing range. Jump past a shell that gets too close.
		c := sim.Command{Move: dir, Jump: nearest < 48 && p.Grounded}
		if nearest >= 48 && nearest <= 125 {
			c.Move = 0
		}
		g, v, a := &k.Grenade, &k.Wheel, &k.Assembly
		if g.Fuse > 0 && g.X != g.FromX && (g.X-p.X)*p.Facing > 119*sim.Unit {
			c.Move = p.Facing
		}
		switch {
		case release:
			c = sim.Command{}
		case i == burst+12 && nearest <= 144:
			c.Skill = true
		case i < hold:
			c.Assembly = true
		case i%pace == offset && r.Snap.Age == 0 && w.SwingRecovered():
			ready := r.Snap.Recovery <= 1 && k.Recovery <= 1
			switch {
			case g.Fuse > 1:
				c.Grenade = true
			case k.Full && v.Available() && a.Cooldown <= 1 && v.Window > 14 && ready:
				c.Assembly = true
				hold = i + k.Tuning.Assembly.Hold
			case v.Available() && nearest < 88:
				c.Wheel = true
			case !ready || i-burst <= 25: // leave room for the catch
			case g.Cooldown <= 1 && (arc || nearest <= 85):
				c.Grenade, c.Drop = true, !arc
			case v.Cooldown <= 1 && arc && (nearest < 72 || k.Full && a.Cooldown < 32):
				c.Wheel, c.Drop = true, true
			case k.Full && a.Cooldown <= 1 && nearest <= 85 && p.Grounded:
				c.Assembly = true
			case nearest <= 144:
				c.Skill = true
			}
		}
		r.Step(c)
		release = r.World != w
		if release {
			dir, hold, burst = 1, 0, -100
			continue
		}
		if v.Swapped {
			totals.swaps++
		}
		if g.Burst && len(g.Hits) > 0 {
			totals.bursts++
			burst = i
		}
		if a.Built {
			totals.crabs++
		}
	}
}

// Repeat the same decisions at three input cadences and three starting
// offsets. Report opportunities in the opening patrol, excluding the lone
// shell beyond the shelves. Totals describe this script, not player skill.
func TestHuntPacing(t *testing.T) {
	for _, mode := range []trial.Mode{trial.Pair, trial.Trio} {
		for _, full := range []bool{false, true} {
			var kills, doubles, denials, deaths int
			var totals huntTotals
			runs := 0
			for _, pace := range []int{24, 30, 36} {
				for _, offset := range []int{0, 7, 17} {
					r := setup(t, mode)
					r.Kit.Full, r.Kit.EnhancedGlass = full, true
					totals.play(r, pace, offset)
					runs++
					if r.Stats.Ticks != huntTicks {
						t.Fatal("hunt clock interrupted")
					}
					kills += r.Stats.Kills
					doubles += r.Stats.DoubleCatches
					denials += r.Stats.DeniedMP
					deaths += r.Stats.Defeats
				}
			}
			t.Logf("mode %d full %t, %d runs: empty %.1f%%, kills %d, double catches %d, MP denials %d, deaths %d, swaps %d, bursts hitting %d, crabs %d",
				mode, full, runs, float64(totals.empty)*100/float64(runs*huntTicks), kills, doubles, denials, deaths, totals.swaps, totals.bursts, totals.crabs)
			if totals.bursts == 0 || full != (totals.crabs > 0) || mode == trial.Trio && (doubles == 0 || totals.swaps == 0) {
				t.Fatal("missing hunt coverage")
			}
		}
	}
}
