package creatureview

import (
	"bytes"
	"os"
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

const tile = 16

var (
	none   = sim.Command{}
	attack = sim.Command{Attack: true}
)

// arena is a flat floor under one area with the monsters of the given kinds
// at the given x pixels. The player spawns at x=160.
func arena(kinds []string, xs []int) *level.Map {
	const w, h = 90, 21
	m := &level.Map{File: "t", TileSize: tile, W: w, H: h, Solid: make([]bool, w*h), Spawn: level.Point{X: 10 * tile, Y: 16 * tile}}
	for y := 16; y < h; y++ {
		for x := range w {
			m.Solid[y*w+x] = true
		}
	}
	m.Areas = []level.Area{{Name: "a", Rect: level.Rect{X: 0, Y: 0, W: m.PixelW(), H: m.PixelH()}}}
	for i, k := range kinds {
		m.Monsters = append(m.Monsters, level.Monster{ID: i + 1, Kind: k, Area: "a", At: level.Point{X: xs[i], Y: 16 * tile}})
	}
	return m
}

type rig struct {
	t *testing.T
	w *sim.World
	h *Herd
}

func newRig(t *testing.T, kinds []string, xs []int) *rig {
	t.Helper()
	tn, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tn, arena(kinds, xs))
	return &rig{t, w, New(w)}
}

func (r *rig) step(c sim.Command) {
	r.w.Step(c)
	r.h.Observe(r.w)
}

// beside puts monster i a short way in front of the player, facing them, so
// a swing reaches it.
func (r *rig) beside(i int) {
	m := &r.w.Monsters[i]
	m.X = r.w.Player.X + 30*sim.Unit + m.Body.Width/2
	m.Dir = -1
	m.Pause = 0
	r.h.Observe(r.w)
}

func TestSheetsMatchTheApprovedStudies(t *testing.T) {
	for kind, src := range map[string]string{
		level.KindOrdinary: "../../docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.png",
		level.KindTough:    "../../docs/art/studies/glasswater-tough-Dewclaw/dewclaw.png",
	} {
		if _, err := Sheet(kind); err != nil {
			t.Fatal(err)
		}
		want, err := os.ReadFile(src)
		if err != nil {
			t.Fatal(err)
		}
		got := ordinaryPNG
		if kind == level.KindTough {
			got = toughPNG
		}
		if !bytes.Equal(got, want) {
			t.Errorf("%s sheet differs from %s", kind, src)
		}
	}
	if _, err := Sheet("nope"); err == nil {
		t.Error("an unknown kind has no sheet")
	}
}

// TestPatrolAdvancesByDistanceAtWalkAndChaseSpeed: a walking monster changes
// pose every WalkSpeed*2 units; every kind loops its eight poses.
func TestPatrolAdvancesByDistanceAtWalkAndChaseSpeed(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		r := newRig(t, []string{kind}, []int{600})
		m := &r.w.Monsters[0]
		for _, chase := range []bool{false, true} {
			// Let the monster get moving, then watch a stretch.
			m.Pause, m.Stagger, m.Chasing = 1, 0, chase
			if chase {
				m.Pause = 0
				r.w.Player.X = m.X
			}
			m.Dir = 1
			r.step(none) // a standing tick restarts the stride
			r.w.Player.X = m.MaxX
			var seen []int
			var dist, posesAt int
			walked := 0
			for range 120 {
				if m.Pause > 0 || m.X >= m.MaxX-m.Body.ChaseSpeed {
					break
				}
				before := m.X
				r.step(none)
				p := r.h.Pose(0)
				if p.Clip != Patrol {
					t.Fatalf("%s chase=%v: walking plays %v", kind, chase, p.Clip)
				}
				dist += m.X - before
				walked++
				want := dist / (m.Body.WalkSpeed * 2) % 8
				if p.Ticks != want || p.Frame != 16+patrolFirst+want {
					t.Fatalf("%s chase=%v: after %d units pose %d frame %d, want pose %d", kind, chase, dist, p.Ticks, p.Frame, want)
				}
				if len(seen) == 0 || seen[len(seen)-1] != p.Ticks {
					seen = append(seen, p.Ticks)
					posesAt = walked
				}
			}
			if len(seen) < 8 || posesAt < 8 {
				t.Errorf("%s chase=%v: only %v poses seen", kind, chase, seen)
			}
			m.Chasing = false
			m.X, m.Dir = m.MinX, 1
			r.step(none)
		}
	}
}

