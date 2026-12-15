package sim

import (
	"errors"
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
)

// level1World returns the arena with a player who reached level 1 there by
// defeating ordinary monsters with the basic attack, standing at the spawn's
// height with no swing under way and no monsters left.
func level1World(t *testing.T) *World {
	t.Helper()
	w := arena(t)
	for w.Progress.Level == 0 {
		defeatWithAttacks(t, w, stillMonster(t, w, level.KindOrdinary))
	}
	for w.Player.Swing.Active {
		w.Step(Command{})
	}
	w.Monsters = nil
	if w.Progress != level1(w) {
		t.Fatalf("reached level 1 with %+v, want %+v", w.Progress, level1(w))
	}
	return w
}

// press steps w once with c and returns the Progress after the step.
func press(w *World, c Command) Progress {
	w.Step(c)
	return w.Progress
}

// learn opens the choice with a fresh menu press, selects sk with a move to
// its side, and confirms with a fresh press, letting go of every button in
// between, as a player at the keyboard does.
func learn(t *testing.T, w *World, sk Skill) {
	t.Helper()
	side := -1
	if sk == Sweep {
		side = 1
	}
	for _, c := range []Command{{Menu: true}, {}, {Move: side}, {}, {Confirm: true}, {}} {
		w.Step(c)
	}
	if w.Progress.Skill != sk || w.Choice.Open {
		t.Fatalf("learned %v with the choice open %v, want %v and closed", w.Progress.Skill, w.Choice.Open, sk)
	}
}

// TestChooseEachSkillWithTheSelectionCommands replays the choice from the
// same level-1 state, once per option: open, select the other option,
// cancel, reopen, select the option, and confirm, holding confirm afterward.
// Cancel keeps the point; the confirm tick spends one skill point and learns
// the skill together; the attribute points stay; holding confirm, or opening
// again, spends nothing more. The chosen skill and the basic attack swing;
// the other skill stays unlearned.
func TestChooseEachSkillWithTheSelectionCommands(t *testing.T) {
	for _, sk := range Skills {
		t.Run(sk.String(), func(t *testing.T) {
			w := level1World(t)
			start := w.Progress
			other, side, otherSide := Sweep, -1, 1
			if sk == Sweep {
				other, side, otherSide = HeavyStrike, 1, -1
			}

			// Open, and move to the other option: nothing is spent.
			if g := press(w, Command{Menu: true}); !w.Choice.Open || w.Choice.Selected != Skills[0] || g != start {
				t.Fatalf("menu press: open %v, selected %v, progress %+v; want open on %v with %+v", w.Choice.Open, w.Choice.Selected, g, Skills[0], start)
			}
			press(w, Command{})
			press(w, Command{Move: otherSide})
			if w.Choice.Selected != other {
				t.Fatalf("selected %v, want %v", w.Choice.Selected, other)
			}
			// Cancel leaves the point.
			if g := press(w, Command{Cancel: true}); w.Choice.Open || g != start {
				t.Fatalf("cancel: open %v, progress %+v; want closed with %+v", w.Choice.Open, g, start)
			}
			press(w, Command{})
			// Reopen: it starts on the first option again.
			press(w, Command{Menu: true})
			if !w.Choice.Open || w.Choice.Selected != Skills[0] {
				t.Fatalf("reopened: open %v, selected %v", w.Choice.Open, w.Choice.Selected)
			}
			press(w, Command{})
			press(w, Command{Move: side})
			press(w, Command{})

			// Immediately before, on, and after the confirmation.
			if w.Progress != start || w.Progress.Skill != NoSkill {
				t.Fatalf("before confirm: %+v, want %+v", w.Progress, start)
			}
			want := start
			want.SkillPoints--
			want.Skill = sk
			if g := press(w, Command{Confirm: true}); g != want || w.Choice.Open {
				t.Fatalf("on confirm: %+v (open %v), want %+v and closed", g, w.Choice.Open, want)
			}
			if want.SkillPoints != 0 || want.AttributePoints != Level1AttributePoints {
				t.Fatalf("after confirm %+v, want no skill point and %d attribute points", want, Level1AttributePoints)
			}
			// Holding confirm, and holding or pressing the menu button, spend
			// nothing more.
			for tick := range 120 {
				c := Command{Confirm: true, Menu: tick%2 == 0}
				if g := press(w, c); g != want || w.Choice.Open {
					t.Fatalf("after confirm, tick %d: %+v (open %v), want %+v and closed", tick+1, g, w.Choice.Open, want)
				}
			}
			if err := w.CanLearn(other); !errors.Is(err, ErrAlreadyChosen) {
				t.Errorf("CanLearn(%v) = %v, want ErrAlreadyChosen", other, err)
			}

			// Only the chosen skill and the basic attack are usable.
			for w.Player.Swing.Active {
				w.Step(Command{})
			}
			w.Step(Command{Skill: true})
			if s := w.Player.Swing; !s.Active || s.Skill != sk {
				t.Fatalf("skill press: swing %+v, want %v", s, sk)
			}
			for w.Player.Swing.Active {
				w.Step(Command{})
			}
			w.Step(Command{Attack: true})
			if s := w.Player.Swing; !s.Active || s.Skill != NoSkill {
				t.Fatalf("attack press: swing %+v, want a basic swing", s)
			}
		})
	}
}

