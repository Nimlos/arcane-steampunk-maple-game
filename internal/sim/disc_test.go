//go:build combatstudy

package sim

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/level"
)

func TestDiscPasses(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := arena(t)
		w.Player.X, w.Player.Facing = px(320), dir
		near := addMonster(t, w, level.KindOrdinary, w.Player.X+dir*px(64))
		tip := addMonster(t, w, level.KindOrdinary, w.Player.X+dir*(px(178)-1))
		edge := addMonster(t, w, level.KindOrdinary, w.Player.X+dir*px(178))
		var d Disc
		for tick := 0; tick <= 49; tick++ {
			// A second tap in flight and holding from just before the catch
			// must both leave this a single throw.
			d.Step(w, Command{Skill: tick == 0 || tick == 21 || tick >= 47, Attack: tick == 0})
			if d.Started != (tick == 0) || d.Released != (tick == 8) || d.Turned != (tick == 28) ||
				d.Caught != (tick == 48) || d.Flying != (tick >= 8 && tick < 48) ||
				d.Returning != (tick > 28 && tick <= 48) || d.Ready(w) != (tick >= 48) {
				t.Fatalf("dir %d tick %d disagrees with flight timing, got %+v", dir, tick, d)
			}
			if s := w.Player.Swing; s.Skill != Sweep || s.Resolved != (tick >= 8) || s.Hit || len(s.Hits) != 0 {
				t.Fatalf("tick %d produced a melee result during the throw, got %+v", tick, s)
			}
			if w.Progress.Skill != NoSkill || w.Player.MP != 80-6+tick/15 {
				t.Fatalf("tick %d learned %v, mana %d", tick, w.Progress.Skill, w.Player.MP)
			}
			switch tick {
			case 8:
				if d.X != w.Player.X+dir*px(20) || d.Y != w.Player.Y-px(29) {
					t.Fatal("disc did not leave the palm")
				}
			case 28:
				if d.X != w.Player.X+dir*px(160) || d.Y != w.Player.Y-px(16) {
					t.Fatal("disc did not reach the turn")
				}
			}
			switch tick {
			case 12, 28, 38:
				target, hp, push := near, 22, dir
				if tick == 28 {
					target = tip
				} else if tick == 38 {
					hp, push = 10, -dir
				}
				m := w.Monsters[target]
				if len(d.Hits) != 1 || d.Hits[0].Target != target || d.Hits[0].HP != hp ||
					m.HP != hp || m.push != push*px(8) || !m.Chasing || m.Stagger != 12 {
					t.Fatalf("tick %d got hits %+v, monster %+v", tick, d.Hits, m)
				}
			default:
				if len(d.Hits) != 0 {
					t.Fatalf("unexpected impacts on tick %d, got %+v", tick, d.Hits)
				}
			}
		}
		if w.Monsters[edge].HP != 30 || w.Monsters[tip].HP != 22 {
			t.Fatal("turn struck a touching edge or hit a target twice in one pass")
		}
		d.Step(w, Command{})
		d.Step(w, Command{Skill: true})
		if !d.Started {
			t.Fatal("fresh press after catch did not throw again")
		}
	}
}

func TestDiscReturnFollowsJump(t *testing.T) {
	for _, jump := range []bool{false, true} {
		w := arena(t)
		low := addMonster(t, w, level.KindOrdinary, w.Player.X+px(64))
		high := addMonster(t, w, level.KindOrdinary, w.Player.X+px(64))
		w.Monsters[high].Y -= px(48)
		var d Disc
		type hit struct{ tick, target int }
		var hits []hit
		for tick := range 49 {
			d.Step(w, Command{Skill: tick == 0, Jump: jump && tick == 28})
			for _, h := range d.Hits {
				hits = append(hits, hit{tick, h.Target})
			}
		}
		want := []hit{{12, low}, {38, low}}
		if jump {
			want[1] = hit{39, high}
		}
		if !slices.Equal(hits, want) || !d.Caught || d.X != w.Player.X || d.Y != w.Player.Y-px(16) {
			t.Fatalf("jump %v got targets %v, want %v and a catch at the current height, disc %+v", jump, hits, want, d)
		}
	}
}

