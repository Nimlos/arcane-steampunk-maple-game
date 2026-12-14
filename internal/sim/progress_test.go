package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// fresh is the Progress of a fresh expedition.
var fresh = Progress{}

// level1 is the Progress of a player who just reached level 1 under the
// game's own tuning: XP capped at the threshold and both awards once.
func level1(w *World) Progress {
	return Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: Level1SkillPoints, AttributePoints: Level1AttributePoints}
}

// configuredXP is the XP reward of kind and the level-1 threshold in
// data/tuning.json.
func configuredXP(t *testing.T, kind string) (reward, threshold int) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return monsterTuning(tu.Monsters, kind).XP, tu.Progression.Level1XP
}

// lethal is what a defeat showed: the Progress after the tick before the
// lethal hit, after the lethal tick, and after the tick after it, and the
// world's Earned and LeveledUp on each of those ticks.
type lethal struct {
	before, on, after Progress
	earned            [3]int
	leveled           [3]bool
	killTick          int
}

// stillMonster puts a still monster of kind ahead of the player on the
// right, inside the attack box and not touching them, and returns its index.
func stillMonster(t *testing.T, w *World, kind string) int {
	t.Helper()
	i := addMonster(t, w, kind, w.Player.X)
	m := &w.Monsters[i]
	x := w.Player.X + w.Body.Width/2 + px(8) + m.Body.Width/2
	m.X, m.MinX, m.MaxX = x, x, x
	return i
}

// defeatWithAttacks holds the attack until monster i is defeated, then steps
// one more tick with no input. It fails the test when a tick earns XP before
// the defeat, or when the defeat takes too long.
func defeatWithAttacks(t *testing.T, w *World, i int) lethal {
	t.Helper()
	var l lethal
	prev := w.Progress
	for tick := 1; ; tick++ {
		if tick > 60*TicksPerSecond {
			t.Fatalf("monster %d not defeated", i)
		}
		w.Step(Command{Attack: true})
		if w.Killed == i {
			l.before, l.on, l.killTick = prev, w.Progress, tick
			l.earned[1], l.leveled[1] = w.Earned, w.LeveledUp
			break
		}
		if w.Earned != 0 || w.LeveledUp || w.Progress != prev {
			t.Fatalf("tick %d: a hit that defeated nothing earned %d XP (leveled %v): %+v -> %+v", tick, w.Earned, w.LeveledUp, prev, w.Progress)
		}
		prev = w.Progress
	}
	w.Step(Command{})
	l.after, l.earned[2], l.leveled[2] = w.Progress, w.Earned, w.LeveledUp
	return l
}

func TestFreshExpeditionStartsAtLevel0(t *testing.T) {
	w := newWorld(t)
	if w.Progress != fresh || w.Earned != 0 || w.LeveledUp {
		t.Errorf("a fresh expedition has %+v (earned %d, leveled %v), want level 0, no XP, no points", w.Progress, w.Earned, w.LeveledUp)
	}
	_, threshold := configuredXP(t, level.KindOrdinary)
	if w.Progression.Level1XP != threshold {
		t.Errorf("level 1 needs %d XP, want the tuned %d", w.Progression.Level1XP, threshold)
	}
}

// TestExactThresholdAwardsOnce defeats ordinary monsters, each paying the
// tuned reward, until the XP lands exactly on the threshold: the lethal hit
// that reaches it sets level 1 and adds 1 skill point and 5 attribute points
// on that tick, once.
func TestExactThresholdAwardsOnce(t *testing.T) {
	reward, threshold := configuredXP(t, level.KindOrdinary)
	if threshold%reward != 0 {
		t.Fatalf("threshold %d isn't a whole number of ordinary rewards %d", threshold, reward)
	}
	w := arena(t)
	for n := 1; n <= threshold/reward; n++ {
		l := defeatWithAttacks(t, w, stillMonster(t, w, level.KindOrdinary))
		want := Progress{XP: (n - 1) * reward}
		if l.before != want {
			t.Fatalf("defeat %d: before the lethal hit %+v, want %+v", n, l.before, want)
		}
		want.XP += reward
		if n == threshold/reward {
			want = level1(w)
		}
		if l.on != want || l.after != want {
			t.Fatalf("defeat %d: on the lethal tick %+v, after it %+v; want %+v", n, l.on, l.after, want)
		}
		if l.earned[1] != reward || l.earned[2] != 0 {
			t.Errorf("defeat %d: earned %d on the lethal tick and %d after, want %d and 0", n, l.earned[1], l.earned[2], reward)
		}
		if wantUp := n == threshold/reward; l.leveled[1] != wantUp || l.leveled[2] {
			t.Errorf("defeat %d: leveled up %v on the lethal tick and %v after, want %v and false", n, l.leveled[1], l.leveled[2], wantUp)
		}
	}
}