// TestChoiceRejectsEarlyDuplicateAndUnaffordable checks that the choice
// opens only at level 1 with an unspent point and no skill learned, and that
// Learn rejects every other case, changing nothing.
func TestChoiceRejectsEarlyDuplicateAndUnaffordable(t *testing.T) {
	// Early: level 0.
	w := arena(t)
	before := w.Progress
	w.Step(Command{Menu: true})
	if w.Choice.Open || w.CanChoose() {
		t.Error("the choice opened at level 0")
	}
	if err := w.Learn(HeavyStrike); !errors.Is(err, ErrNotLevel1) || w.Progress != before {
		t.Errorf("Learn at level 0 = %v with %+v, want ErrNotLevel1 and no change", err, w.Progress)
	}

	// Duplicate: a second choice after the first.
	w = level1World(t)
	learn(t, w, HeavyStrike)
	before = w.Progress
	w.Step(Command{})
	w.Step(Command{Menu: true})
	if w.Choice.Open {
		t.Error("the choice opened again after a skill was learned")
	}
	for _, sk := range Skills {
		if err := w.Learn(sk); !errors.Is(err, ErrAlreadyChosen) || w.Progress != before {
			t.Errorf("second Learn(%v) = %v with %+v, want ErrAlreadyChosen and no change", sk, err, w.Progress)
		}
	}

	// Unaffordable: level 1 with no point left.
	w = level1World(t)
	w.Progress.SkillPoints = 0
	before = w.Progress
	w.Step(Command{Menu: true})
	if w.Choice.Open {
		t.Error("the choice opened without a skill point")
	}
	if err := w.Learn(Sweep); !errors.Is(err, ErrNoSkillPoint) || w.Progress != before {
		t.Errorf("Learn without a point = %v with %+v, want ErrNoSkillPoint and no change", err, w.Progress)
	}

	// Not a skill.
	w = level1World(t)
	if err := w.Learn(NoSkill); !errors.Is(err, ErrUnknownSkill) {
		t.Errorf("Learn(NoSkill) = %v, want ErrUnknownSkill", err)
	}
}

