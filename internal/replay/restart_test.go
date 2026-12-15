package replay

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/sim"
)

// hold steps d's world n ticks with c and reports the hold's tick each
// restart came on, counted from 1.
func (d *driver) hold(c sim.Command, n int) (restarts []int) {
	for k := 1; k <= n; k++ {
		d.step(c)
		if d.w.Restarted {
			restarts = append(restarts, k)
		}
	}
	return restarts
}

// TestRestartHold59_60_61 holds the restart button, R or Start, for 59, 60,
// and 61 ticks. 59 ticks and a release restart nothing and start the count
// over; the 60th tick restarts once, and the 61st and every tick after it
// while the button stays down restart nothing until it goes up.
func TestRestartHold59_60_61(t *testing.T) {
	for _, c := range []struct {
		name string
		held sim.Command
	}{
		{"R", sim.Command{Restart: true}},
		{"Start", sim.Command{Restart: true, Menu: true}},
	} {
		t.Run(c.name, func(t *testing.T) {
			d := newDriver(t)
			d.begin("hold " + c.name)
			d.walkToX(200, 600)
			x := d.w.Player.X

			if r := d.hold(c.held, sim.RestartHoldTicks-1); len(r) > 0 {
				d.failf("59 ticks restarted on %v", r)
			}
			if held, need := d.w.RestartProgress(); held != 59 || need != 60 {
				d.failf("progress %d of %d after 59 ticks, want 59 of 60", held, need)
			}
			d.step(sim.Command{})
			if held, _ := d.w.RestartProgress(); held != 0 || d.w.Player.X != x {
				d.failf("the release left progress %d and moved the player to %d", held, d.w.Player.X)
			}
			// The cancelled hold counts nothing toward the next one.
			if r := d.hold(c.held, sim.RestartHoldTicks-1); len(r) > 0 {
				d.failf("the second 59 ticks restarted on %v", r)
			}
			d.step(sim.Command{})

			// 61 ticks: the 60th restarts, the 61st doesn't.
			if r := d.hold(c.held, sim.RestartHoldTicks+1); !reflect.DeepEqual(r, []int{60}) {
				d.failf("61 ticks restarted on %v, want on 60 alone", r)
			}
			if held, _ := d.w.RestartProgress(); held != 0 {
				d.failf("the hold shows progress %d after the restart", held)
			}
			// Still down: no second restart until a release.
			if r := d.hold(c.held, 3*sim.RestartHoldTicks); len(r) > 0 {
				d.failf("the held button restarted again on %v", r)
			}
			d.step(sim.Command{})
			if r := d.hold(c.held, sim.RestartHoldTicks); !reflect.DeepEqual(r, []int{60}) {
				d.failf("a hold after the release restarted on %v, want 60", r)
			}
		})
	}
}

