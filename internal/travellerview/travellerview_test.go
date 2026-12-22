package travellerview

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

const tile = 16

var (
	right = sim.Command{Move: 1}
	left  = sim.Command{Move: -1}
	jump  = sim.Command{Jump: true}
	none  = sim.Command{}
)

func atlas(t *testing.T) *travellerframes.Atlas {
	t.Helper()
	a, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	return a
}

func tune(t *testing.T) tuning.Tuning {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return tu
}

// mapOf builds a 60x21-tile map with the given solid tiles, spawning at tile
// column 10 standing on row 16.
func mapOf(solid func(x, y int) bool) *level.Map {
	const w, h = 60, 21
	m := &level.Map{File: "t", TileSize: tile, W: w, H: h, Solid: make([]bool, w*h), Spawn: level.Point{X: 10 * tile, Y: 16 * tile}}
	for y := range h {
		for x := range w {
			m.Solid[y*w+x] = solid(x, y)
		}
	}
	return m
}

func floor(x, y int) bool { return y >= 16 }

type rig struct {
	t *testing.T
	w *sim.World
	a *Anim
}

func newRig(t *testing.T, m *level.Map) *rig {
	w := sim.New(tune(t), m)
	return &rig{t, w, New(atlas(t), w)}
}

func (r *rig) step(c sim.Command, n int) {
	for range n {
		r.w.Step(c)
		r.a.Observe(r.w, c)
	}
}

func (r *rig) frameIs(tag string, ticks int) {
	r.t.Helper()
	tg, _ := atlas(r.t).Tag(tag)
	want, _ := atlas(r.t).Pose(tg, ticks)
	if r.a.Frame() != want {
		r.t.Fatalf("frame %d, want %s tick %d = %d (state %v)", r.a.Frame(), tag, ticks, want, r.a.State())
	}
}

func TestBothFacings(t *testing.T) {
	r := newRig(t, mapOf(floor))
	if r.a.Facing() != 1 {
		t.Fatal("new traveller faces right")
	}
	r.step(left, 10)
	if r.a.Facing() != -1 || r.a.State() != Run {
		t.Fatalf("left: facing %d state %v", r.a.Facing(), r.a.State())
	}
	r.step(none, 5)
	if r.a.Facing() != -1 || r.a.State() != Idle {
		t.Fatalf("stopped: facing %d state %v", r.a.Facing(), r.a.State())
	}
	r.step(right, 10)
	if r.a.Facing() != 1 || r.a.State() != Run {
		t.Fatalf("right: facing %d state %v", r.a.Facing(), r.a.State())
	}
}

func TestWallStopSettlesToIdle(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return floor(x, y) || (x == 20 && y < 16) }))
	r.step(right, 80)
	x := r.w.Player.X
	r.step(right, 3)
	if r.w.Player.X != x {
		t.Fatal("the player should be against the wall")
	}
	if r.a.State() != Idle {
		t.Fatalf("pushing into a wall plays %v, want Idle", r.a.State())
	}
	if r.a.Facing() != 1 {
		t.Fatal("facing stays toward the wall")
	}
}

func TestLedgeDropStartsInFall(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return (y >= 16 && x < 16) || y >= 19 }))
	for range 60 {
		r.step(right, 1)
		if !r.w.Player.Grounded {
			break
		}
	}
	if r.w.Player.Grounded {
		t.Fatal("never left the ledge")
	}
	if r.a.State() != Fall {
		t.Fatalf("ledge drop plays %v, want Fall", r.a.State())
	}
	r.frameIs("Fall", 0)
	for !r.w.Player.Grounded {
		if s := r.a.State(); s == Jump || s == Land {
			t.Fatalf("airborne drop plays %v", s)
		}
		r.step(right, 1)
	}
	if r.a.State() != Land {
		t.Fatalf("first grounded tick plays %v, want Land", r.a.State())
	}
}