// TestChoiceNeedsFreshPresses holds buttons through the choice: an attack
// held while it opens and closes doesn't swing until pressed again, the
// gamepad's A held from confirming doesn't jump, a move held from selecting
// doesn't switch options, and a confirm or cancel held from before the
// choice opened does nothing in it.
func TestChoiceNeedsFreshPresses(t *testing.T) {
	w := level1World(t)
	// Open while attacking and holding confirm and cancel.
	w.Step(Command{Menu: true, Confirm: true, Cancel: true, Attack: true})
	if !w.Choice.Open || w.Player.Swing.Active {
		t.Fatalf("open %v, swing %v; want open with no swing", w.Choice.Open, w.Player.Swing.Active)
	}
	w.Step(Command{Confirm: true, Cancel: true, Attack: true})
	if !w.Choice.Open || w.Progress.Skill != NoSkill {
		t.Fatalf("held confirm and cancel acted: open %v, skill %v", w.Choice.Open, w.Progress.Skill)
	}
	// A move held selects once; holding it doesn't flip back.
	for range 3 {
		w.Step(Command{Move: 1, Attack: true})
	}
	if w.Choice.Selected != Sweep {
		t.Fatalf("selected %v, want Sweep", w.Choice.Selected)
	}
	// Confirm with the gamepad's A, which also jumps, holding the attack.
	w.Step(Command{Attack: true})
	y := w.Player.Y
	w.Step(Command{Confirm: true, Jump: true, Attack: true})
	if w.Choice.Open || w.Progress.Skill != Sweep {
		t.Fatalf("confirm: open %v, skill %v", w.Choice.Open, w.Progress.Skill)
	}
	for tick := 1; tick <= 30; tick++ {
		w.Step(Command{Confirm: true, Jump: true, Attack: true})
		if w.Player.Swing.Active || w.Player.Y != y || !w.Player.Grounded {
			t.Fatalf("tick %d after confirm: swing %v, y %d (was %d); want no swing and no jump", tick, w.Player.Swing.Active, w.Player.Y, y)
		}
	}
	// Let go, and press again: now they act.
	w.Step(Command{})
	w.Step(Command{Attack: true, Jump: true})
	if !w.Player.Swing.Active || w.Player.Grounded {
		t.Errorf("fresh presses: swing %v, grounded %v; want a swing and a jump", w.Player.Swing.Active, w.Player.Grounded)
	}
}

// TestChoicePausesTheWorld opens the choice with a monster roaming and the
// player protected and cooling down: while it is open nothing moves or
// counts down, and the world goes on after a cancel.
func TestChoicePausesTheWorld(t *testing.T) {
	w := sweepWorld(t, 400)
	w.Progress = level1(w)
	w.Player.Protected = 30
	w.Step(Command{Move: 1})
	w.Step(Command{Menu: true, Move: 1})
	p, m := w.Player, w.Monsters[0]
	for range 100 {
		w.Step(Command{Move: 1, Jump: true})
		if !reflect.DeepEqual(w.Player, p) || !reflect.DeepEqual(w.Monsters[0], m) {
			t.Fatal("the world moved while the choice was open")
		}
	}
	w.Step(Command{Cancel: true})
	w.Step(Command{Move: 1})
	if w.Player.X == p.X || w.Player.Protected != p.Protected-1 || w.Monsters[0].X == m.X {
		t.Error("the world didn't go on after a cancel")
	}
}

// learned returns a level-1 world in the arena that learned sk through the
// choice, with nothing in the way.
func learned(t *testing.T, sk Skill) *World {
	t.Helper()
	w := level1World(t)
	learn(t, w, sk)
	return w
}

// strike starts the swing c asks for and steps until its impact tick, and
// returns the damage it did to each monster.
func strike(t *testing.T, w *World, c Command) []int {
	t.Helper()
	hp := make([]int, len(w.Monsters))
	for i := range w.Monsters {
		hp[i] = w.Monsters[i].HP
	}
	w.Step(c)
	if !w.Player.Swing.Active {
		t.Fatal("no swing started")
	}
	for w.AttackPhase() != AttackImpact {
		w.Step(Command{})
	}
	for i := range w.Monsters {
		hp[i] -= w.Monsters[i].HP
	}
	return hp
}