// TestRestartDuringCombat restarts on the tick a swing is still winding up
// and a contact hit still protects and shoves the player. The tick before
// shows both; the restart tick is a fresh expedition with no swing,
// protection, shove, or hit; and the attack button, held through the
// restart, doesn't swing until it is pressed again. The swing's impact tick
// passes with nothing hit, and the commands after it play as on a fresh
// expedition.
func TestRestartDuringCombat(t *testing.T) {
	d := newDriver(t)
	d.begin("combat")
	// Walk into the yard's first monster swinging until its touch has hit
	// the player and a fresh swing winds up.
	found := false
	for range 30 * sim.TicksPerSecond {
		d.step(sim.Command{Move: 1, Attack: true})
		p := d.w.Player
		if d.w.Hits > 0 && p.Protected > 0 && p.Knockback > 0 && d.w.AttackPhase() == sim.AttackWindUp {
			found = true
			break
		}
	}
	if !found {
		d.failf("no tick with a swing winding up and a shove under way")
	}
	// The same commands with the restart button held through the last 59 of
	// them, then on the next tick: the hold doesn't change the play.
	r := newDriver(t)
	r.begin("combat with restart")
	n := len(d.cmds)
	for i, c := range d.cmds {
		c.Restart = i >= n-(sim.RestartHoldTicks-1)
		r.step(c)
	}
	if !reflect.DeepEqual(r.w.Player, d.w.Player) || !reflect.DeepEqual(r.w.Monsters, d.w.Monsters) {
		r.failf("holding the restart button changed the play before the restart")
	}
	before := r.w.Player
	r.step(sim.Command{Move: 1, Attack: true, Restart: true})
	if !r.w.Restarted {
		r.failf("no restart on the hold's 60th tick")
	}
	r.fresh()
	if p := r.w.Player; p.Swing.Active || p.Protected > 0 || p.Knockback > 0 || r.w.HitBy >= 0 || r.w.Hits > 0 {
		r.failf("the restart tick kept combat: swing %+v, protected %d, shove %d, hit by %d (before: %+v)", p.Swing, p.Protected, p.Knockback, r.w.HitBy, before)
	}
	// From the release on, the restarted world plays as a fresh one does.
	// A copy goes on with the attack button down instead.
	held := &driver{t: t, w: clone(r.w), route: "attack held through the restart"}
	f := newDriver(t)
	r.step(sim.Command{})
	f.step(sim.Command{})
	for _, c := range d.cmds {
		r.step(c)
		f.step(c)
	}

	// The attack button stays down: no swing, and nothing resolves on the
	// old swing's impact tick.
	for range 2 * held.w.Attack.Impact {
		held.step(sim.Command{Attack: true})
		if held.w.Player.Swing.Active || held.w.HitBy >= 0 || held.w.Killed >= 0 || held.w.Hits > 0 {
			held.failf("combat leaked into the new run: swing %+v, hit by %d", held.w.Player.Swing, held.w.HitBy)
		}
	}
	held.step(sim.Command{})
	held.step(sim.Command{Attack: true})
	if !held.w.Player.Swing.Active {
		held.failf("a fresh press of attack didn't swing after the restart")
	}
	if !reflect.DeepEqual(*r.w, *f.w) {
		r.failf("the same commands after the restart ended unlike a fresh expedition")
	}
}

// TestRestartDuringSkillChoice reaches level 1 in the yard, opens the skill
// choice, and selects the sweep, then restarts: with R, and with Start, which
// also opens the choice, held. The tick before shows the choice open with a
// point unspent; the restart tick is a fresh level-0 expedition with the
// choice closed and nothing learned; and confirm, the menu button, and the
// selection do nothing on the ticks after.
func TestRestartDuringSkillChoice(t *testing.T) {
	for _, c := range []struct {
		name string
		held sim.Command
	}{
		{"R", sim.Command{Restart: true}},
		{"Start", sim.Command{Restart: true, Menu: true}},
	} {
		t.Run(c.name, func(t *testing.T) {
			d := newDriver(t)
			d.begin("choice with " + c.name)
			d.train(60 * sim.TicksPerSecond)
			if c.name == "R" {
				d.press(sim.Command{Menu: true})
			}
			for k := 1; k < sim.RestartHoldTicks; k++ {
				held := c.held
				// Select the sweep while the hold goes on.
				held.Move = 0
				if k == 10 {
					held.Move = 1
				}
				d.step(held)
				if !d.w.Choice.Open || d.w.Restarted {
					d.failf("on the hold's tick %d the choice is open %v, restarted %v", k, d.w.Choice.Open, d.w.Restarted)
				}
			}
			if d.w.Choice.Selected != sim.Sweep || d.w.Progress.SkillPoints != sim.Level1SkillPoints {
				d.failf("before the restart: selected %v with %d skill points", d.w.Choice.Selected, d.w.Progress.SkillPoints)
			}
			d.step(c.held)
			if !d.w.Restarted || d.w.Choice.Open || d.w.Progress != (sim.Progress{}) {
				d.failf("the restart tick: restarted %v, choice %+v, progress %+v", d.w.Restarted, d.w.Choice, d.w.Progress)
			}
			d.fresh()
			// The selection and a confirm don't carry over.
			for _, next := range []sim.Command{{Confirm: true}, {}, {Menu: true}, {}, {Move: 1}, {Confirm: true}} {
				d.step(next)
				if d.w.Choice.Open || d.w.Progress != (sim.Progress{}) {
					d.failf("after the restart: choice %+v, progress %+v", d.w.Choice, d.w.Progress)
				}
			}
		})
	}
}

