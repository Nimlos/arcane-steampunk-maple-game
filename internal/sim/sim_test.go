package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// newWorld returns a world tuned by the game's own tuning data on the game's own
// map, which the scenarios run with.
func newWorld(t *testing.T) *World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tu, expedition(t))
}

func expedition(t *testing.T) *level.Map {
	t.Helper()
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return m
}

// Scenario timing: a jump peaks on jumpPeakTick, counted from the tick that
// starts it, and lands on jumpLandTick. scenarios/ use these ticks.
const (
	jumpPeakTick = 20
	jumpLandTick = 41
)

// jump holds the jump button for hold ticks from a standing start and returns
// the peak height, the tick it is first reached, and the tick of landing.
func jump(t *testing.T, w *World, hold, move int) (peak, peakTick, landTick int) {
	t.Helper()
	if !w.Player.Grounded {
		t.Fatal("the player must start on the ground")
	}
	groundY := w.Player.Y
	for tick := 1; tick <= 300; tick++ {
		w.Step(Command{Move: move, Jump: tick <= hold})
		if h := groundY - w.Player.Y; h > peak {
			peak, peakTick = h, tick
		}
		if w.Player.Grounded {
			if tick == 1 {
				t.Fatal("the jump did not leave the ground")
			}
			return peak, peakTick, tick
		}
	}
	t.Fatal("the player never landed")
	return
}

func TestTappedAndHeldJumpsMatch(t *testing.T) {
	for _, move := range []int{-1, 0, 1} {
		tapPeak, tapPeakTick, tapLand := jump(t, newWorld(t), 1, move)
		for _, hold := range []int{2, 10, jumpPeakTick, 30, 300} {
			peak, peakTick, land := jump(t, newWorld(t), hold, move)
			if peak != tapPeak || peakTick != tapPeakTick || land != tapLand {
				t.Errorf("move %d: holding %d ticks gives peak %d at tick %d, landing at %d; a tap gives %d, %d, %d",
					move, hold, peak, peakTick, land, tapPeak, tapPeakTick, tapLand)
			}
		}
	}
}

func TestJumpTiming(t *testing.T) {
	_, peakTick, landTick := jump(t, newWorld(t), 1, 0)
	if peakTick != jumpPeakTick || landTick != jumpLandTick {
		t.Errorf("peak at tick %d and landing at %d, want %d and %d", peakTick, landTick, jumpPeakTick, jumpLandTick)
	}
}

func TestHoldingJumpDoesNotJumpAgain(t *testing.T) {
	w := newWorld(t)
	jump(t, w, 300, 0)
	for range 60 {
		w.Step(Command{Jump: true})
		if !w.Player.Grounded {
			t.Fatal("a held button started a second jump")
		}
	}
	w.Step(Command{})
	w.Step(Command{Jump: true})
	if w.Player.Grounded {
		t.Error("a new press did not jump")
	}
}

func TestNoJumpInMidair(t *testing.T) {
	w := newWorld(t)
	landed := 0
	for tick := 1; landed == 0 && tick <= 300; tick++ {
		// Press on every other tick until just before landing.
		w.Step(Command{Jump: tick%2 == 1 && tick < jumpLandTick})
		if w.Player.Grounded {
			landed = tick
		}
	}
	if landed != jumpLandTick {
		t.Errorf("mashing jump landed at tick %d, want %d", landed, jumpLandTick)
	}
}

func TestPlayerWalksBothWays(t *testing.T) {
	for _, move := range []int{-1, 1} {
		w := newWorld(t)
		start := w.Player
		for range 10 {
			w.Step(Command{Move: move})
		}
		if got, want := w.Player.X-start.X, 10*move*w.Body.WalkSpeed; got != want {
			t.Errorf("move %d: walked %d, want %d", move, got, want)
		}
		w.Step(Command{})
		if got, want := w.Player.X-start.X, 10*move*w.Body.WalkSpeed; got != want {
			t.Errorf("move %d: at %d after stopping, want %d", move, got, want)
		}
		if w.Player.Y != start.Y || !w.Player.Grounded {
			t.Errorf("move %d: walking left the ground", move)
		}
	}
}

// TestTerrainStopsThePlayer walks into the expedition's left wall and into the
// yard's crates.
func TestTerrainStopsThePlayer(t *testing.T) {
	const tile = 16 * Unit
	for move, wallEdge := range map[int]int{-1: 1 * tile, 1: 22 * tile} {
		w := newWorld(t)
		want := wallEdge - move*w.Body.Width/2
		for range 1000 {
			w.Step(Command{Move: move})
		}
		if w.Player.X != want || !w.Player.Grounded {
			t.Errorf("move %d: stopped at %d (grounded %v), want %d on the ground", move, w.Player.X, w.Player.Grounded, want)
		}
	}
}

