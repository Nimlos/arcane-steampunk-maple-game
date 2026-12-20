package travellerview

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

// intensityTick is everything a tick shows that intensity must not change.
type intensityTick struct {
	world sim.World
	fx    *travellerframes.Effect
	pose  int
	frame int
}

// Compare hit ticks, damage, XP, cooldown, defeat and restart across
// intensities, for hits and misses facing both ways.
func TestCombatIsTheSameAtEveryCommittedIntensity(t *testing.T) {
	var script []sim.Command
	add := func(c sim.Command, n int) {
		for range n {
			script = append(script, c)
		}
	}
	cast := func(dir int) {
		add(sim.Command{Move: dir}, 1)
		add(skill, 1)
		add(none, 130)
	}
	add(none, 3)
	cast(-1) // miss left
	cast(1)  // miss right
	add(sim.Command{Move: 1}, 75)
	for range 4 {
		cast(1) // hits right, until the monsters fall
	}
	add(sim.Command{Move: 1}, 110) // past them
	for range 4 {
		cast(-1) // hits left
	}
	add(sim.Command{Restart: true}, sim.RestartHoldTicks+2)
	add(none, 10)

	for _, sk := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		var base []intensityTick
		for _, intensity := range []int{100, 30, 0} {
			m := menu.New(menu.Fixture())
			m.Settings = settings.NewSession(settings.Controller)
			if err := m.Settings.M.Set("interface.self", intensity); err != nil {
				t.Fatal(err)
			}
			if err := m.Settings.M.Apply(); err != nil {
				t.Fatal(err)
			}
			router := menu.NewRouter(m)
			w := sim.New(tune(t), arena(110, 230, 260))
			w.Progress.Skill = sk
			a := New(atlas(t), w)
			var trace []intensityTick
			hits, misses := map[int]int{}, map[int]int{}
			cooled, killed, restarted := false, false, false
			for _, c := range script {
				cmd, play := router.Route(c, menu.Buttons{}, true)
				if !play {
					t.Fatal("the closed menu held the world")
				}
				w.Step(cmd)
				a.Observe(w, cmd)
				if s := w.Player.Swing; s.Active && s.Resolved && s.Tick == s.ResolvedAt {
					if s.Hit {
						hits[s.Dir]++
					} else {
						misses[s.Dir]++
					}
				}
				cooled = cooled || w.Player.Cooldown > 0
				for i := range w.Monsters {
					killed = killed || w.Monsters[i].Removed
				}
				restarted = restarted || w.Restarted
				e, p := a.Effect()
				snap := *w
				snap.Monsters = append(snap.Monsters[:0:0], w.Monsters...)
				trace = append(trace, intensityTick{snap, e, p, a.Frame()})
			}
			if m.SelfEffects() != intensity {
				t.Fatalf("live intensity %d, want %d", m.SelfEffects(), intensity)
			}
			if hits[-1] == 0 || hits[1] == 0 || misses[-1] == 0 || misses[1] == 0 || !cooled || !killed || !restarted {
				t.Fatalf("skill %v: script is too weak: hits %v misses %v cooldown %v defeat %v restart %v",
					sk, hits, misses, cooled, killed, restarted)
			}
			if base == nil {
				base = trace
			} else if !reflect.DeepEqual(base, trace) {
				t.Fatalf("skill %v: intensity %d changed the run", sk, intensity)
			}
		}
	}
}