func TestDiscTurnAway(t *testing.T) {
	w := arena(t)
	w.Player.X = px(320)
	var d Disc
	for tick := range 69 {
		move := 1
		if tick == 0 {
			move = -1
		}
		d.Step(w, Command{Skill: tick == 0 || tick == 68, Move: move})
		if tick == 8 && (d.Dir != -1 || d.X != w.Player.X-px(20)) {
			t.Fatal("turning in wind-up redirected the throw")
		}
		if tick == 28 && (d.Dir != -1 || d.X != px(177)+Unit/2) {
			t.Fatal("running away dragged the outbound disc")
		}
		if tick == 67 && (!d.Caught || d.X != w.Player.X || d.Dir != 1 || !d.Ready(w)) {
			t.Fatal("failed to catch up with the retreating player")
		}
	}
	if !d.Started {
		t.Fatal("missed the first fresh press after catching")
	}
}

func TestDiscCrossing(t *testing.T) {
	// Jump over the creature behind the player after release. The return
	// crosses it on the way to the new landing spot.
	w := arena(t)
	w.Player.X = px(320)
	front := addMonster(t, w, level.KindOrdinary, w.Player.X+px(64))
	rear := addMonster(t, w, level.KindTough, w.Player.X-px(60))
	var d Disc
	for tick := range 68 {
		move := 0
		if tick >= 9 {
			move = -1
		}
		d.Step(w, Command{Skill: tick == 0, Move: move, Jump: tick == 9})
		if tick == 53 && (len(d.Hits) != 1 || d.Hits[0].Target != rear || !d.Returning) {
			t.Fatalf("missed the rear target on the return, got %+v", d)
		}
	}
	if w.Hits != 0 || !d.Caught || w.Monsters[front].HP != 22 || w.Monsters[rear].HP != 68 {
		t.Fatalf("expected a clean crossing and one hit per target, got %+v, %+v", d, w.Monsters)
	}
}

func TestDiscAndBasicKillTogether(t *testing.T) {
	w := arena(t)
	near := addMonster(t, w, level.KindOrdinary, w.Player.X+px(34))
	high := addMonster(t, w, level.KindOrdinary, w.Player.X+px(136))
	w.Monsters[high].Y -= px(16)
	far := addMonster(t, w, level.KindOrdinary, w.Player.X+px(135))
	w.Monsters[near].HP, w.Monsters[far].HP, w.Monsters[high].HP = 18, 20, 20
	var d Disc
	for tick := range 30 {
		d.Step(w, Command{Skill: tick == 0, Attack: tick == 21})
	}
	s := w.Player.Swing
	if !s.Killed || s.Target != near || s.Skill != NoSkill ||
		len(d.Hits) != 2 || !d.Hits[0].Killed || !d.Hits[1].Killed || !d.Returning ||
		!slices.Equal(w.KilledAll, []int{near, far, high}) || w.Kills != 3 || w.Earned != 30 || !w.LeveledUp {
		t.Fatalf("unexpected simultaneous attacks, swing %+v, disc %+v, kills %v, progress %+v", s, d, w.KilledAll, w.Progress)
	}
	d.Step(w, Command{})
	if w.Earned != 0 || len(d.Hits) != 0 || w.Killed >= 0 {
		t.Fatal("kills repeated")
	}
}

