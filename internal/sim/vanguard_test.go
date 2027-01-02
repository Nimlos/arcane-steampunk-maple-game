package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

func ballastYard(t *testing.T, offsets ...int) *World {
	t.Helper()
	kinds := make([]string, len(offsets))
	for i := range kinds {
		kinds[i] = level.KindOrdinary
	}
	w := yardWorld(t, kinds...)
	w.Player.X = 400 * Unit
	w.Player.MP = 30
	for i, dx := range offsets {
		m := &w.Monsters[i]
		m.X = w.Player.X + dx*Unit
		m.Pause = 3000
	}
	return w
}

func TestBallastGuardWindow(t *testing.T) {
	for _, tt := range []struct {
		at                 int
		hold, block, catch bool
	}{
		{0, false, true, true}, {13, false, true, true}, {14, false, false, false},
		{14, true, true, false}, {59, true, true, false}, {60, true, false, false},
	} {
		w := ballastYard(t, 38)
		v := Vanguard{}
		for j := 0; j < tt.at; j++ {
			v.Step(w, VanguardInput{Guard: tt.hold || j == 0})
		}
		v.Step(w, VanguardInput{Guard: tt.hold || tt.at == 0}, VanguardBlow{Monster: 0, Dir: -1, Range: 36})
		if (v.Events.Blocked > 0) != tt.block || v.Events.Caught != tt.catch || (v.Weight > 0) != tt.catch || (w.Hits == 0) != tt.block || (v.Events.Refunded == 2) != tt.catch {
			t.Fatalf("tick %d, held=%t, guard %d, events %+v, hits %d", tt.at, tt.hold, v.Guard, v.Events, w.Hits)
		}
		if w.Monsters[0].Chasing {
			t.Fatal("block woke roaming shell")
		}
	}
}

func TestEqualPressureRefund(t *testing.T) {
	for _, tt := range []struct {
		mp, manaTicks int
		opening       bool
		refund, wait  int
	}{
		{60, 0, false, 0, 0},
		{59, 14, false, 0, 0}, // natural recovery fills the bar before the catch
		{59, 0, false, 1, 240},
		{58, 0, false, 2, 240},
		{45, 0, false, 2, 240},
		{58, 0, true, 0, 0},
	} {
		w := ballastYard(t, 35)
		w.Body.MaxMP, w.Player.MP, w.Player.ManaTicks = 60, tt.mp, tt.manaTicks
		v := Vanguard{Opening: tt.opening}
		want := w.mpNextTick() + tt.refund
		v.Step(w, VanguardInput{Guard: true}, VanguardBlow{Monster: 0, Dir: -1, Range: 38})
		if !v.Events.Caught || v.Weight != BallastTicks || v.Events.Refunded != tt.refund || w.Player.MP != want || v.RefundWait != tt.wait {
			t.Errorf("%+v: events %+v, weight %d, MP %d, wait %d", tt, v.Events, v.Weight, w.Player.MP, v.RefundWait)
		}
	}
}

func TestEqualPressureAfterFullCatch(t *testing.T) {
	w := ballastYard(t, 35)
	w.Body.MaxMP, w.Player.MP = 60, 60
	v := Vanguard{}
	blow := VanguardBlow{Monster: 0, Dir: -1, Range: 80}
	v.Step(w, VanguardInput{Guard: true}, blow)
	// Spend the stored weight facing away so the same shell can strike again.
	v.Step(w, VanguardInput{Skill: KeelCut, Down: true, Move: -1})
	if !v.Heavy || v.Weight != 0 || w.Player.MP != 56 {
		t.Fatal("catch at full MP did not supply the counter")
	}
	for range v.Recovery - 1 {
		v.Step(w, VanguardInput{})
	}
	v.Step(w, VanguardInput{Guard: true, Move: 1}, blow)
	if !v.Events.Caught || v.Events.Refunded != 2 || w.Player.MP != 60 || v.RefundWait != 240 {
		t.Fatalf("next catch: events %+v, MP %d, wait %d", v.Events, w.Player.MP, v.RefundWait)
	}
}

