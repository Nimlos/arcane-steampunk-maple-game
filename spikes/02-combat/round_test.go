//go:build combatstudy

package combat

import (
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func start(t *testing.T, move Move, setup Setup) *Round {
	t.Helper()
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tune, m, move, setup)
}

func TestLineup(t *testing.T) {
	for _, trial := range []struct {
		move             Move
		hp               []int
		hits, back, cost int
	}{
		{Heavy, []int{10, 30, 30, 30}, 1, 0, 8},
		{Palm, []int{20, 20, 20, 30}, 3, 0, 6},
		{Disc, []int{10, 10, 10, 10}, 8, 4, 6},
	} {
		r := start(t, trial.move, Lineup)
		w := r.World
		for range 600 {
			r.Step(sim.Command{})
		}
		for i := range w.Monsters {
			m := &w.Monsters[i]
			if m.X != m.Marker.At.X*sim.Unit || m.Chasing || m.Body.WalkSpeed <= 0 {
				t.Fatal("reading the guide changed the opening shot", i, m)
			}
		}
		for tick := range 52 {
			r.Step(sim.Command{Skill: true})
			if r.Cast.Tick != tick || r.Cast.Released != (tick >= 8) || w.Player.MP != 80-trial.cost+tick/15 {
				t.Fatalf("%s tick %d, cast %+v, MP %d", trial.move, tick, r.Cast, w.Player.MP)
			}
			if tick == 8 && trial.move == Disc && r.Cast.Hits != 0 {
				t.Fatal("the launch pose also hit as a melee swing")
			}
			if trial.move == Disc && ((w.HitBy >= 0) != (tick == 39) || r.Disc.Caught != (tick == 51)) {
				t.Fatal("check the shove and delayed catch", tick, w.HitBy, r.Disc.Caught)
			}
		}
		var hp []int
		for _, m := range w.Monsters {
			if m.Chasing != (m.HP < m.Body.MaxHP) {
				t.Fatal("only hurt survivors should chase", trial.move, m)
			}
			hp = append(hp, m.HP)
		}
		if !slices.Equal(hp, trial.hp) || r.Cast.Hits != trial.hits || r.Cast.Back != trial.back {
			t.Fatalf("%s got %v and %+v", trial.move, hp, r.Cast)
		}
	}
}

func TestHeavyPicksOne(t *testing.T) {
	r := start(t, Heavy, Lineup)
	// A step forward brings the second shell inside the uppercut too.
	r.Step(sim.Command{Skill: true, Move: 1})
	for range 8 {
		r.Step(sim.Command{})
	}
	w := r.World
	if eligible := w.SwingTargets(sim.HeavyStrike, 1); !slices.Equal(eligible, []int{0, 1}) {
		t.Fatal("need two choices at impact", eligible)
	}
	if r.Cast.Hits != 1 || w.Monsters[0].HP != 10 || w.Monsters[1].HP != 30 || w.Monsters[1].Chasing {
		t.Fatal("the second shell should be untouched", r.Cast)
	}
}

func TestEdgesAndNextTap(t *testing.T) {
	for move := range Moves {
		for _, setup := range []Setup{JustIn, JustOut} {
			r := start(t, move, setup)
			impact, ready := 8, 24
			if setup == JustOut {
				ready = 21
			}
			if move == Disc {
				// Continuing 30 px after release saves three return ticks.
				impact, ready = 28, 46
			}
			for tick := range ready {
				r.Step(setup.Demo(tick))
				wantHit := setup == JustIn && tick >= impact
				if (r.Cast.Hits == 1) != wantHit || r.Cast.Hits > 1 || r.Ready() != (tick == ready-1) {
					t.Fatalf("%s %s tick %d, ready %v, cast %+v", move, setup, tick, r.Ready(), r.Cast)
				}
				if tick >= 8 && r.Cast.Origin.X != r.World.Map.Spawn.X+23 {
					t.Fatal("release point followed the runner", r.Cast)
				}
			}
			r.Step(sim.Command{Skill: true})
			if r.Cast.Tick != 0 || r.Rejected != 0 {
				t.Fatal("lost the first legal tap", move, setup, r.Cast)
			}
		}
	}
}

func TestSteeringChangesWhoGetsHit(t *testing.T) {
	type impact struct{ tick, target int }
	for _, trial := range []struct {
		setup Setup
		jump  int
		catch int
		want  []impact
	}{
		{Crossing, 0, 48, []impact{{18, 1}, {32, 1}}},
		{Crossing, 14, 62, []impact{{18, 1}, {55, 0}}},
		{LowPair, 14, 62, []impact{{18, 1}}},
		{LowPair, 9, 62, []impact{{18, 1}, {57, 0}}},
	} {
		r := start(t, Disc, trial.setup)
		var hit []impact
		for tick := range 70 {
			c := sim.Command{Skill: tick == 0}
			if trial.jump != 0 {
				c = jumpLeft(tick, trial.jump, 42)
			}
			if trial.jump == 14 && c != trial.setup.Demo(tick) {
				t.Fatal("demo drifted from the recorded jump", trial, tick)
			}
			r.Step(c)
			for _, h := range r.Disc.Hits {
				hit = append(hit, impact{tick, h.Target})
			}
			if r.Disc.Caught != (tick == trial.catch) || tick <= trial.catch && r.World.Hits > 0 {
				t.Fatal("unexpected catch or contact", trial, tick, r.Disc.Caught, r.World.Hits)
			}
		}
		if !slices.Equal(hit, trial.want) || r.Cast.Back != len(trial.want)-1 || r.Disc.Flying {
			t.Fatalf("trial %v, got %v with %+v", trial, hit, r.Cast)
		}
	}
}

