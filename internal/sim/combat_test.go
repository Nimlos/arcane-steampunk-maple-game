package sim

import (
	"fmt"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

func defaultTuning(t *testing.T) tuning.Tuning {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return tu
}

// duelMap is a flat floor 640 pixels wide, top at y 160, with one area over
// all of it and a monster of each kind given, in order, at the x positions
// given, and the walls given as tile columns that stand two tiles tall on the
// floor.
func duelMap(t *testing.T, monsters []level.Monster, walls ...int) *level.Map {
	t.Helper()
	m := gridMap(t, arenaRows...)
	for _, col := range walls {
		for ty := 8; ty <= 9; ty++ {
			m.Solid[ty*m.W+col] = true
		}
	}
	m.Areas = []level.Area{{Name: "arena", Rect: level.Rect{X: 0, Y: 0, W: m.PixelW(), H: m.PixelH()}}}
	for i := range monsters {
		monsters[i].ID = i + 1
		monsters[i].Area = "arena"
		monsters[i].At.Y = 160
	}
	m.Monsters = monsters
	return m
}

// testFail builds a duel's failure for the tests that run one side alone.
func testFail(tick int, cause CombatCause, format string, args ...any) *CombatError {
	return &CombatError{Tick: tick, Cause: cause, Reason: fmt.Sprintf(format, args...)}
}

// TestCombat001PassesOnTheShippedData covers "the level-0 basic attack damages
// both monster types" and "contact with either monster type damages the
// player" on the game's own tuning and map, with the game's own Step.
func TestCombat001PassesOnTheShippedData(t *testing.T) {
	if errs := CheckCombat(defaultTuning(t), expedition(t)); len(errs) != 0 {
		for _, e := range errs {
			t.Error(e)
		}
	}
}

// TestCombat001DuelsUseTheRealDamage checks that each duel's damage is the
// tuned damage from the game's own Step: a basic attack takes attack.damage
// from a monster of each kind, and a touch takes its kind's contact_damage
// from the player.
func TestCombat001DuelsUseTheRealDamage(t *testing.T) {
	tu := defaultTuning(t)
	m := duelMap(t, []level.Monster{{Kind: level.KindOrdinary, At: level.Point{X: 200}}, {Kind: level.KindTough, At: level.Point{X: 450}}})
	for i, kind := range []string{level.KindOrdinary, level.KindTough} {
		w := New(tu, m)
		if !w.standBeside(i, 1) {
			t.Fatalf("%s: the player can't stand beside it", kind)
		}
		if err := w.duelAttack(i, testFail); err != nil {
			t.Fatalf("%s: %v", kind, err)
		}
		if got, want := w.Monsters[i].HP, w.Monsters[i].Body.MaxHP-tu.Attack.Damage; got != want {
			t.Errorf("%s: monster HP %d after the duel's swing, want %d", kind, got, want)
		}
		if w.Progress.Level != 0 {
			t.Errorf("%s: player at level %d, want 0", kind, w.Progress.Level)
		}

		w = New(tu, m)
		w.standBeside(i, -1)
		if err := w.duelTouch(i, -1, testFail); err != nil {
			t.Fatalf("%s: %v", kind, err)
		}
		if got, want := w.Player.HP, w.Body.MaxHP-monsterTuning(tu.Monsters, kind).ContactDamage; got != want {
			t.Errorf("%s: player HP %d after the touch, want %d", kind, got, want)
		}
	}
}

// TestCombat001ReportsKindAndDirection covers "report the monster type and
// damage direction on failure": a map with no tough monster fails both of the
// tough kind's directions, and a walled-in ordinary monster fails both of the
// ordinary kind's, each error naming its kind, direction, and cause.
func TestCombat001ReportsKindAndDirection(t *testing.T) {
	tu := defaultTuning(t)
	// The ordinary monster's center is at x 200, between walls at columns 11
	// and 13, so it stands in the one-tile pocket of column 12.
	m := duelMap(t, []level.Monster{{Kind: level.KindOrdinary, At: level.Point{X: 200}}}, 11, 13)
	errs := CheckCombat(tu, m)
	want := []CombatError{
		{Kind: level.KindOrdinary, Direction: PlayerToMonster, Cause: NoRoom},
		{Kind: level.KindOrdinary, Direction: MonsterToPlayer, Cause: NoRoom},
		{Kind: level.KindTough, Direction: PlayerToMonster, Cause: NoMonster},
		{Kind: level.KindTough, Direction: MonsterToPlayer, Cause: NoMonster},
	}
	if len(errs) != len(want) {
		t.Fatalf("got %d errors %v, want %d", len(errs), errs, len(want))
	}
	for k, e := range errs {
		if e.Kind != want[k].Kind || e.Direction != want[k].Direction || e.Cause != want[k].Cause {
			t.Errorf("error %d is %s monster, %s, cause %d; want %s monster, %s, cause %d",
				k, e.Kind, e.Direction, e.Cause, want[k].Kind, want[k].Direction, want[k].Cause)
		}
	}
	if e := errs[0]; e.Marker.ID != 1 || e.Tried != 1 || e.Tick != 0 {
		t.Errorf("walled-in error names marker %d, tried %d, tick %d; want marker 1, 1 tried, tick 0", e.Marker.ID, e.Tried, e.Tick)
	}
	if e := errs[2]; e.Marker.ID != 0 || e.Reason != "the map has no tough monster" {
		t.Errorf("missing-kind error is %v, want no marker and the reason that the map has none", e)
	}
	// The same input gives the same errors.
	again := CheckCombat(tu, m)
	for k := range errs {
		if *errs[k] != *again[k] {
			t.Errorf("error %d differs between runs: %v and %v", k, errs[k], again[k])
		}
	}
}

// TestCombat001TriesTheOtherSideAndMonster checks that a wall on one side of
// a monster, or a walled-in monster of a kind that has another, doesn't fail
// the check: the duel uses the side and the monster where the player fits.
func TestCombat001TriesTheOtherSideAndMonster(t *testing.T) {
	tu := defaultTuning(t)
	// A wall at column 11, just left of the ordinary monster at x 200.
	m := duelMap(t, []level.Monster{
		{Kind: level.KindOrdinary, At: level.Point{X: 200}},
		{Kind: level.KindTough, At: level.Point{X: 450}},
	}, 11)
	if errs := CheckCombat(tu, m); len(errs) != 0 {
		t.Errorf("a wall on one side: %v, want no errors", errs)
	}
	m = duelMap(t, []level.Monster{
		{Kind: level.KindOrdinary, At: level.Point{X: 200}},
		{Kind: level.KindOrdinary, At: level.Point{X: 350}},
		{Kind: level.KindTough, At: level.Point{X: 500}},
	}, 11, 13)
	if errs := CheckCombat(tu, m); len(errs) != 0 {
		t.Errorf("one of two ordinary monsters walled in: %v, want no errors", errs)
	}
}

// TestCombat001NoDamageNamesTheDirection checks the duels' own failures: an
// attack that takes no health and a touch that takes none each fail with
// the cause NoDamage and a reason that names the kind.
func TestCombat001NoDamageNamesTheDirection(t *testing.T) {
	tu := defaultTuning(t)
	m := duelMap(t, []level.Monster{{Kind: level.KindTough, At: level.Point{X: 300}}})
	w := New(tu, m)
	w.standBeside(0, 1)
	w.Attack.Damage = 0
	err := w.duelAttack(0, testFail)
	if want := "the level-0 basic attack hit the tough monster but took none of its 80 health"; err == nil ||
		err.Cause != NoDamage || err.Tick != tu.Attack.ImpactTicks+1 || err.Reason != want {
		t.Errorf("attack with no damage: %v, want NoDamage on tick %d with %q", err, tu.Attack.ImpactTicks+1, want)
	}

	w = New(tu, m)
	w.standBeside(0, 1)
	w.Monsters[0].Body.ContactDamage = 0
	err = w.duelTouch(0, 1, testFail)
	if want := "the tough monster's touch hit the player but took none of their 100 health"; err == nil ||
		err.Cause != NoDamage || err.Reason != want {
		t.Errorf("touch with no damage: %v, want NoDamage with %q", err, want)
	}
}