func TestEqualPressureCooldown(t *testing.T) {
	for _, tick := range []int{239, 240, 241} {
		w := ballastYard(t, 35)
		v := Vanguard{}
		blow := VanguardBlow{Monster: 0, Dir: -1, Range: 80}
		v.Step(w, VanguardInput{Guard: true}, blow)
		for range tick - 1 {
			v.Step(w, VanguardInput{})
		}
		want, wait := 2, 240
		if tick < 240 {
			want, wait = 0, 1
		}
		mp := w.mpNextTick()
		v.Step(w, VanguardInput{Guard: true}, blow)
		if !v.Events.Caught || v.Weight != BallastTicks || v.Events.Refunded != want || w.Player.MP != mp+want || v.RefundWait != wait {
			t.Errorf("tick %d: events %+v, MP %d, wait %d", tick, v.Events, w.Player.MP, v.RefundWait)
		}
	}
}

func TestBallastFacingAndOneBlow(t *testing.T) {
	w := ballastYard(t, 38, -42)
	v := Vanguard{}
	v.Step(w, VanguardInput{Guard: true}, VanguardBlow{Monster: 0, Dir: -1, Range: 38}, VanguardBlow{Monster: 1, Dir: 1, Range: 42})
	if !v.Events.Caught || v.Events.Blocked != 1 || w.HitBy != 1 || w.Player.HP != 90 {
		t.Fatal("guard must not protect the back")
	}
	for range 65 {
		v.Step(w, VanguardInput{Guard: true})
	}
	if v.Guard != 0 {
		t.Fatal("held guard rearmed")
	}
	w = ballastYard(t, -41)
	v = Vanguard{}
	v.Step(w, VanguardInput{Guard: true, Move: -1}, VanguardBlow{Monster: 0, Dir: 1, Range: 41})
	if !v.Events.Caught || w.Player.Facing != -1 || w.Player.X != 400*Unit {
		t.Fatal("turn and brace must face left before the hit")
	}
}

func TestGuardCanInterruptOnlyFreeSwing(t *testing.T) {
	for _, action := range []VanguardMove{0, KeelCut, LiftStep, Breakwater, Deadweight} {
		w := ballastYard(t, 38)
		v := Vanguard{}
		v.Step(w, VanguardInput{Attack: action == 0, Skill: action})
		v.Step(w, VanguardInput{Guard: true, Attack: true}, VanguardBlow{Monster: 0, Dir: -1, Range: 30})
		if action == 0 {
			if !v.Events.Caught || w.Player.Swing.Active || w.Hits != 0 {
				t.Fatal("fresh guard lost to held free swing")
			}
		} else if v.Action != action || v.Events.Denied != VanguardBusy || v.Events.Caught {
			t.Fatalf("cancelled paid action %d", action)
		}
	}
}

func TestStoredCounterBeatsHeldAttackOnlyWhenAccepted(t *testing.T) {
	w := ballastYard(t, 38)
	v := Vanguard{}
	held := VanguardInput{Attack: true}
	v.Step(w, held)
	v.Step(w, VanguardInput{Attack: true, Guard: true}, VanguardBlow{Monster: 0, Dir: -1, Range: 32})
	v.Step(w, held)
	if !w.Player.Swing.Active || v.Weight == 0 {
		t.Fatal("missing automatic swing after catch")
	}
	counter := VanguardInput{Attack: true, Down: true, Skill: KeelCut}
	w.Player.MP = 0
	v.Step(w, counter)
	if v.Events.Denied != VanguardMana || !w.Player.Swing.Active || v.Weight == 0 {
		t.Fatal("failed spend cancelled a swing or lost the catch")
	}
	v.Step(w, held)
	w.Player.MP = 8
	v.Step(w, counter)
	if w.Player.Swing.Active || !v.Heavy || v.Action != KeelCut || v.Weight != 0 || w.Player.MP != 4 {
		t.Fatal("held free swing swallowed a valid counter")
	}
}