// customMonsters is the "monsters" key of the custom tuning files the tests
// parse: values unlike the committed ones, so a test sees where each comes from.
const customMonsters = `"attack": {"reach_px": 15, "impact_ticks": 4, "hit_recovery_ticks": 12, "miss_recovery_ticks": 10, "damage": 7},
	"monsters": {
	"ordinary": {"width_px": 10, "height_px": 8, "walk_speed": 100, "turn_pause_ticks": 5, "respawn_ticks": 50, "contact_damage": 3, "hp": 14, "chase_speed": 150, "xp": 6},
	"tough": {"width_px": 30, "height_px": 20, "walk_speed": 200, "turn_pause_ticks": 7, "respawn_ticks": 70, "contact_damage": 4, "hp": 35, "chase_speed": 250, "xp": 9}},
	"progression": {"level_1_xp": 12},
	"skills": {
	"heavy_strike": {"reach_px": 13, "impact_ticks": 5, "hit_recovery_ticks": 11, "miss_recovery_ticks": 9, "damage": 17, "cooldown_ticks": 90, "mp_cost": 21},
	"sweep": {"reach_px": 33, "impact_ticks": 6, "hit_recovery_ticks": 14, "miss_recovery_ticks": 13, "damage": 5, "cooldown_ticks": 70, "mp_cost": 19}}`

// TestPlayableUsesTuningFromJSON checks that every value the simulation moves
// the player with comes from the tuning JSON.
func TestPlayableUsesTuningFromJSON(t *testing.T) {
	tu, err := tuning.Parse("custom.json", []byte(`{"player": {
		"width_px": 10, "height_px": 30, "walk_speed": 300, "jump_speed": 1000, "gravity": 100,
		"max_hp": 40, "protection_ticks": 9, "knockback_speed": 200, "knockback_ticks": 6,
		"max_mp": 50, "mp_recovery_ticks": 7}, `+customMonsters+`}`))
	if err != nil {
		t.Fatal(err)
	}
	w := New(tu, expedition(t))
	if want := (Body{Width: 10 * Unit, Height: 30 * Unit, WalkSpeed: 300, JumpSpeed: 1000, Gravity: 100,
		MaxHP: 40, Protection: 9, KnockbackSpeed: 200, KnockbackTicks: 6,
		MaxMP: 50, MPRecoveryTicks: 7}); w.Body != want {
		t.Fatalf("body is %+v, want %+v", w.Body, want)
	}

	x := w.Player.X
	w.Step(Command{Move: 1})
	if got := w.Player.X - x; got != 300 {
		t.Errorf("walked %d in a tick, want the tuned 300", got)
	}

	// A jump of speed 1000 under gravity 100 rises for 10 ticks, then falls for
	// 10, so it peaks on tick 10 and lands on tick 21.
	peak, peakTick, landTick := jump(t, New(tu, expedition(t)), 1, 0)
	if peak != 5500 || peakTick != 10 || landTick != 21 {
		t.Errorf("jump peaks at %d on tick %d and lands on tick %d, want 5500, 10, 21", peak, peakTick, landTick)
	}

	w = New(tu, expedition(t))
	for range 1000 {
		w.Step(Command{Move: -1})
	}
	if want := 16*Unit + 5*Unit; w.Player.X != want {
		t.Errorf("stopped at %d at the left wall, want the wall plus half the tuned width, %d", w.Player.X, want)
	}

	// The attack, each monster kind's health, chase, and XP, and the level-1
	// threshold come from the JSON.
	if want := (AttackBody{Reach: 15 * Unit, Impact: 4, HitRecovery: 12, MissRecovery: 10, Damage: 7}); w.Attack != want {
		t.Errorf("attack is %+v, want %+v", w.Attack, want)
	}
	for _, m := range w.Monsters {
		want := [3]int{14, 150, 6}
		if m.Kind() == level.KindTough {
			want = [3]int{35, 250, 9}
		}
		if got := [3]int{m.HP, m.Body.ChaseSpeed, m.Body.XP}; m.Body.MaxHP != want[0] || got != want {
			t.Errorf("monster %d (%s): max HP %d, HP, chase speed, and XP %v; want %v", m.Marker.ID, m.Kind(), m.Body.MaxHP, got, want)
		}
	}
	if w.Progression.Level1XP != 12 {
		t.Errorf("level 1 needs %d XP, want the tuned 12", w.Progression.Level1XP)
	}
	// So do the skills' damage, reach, timing, and cooldown.
	if want := (SkillBodies{
		HeavyStrike: SkillBody{AttackBody{Reach: 13 * Unit, Impact: 5, HitRecovery: 11, MissRecovery: 9, Damage: 17}, 90, 21},
		Sweep:       SkillBody{AttackBody{Reach: 33 * Unit, Impact: 6, HitRecovery: 14, MissRecovery: 13, Damage: 5}, 70, 19},
	}); w.Skills != want {
		t.Errorf("skills are %+v, want %+v", w.Skills, want)
	}
}
