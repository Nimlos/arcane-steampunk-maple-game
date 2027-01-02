package sim

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/level"
)

func TestDeadweightImpactAndRecovery(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := yardWorld(t)
		start := px(320) + Unit/2
		w.Player.X = start
		addMonster(t, w, level.KindOrdinary, start+dir*px(112))
		addMonster(t, w, level.KindOrdinary, start+dir*(px(112)+1))
		addMonster(t, w, level.KindOrdinary, start-dir*px(32))
		var v Vanguard
		v.Step(w, VanguardInput{Move: dir, Skill: Deadweight})
		if v.Action != Deadweight || v.Age != 0 || w.Player.MP != w.Body.MaxMP-14 || v.QuakeReach(w, dir) != 112 {
			t.Fatalf("dir %d: incorrect start, MP %d, %+v", dir, w.Player.MP, v)
		}
		for age := 1; age <= 38; age++ {
			v.Step(w, VanguardInput{Move: -dir, Attack: true})
			if age < 38 && (w.Player.X != start || w.Player.Swing.Active || v.Dir != dir) {
				t.Fatalf("dir %d: lost the plant on tick %d", dir, age)
			}
			want := 30
			if age >= 14 {
				want -= 26
			}
			if w.Monsters[0].HP != want || w.Monsters[1].HP != 30 || w.Monsters[2].HP != 30 {
				t.Fatalf("dir %d tick %d: wrong damage at limit, beyond or behind: %+v", dir, age, w.Monsters)
			}
			if age == 14 {
				if len(v.Events.Hits) != 1 || v.Events.Hits[0].Target != 0 || !w.Monsters[0].Chasing {
					t.Fatalf("dir %d: missing impact or pursuit: %+v", dir, v.Events)
				}
			} else if len(v.Events.Hits) != 0 {
				t.Fatalf("dir %d: stray impact at %d", dir, age)
			}
		}
		if w.Player.X != start-dir*w.Body.WalkSpeed || !w.Player.Swing.Active {
			t.Fatalf("dir %d: still planted on tick 38", dir)
		}
	}
}

func TestDeadweightHeavyHitsNearestFourPerSide(t *testing.T) {
	w := yardWorld(t)
	w.Player.X, w.Player.Protected = px(320), 15 // Protection expires at impact.
	w.Build.Alloc[Strength] = 2
	offsets := []int{-108, 88, -51, -20, 0, -38, 60, 30, -72, 100}
	for _, dx := range offsets {
		addMonster(t, w, level.KindOrdinary, w.Player.X-px(dx))
	}
	v := Vanguard{Weight: BallastTicks}
	v.Step(w, VanguardInput{Move: -1, Skill: Deadweight, Down: true})
	for range 14 {
		v.Step(w, VanguardInput{})
	}
	if v.Weight != 0 || len(v.Events.Hits) != 8 || w.Hits != 0 {
		t.Fatalf("expected one heavy impact before contact, got %+v and %d contacts", v, w.Hits)
	}
	for i, m := range w.Monsters {
		if i == 0 || i == 9 {
			if m.HP != 30 || m.Chasing {
				t.Errorf("fifth shell on side was hit: %+v", m)
			}
			continue
		}
		dir := -1
		if offsets[i] < 0 {
			dir = 1
		}
		if m.HP != 2 || !m.Chasing || m.Stagger == 0 || m.push*dir <= 0 {
			t.Errorf("shell at offset %d should take one scaled hit and recoil outward: %+v", offsets[i], m)
		}
	}
}

func TestDeadweightClipsToContinuousFloor(t *testing.T) {
	for _, tc := range []struct {
		name          string
		x, dir, reach int
	}{
		{"gap right", 688, 1, 47}, // Missing floor at [736,784).
		{"gap left", 832, -1, 48},
		{"wall right", 320, 1, 47}, // Solid at [368,384).
		{"wall left", 432, -1, 48},
	} {
		t.Run(tc.name, func(t *testing.T) {
			w := yardWorld(t)
			w.Map.Solid[9*w.Map.W+23] = true
			w.Player.X = px(tc.x) + Unit/2
			addMonster(t, w, level.KindOrdinary, w.Player.X+tc.dir*px(32))
			addMonster(t, w, level.KindOrdinary, w.Player.X+tc.dir*px(112))
			var v Vanguard
			v.Step(w, VanguardInput{Move: tc.dir, Skill: Deadweight})
			for range 14 {
				v.Step(w, VanguardInput{})
			}
			if got := v.QuakeReach(w, tc.dir); got != tc.reach {
				t.Errorf("visible line reaches %d, want %d", got, tc.reach)
			}
			if len(v.Events.Hits) != 1 || v.Events.Hits[0].Target != 0 {
				t.Errorf("expected only the near shell on this floor: %+v", v.Events)
			}
		})
	}
}

