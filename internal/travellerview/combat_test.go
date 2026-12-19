package travellerview

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

var (
	attack = sim.Command{Attack: true}
	skill  = sim.Command{Skill: true}
)

// arena is mapOf's floor with one area over all of it and the given ordinary
// monsters, placed on the floor at the x pixels given.
func arena(xs ...int) *level.Map {
	m := mapOf(floor)
	m.Areas = []level.Area{{Name: "arena", Rect: level.Rect{X: 0, Y: 0, W: m.PixelW(), H: m.PixelH()}}}
	for i, x := range xs {
		m.Monsters = append(m.Monsters, level.Monster{ID: i + 1, Kind: level.KindOrdinary, Area: "arena", At: level.Point{X: x, Y: 16 * tile}})
	}
	return m
}

// pin stands monster i at center x, and its patrol there so it never walks.
func (r *rig) pin(i, x int) {
	m := &r.w.Monsters[i]
	m.X, m.MinX, m.MaxX = x, x, x
}

// frontEdge returns the x where a swing facing dir ends, in units.
func (r *rig) frontEdge(sk sim.Skill, dir int) int {
	l, _, rt, _ := r.w.SwingBox(sk, dir)
	if dir < 0 {
		return l
	}
	return rt
}

// edgeX is the center x that puts a monster's near edge at edge when it
// faces the player from the side dir of travel.
func (r *rig) edgeX(i, edge, dir int) int {
	m := &r.w.Monsters[i]
	if dir > 0 {
		return edge + m.Body.Width/2
	}
	return edge - m.Body.Width/2
}

// TestHitAndMissAtTheSameRangeBoundary: a monster whose body overlaps the
// swing box by one unit is hit, and one that touches it by an edge is missed,
// facing either way. A hit shows one flash and a miss none.
func TestHitAndMissAtTheSameRangeBoundary(t *testing.T) {
	for _, dir := range []int{1, -1} {
		for _, hit := range []bool{true, false} {
			r := newRig(t, arena(500))
			c := sim.Command{Move: dir}
			r.step(c, 1)
			r.step(none, 1)
			edge := r.frontEdge(sim.NoSkill, dir)
			over := -dir // one unit inside the box
			if !hit {
				over = 0
			}
			x := r.edgeX(0, edge+over, dir)
			started := 0
			for tick := range 40 {
				r.pin(0, x)
				if tick == 0 {
					r.step(attack, 1)
				} else {
					r.step(none, 1)
				}
				if tick == 0 && r.a.Reaction() != ReactBasic {
					t.Fatalf("dir %d hit %v: swing plays %v", dir, hit, r.a.Reaction())
				}
				s := r.w.Player.Swing
				if s.Active && s.Resolved && s.Tick == s.ResolvedAt {
					if s.Hit != hit {
						t.Fatalf("dir %d: simulation hit = %v, want %v", dir, s.Hit, hit)
					}
					if got := len(r.a.Flashes()); got != map[bool]int{true: 1, false: 0}[hit] {
						t.Fatalf("dir %d hit %v: %d flashes on the impact tick", dir, hit, got)
					}
					started = r.a.FlashesStarted()
				}
				if r.a.Hurts() != 0 {
					t.Fatalf("dir %d hit %v: hurt without contact", dir, hit)
				}
			}
			want := 0
			if hit {
				want = 1
			}
			if r.a.FlashesStarted() != want || started != want {
				t.Errorf("dir %d hit %v: %d flashes started, want %d", dir, hit, r.a.FlashesStarted(), want)
			}
			if r.a.Facing() != dir {
				t.Errorf("dir %d hit %v: facing %d", dir, hit, r.a.Facing())
			}
			if len(r.a.Flashes()) != 0 {
				t.Errorf("dir %d hit %v: a flash is still showing", dir, hit)
			}
		}
	}
}