// TestOvershootAwardsOnce defeats an ordinary monster, then a tough one whose
// reward takes the XP past the threshold: the lethal hit sets level 1 with
// the XP stopped at the threshold, and adds each award once.
func TestOvershootAwardsOnce(t *testing.T) {
	ordinary, threshold := configuredXP(t, level.KindOrdinary)
	tough, _ := configuredXP(t, level.KindTough)
	if ordinary >= threshold || ordinary+tough <= threshold {
		t.Fatalf("rewards %d then %d don't overshoot the threshold %d", ordinary, tough, threshold)
	}
	w := arena(t)
	defeatWithAttacks(t, w, stillMonster(t, w, level.KindOrdinary))
	l := defeatWithAttacks(t, w, stillMonster(t, w, level.KindTough))
	if want := (Progress{XP: ordinary}); l.before != want {
		t.Errorf("before the lethal hit %+v, want %+v", l.before, want)
	}
	if want := level1(w); l.on != want || l.after != want {
		t.Errorf("on the lethal tick %+v, after it %+v; want %+v", l.on, l.after, want)
	}
	if l.earned[1] != threshold-ordinary || !l.leveled[1] || l.earned[2] != 0 || l.leveled[2] {
		t.Errorf("earned %v and leveled %v on the lethal tick and after, want %d then 0, true then false",
			l.earned[1:], l.leveled[1:], threshold-ordinary)
	}
}

// TestEachKindPaysItsReward defeats one monster of each kind from a fresh
// expedition, below the threshold: each pays its configured reward.
func TestEachKindPaysItsReward(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		t.Run(kind, func(t *testing.T) {
			reward, threshold := configuredXP(t, kind)
			if reward >= threshold {
				t.Fatalf("reward %d reaches the threshold %d", reward, threshold)
			}
			w := arena(t)
			i := stillMonster(t, w, kind)
			if w.Monsters[i].Body.XP != reward {
				t.Fatalf("monster pays %d, want the tuned %d", w.Monsters[i].Body.XP, reward)
			}
			l := defeatWithAttacks(t, w, i)
			if want := (Progress{XP: reward}); l.on != want || l.after != want || l.before != fresh {
				t.Errorf("before, on, and after the lethal tick %+v, %+v, %+v; want %+v, then %+v", l.before, l.on, l.after, fresh, want)
			}
		})
	}
}

// TestRemovedMonsterPaysOnceUntilItRespawns defeats an ordinary monster:
// while it is away no tick pays, and defeating it again after its normal
// respawn pays a new reward.
func TestRemovedMonsterPaysOnceUntilItRespawns(t *testing.T) {
	reward, threshold := configuredXP(t, level.KindOrdinary)
	if 2*reward >= threshold {
		t.Fatalf("two rewards of %d reach the threshold %d", reward, threshold)
	}
	w := arena(t)
	i := stillMonster(t, w, level.KindOrdinary)
	m := &w.Monsters[i]
	defeatWithAttacks(t, w, i)
	// Swing through where it stood until it comes back.
	for tick := 1; m.Removed; tick++ {
		if tick > m.Body.RespawnDelay {
			t.Fatal("never respawned")
		}
		w.Step(Command{Attack: true})
		if w.Earned != 0 || w.Progress != (Progress{XP: reward}) {
			t.Fatalf("tick %d while away: earned %d, progress %+v; want %d XP and nothing more", tick, w.Earned, w.Progress, reward)
		}
	}
	if m.Respawns != 1 {
		t.Fatalf("respawned %d times, want 1", m.Respawns)
	}
	for w.Player.Swing.Active {
		w.Step(Command{})
	}
	l := defeatWithAttacks(t, w, i)
	if want := (Progress{XP: 2 * reward}); l.on != want || l.earned[1] != reward {
		t.Errorf("second defeat: %+v, earned %d; want %+v, earned %d", l.on, l.earned[1], want, reward)
	}
}