func TestDeadweightStaysOnOneWayShelf(t *testing.T) {
	w := shelfWorld(t) // One-way top from x 224 through 351, floor 48 px below.
	w.place(px(288), px(112))
	addMonster(t, w, level.KindOrdinary, px(256))
	addMonster(t, w, level.KindOrdinary, px(320))
	below := addMonster(t, w, level.KindOrdinary, px(320))
	w.Monsters[below].Y = px(160)
	v := Vanguard{Weight: BallastTicks}
	v.Step(w, VanguardInput{Skill: Deadweight, Down: true})
	for range 14 {
		v.Step(w, VanguardInput{})
	}
	if v.QuakeReach(w, -1) != 64 || v.QuakeReach(w, 1) != 63 {
		t.Fatal("heavy cast should reach both edges of the shelf")
	}
	if len(v.Events.Hits) != 2 || w.Monsters[below].HP != 30 {
		t.Fatalf("expected only the two targets on the shelf: %+v", v.Events)
	}
}

func TestDeadweightNeedsGround(t *testing.T) {
	w := yardWorld(t)
	var v Vanguard
	v.Step(w, VanguardInput{Jump: true})
	v.Step(w, VanguardInput{Skill: Deadweight})
	if v.Events.Denied != VanguardGround || v.Action != 0 || v.Cooldown[Deadweight] != 0 || w.Player.MP != w.Body.MaxMP || v.QuakeReach(w, 1) != 0 {
		t.Fatalf("airborne press: %+v, MP %d", v, w.Player.MP)
	}

	// A planted cast can still be shoved off the ledge during wind-up.
	w = yardWorld(t)
	w.Player.X = px(734)
	addMonster(t, w, level.KindOrdinary, px(702))
	v = Vanguard{}
	v.Step(w, VanguardInput{Move: -1, Skill: Deadweight})
	for range 3 {
		v.Step(w, VanguardInput{})
	}
	v.Step(w, VanguardInput{}, VanguardBlow{Monster: 0, Dir: 1, Range: 48})
	for range 10 {
		v.Step(w, VanguardInput{})
	}
	if v.Age != 14 || w.Player.Grounded || len(v.Events.Hits) != 0 || v.QuakeReach(w, -1) != 0 {
		t.Fatalf("airborne impact: %+v, player %+v", v, w.Player)
	}
}

func TestDeadweightEarnsBothSidesBeforeLethalBlow(t *testing.T) {
	w := yardWorld(t)
	w.Player.X, w.Player.HP = px(320), 1
	for _, dx := range []int{88, -32, 54} {
		i := addMonster(t, w, level.KindOrdinary, w.Player.X+px(dx))
		w.Monsters[i].HP = 26
	}
	other := addMonster(t, w, level.KindOrdinary, w.Player.X+px(128))
	v := Vanguard{Weight: BallastTicks}
	v.Step(w, VanguardInput{Skill: Deadweight, Down: true})
	for range 13 {
		v.Step(w, VanguardInput{})
	}
	v.Step(w, VanguardInput{}, VanguardBlow{Monster: other, Dir: -1, Range: 144})
	if w.Defeats != 1 || w.Kills != 3 || w.Killed != 1 || !slices.Equal(w.KilledAll, []int{1, 2, 0}) {
		t.Fatalf("defeats %d, kills %d, order %v", w.Defeats, w.Kills, w.KilledAll)
	}
	if !w.LeveledUp || w.Earned != 30 || w.Progress.Level != 1 || w.Progress.SkillPoints != 1 || w.Progress.AttributePoints != 5 {
		t.Fatalf("incorrect simultaneous reward: %d XP, %+v", w.Earned, w.Progress)
	}
	v.Step(w, VanguardInput{})
	if w.Earned != 0 || w.LeveledUp || len(w.KilledAll) != 0 || w.Progress.XP != 30 {
		t.Fatal("reward or defeat events persisted after respawn")
	}
}