// TestContactPoseLandsOnTheResolvedTick: for the basic attack and each skill
// the art's contact pose shows on the tick the simulation resolved the swing,
// and not before.
func TestContactPoseLandsOnTheResolvedTick(t *testing.T) {
	for _, tc := range []struct {
		name  string
		skill sim.Skill
		cmd   sim.Command
		tag   string
		pose  int
		react Reaction
	}{
		{"basic", sim.NoSkill, attack, "BasicAttack", 4, ReactBasic},
		{"heavy", sim.HeavyStrike, skill, "HeavyStrike", 6, ReactHeavy},
		{"palm", sim.Sweep, skill, "PalmWave", 7, ReactPalm},
	} {
		for _, hit := range []bool{true, false} {
			r := newRig(t, arena(500))
			r.w.Progress.Skill = tc.skill
			tag, _ := atlas(t).Tag(tc.tag)
			x := r.edgeX(0, r.frontEdge(tc.skill, 1)-sim.Unit, 1)
			if !hit {
				x = 500 * sim.Unit
			}
			resolved := -1
			for tick := range 60 {
				r.pin(0, x)
				if tick == 0 {
					r.step(tc.cmd, 1)
				} else {
					r.step(none, 1)
				}
				s := r.w.Player.Swing
				if s.Active && s.Resolved && s.Tick == s.ResolvedAt && resolved < 0 {
					resolved = tick
					if r.a.Frame() != tag.First+tc.pose || r.a.Reaction() != tc.react {
						t.Fatalf("%s hit %v: tick %d shows frame %d (%v), want contact pose %d", tc.name, hit, tick, r.a.Frame(), r.a.Reaction(), tag.First+tc.pose)
					}
				}
				if resolved < 0 && r.a.Frame() >= tag.First+tc.pose && r.a.Reaction() == tc.react {
					t.Fatalf("%s hit %v: tick %d is at the contact pose before the simulation resolved", tc.name, hit, tick)
				}
				if resolved >= 0 && r.a.Reaction() == tc.react && r.a.Frame() < tag.First+tc.pose {
					t.Fatalf("%s hit %v: tick %d goes back before the contact pose", tc.name, hit, tick)
				}
			}
			want := r.w.Move(tc.skill).Impact
			if tc.skill == sim.NoSkill && !hit {
				want += 3 // a basic swing keeps looking for a target for four ticks
			}
			if resolved != want {
				t.Errorf("%s hit %v: resolved on tick %d, want %d", tc.name, hit, resolved, want)
			}
			if r.a.Reaction() != ReactNone {
				t.Errorf("%s hit %v: still %v 60 ticks later", tc.name, hit, r.a.Reaction())
			}
		}
	}
}

// TestHeavyStrikeOneTargetAndPalmWaveManyTargets: Heavy Strike with two
// monsters in reach flashes once at the closest; Palm Wave flashes once at
// each of two in reach and not at a third outside it.
func TestHeavyStrikeOneTargetAndPalmWaveManyTargets(t *testing.T) {
	for _, tc := range []struct {
		skill sim.Skill
		flash int
	}{{sim.HeavyStrike, 1}, {sim.Sweep, 2}} {
		r := newRig(t, arena(500, 500, 500))
		r.w.Progress.Skill = tc.skill
		edge := r.frontEdge(tc.skill, 1)
		pins := map[int]int{0: r.edgeX(0, edge-sim.Unit, 1), 1: r.edgeX(1, edge-21*sim.Unit, 1), 2: r.edgeX(2, edge+10*sim.Unit, 1)}
		var seen []Flash
		for tick := range 30 {
			for i, x := range pins {
				r.pin(i, x)
			}
			if tick == 0 {
				r.step(skill, 1)
			} else {
				r.step(none, 1)
			}
			s := r.w.Player.Swing
			if s.Active && s.Resolved && s.Tick == s.ResolvedAt {
				seen = append([]Flash(nil), r.a.Flashes()...)
				if len(s.Hits) != tc.flash {
					t.Fatalf("%v: simulation hit %d, want %d", tc.skill, len(s.Hits), tc.flash)
				}
			}
		}
		if len(seen) != tc.flash || r.a.FlashesStarted() != tc.flash {
			t.Fatalf("%v: %d flashes shown, %d started, want %d", tc.skill, len(seen), r.a.FlashesStarted(), tc.flash)
		}
		for i, f := range seen {
			if f.X != r.w.Player.Swing.Hits[i].X || f.Y != r.w.Player.Swing.Hits[i].Y {
				t.Errorf("%v: flash %d at (%d,%d), want the hit at (%d,%d)", tc.skill, i, f.X, f.Y, r.w.Player.Swing.Hits[i].X, r.w.Player.Swing.Hits[i].Y)
			}
		}
		if r.w.Monsters[2].HP != r.w.Monsters[2].Body.MaxHP {
			t.Errorf("%v: the monster outside reach lost health", tc.skill)
		}
	}
}