// TestSpringCueOncePerRun crosses to the spring: the cue starts on the first
// tick the player stands in it, as StandsIn says, counts down while the
// player keeps moving, and ends. The player walks back to the yard and into
// the spring again with no second cue. After a restart, the first arrival
// shows it again.
func TestSpringCueOncePerRun(t *testing.T) {
	d := newDriver(t)
	d.begin("spring cue")
	spring := d.area("spring")
	start := -1
	for range 30 * sim.TicksPerSecond {
		if d.w.SpringReached {
			break
		}
		// The walk itself checks nothing about the cue; cross does the
		// walking below. Here the cue's first tick is found.
		w := clone(d.w)
		if r := walk(w, spring, true, 30*sim.TicksPerSecond, w.Step); r.ok && r.toughHits == 0 {
			r := walk(d.w, spring, true, 30*sim.TicksPerSecond, func(c sim.Command) {
				d.step(c)
				if d.w.SpringCue == sim.SpringCueTicks && start < 0 {
					start = d.tick()
					if !d.w.StandsIn(spring) {
						d.failf("the cue started without the player standing in the spring")
					}
				}
				if d.w.SpringCue == 0 && !d.w.SpringReached && d.w.StandsIn(spring) {
					d.failf("the player stands in the spring with no arrival")
				}
			})
			if !r.ok {
				d.failf("the walk to the spring failed: %+v", r)
			}
			break
		}
		d.step(sim.Command{})
		if d.w.SpringReached || d.w.SpringCue > 0 {
			d.failf("the cue started before the spring")
		}
	}
	if start < 0 {
		d.failf("no cue on the first arrival")
	}
	// The cue doesn't block: the player keeps walking while it shows, and it
	// ends after SpringCueTicks.
	x := d.w.Player.X
	for k := 1; d.w.SpringCue > 0; k++ {
		d.step(sim.Command{Move: 1})
		if k > sim.SpringCueTicks {
			d.failf("the cue outlasted %d ticks", sim.SpringCueTicks)
		}
	}
	if d.w.Player.X == x {
		d.failf("the player didn't move while the cue showed")
	}
	// Back to the yard and into the spring again: no second cue.
	d.cross("yard", 60*sim.TicksPerSecond)
	if !d.w.StandsIn(d.area("yard")) {
		d.failf("didn't return to the yard")
	}
	for range 60 * sim.TicksPerSecond {
		w := clone(d.w)
		if r := walk(w, spring, true, 30*sim.TicksPerSecond, w.Step); r.ok && r.toughHits == 0 {
			walk(d.w, spring, true, 30*sim.TicksPerSecond, func(c sim.Command) {
				d.step(c)
				if d.w.SpringCue > 0 {
					d.failf("the cue showed again on re-entry")
				}
			})
			break
		}
		d.step(sim.Command{})
	}
	if !d.w.StandsIn(spring) {
		d.failf("didn't re-enter the spring")
	}
	// A restart enables it again.
	d.restart()
	if d.w.SpringReached {
		d.failf("the restart kept the arrival")
	}
	d.cross("spring", 30*sim.TicksPerSecond)
	if !d.w.SpringReached || d.w.SpringCue == 0 {
		d.failf("no cue on the first arrival after the restart")
	}
}