// TestPatrolTicksPerPose pins the studies' tick counts: ordinary walks 2 ticks
// per pose and 1 chasing, tough 2 and 1.2.
func TestPatrolTicksPerPose(t *testing.T) {
	for _, tc := range []struct {
		kind  string
		speed func(b sim.MonsterBody) int
		loop  float64
	}{
		{level.KindOrdinary, func(b sim.MonsterBody) int { return b.WalkSpeed }, 16},
		{level.KindOrdinary, func(b sim.MonsterBody) int { return b.ChaseSpeed }, 8},
		{level.KindTough, func(b sim.MonsterBody) int { return b.WalkSpeed }, 16},
		{level.KindTough, func(b sim.MonsterBody) int { return b.ChaseSpeed }, 9.6},
	} {
		tn, _ := tuning.Default()
		var m tuning.Monster
		if tc.kind == level.KindOrdinary {
			m = tn.Monsters.Ordinary
		} else {
			m = tn.Monsters.Tough
		}
		b := sim.NewMonsterBody(m)
		got := float64(b.WalkSpeed*2*8) / float64(tc.speed(b))
		if got != tc.loop {
			t.Errorf("%s: loop takes %.1f ticks, want %.1f", tc.kind, got, tc.loop)
		}
	}
}

// TestTurnShownForTheWholePauseInTheNewFacing.
func TestTurnShownForTheWholePauseInTheNewFacing(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		r := newRig(t, []string{kind}, []int{600})
		m := &r.w.Monsters[0]
		for range 3000 {
			r.step(none)
			if m.Pause > 0 {
				break
			}
		}
		if m.Pause == 0 {
			t.Fatalf("%s never turned", kind)
		}
		n := m.Pause
		if n != m.Body.TurnPause {
			t.Fatalf("pause %d, want %d", n, m.Body.TurnPause)
		}
		for i := range n + 1 { // the tick that counts down to zero still stands
			p := r.h.Pose(0)
			base := turnFrame
			if m.Dir > 0 {
				base += 16
			}
			if p.Clip != Turn || p.Frame != base || p.Facing != m.Dir {
				t.Fatalf("%s turn tick %d: %+v, facing %d", kind, i, p, m.Dir)
			}
			r.step(none)
		}
		if p := r.h.Pose(0); p.Clip != Patrol || p.Ticks != 0 {
			t.Fatalf("%s after the pause: %+v, want patrol pose 1", kind, p)
		}
	}
}

// hurtFrames is each kind's hurt frame per tick of its stagger.
func hurtFrames(kind string) []int {
	var fs []int
	for i, d := range hurtTicks[kind] {
		for range d {
			fs = append(fs, hurtFirst+i)
		}
	}
	return fs
}

// TestRecoilThenPursuitAfterConfirmedHit: a hit plays Hurt for exactly the
// stagger, tick by tick, in the facing the monster has, then pursues.
func TestRecoilThenPursuitAfterConfirmedHit(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		r := newRig(t, []string{kind}, []int{600})
		r.beside(0)
		m := &r.w.Monsters[0]
		for range 40 {
			r.step(attack)
			if m.Stagger > 0 {
				break
			}
		}
		want := hurtFrames(kind)
		if m.Stagger != len(want) {
			t.Fatalf("%s stagger %d, hurt clip %d ticks", kind, m.Stagger, len(want))
		}
		for i, f := range want {
			p := r.h.Pose(0)
			if m.Dir > 0 {
				f += 16
			}
			if p.Clip != Hurt || p.Frame != f || p.Ticks != i {
				t.Fatalf("%s hurt tick %d: %+v, want frame %d", kind, i, p, f)
			}
			r.step(none)
		}
		if !m.Chasing {
			t.Fatalf("%s should chase after the hit", kind)
		}
		if p := r.h.Pose(0); p.Clip == Hurt {
			t.Fatalf("%s still hurt after the stagger", kind)
		}
	}
}

// TestDefeatHoldsUntilRespawnThenIdles.
func TestDefeatHoldsUntilRespawnThenIdles(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		r := newRig(t, []string{kind}, []int{600})
		r.beside(0)
		m := &r.w.Monsters[0]
		m.HP = 1
		for range 40 {
			r.step(attack)
			if m.Removed {
				break
			}
		}
		if !m.Removed {
			t.Fatalf("%s not defeated", kind)
		}
		dir := m.Dir
		off := 0
		if dir > 0 {
			off = 16
		}
		for tick := 0; m.Removed; tick++ {
			want := defeatFirst + pickPose(defeatTicks, tick) + off
			if p := r.h.Pose(0); p.Clip != Defeat || p.Frame != want {
				t.Fatalf("%s defeat tick %d: %+v, want frame %d", kind, tick, p, want)
			}
			if tick == 0 && r.h.Pose(0).Frame != defeatFirst+off {
				t.Fatal("defeat starts on its first pose")
			}
			r.step(none)
		}
		if m.Respawns != 1 {
			t.Fatalf("respawns %d", m.Respawns)
		}
		off = 0
		if m.Dir > 0 {
			off = 16
		}
		if p := r.h.Pose(0); p.Clip != Idle || p.Frame != off {
			t.Fatalf("%s respawned as %+v", kind, p)
		}
	}
}