// touching returns a rig with the player and an ordinary monster overlapping
// after the first step.
func touching(t *testing.T) *rig {
	r := newRig(t, arena(500))
	return r
}

// TestOneHurtPerSurvivingContact: a monster that keeps touching the player
// hits them once per period of protection, and each hit plays one Hurt.
func TestOneHurtPerSurvivingContact(t *testing.T) {
	r := touching(t)
	hurt, _ := atlas(t).Tag("Hurt")
	for tick := range 400 {
		r.pin(0, r.w.Player.X)
		r.step(none, 1)
		if r.w.HitBy >= 0 {
			if r.a.Reaction() != ReactHurt || r.a.Frame() != hurt.First {
				t.Fatalf("tick %d: contact shows %v frame %d", tick, r.a.Reaction(), r.a.Frame())
			}
		}
		if r.a.Hurts() != r.w.Hits-r.w.Defeats {
			t.Fatalf("tick %d: %d hurts for %d contact hits and %d defeats", tick, r.a.Hurts(), r.w.Hits, r.w.Defeats)
		}
		if r.a.Reaction() == ReactHurt && (r.a.Frame() < hurt.First || r.a.Frame() > hurt.Last) {
			t.Fatalf("tick %d: Hurt shows frame %d", tick, r.a.Frame())
		}
	}
	if r.w.Hits < 2 || r.a.Hurts() != r.w.Hits-r.w.Defeats {
		t.Fatalf("%d contact hits, %d hurts", r.w.Hits, r.a.Hurts())
	}
}

// TestProtectedContactShowsNoNewReaction: while protected, touching again
// plays no second Hurt, and the reaction ends well before protection does.
func TestProtectedContactShowsNoNewReaction(t *testing.T) {
	r := touching(t)
	r.pin(0, r.w.Player.X)
	r.step(none, 1)
	if r.a.Hurts() != 1 {
		t.Fatalf("%d hurts after the first touch", r.a.Hurts())
	}
	for range r.w.Body.Protection - 2 {
		r.pin(0, r.w.Player.X)
		r.step(none, 1)
	}
	if r.a.Hurts() != 1 || r.w.Hits != 1 {
		t.Fatalf("%d hurts, %d contact hits while protected", r.a.Hurts(), r.w.Hits)
	}
	if r.a.Reaction() != ReactNone {
		t.Fatalf("still %v near the end of protection", r.a.Reaction())
	}
}