func jumpLeft(tick, jump, duration int) sim.Command {
	c := sim.Command{Skill: tick == 0, Jump: tick == jump}
	if tick >= jump && tick < jump+duration {
		c.Move = -1
	}
	return c
}

// Count contact at catch, then give surviving targets another 200 ms
// to pursue the player. A good return can still leave a dangerous landing.
func crossingWindow(t *testing.T, setup Setup, behind, ahead int) (both, clean, later int) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	ground, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	for jump := 8; jump <= 22; jump++ {
		for duration := 32; duration <= 54; duration += 2 {
			r := New(tu, ground, Disc, setup)
			// Shift starting centres along the same uninterrupted patrol.
			// Neither shell can die from this single throw.
			r.World.Monsters[0].X -= behind * sim.Unit
			r.World.Monsters[1].X += ahead * sim.Unit
			for _, m := range r.World.Monsters {
				if m.X < m.MinX || m.X > m.MaxX {
					t.Fatal("spacing outside patrol", setup, behind, ahead)
				}
			}
			front, rear := false, false
			for tick := range 95 {
				r.Step(jumpLeft(tick, jump, duration))
				for _, hit := range r.Disc.Hits {
					if !r.Disc.Returning && hit.Target == 1 {
						front = true
					}
					if r.Disc.Returning && hit.Target == 0 {
						rear = true
					}
				}
				if r.Disc.Caught {
					break
				}
			}
			if !r.Disc.Caught {
				t.Fatal("lost the disc", jump, duration)
			}
			if !front || !rear {
				continue
			}
			both++
			if r.World.Hits == 0 {
				clean++
			}
			for range 12 {
				r.Step(sim.Command{})
			}
			if r.World.Hits == 0 {
				later++
			}
		}
	}
	return
}

func TestCrossingWindow(t *testing.T) {
	for _, want := range []struct {
		setup              Setup
		both, clean, later int
	}{{Crossing, 170, 139, 80}, {LowPair, 28, 28, 7}} {
		both, clean, later := crossingWindow(t, want.setup, 0, 0)
		t.Logf("%s, %d of 180 hit both, %d untouched at catch, %d still untouched after 12 ticks", want.setup, both, clean, later)
		if both != want.both || clean != want.clean || later != want.later {
			t.Error("return timing changed, recheck the movement comparison")
		}
	}
}

// Check whether the rehearsal spots overstate the chance of a safe return.
func TestCrossingSpacing(t *testing.T) {
	for _, s := range []Setup{Crossing, LowPair} {
		var hits, safe, later int
		for behind := -16; behind <= 24; behind += 8 {
			for ahead := -16; ahead <= 16; ahead += 16 {
				h, c, l := crossingWindow(t, s, behind, ahead)
				hits, safe, later = hits+h, safe+c, later+l
			}
		}
		t.Logf("%s, %d of 3240 hit both, %d untouched at catch, %d still untouched after 12 ticks", s, hits, safe, later)
		if later == 0 || later >= safe || safe >= hits {
			t.Fatal("expected safe returns as well as exposed landings", s)
		}
	}
}

func TestRefusedTapDoesNotQueue(t *testing.T) {
	for move := range Moves {
		r := start(t, move, Duel)
		for tick := range 60 {
			r.Step(sim.Command{Skill: tick == 0 || tick >= 23})
			if tick == 23 && r.Rejected == 0 {
				t.Fatal("no early tap feedback", move)
			}
			if r.Cast.Tick != tick {
				t.Fatal("held press repeated", move, tick)
			}
		}
		r.Step(sim.Command{})
		r.World.Player.MP = 0
		r.Step(sim.Command{Skill: true})
		if r.Rejected == 0 || r.Affordable() || r.Cast.Tick == 0 {
			t.Fatal("low mana", move)
		}
	}
}

// The free hunt must use the same commands, map, patrols, and recovery
// as a normal world with the same skill and build.
func TestFreeHuntMatchesWorld(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	ground, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, move := range []Move{Heavy, Palm} {
		r := New(tu, ground, move, Hunt)
		w := sim.New(tu, ground)
		w.Progress = r.World.Progress
		for tick := range 1800 {
			c := sim.Command{Move: 1 - (tick/150%2)*2, Skill: tick%27 == 1, Attack: tick%9 == 0, Jump: tick%101 == 47}
			w.Step(c)
			r.Step(c)
			if !reflect.DeepEqual(w, r.World) {
				t.Fatalf("%s differs on tick %d", move, tick)
			}
		}
	}
}