// TestHeavyStrikeHitsHarderThanBasic compares one basic hit and one Heavy
// Strike on each kind, at full health and at level 1 in both runs: the hit
// leaves the monster health, so neither overkills, and Heavy Strike takes
// more. A second monster in Heavy Strike's reach takes nothing.
func TestHeavyStrikeHitsHarderThanBasic(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		t.Run(kind, func(t *testing.T) {
			basic := learned(t, HeavyStrike)
			heavy := learned(t, HeavyStrike)
			if basic.Progress != heavy.Progress {
				t.Fatalf("the runs start at %+v and %+v", basic.Progress, heavy.Progress)
			}
			bi, hi := stillMonster(t, basic, kind), stillMonster(t, heavy, kind)
			bd := strike(t, basic, Command{Attack: true})[bi]
			hd := strike(t, heavy, Command{Skill: true})[hi]
			if basic.Monsters[bi].HP <= 0 || heavy.Monsters[hi].HP <= 0 {
				t.Fatalf("a hit defeated the %s monster, so its damage is capped", kind)
			}
			if bd != basic.Attack.Damage || hd != heavy.Skills.HeavyStrike.Damage || hd <= bd {
				t.Errorf("basic took %d, Heavy Strike %d; want %d and %d, Heavy Strike more", bd, hd, basic.Attack.Damage, heavy.Skills.HeavyStrike.Damage)
			}
		})
	}

	// A second target in reach.
	w := learned(t, HeavyStrike)
	near := stillMonster(t, w, level.KindOrdinary)
	far := addMonster(t, w, level.KindOrdinary, w.Monsters[near].X+px(12))
	_, _, r, _ := w.SwingBox(HeavyStrike, 1)
	if l, _, _, _ := w.Monsters[far].Bounds(); l >= r {
		t.Fatal("the second monster is outside Heavy Strike's reach")
	}
	d := strike(t, w, Command{Skill: true})
	if d[near] != w.Skills.HeavyStrike.Damage || d[far] != 0 || len(w.Player.Swing.Hits) != 1 {
		t.Errorf("Heavy Strike took %v from the near and far monster, with %d hits; want %d and 0, one hit", d, len(w.Player.Swing.Hits), w.Skills.HeavyStrike.Damage)
	}
}

// sweepWorld returns the arena with one area over all of it and an ordinary
// monster with its marker at each x in pixels, each roaming the whole floor.
func sweepWorld(t *testing.T, xs ...int) *World {
	t.Helper()
	m := gridMap(t, arenaRows...)
	m.Areas = []level.Area{{Name: "field", Rect: level.Rect{W: m.PixelW(), H: m.PixelH()}}}
	for k, x := range xs {
		m.Monsters = append(m.Monsters, level.Monster{ID: k + 1, At: level.Point{X: x, Y: 160}, Area: "field", Kind: level.KindOrdinary})
	}
	w := New(defaultTuning(t), m)
	for i := range w.Monsters {
		if mo := &w.Monsters[i]; mo.MinX >= mo.MaxX {
			t.Fatalf("monster %d has no patrol", mo.Marker.ID)
		}
	}
	return w
}

// sweepGroup returns a world in which the player learned the sweep and faces
// right with two ordinary monsters standing in the sweep's reach, 4 and 36
// pixels past the front of their body, and a third roaming 120 pixels ahead,
// out of reach. Only the sweep reaches the second.
func sweepGroup(t *testing.T) (w *World, a, b, c int) {
	t.Helper()
	w = sweepWorld(t, 200, 260, 400)
	w.Progress = level1(w)
	if err := w.Learn(Sweep); err != nil {
		t.Fatal(err)
	}
	half := w.Monsters[0].Body.Width / 2
	front := w.Player.X + w.Body.Width/2
	w.Monsters[0].X, w.Monsters[0].Pause = front+px(4)+half, 1000
	w.Monsters[1].X, w.Monsters[1].Pause = front+px(36)+half, 1000
	w.Monsters[2].X = front + px(120)
	_, _, basicR, _ := w.AttackBox(1)
	_, _, sweepR, _ := w.SwingBox(Sweep, 1)
	if l, _, _, _ := w.Monsters[1].Bounds(); l < basicR || l >= sweepR {
		t.Fatalf("the second monster's near side %d is not between the basic reach %d and the sweep's %d", l, basicR, sweepR)
	}
	if l, _, _, _ := w.Monsters[2].Bounds(); l <= sweepR+px(32) {
		t.Fatal("the third monster is too close")
	}
	return w, 0, 1, 2
}