// TestDefeatRespawnAndRestartCancelStaleEffects: a swing's pose and flash
// and a Hurt are gone after a defeat, a respawn and a restart.
func TestDefeatRespawnAndRestartCancelStaleEffects(t *testing.T) {
	prime := func(r *rig) {
		x := r.edgeX(0, r.frontEdge(sim.NoSkill, 1)-sim.Unit, 1)
		for tick := range 10 {
			r.pin(0, x)
			if tick == 0 {
				r.step(attack, 1)
			} else {
				r.step(none, 1)
			}
		}
		if r.a.Reaction() != ReactBasic || len(r.a.Flashes()) == 0 {
			t.Fatalf("setup: %v with %d flashes", r.a.Reaction(), len(r.a.Flashes()))
		}
	}
	clear := func(t *testing.T, r *rig, why string) {
		t.Helper()
		if r.a.Reaction() != ReactNone || len(r.a.Flashes()) != 0 {
			t.Fatalf("%s: %v with %d flashes", why, r.a.Reaction(), len(r.a.Flashes()))
		}
		for range 40 {
			r.step(none, 1)
			if r.a.Reaction() != ReactNone || len(r.a.Flashes()) != 0 {
				t.Fatalf("%s: an effect came back", why)
			}
		}
	}

	t.Run("defeat", func(t *testing.T) {
		r := newRig(t, arena(500, 500))
		prime(r)
		hurts := r.a.Hurts()
		r.w.Player.HP = 1
		r.w.Player.Protected = 0
		r.w.Monsters[1].Stagger = 0
		r.pin(1, r.w.Player.X)
		r.step(none, 1)
		if r.w.Defeats != 1 {
			t.Fatal("the player should be defeated")
		}
		if r.a.Hurts() != hurts {
			t.Error("a defeat plays Hurt")
		}
		r.w.Monsters[0].Removed, r.w.Monsters[1].Removed = true, true
		clear(t, r, "defeat")
	})
	t.Run("respawn", func(t *testing.T) {
		r := newRig(t, arena(500))
		prime(r)
		r.w.Player.Y += (r.w.Map.PixelH() + 100) * sim.Unit
		r.step(none, 1)
		if r.w.Respawns != 1 {
			t.Fatal("the player should have respawned")
		}
		r.w.Monsters[0].Removed = true
		clear(t, r, "respawn")
	})
	t.Run("restart", func(t *testing.T) {
		r := newRig(t, arena(500))
		prime(r)
		restarted := false
		for range sim.RestartHoldTicks {
			r.step(sim.Command{Restart: true}, 1)
			restarted = restarted || r.w.Restarted
		}
		if !restarted {
			t.Fatal("the world should have restarted")
		}
		r.step(none, 1)
		r.w.Monsters[0].Removed = true
		clear(t, r, "restart")
	})
}

// TestMovementAfterTheSwingEndsInterruptsItsPose: movement ends the pose once
// the swing is over, never while it is under way.
func TestMovementAfterTheSwingEndsInterruptsItsPose(t *testing.T) {
	r := newRig(t, arena(500))
	r.step(attack, 1)
	r.step(right, 5)
	if r.a.Reaction() != ReactBasic {
		t.Fatalf("walking during a swing plays %v", r.a.Reaction())
	}
	for r.w.Player.Swing.Active {
		r.step(none, 1)
	}
	if r.a.Reaction() != ReactBasic {
		t.Fatalf("the pose ends with the swing at %v", r.a.Reaction())
	}
	r.step(right, 1)
	if r.a.Reaction() != ReactNone {
		t.Fatalf("movement after the swing leaves %v", r.a.Reaction())
	}
}

// TestCombatViewChangesNothingInTheSimulation: the same inputs step a world
// with and without the view to the same state, so damage, cooldowns and
// progression are the grey box's.
func TestCombatViewChangesNothingInTheSimulation(t *testing.T) {
	script := []sim.Command{}
	add := func(c sim.Command, n int) {
		for range n {
			script = append(script, c)
		}
	}
	add(none, 5)
	add(sim.Command{Move: 1}, 60)
	add(attack, 1)
	add(none, 30)
	add(skill, 1)
	add(sim.Command{Move: -1, Jump: true}, 3)
	add(attack, 1)
	add(none, 200)
	build := func() *sim.World {
		w := sim.New(tune(t), arena(300, 330, 420))
		w.Progress.Skill = sim.Sweep
		return w
	}
	plain, seen := build(), build()
	a := New(atlas(t), seen)
	for i, c := range script {
		plain.Step(c)
		seen.Step(c)
		a.Observe(seen, c)
		if !reflect.DeepEqual(plain, seen) {
			t.Fatalf("tick %d: the worlds differ", i)
		}
	}
	if seen.Hits == 0 && seen.Kills == 0 && seen.Monsters[0].HP == seen.Monsters[0].Body.MaxHP {
		t.Fatal("the script never fought")
	}
}