func TestHeavyClawCommitment(t *testing.T) {
	for _, tc := range []struct {
		kind     string
		hp       int
		skill    VanguardMove
		takesHit bool
	}{
		{level.KindOrdinary, 30, 0, false},
		{level.KindTough, 80, 0, true},
		{level.KindTough, 80, KeelCut, false},
		{level.KindTough, 10, 0, false},
	} {
		w := yardWorld(t, tc.kind)
		m := &w.Monsters[0]
		w.Player.X = 400 * Unit
		m.X, m.Pause, m.HP = 438*Unit, 200, tc.hp
		v := Vanguard{}
		for i := 0; i <= 8; i++ {
			in := VanguardInput{}
			if i == 0 {
				in.Skill, in.Attack = tc.skill, tc.skill == 0
			}
			v.Step(w, in, VanguardBlow{Monster: 0, Dir: -1, Range: 38, Until: 8 - i})
			if i < 8 && w.Hits != 0 {
				t.Fatal("warning caused damage")
			}
		}
		if (w.Hits == 1) != tc.takesHit || m.HP >= tc.hp || (m.Removed != (tc.hp == 10)) {
			t.Fatalf("%+v damage %d, hp %d", tc, w.MaxHP()-w.Player.HP, m.HP)
		}
	}
}

func TestBallastRefreshAndVent(t *testing.T) {
	w := ballastYard(t, 35)
	v := Vanguard{}
	for i := 0; i <= 200; i++ {
		if i == 0 || i == 20 {
			v.Step(w, VanguardInput{Guard: true}, VanguardBlow{Monster: 0, Dir: -1, Range: 80})
			if !v.Events.Caught || v.Weight != BallastTicks || (v.Events.Refunded > 0) != (i == 0) {
				t.Fatalf("catch %d %+v", i, v)
			}
		} else {
			v.Step(w, VanguardInput{})
			if v.Events.Vented != (i == 200) {
				t.Fatalf("expiry at %d, weight %d", i, v.Weight)
			}
		}
	}
	v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
	if v.Events.Vented || v.Events.Denied != VanguardEmpty || v.Action != 0 {
		t.Fatal("expiry repeated or stale heavy cast")
	}
}

func TestKeelPaidOnceAndPinned(t *testing.T) {
	w := ballastYard(t, 34, 61)
	start := w.Player.X
	v := Vanguard{Weight: 120}
	for i := 0; i <= 32; i++ {
		v.Step(w, VanguardInput{Skill: KeelCut, Down: true, Move: 1, Jump: i > 0})
		hits := map[int]int{8: 2, 18: 1}[i]
		if len(v.Events.Hits) != hits {
			t.Fatalf("tick %d got %+v", i, v.Events.Hits)
		}
		if v.Weight != 0 || w.Player.MP != 26+(i+1)/15 {
			t.Fatalf("weight or mana at %d, %d %d", i, v.Weight, w.Player.MP)
		}
		if i < 32 && (w.Player.X != start || !w.Player.Grounded) {
			t.Fatalf("heavy moved at %d", i)
		}
	}
	if v.Action != 0 || w.Kills != 1 || w.Monsters[1].HP != 15 || w.Progress.XP != 10 || !w.Player.Grounded || w.Player.X == start {
		t.Fatalf("after recovery: %+v, kills %d, player %+v", v, w.Kills, w.Player)
	}
}

func TestKeelReturnCannotJumpTargets(t *testing.T) {
	for _, dx := range []int{32, 70, 74} {
		w := ballastYard(t, dx)
		v := Vanguard{Weight: 180}
		for i := 0; i <= 18; i++ {
			v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
			if i == 8 && (len(v.Events.Hits) > 0) != (dx < 74) {
				t.Fatal("wrong leading edge")
			}
			if i == 8 && dx == 74 {
				w.Monsters[0].X = w.Player.X + 40*Unit
			}
		}
		if (len(v.Events.Hits) > 0) != (dx == 32) {
			t.Errorf("wrong second hit at %d", dx)
		}
	}
	w := ballastYard(t, 28, 54)
	w.Monsters[0].HP = 10
	v := Vanguard{Weight: 100}
	for range 19 {
		v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
	}
	if w.Kills != 1 || w.Monsters[1].HP != 15 {
		t.Fatal("return transferred to another target")
	}
}