// TestSweepHitsEveryTargetInReachOnce sweeps two nearby ordinary monsters
// with a third out of reach. On the impact tick both lose the sweep's damage,
// once, and chase from then on; the third keeps its health and roams.
func TestSweepHitsEveryTargetInReachOnce(t *testing.T) {
	w, a, b, c := sweepGroup(t)
	full := w.Monsters[a].Body.MaxHP
	d := strike(t, w, Command{Skill: true})
	dmg := w.Skills.Sweep.Damage
	if d[a] != dmg || d[b] != dmg || d[c] != 0 {
		t.Fatalf("the sweep took %v, want %d, %d, and 0", d, dmg, dmg)
	}
	if hs := w.Player.Swing.Hits; len(hs) != 2 || hs[0].Target != a || hs[1].Target != b {
		t.Fatalf("hits %+v, want monsters %d then %d", hs, a, b)
	}
	cx := w.Monsters[c].X
	da, db := w.Monsters[a].X-w.Player.X, w.Monsters[b].X-w.Player.X
	for tick := 1; tick <= 60; tick++ {
		w.Step(Command{})
		for _, i := range []int{a, b} {
			if m := w.Monsters[i]; m.HP != full-dmg || !m.Chasing {
				t.Fatalf("tick %d after impact: monster %d has %d HP, chasing %v; want %d once and chasing", tick, i, m.HP, m.Chasing, full-dmg)
			}
		}
		if m := w.Monsters[c]; m.HP != full || m.Chasing {
			t.Fatalf("tick %d after impact: the third monster has %d HP, chasing %v; want untouched and roaming", tick, m.HP, m.Chasing)
		}
	}
	if w.Monsters[a].X-w.Player.X >= da || w.Monsters[b].X-w.Player.X >= db {
		t.Error("the survivors didn't come closer to the player")
	}
	if w.Monsters[c].X == cx {
		t.Error("the third monster stood still instead of roaming")
	}
}

// TestSweepLethalAndSurvivor sweeps a monster with the sweep's damage left,
// standing on the player, and a full one: the first is defeated and removed
// on the impact tick, before its touch, and reported once; the second
// survives and chases.
func TestSweepLethalAndSurvivor(t *testing.T) {
	w, a, b, c := sweepGroup(t)
	ma := &w.Monsters[a]
	ma.HP = w.Skills.Sweep.Damage
	ma.X = w.Player.X + w.Body.Width/2 // overlapping the player's front half
	// The player's protection ends on the impact tick, the swing's 9th Step.
	w.Player.Protected = w.Skills.Sweep.Impact + 1
	kills, xp := w.Kills, w.Progress.XP
	strike(t, w, Command{Skill: true})
	if !w.Monsters[a].Removed || w.Killed != a || len(w.KilledAll) != 1 || w.KilledAll[0] != a || w.Kills != kills+1 {
		t.Fatalf("on impact: removed %v, killed %d, all %v, kills %d; want monster %d defeated once", w.Monsters[a].Removed, w.Killed, w.KilledAll, w.Kills-kills, a)
	}
	if w.HitBy >= 0 || w.Player.HP != w.Body.MaxHP {
		t.Errorf("on impact the player was hit by %d: the defeat must come first", w.HitBy)
	}
	if w.Progress.XP != xp {
		t.Errorf("XP %d, want %d: level 1 earns no more", w.Progress.XP, xp)
	}
	mb := w.Monsters[b]
	if mb.HP != mb.Body.MaxHP-w.Skills.Sweep.Damage || !mb.Chasing {
		t.Errorf("survivor: %d HP, chasing %v", mb.HP, mb.Chasing)
	}
	if h := w.Player.Swing.Hits; len(h) != 2 || !h[0].Killed || h[1].Killed {
		t.Errorf("hits %+v, want the lethal one then the survivor", h)
	}
	for range 30 {
		w.Step(Command{})
		if w.Killed >= 0 || len(w.KilledAll) != 0 || w.Kills != kills+1 {
			t.Fatal("the defeat was reported again")
		}
	}
	if !w.Monsters[a].Removed || !w.Monsters[b].Chasing || w.Monsters[c].Chasing {
		t.Error("after impact: want the lethal one gone, the survivor chasing, the third roaming")
	}
}

// TestSweepEarnsEachDefeat sweeps two monsters a level-0 player can defeat
// in one hit: each pays its XP once, on the impact tick.
func TestSweepEarnsEachDefeat(t *testing.T) {
	w, a, b, _ := sweepGroup(t)
	w.Progress = Progress{Skill: Sweep}
	w.Monsters[a].HP, w.Monsters[b].HP = 1, 1
	strike(t, w, Command{Skill: true})
	reward := w.Monsters[a].Body.XP
	if w.Earned != 2*reward || w.Progress.XP != 2*reward || len(w.KilledAll) != 2 {
		t.Errorf("earned %d, XP %d, killed %v; want %d from two defeats", w.Earned, w.Progress.XP, w.KilledAll, 2*reward)
	}
}