// TestOnlyDefeatsByAttacksPay checks that a nonlethal hit, a contact hit, a
// debug removal, and a monster's respawn earn no XP.
func TestOnlyDefeatsByAttacksPay(t *testing.T) {
	w := arena(t)
	i := stillMonster(t, w, level.KindTough)
	m := &w.Monsters[i]
	// Nonlethal hits.
	for m.HP == m.Body.MaxHP || w.Player.Swing.Active {
		w.Step(Command{Attack: m.HP == m.Body.MaxHP})
		if w.Earned != 0 || w.Progress != fresh {
			t.Fatalf("a nonlethal hit earned %d: %+v", w.Earned, w.Progress)
		}
	}
	// A contact hit: walk into it.
	for range 60 {
		w.Step(Command{Move: 1})
		if w.Earned != 0 || w.Progress != fresh {
			t.Fatalf("contact earned %d: %+v", w.Earned, w.Progress)
		}
	}
	if w.Hits == 0 {
		t.Fatal("the monster never touched the player")
	}
	// A debug removal, then the monster's respawn.
	w.Step(Command{RemoveNearest: true})
	if !m.Removed || w.Earned != 0 || w.Progress != fresh {
		t.Fatalf("debug removal: removed %v, earned %d, %+v; want removed, nothing earned", m.Removed, w.Earned, w.Progress)
	}
	for range m.Body.RespawnDelay {
		w.Step(Command{})
		if w.Earned != 0 || w.Progress != fresh {
			t.Fatalf("waiting for the respawn earned %d: %+v", w.Earned, w.Progress)
		}
	}
	if m.Removed || m.Respawns != 1 {
		t.Fatal("the removed monster didn't respawn")
	}
}

// TestNoMoreAwardsAtLevel1 reaches level 1, then repeats attacks and defeats
// of both kinds: no further level, XP, or points are awarded, and the basic
// attack still swings and hits.
func TestNoMoreAwardsAtLevel1(t *testing.T) {
	w := arena(t)
	for w.Progress.Level == 0 {
		defeatWithAttacks(t, w, stillMonster(t, w, level.KindOrdinary))
	}
	want := level1(w)
	for _, kind := range []string{level.KindOrdinary, level.KindTough, level.KindOrdinary} {
		l := defeatWithAttacks(t, w, stillMonster(t, w, kind))
		if l.before != want || l.on != want || l.after != want || l.earned[1] != 0 || l.leveled[1] {
			t.Errorf("defeating a %s at level 1: %+v, %+v, %+v, earned %d, leveled %v; want %+v throughout",
				kind, l.before, l.on, l.after, l.earned[1], l.leveled[1], want)
		}
		if !w.Player.Swing.Hit || !w.Player.Swing.Killed {
			t.Errorf("at level 1 the basic attack's swing is %+v, want a defeating hit", w.Player.Swing)
		}
	}
}

// TestFreshExpeditionRestoresInitialState starts a new expedition after
// reaching level 1: it is back at level 0 with nothing.
func TestFreshExpeditionRestoresInitialState(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := arena(t)
	for w.Progress.Level == 0 {
		defeatWithAttacks(t, w, stillMonster(t, w, level.KindOrdinary))
	}
	w = New(tu, w.Map)
	if w.Progress != fresh || w.Earned != 0 || w.LeveledUp {
		t.Errorf("a new expedition after level 1 has %+v, want %+v", w.Progress, fresh)
	}
}

// TestRespawnKeepsProgress sends the player back to the spawn, by a fall and
// by a lethal contact hit, with partial progress and at level 1: they keep
// their XP, level, and points.
func TestRespawnKeepsProgress(t *testing.T) {
	reward, _ := configuredXP(t, level.KindOrdinary)
	for _, tt := range []struct {
		name string
		g    func(w *World) Progress
	}{
		{"partial", func(w *World) Progress { return Progress{XP: reward} }},
		{"level 1", level1},
	} {
		t.Run(tt.name, func(t *testing.T) {
			// A fall off the map.
			w := gridWorld(t,
				"#.......#",
				"#.......#",
				"#.......#",
				"#.S.....#",
				"####....#",
			)
			w.Progress = tt.g(w)
			want := w.Progress
			for tick := 1; tick <= 300 && w.Respawns == 0; tick++ {
				w.Step(Command{Move: 1})
			}
			if w.Respawns != 1 || w.Progress != want {
				t.Errorf("after %d falls progress is %+v, want 1 fall keeping %+v", w.Respawns, w.Progress, want)
			}

			// A lethal contact hit.
			w = arena(t)
			w.Progress = tt.g(w)
			w.Player.HP = 1
			addMonster(t, w, level.KindOrdinary, w.Player.X)
			w.Step(Command{})
			if w.Defeats != 1 || w.Progress != want {
				t.Errorf("after %d defeats progress is %+v, want 1 defeat keeping %+v", w.Defeats, w.Progress, want)
			}
		})
	}
}