func TestBallastOnlyOnAcceptedGroundCast(t *testing.T) {
	w := ballastYard(t)
	w.Player.MP = 3
	v := Vanguard{Weight: 100}
	v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
	if v.Weight != 99 || w.Player.MP != 3 || v.Events.Denied != VanguardMana {
		t.Fatal("rejected skill spent resources")
	}
	w.Player.MP = 40
	v.Step(w, VanguardInput{})
	v.Step(w, VanguardInput{Jump: true, Skill: KeelCut, Move: 1})
	if w.Player.Grounded || v.Heavy || v.Weight != 97 || w.Player.MP != 36 || w.Player.X <= 400*Unit {
		t.Fatal("ordinary aerial cut should stay mobile and save catch")
	}
	for range 23 {
		v.Step(w, VanguardInput{})
	}
	v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
	if v.Events.Denied != VanguardGround || v.Weight == 0 {
		t.Fatal("airborne rejection consumed a catch")
	}
	for !w.Player.Grounded {
		v.Step(w, VanguardInput{})
	}
	w.Player.MP = 4
	v.Step(w, VanguardInput{Skill: KeelCut, Down: true})
	if !v.Heavy || v.Weight != 0 || w.Player.MP > 1 {
		t.Fatal("valid grounded whiff should pay")
	}
}

func TestFeatherEdgeTurnOnMovingBasic(t *testing.T) {
	for _, tt := range []struct {
		opening, move, hit bool
		ready              int
	}{
		{false, true, true, 19}, {true, true, true, 24}, {false, false, true, 24}, {false, true, false, 21},
	} {
		dx := 50
		if !tt.hit {
			dx = 110
		}
		w := ballastYard(t, dx)
		v := Vanguard{Opening: tt.opening, Weight: 160}
		count := 0
		for i := 0; i <= tt.ready; i++ {
			in := VanguardInput{Attack: true}
			if tt.move {
				in.Move = 1
			}
			if i >= 10 {
				in.Move = -1
			}
			v.Step(w, in)
			if v.Events.Feathered {
				count++
			}
			if i > 0 && (w.Player.Swing.Tick == 0) != (i == tt.ready) {
				t.Fatalf("%+v fresh swing on tick %d", tt, i)
			}
		}
		if (count == 1) != (tt.ready == 19) || v.Weight == 0 {
			t.Fatalf("%+v events %d, weight %d", tt, count, v.Weight)
		}
	}
}

func TestBreakwaterFrontCapacity(t *testing.T) {
	for _, heavy := range []bool{false, true} {
		w := ballastYard(t, 38, 78)
		v := Vanguard{Weight: 80}
		v.Step(w, VanguardInput{Skill: Breakwater, Down: heavy}, VanguardBlow{Monster: 0, Dir: -1, Range: 45}, VanguardBlow{Monster: 1, Dir: -1, Range: 82})
		if v.Slab != 0 || (v.Events.Blocked == 2) != heavy || (w.Hits == 0) != heavy || w.Player.MP != 22 || (v.Weight == 0) != heavy || v.Events.Caught {
			t.Fatalf("heavy=%v events=%+v hp=%d", heavy, v.Events, w.Player.HP)
		}
	}
	w := ballastYard(t, -40)
	v := Vanguard{}
	v.Step(w, VanguardInput{Skill: Breakwater})
	v.Step(w, VanguardInput{Move: -1}, VanguardBlow{Monster: 0, Dir: 1, Range: 42})
	if w.Hits != 1 || v.Slab != 1 {
		t.Fatal("turning carried the ward around")
	}
	for range 119 {
		v.Step(w, VanguardInput{})
	}
	if v.Slab != 0 || v.Cooldown[Breakwater] != 420 {
		t.Fatal("ward expiry changed cooldown")
	}
}