// TestSkillMissRecoveryAndReuse uses Heavy Strike at nothing on tick 1: it
// winds up, misses on its impact tick, and recovers. A press during the
// recovery, and one on tick 120, start nothing; a basic swing works between;
// the first legal reuse is a fresh press on tick 121, 120 ticks after the
// first use. Both buttons at once start the skill when it is ready.
func TestSkillMissRecoveryAndReuse(t *testing.T) {
	w := learned(t, HeavyStrike)
	hs := w.Skills.HeavyStrike
	press := map[int]Command{1: {Skill: true}, 15: {Skill: true}, 16: {Skill: true}, 40: {Attack: true}, 119: {Skill: true}, 121: {Skill: true, Attack: true}}
	for tick := 1; tick <= 125; tick++ {
		w.Step(press[tick])
		s, phase := w.Player.Swing, w.AttackPhase()
		var want AttackPhase
		switch {
		case tick <= hs.Impact:
			want = AttackWindUp
		case tick == hs.Impact+1:
			want = AttackImpact
			if !s.Resolved || s.Hit {
				t.Fatalf("tick %d: resolved %v, hit %v; want a miss", tick, s.Resolved, s.Hit)
			}
		case tick <= hs.MissRecovery:
			want = AttackRecovery
		case tick < 40 || tick >= 40+w.Attack.MissRecovery && tick < 121:
			want = AttackReady
		case tick < 121:
			if s.Skill != NoSkill {
				t.Fatalf("tick %d: a %v swing, want a basic one", tick, s.Skill)
			}
			continue
		default:
			if !s.Active || s.Skill != HeavyStrike || s.Tick != tick-121 {
				t.Fatalf("tick %d: swing %+v, want Heavy Strike from tick 121", tick, s)
			}
			continue
		}
		if phase != want {
			t.Fatalf("tick %d: phase %v, want %v", tick, phase, want)
		}
		if tick <= hs.MissRecovery && (s.Skill != HeavyStrike || s.Tick != tick-1) {
			t.Fatalf("tick %d: swing %+v, want the first Heavy Strike's tick %d", tick, s, tick-1)
		}
		// Ready for the next tick only from tick 120 on.
		if ready := w.SkillReady(); ready != (tick >= 120 && tick < 121) {
			t.Fatalf("tick %d: SkillReady %v", tick, ready)
		}
		if tick == 120 && w.Player.Cooldown != 1 {
			t.Fatalf("tick 120: cooldown %d, want 1", w.Player.Cooldown)
		}
	}
	if hs.Cooldown != 120 {
		t.Errorf("the cooldown is %d, want the tuned 120 these ticks assume", hs.Cooldown)
	}
}

// TestRespawnKeepsTheChoiceAndANewExpeditionClearsIt sends a player who
// learned the sweep back to the spawn with a lethal touch: the skill stays
// learned and usable. A fresh expedition starts with none.
func TestRespawnKeepsTheChoiceAndANewExpeditionClearsIt(t *testing.T) {
	w := learned(t, Sweep)
	want := w.Progress
	w.Player.HP = 1
	addMonster(t, w, level.KindOrdinary, w.Player.X)
	w.Step(Command{})
	if w.Defeats != 1 || w.Progress != want {
		t.Fatalf("after %d defeats: %+v, want %+v", w.Defeats, w.Progress, want)
	}
	w.Monsters = nil
	w.Step(Command{})
	w.Step(Command{Skill: true})
	if s := w.Player.Swing; !s.Active || s.Skill != Sweep {
		t.Errorf("after the respawn the skill press swung %+v, want the sweep", s)
	}
	w = New(defaultTuning(t), w.Map)
	if w.Progress != (Progress{}) || w.Progress.Skill != NoSkill || w.Player.Cooldown != 0 {
		t.Errorf("a fresh expedition has %+v, want no skill", w.Progress)
	}
	w.Step(Command{Skill: true})
	if w.Player.Swing.Active {
		t.Error("a fresh expedition swung a skill")
	}
}