// TestFlashPlaysImpactFromTheResolvedTick: the flash starts on the first
// Impact pose on the tick of the hit and ends after the tag's 200 ms.
func TestFlashPlaysImpactFromTheResolvedTick(t *testing.T) {
	r := newRig(t, arena(500))
	imp, _ := atlas(t).Tag("Impact")
	x := r.edgeX(0, r.frontEdge(sim.NoSkill, 1)-sim.Unit, 1)
	hitTick, shown := -1, 0
	for tick := range 40 {
		r.pin(0, x)
		if tick == 0 {
			r.step(attack, 1)
		} else {
			r.step(none, 1)
		}
		if s := r.w.Player.Swing; s.Hit && hitTick < 0 {
			hitTick = tick
		}
		fl := r.a.Flashes()
		if hitTick < 0 && len(fl) != 0 {
			t.Fatalf("tick %d: a flash before the hit", tick)
		}
		if len(fl) > 0 {
			want, _ := atlas(t).Pose(imp, (tick-hitTick)*1)
			if fl[0].Frame != want || fl[0].Frame < imp.First || fl[0].Frame > imp.Last {
				t.Fatalf("tick %d: flash frame %d, want %d", tick, fl[0].Frame, want)
			}
			shown++
		}
	}
	if shown != 12 {
		t.Errorf("flash showed %d ticks, want 12 (200 ms)", shown)
	}
}

// fxRun swings skill at a monster in reach (hit) or far away (miss) and
// records the body frame and overlay seen on each tick.
type fxTick struct {
	fx   *travellerframes.Effect
	pose int
	body int
}

func fxRun(t *testing.T, sk sim.Skill, hit bool, dir int) (ticks []fxTick, r *rig) {
	t.Helper()
	r = newRig(t, arena(500))
	r.w.Progress.Skill = sk
	r.step(sim.Command{Move: dir}, 1)
	r.step(none, 1)
	x := r.edgeX(0, r.frontEdge(sk, dir)-dir*sim.Unit, dir)
	if !hit {
		x = 500 * sim.Unit
	}
	for tick := range 60 {
		r.pin(0, x)
		if tick == 0 {
			r.step(skill, 1)
		} else {
			r.step(none, 1)
		}
		e, p := r.a.Effect()
		ticks = append(ticks, fxTick{fx: e, pose: p, body: r.a.Frame()})
	}
	return ticks, r
}

// TestHeavyChargeOnPosesOneToSixBurstOnSevenToFourteen: the charge plays on
// poses 1-6 on a hit or a miss; poses 7-14 play only after a confirmed hit.
func TestHeavyChargeOnPosesOneToSixBurstOnSevenToFourteen(t *testing.T) {
	heavy, _ := atlas(t).Tag("HeavyStrike")
	for _, dir := range []int{1, -1} {
		for _, hit := range []bool{true, false} {
			ticks, r := fxRun(t, sim.HeavyStrike, hit, dir)
			seen := map[int]bool{}
			last := -1
			for i, f := range ticks {
				if f.fx == nil {
					continue
				}
				if f.fx != &travellerframes.Heavy {
					t.Fatalf("tick %d: wrong effect", i)
				}
				if f.pose < f.fx.Lead() && f.body != heavy.First+f.pose {
					t.Errorf("dir %d hit %v tick %d: body pose %d, charge pose %d", dir, hit, i, f.body-heavy.First+1, f.pose+1)
				}
				if f.pose < last {
					t.Fatalf("dir %d hit %v tick %d: pose went back", dir, hit, i)
				}
				last = f.pose
				seen[f.pose] = true
			}
			for p := range 6 {
				if !seen[p] {
					t.Errorf("dir %d hit %v: charge pose %d never showed", dir, hit, p+1)
				}
			}
			for p := 6; p < 14; p++ {
				if seen[p] != hit {
					t.Errorf("dir %d hit %v: burst pose %d shown = %v", dir, hit, p+1, seen[p])
				}
			}
			if hit && r.w.Player.Swing.Hit == false && r.a.FlashesStarted() == 0 {
				t.Errorf("dir %d: no confirmed hit", dir)
			}
			if r.a.Facing() != dir {
				t.Errorf("dir %d: facing %d", dir, r.a.Facing())
			}
			if e, _ := r.a.Effect(); e != nil {
				t.Errorf("dir %d hit %v: overlay still showing after the swing", dir, hit)
			}
		}
	}
}