func TestJumpStartsOnInputTick(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(none, 5)
	r.step(jump, 1)
	if r.w.Player.Grounded || r.a.State() != Jump {
		t.Fatalf("grounded %v state %v on the input tick", r.w.Player.Grounded, r.a.State())
	}
	r.frameIs("StartJump", 0)
	r.step(jump, 1)
	if sj, _ := atlas(r.t).Tag("StartJump"); r.a.Frame() != sj.First+1 {
		t.Fatalf("frame %d, want the second StartJump pose", r.a.Frame())
	}
}

// TestAnticipationWithoutDelayedJump: the simulation lifts the traveller on
// the input tick, facing either way and standing or moving, and the three
// StartJump poses play one tick each over the first rising ticks, then Jump.
func TestAnticipationWithoutDelayedJump(t *testing.T) {
	for _, dir := range []int{1, -1, 0} {
		r := newRig(t, mapOf(floor))
		r.step(sim.Command{Move: dir}, 5)
		y := r.w.Player.Y
		c := sim.Command{Move: dir, Jump: true}
		r.step(c, 1)
		if r.w.Player.Y >= y || r.w.Player.VY >= 0 {
			t.Fatalf("dir %d: no lift on the input tick", dir)
		}
		sj, _ := atlas(t).Tag("StartJump")
		jp, _ := atlas(t).Tag("Jump")
		if dir != 0 && r.a.Facing() != dir {
			t.Fatalf("dir %d: facing %d", dir, r.a.Facing())
		}
		for i := range 3 {
			if r.a.State() != Jump || r.a.Frame() != sj.First+i {
				t.Fatalf("dir %d tick %d: frame %d state %v, want StartJump pose %d", dir, i, r.a.Frame(), r.a.State(), i)
			}
			if r.w.Player.Y >= y {
				t.Fatalf("dir %d tick %d: the traveller sank", dir, i)
			}
			y = r.w.Player.Y
			r.step(c, 1)
		}
		if f := r.a.Frame(); f != jp.First {
			t.Fatalf("dir %d: frame %d after the anticipation, want Jump pose 1 (%d)", dir, f, jp.First)
		}
	}
}

func TestJumpArcPlaysJumpThenFallThenLand(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(jump, 1)
	var seq []State
	for range 80 {
		r.step(none, 1)
		if len(seq) == 0 || seq[len(seq)-1] != r.a.State() {
			seq = append(seq, r.a.State())
		}
		if r.w.Player.Grounded && r.a.State() == Land {
			break
		}
	}
	if want := []State{Jump, Fall, Land}; !reflect.DeepEqual(seq, want) {
		t.Fatalf("states %v, want %v", seq, want)
	}
}

func TestCeilingContactNeverLands(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return floor(x, y) || y <= 11 }))
	r.step(jump, 1)
	for !r.w.Player.Grounded {
		if r.a.State() == Land {
			t.Fatal("airborne Land")
		}
		r.step(none, 1)
	}
	if r.a.State() != Land {
		t.Fatalf("landing plays %v", r.a.State())
	}
	// The head did hit: the arc was cut short of the full 72 px.
}

func TestInterruptedLanding(t *testing.T) {
	land := func() *rig {
		r := newRig(t, mapOf(floor))
		r.step(jump, 1)
		for !r.w.Player.Grounded {
			r.step(none, 1)
		}
		r.step(none, 1)
		if r.a.State() != Land {
			t.Fatalf("recovery plays %v", r.a.State())
		}
		return r
	}
	// Left alone, Land ends before its long final hold.
	r := land()
	r.step(none, 30)
	if r.a.State() != Idle {
		t.Fatalf("after recovery %v", r.a.State())
	}
	// Movement interrupts it on that tick.
	r = land()
	r.step(right, 1)
	if r.a.State() != Run {
		t.Fatalf("movement during Land plays %v", r.a.State())
	}
	// So does a jump, on its input tick.
	r = land()
	r.step(jump, 1)
	if r.a.State() != Jump {
		t.Fatalf("jump during Land plays %v", r.a.State())
	}
}

