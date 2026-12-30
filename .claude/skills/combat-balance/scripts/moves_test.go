//go:build combatstudy

package main

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	study "arcanesteampunk/spikes/02-combat"
)

func TestIdeal(t *testing.T) {
	b := sim.SkillBody{AttackBody: sim.AttackBody{Damage: 10, Impact: 8, HitRecovery: 24}}
	for _, tc := range []struct{ hp, n, tick int }{{1, 1, 8}, {10, 1, 8}, {11, 2, 32}, {30, 3, 56}, {31, 4, 80}} {
		if n, tick := ideal(tc.hp, b); n != tc.n || tick != tc.tick {
			t.Errorf("%d HP: %d hits, tick %d", tc.hp, n, tick)
		}
	}
}

func TestStudy(t *testing.T) {
	cfg, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	ground, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	play := func(c tuning.Tuning, room study.Setup, sk sim.Skill, str, every int) outcome {
		t.Helper()
		r, err := round(c, ground, room, sk, build{strength: str})
		if err != nil {
			t.Fatal(err)
		}
		return replay(r, pattern{move: sk}, every)
	}
	// Keep these fixtures tied to the worked examples. Revisit them deliberately
	// if the game retunes these moves or the study places its targets differently.
	h := play(cfg, study.Duel, sim.HeavyStrike, 0, 24)
	if h.firstKO != 80 || h.stop != "clear" || h.casts != 4 || h.paidToKO != 32 || h.mp != 53 || h.early != 0 || h.dry != 0 {
		t.Errorf("duel %+v", h)
	}
	early := play(cfg, study.Duel, sim.HeavyStrike, 0, 21)
	if early.early == 0 || early.dry != 0 || early.firstKO <= h.firstKO {
		t.Errorf("cadence %+v", early)
	}
	low := cfg
	low.Player.MaxMP = cfg.Skills.HeavyStrike.MPCost
	exhausted := play(low, study.Duel, sim.HeavyStrike, 0, 24)
	if exhausted.early != 0 || exhausted.dry == 0 || exhausted.firstKO != -1 || exhausted.paidToKO != -1 {
		t.Errorf("mana %+v", exhausted)
	}
	basic := play(cfg, study.Lineup, sim.NoSkill, 0, 24)
	palm := play(cfg, study.Lineup, sim.Sweep, 0, 24)
	if basic.firstTargets != 1 || basic.mp != cfg.Player.MaxMP || palm.firstTargets != 3 || palm.kills != 3 || palm.firstKO != 56 || palm.misses == 0 {
		t.Errorf("basic %+v, palm %+v", basic, palm)
	}
	for _, strength := range []int{4, 5} {
		got := play(cfg, study.Lineup, sim.Sweep, strength, 24)
		if got.firstKO != map[int]int{4: 56, 5: 32}[strength] {
			t.Errorf("strength %d: %+v", strength, got)
		}
	}
	fast := cfg
	fast.Monsters.Ordinary.RespawnTicks = 1
	if got := play(fast, study.Lineup, sim.Sweep, 0, 24); got.stop != "respawn due" || got.end != got.firstKO {
		t.Errorf("respawn %+v", got)
	}
}

func TestHeavyOpener(t *testing.T) {
	cfg, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	ground, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	ring, err := loanRing()
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		hp      int
		gear    sim.Gear
		firstKO int
	}{
		{30, sim.Gear{}, 32}, {31, sim.Gear{}, 56}, {31, ring, 32},
	} {
		cfg.Monsters.Ordinary.HP = tc.hp
		r, err := round(cfg, ground, study.Lineup, sim.HeavyStrike, build{gear: tc.gear})
		if err != nil {
			t.Fatal(err)
		}
		got := replay(r, pattern{move: sim.HeavyStrike, once: true}, 24)
		if got.firstKO != tc.firstKO || got.paidToKO != cfg.Skills.HeavyStrike.MPCost {
			t.Errorf("opener %+v: %+v", tc, got)
		}
	}
}