// TestPalmWaveOnPosesOneToFourteenIncludingMisses: the wave plays all 14
// poses on a hit and on a miss.
func TestPalmWaveOnPosesOneToFourteenIncludingMisses(t *testing.T) {
	for _, dir := range []int{1, -1} {
		for _, hit := range []bool{true, false} {
			ticks, r := fxRun(t, sim.Sweep, hit, dir)
			seen := map[int]bool{}
			for _, f := range ticks {
				if f.fx != nil {
					if f.fx != &travellerframes.Palm {
						t.Fatal("wrong effect")
					}
					seen[f.pose] = true
				}
			}
			for p := range 14 {
				if !seen[p] {
					t.Errorf("dir %d hit %v: wave pose %d never showed", dir, hit, p+1)
				}
			}
			if r.a.Facing() != dir {
				t.Errorf("dir %d: facing %d", dir, r.a.Facing())
			}
		}
	}
}

// TestOverlaysClearOnDefeatFallAndRestart: a charge in progress is gone after
// a defeat, a fall that respawns and a restart, and never comes back.
func TestOverlaysClearOnDefeatFallAndRestart(t *testing.T) {
	for _, how := range []string{"defeat", "fall", "restart"} {
		r := newRig(t, arena(500, 500))
		r.w.Progress.Skill = sim.HeavyStrike
		r.step(skill, 4)
		if e, _ := r.a.Effect(); e == nil {
			t.Fatalf("%s: setup shows no overlay", how)
		}
		switch how {
		case "defeat":
			r.w.Player.HP, r.w.Player.Protected = 1, 0
			r.w.Monsters[1].Stagger = 0
			r.pin(1, r.w.Player.X)
			r.step(none, 1)
			if r.w.Defeats != 1 {
				t.Fatal("the player should be defeated")
			}
		case "fall":
			r.w.Player.Y += (r.w.Map.PixelH() + 100) * sim.Unit
			r.step(none, 1)
			if r.w.Respawns != 1 {
				t.Fatal("the player should have respawned")
			}
		case "restart":
			for range sim.RestartHoldTicks {
				r.step(sim.Command{Restart: true}, 1)
			}
			r.step(none, 1)
		}
		r.w.Monsters[0].Removed, r.w.Monsters[1].Removed = true, true
		for i := range 60 {
			if e, _ := r.a.Effect(); e != nil {
				t.Fatalf("%s: overlay at tick %d", how, i)
			}
			r.step(none, 1)
		}
	}
}

// TestReplayOutcomesMatchWithAndWithoutOverlays: one command script through
// a defeat, a fall and a restart ends in the same world with the view off
// and on, tick by tick.
func TestReplayOutcomesMatchWithAndWithoutOverlays(t *testing.T) {
	var script []sim.Command
	add := func(c sim.Command, n int) {
		for range n {
			script = append(script, c)
		}
	}
	add(none, 3)
	add(skill, 1)
	add(none, 40)
	add(sim.Command{Move: 1}, 30)
	add(skill, 1)
	add(none, 40)
	add(sim.Command{Move: 1}, 400) // off the edge of the arena
	add(sim.Command{Restart: true}, sim.RestartHoldTicks+2)
	add(skill, 1)
	add(none, 60)
	for _, sk := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		build := func() *sim.World {
			w := sim.New(tune(t), arena(200, 230, 260))
			w.Progress.Skill = sk
			return w
		}
		plain, seen := build(), build()
		a := New(atlas(t), seen)
		effects := 0
		for i, c := range script {
			plain.Step(c)
			seen.Step(c)
			a.Observe(seen, c)
			if e, _ := a.Effect(); e != nil {
				effects++
			}
			if !reflect.DeepEqual(plain, seen) {
				t.Fatalf("skill %v tick %d: the worlds differ", sk, i)
			}
		}
		if effects == 0 {
			t.Fatalf("skill %v: no overlay played", sk)
		}
	}
}