func TestLandingShowsEvenWhileHoldingForward(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(sim.Command{Move: 1, Jump: true}, 1)
	for !r.w.Player.Grounded {
		r.step(right, 1)
	}
	if r.a.State() != Land {
		t.Fatalf("landing tick plays %v", r.a.State())
	}
}

func TestConsecutiveJumps(t *testing.T) {
	r := newRig(t, mapOf(floor))
	for i := range 3 {
		r.step(none, 1) // the button must go up to jump again
		r.step(jump, 1)
		if r.a.State() != Jump {
			t.Fatalf("jump %d plays %v", i, r.a.State())
		}
		r.frameIs("StartJump", 0)
		for !r.w.Player.Grounded {
			r.step(none, 1)
		}
	}
}

func TestRestartClearsStaleState(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(left, 20)
	r.step(sim.Command{Jump: true, Move: -1}, 1)
	hold := sim.Command{Restart: true}
	r.step(hold, sim.RestartHoldTicks-1)
	if r.w.Restarted {
		t.Fatal("restarted early")
	}
	r.step(hold, 1)
	if !r.w.Restarted {
		t.Fatal("did not restart")
	}
	if r.a.State() != Idle || r.a.Facing() != 1 || r.a.phase != 0 || r.a.ticks != 0 {
		t.Fatalf("stale state %v facing %d phase %d ticks %d", r.a.State(), r.a.Facing(), r.a.phase, r.a.ticks)
	}
	r.frameIs("Idle", 0)
}

func TestRespawnClearsStaleState(t *testing.T) {
	r := newRig(t, mapOf(func(x, y int) bool { return y >= 16 && x < 14 }))
	for i := 0; r.w.Respawns == 0; i++ {
		if i > 400 {
			t.Fatal("never fell off")
		}
		r.step(right, 1)
	}
	if r.a.State() != Idle || r.a.Facing() != 1 || r.a.phase != 0 {
		t.Fatalf("after respawn: %v facing %d phase %d", r.a.State(), r.a.Facing(), r.a.phase)
	}
	// The jump from the fall is not carried over: standing still stays Idle.
	r.step(none, 3)
	if r.a.State() != Idle {
		t.Fatalf("still %v", r.a.State())
	}
}

func TestStrideMatchesDisplacement(t *testing.T) {
	a := atlas(t)
	run, _ := a.Tag("Run")
	r := newRig(t, mapOf(floor))
	start := r.w.Player.X
	// 9 ticks at 640 units is 22.5 px: 187.5 ms of the 72 px, 600 ms run.
	r.step(right, 9)
	px := r.w.Player.X - start
	if px != 9*r.w.Body.WalkSpeed {
		t.Fatalf("travelled %d units", px)
	}
	if r.a.State() != Run {
		t.Fatalf("state %v", r.a.State())
	}
	ms60 := px * 600 * travellerframes.TicksPerMs / (72 * sim.Unit)
	want, _ := a.PoseAt(run, ms60)
	if r.a.Frame() != want {
		t.Fatalf("frame %d, want %d", r.a.Frame(), want)
	}
	// A whole stride of 72 px returns the loop to the same pose.
	r2 := newRig(t, mapOf(floor))
	r2.w.Body.WalkSpeed = 72 * sim.Unit / 36 // 2 px a tick: 36 ticks per stride
	r2.step(right, 1)
	f0 := r2.a.Frame()
	r2.step(right, 36)
	if r2.a.State() != Walk && r2.a.State() != Run {
		t.Fatalf("state %v", r2.a.State())
	}
	if r2.a.Frame() != f0 {
		t.Fatalf("a whole stride changed the pose %d -> %d", f0, r2.a.Frame())
	}
}