func TestDiscSolidWalls(t *testing.T) {
	for _, col := range []int{7, 10} {
		w := New(defaultTuning(t), duelMap(t, nil, col))
		behind := addMonster(t, w, level.KindOrdinary, px(16*col+26))
		var d Disc
		var turned, caught bool
		for tick := range 30 {
			d.Step(w, Command{Skill: tick == 0})
			if d.X+DiscRadius > px(16*col) || w.Monsters[behind].HP != 30 {
				t.Fatalf("crossed wall %d on tick %d", col, tick)
			}
			turned = turned || d.Turned && d.Blocked
			caught = caught || d.Caught
		}
		if !turned || !caught {
			t.Fatalf("wall %d did not turn the throw back to the player", col)
		}
	}

	// Pass under a lintel, then jump on the return to draw the disc into it.
	w := arena(t)
	w.Map.Solid[7*w.Map.W+8] = true
	behind := addMonster(t, w, level.KindOrdinary, px(110))
	w.Monsters[behind].Y -= px(48)
	var d Disc
	for tick := range 50 {
		d.Step(w, Command{Skill: tick == 0, Jump: tick == 28})
		if d.Blocked {
			if !d.Returning || d.Flying || d.Caught || d.X-DiscRadius < px(144) || !d.Ready(w) || w.Monsters[behind].HP != 30 {
				t.Fatalf("blocked return got %+v", d)
			}
			return
		}
	}
	t.Fatal("return passed through solid terrain")
}

func TestDiscManaAndFreshPress(t *testing.T) {
	w := arena(t)
	var d Disc
	w.Player.MP, w.Player.ManaTicks = d.Cost(w)-1, w.Body.MPRecoveryTicks-2
	if d.Affordable(w) || d.Ready(w) {
		t.Fatal("short by one MP")
	}
	d.Step(w, Command{Skill: true})
	if d.Started || !d.Ready(w) {
		t.Fatal("only a fresh press on the recovery tick should succeed")
	}
	d.Step(w, Command{Skill: true})
	if d.Started || w.Player.MP != d.Cost(w) {
		t.Fatal("held press spent mana")
	}
	d.Step(w, Command{})
	d.Step(w, Command{Skill: true})
	if !d.Started || w.Player.MP != 0 {
		t.Fatal("exact cost did not start a throw")
	}
}

func TestDiscInterrupts(t *testing.T) {
	for _, reason := range []string{"restart", "fall", "defeat"} {
		w := arena(t)
		addMonster(t, w, level.KindOrdinary, w.Player.X+px(64))
		addMonster(t, w, level.KindOrdinary, px(400))
		var d Disc
		for tick := range 11 {
			d.Step(w, Command{Skill: tick == 0})
		}
		switch reason {
		case "restart":
			w.RestartHeld = RestartHoldTicks - 1
		case "fall":
			w.Player.Y = w.Map.PixelH()*Unit + w.Body.Height
		case "defeat":
			w.Player.HP = 1
			w.Monsters[1].X, w.Monsters[1].Pause = w.Player.X, 2
		}
		for tick := range 40 {
			d.Step(w, Command{Restart: reason == "restart" && tick == 0})
			if d.Flying || d.Caught || d.Turned || len(d.Hits) != 0 {
				t.Fatalf("stale disc after %s, got %+v", reason, d)
			}
		}
	}
}

func TestDiscImpactBeforeLethalContact(t *testing.T) {
	w := arena(t)
	w.Player.HP = 1
	near := addMonster(t, w, level.KindOrdinary, w.Player.X+px(64))
	other := addMonster(t, w, level.KindOrdinary, px(400))
	var d Disc
	for tick := range 12 {
		d.Step(w, Command{Skill: tick == 0})
	}
	w.Monsters[other].X, w.Monsters[other].Pause = w.Player.X, 2
	d.Step(w, Command{})
	if w.Defeats != 1 || d.Flying || len(d.Hits) != 1 || d.Hits[0].Target != near || d.Dir != 1 {
		t.Fatal("lethal contact should cancel flight after the confirmed hit")
	}
	d.Step(w, Command{})
	if len(d.Hits) != 0 {
		t.Fatal("contact replayed an old hit")
	}
}