// TestMultipleHitsAndABystander: the monster hit again restarts its recoil, a
// bystander out of reach keeps its health and never shows Hurt, and drawing
// changes no state, contact ticks included, against a world with no view.
func TestMultipleHitsAndABystander(t *testing.T) {
	kinds := []string{level.KindTough, level.KindOrdinary}
	r := newRig(t, kinds, []int{600, 1000})
	plain := newRig(t, kinds, []int{600, 1000})
	r.beside(0)
	plain.beside(0)
	hits, bystanderHP := 0, r.w.Monsters[1].HP
	var contactsView, contactsPlain []int
	for tick := range 400 {
		c := none
		if tick%20 == 0 {
			c = attack
		}
		hp := r.w.Monsters[0].HP
		r.step(c)
		plain.w.Step(c)
		if r.w.Monsters[0].HP < hp {
			hits++
			if p := r.h.Pose(0); p.Clip != Hurt || p.Ticks != 0 {
				t.Fatalf("hit %d starts as %+v", hits, p)
			}
		}
		if p := r.h.Pose(1); p.Clip == Hurt || p.Clip == Defeat {
			t.Fatalf("bystander shows %v", p.Clip)
		}
		if r.w.HitBy >= 0 {
			contactsView = append(contactsView, tick)
		}
		if plain.w.HitBy >= 0 {
			contactsPlain = append(contactsPlain, tick)
		}
		if !reflect.DeepEqual(r.w.Monsters, plain.w.Monsters) || !reflect.DeepEqual(r.w.Player, plain.w.Player) {
			t.Fatalf("tick %d: observing changed the simulation", tick)
		}
	}
	if hits < 2 {
		t.Fatalf("only %d confirmed hits", hits)
	}
	if r.w.Monsters[1].HP != bystanderHP {
		t.Fatal("the bystander lost health")
	}
	if !reflect.DeepEqual(contactsView, contactsPlain) {
		t.Fatalf("contact ticks differ: %v vs %v", contactsView, contactsPlain)
	}
}

// TestContactKeepsTheLocomotionPose: a monster touching the player plays no
// attack gesture; it keeps walking or idling, and the player is hurt.
func TestContactKeepsTheLocomotionPose(t *testing.T) {
	r := newRig(t, []string{level.KindOrdinary}, []int{250})
	for range 600 {
		r.step(sim.Command{Move: 1})
		if r.w.HitBy >= 0 {
			if c := r.h.Pose(0).Clip; c != Patrol && c != Idle && c != Turn {
				t.Fatalf("contact shows %v", c)
			}
			return
		}
	}
	t.Fatal("no contact")
}

func TestApprovedDewclawDrawings(t *testing.T) {
	for _, tc := range []struct {
		kind                              string
		width, blink, turn, patrol, chase int
	}{
		{level.KindOrdinary, 22, 34, 4, -1, 8},
		{level.KindTough, 32, 22, 6, 10, 18},
	} {
		for _, dir := range []int{-1, 1} {
			s := state{kind: tc.kind, pose: Pose{Facing: dir}}
			h := Herd{ms: []state{s}}
			check := func(want int) {
				t.Helper()
				got, ok := h.Drawing(0)
				if want < 0 {
					if ok {
						t.Fatal("ordinary patrol must retain the original strip")
					}
					return
				}
				if dir > 0 {
					want += tc.width
				}
				if !ok || got != want {
					t.Fatalf("%s dir %d: got %d,%v want %d", tc.kind, dir, got, ok, want)
				}
			}
			m := &h.ms[0]
			check(0)
			m.age = tc.blink
			check(1)
			m.pose.Clip = Turn
			m.age = 0
			check(tc.turn)
			m.age = 40
			check(tc.turn + 3)
			m.pose.Clip = Patrol
			check(tc.patrol)
			m.chase = true
			m.pose.Ticks = 7
			check(tc.chase + 7)
			m.pose.Clip = Hurt
			m.pose.Frame = hurtFirst
			check(tc.width - 6)
			m.pose.Clip = Defeat
			m.pose.Frame = defeatFirst + 2
			check(tc.width - 1)
		}
	}
}