func TestSlowTravelWalksAtItsOwnStride(t *testing.T) {
	a := atlas(t)
	walk, _ := a.Tag("Walk")
	r := newRig(t, mapOf(floor))
	r.w.Body.WalkSpeed = 256 // 1 px a tick: below RunMin
	r.step(right, 36)        // one 36 px Walk stride
	if r.a.State() != Walk {
		t.Fatalf("state %v", r.a.State())
	}
	want, _ := a.PoseAt(walk, 0)
	if r.a.Frame() != want {
		t.Fatalf("a whole walk stride ends on %d, want %d", r.a.Frame(), want)
	}
	r.step(right, 18)
	half, _ := a.PoseAt(walk, 420*travellerframes.TicksPerMs)
	if r.a.Frame() != half {
		t.Fatalf("half a stride is frame %d, want %d", r.a.Frame(), half)
	}
}

func TestRedrawingATickKeepsThePose(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(right, 7)
	f, s, d := r.a.Frame(), r.a.State(), r.a.Facing()
	for range 5 {
		if r.a.Frame() != f || r.a.State() != s || r.a.Facing() != d {
			t.Fatal("reading the pose changed it")
		}
	}
}

func TestKnockbackIsNotStride(t *testing.T) {
	r := newRig(t, mapOf(floor))
	r.step(none, 3)
	r.w.Player.Knockback, r.w.Player.KnockbackDir = 5, 1
	r.a.prevKnock = 5
	r.step(none, 2)
	if r.a.State() != Idle || r.a.phase != 0 {
		t.Fatalf("a shove played %v", r.a.State())
	}
}

// A script of commands that jumps, turns, stops and attacks, long enough to
// cross each room.
func script() []sim.Command {
	var cs []sim.Command
	seed := uint32(7)
	next := func() uint32 { seed = seed*1664525 + 1013904223; return seed >> 16 }
	for len(cs) < 6000 {
		c := sim.Command{Move: int(next()%3) - 1, Jump: next()%5 == 0, Attack: next()%7 == 0}
		if len(cs) > 2500 {
			c.Move = 1
		}
		for range int(next()%20) + 1 {
			cs = append(cs, c)
		}
	}
	return cs
}

func TestBothViewsPlayTheSameGameInAllThreeRooms(t *testing.T) {
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	cs := script()
	for room := range playtest.Count {
		plain := playtest.New(tune(t), m)
		shown := playtest.New(tune(t), m)
		plain.Current, shown.Current = room, room
		an := New(atlas(t), shown.World())
		for i, c := range cs {
			plain.Step(c)
			shown.Step(c)
			an.Observe(shown.World(), c)
			p, s := plain.World().Player, shown.World().Player
			if p.X != s.X || p.Y != s.Y || p.VY != s.VY || p.Grounded != s.Grounded || p.HP != s.HP ||
				plain.World().Respawns != shown.World().Respawns || plain.World().Defeats != shown.World().Defeats {
				t.Fatalf("room %d tick %d diverged: %+v vs %+v", room, i, p, s)
			}
		}
		if !reflect.DeepEqual(plain.World().Player, shown.World().Player) {
			t.Fatalf("room %d final players differ", room)
		}
	}
}

func TestStrideHalf(t *testing.T) {
	r := newRig(t, mapOf(floor))
	if r.a.StrideHalf() != -1 {
		t.Fatal("idle footfall")
	}
	r.w.Body.WalkSpeed = 2 * sim.Unit
	for i := 1; i <= 36; i++ {
		r.step(right, 1)
		if half := r.a.StrideHalf(); half != (i/18)%2 {
			t.Fatalf("step %d foot %d", i, half)
		}
	}
	// Reverse after 24 pixels. Spring reflects the stride and wraps
	// to the other foot during the six turn samples.
	r.step(right, 12)
	for tick := range 6 {
		r.step(left, 1)
		body := r.a.Body(Spring)
		phase := (body.Cells[0] - springTurn) % runStridePx
		if got := r.a.StrideHalf(); got != phase/(runStridePx/2) {
			t.Fatalf("turn tick %d: foot %d at Spring phase %d", tick, got, phase)
		}
	}
	r.step(jump, 1)
	if r.a.StrideHalf() != -1 {
		t.Fatal("airborne footfall")
	}
}
