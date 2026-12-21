package replay

import (
	"fmt"
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// The route tests play the expedition the way a player does: every tick is one
// sim.Command, built from what the player sees, on the shipped map with the
// shipped tuning. They never use the debug removal, never award XP, and never
// move the player or a monster except through Step. Each route records its
// commands, so a replay of them from a fresh start can be checked against the
// first play.

// driver plays one world, a tick at a time, and records each tick's command.
type driver struct {
	t *testing.T
	w *sim.World
	// route names the route being played, for failures.
	route string
	// start is the index in cmds of the route's first tick.
	start int
	cmds  []sim.Command
	// toughHits counts the contact hits the tough monster dealt the player,
	// and swings the swings the player started, on this route.
	toughHits int
	swings    []sim.Swing
	// blocked reports that terrain stopped the player's walk on the last
	// tick, so the next walk jumps.
	blocked bool
	// j is the Journal fed from the world every tick, and done counts the
	// ticks on which the spring objective became Completed.
	j    *quest.Journal
	done int
}

// newDriver starts a fresh expedition with the shipped map and tuning.
func newDriver(t *testing.T) *driver {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return &driver{t: t, w: sim.New(tu, m)}
}

// begin starts the route named name from the next tick.
func (d *driver) begin(name string) {
	d.route, d.start, d.toughHits, d.swings = name, len(d.cmds), 0, nil
}

// end checks that the route never lost all the player's health or fell off
// the map: the expedition was fresh when it began, so the counters started
// at 0.
func (d *driver) end() {
	d.t.Helper()
	if d.w.Defeats > 0 || d.w.Respawns > 0 {
		d.failf("the player was defeated %d times and fell %d times", d.w.Defeats, d.w.Respawns)
	}
	// The spring objective completed once on this route, with one progress,
	// and the revisits after it added nothing.
	if d.done != 1 || d.j.Status(quest.SpringID) != quest.Completed || d.j.Progress(quest.SpringID) != 1 {
		d.failf("spring objective completed %d times, status %v, progress %d", d.done, d.j.Status(quest.SpringID), d.j.Progress(quest.SpringID))
	}
	d.done = 0
}

// tick is the route's current tick: how many ticks it has run.
func (d *driver) tick() int { return len(d.cmds) - d.start }

// failf stops the test, naming the route and its failing tick.
func (d *driver) failf(format string, args ...any) {
	d.t.Helper()
	p := d.w.Player.Feet()
	d.t.Fatalf("route %q, tick %d (feet at %d, %d, %d HP): %s", d.route, d.tick(), p.X, p.Y, d.w.Player.HP, fmt.Sprintf(format, args...))
}

// step runs one tick with c and records it.
func (d *driver) step(c sim.Command) {
	d.t.Helper()
	if c.RemoveNearest {
		d.failf("the route uses the debug removal")
	}
	before := d.w.Player.Swing
	x := d.w.Player.X
	d.w.Step(c)
	if d.j == nil {
		d.j = quest.Sample()
		d.j.BeginExpedition()
	}
	was := d.j.Status(quest.SpringID)
	d.j.ObserveExpedition(d.w.SpringReached, d.w.Restarted)
	if was != quest.Completed && d.j.Status(quest.SpringID) == quest.Completed {
		d.done++
	}
	d.blocked = c.Move != 0 && !c.Jump && d.w.Player.Grounded && d.w.Player.X == x
	d.cmds = append(d.cmds, c)
	if i := d.w.HitBy; i >= 0 && d.w.Monsters[i].Kind() == level.KindTough {
		d.toughHits++
	}
	if s := d.w.Player.Swing; s.Active && (!before.Active || s.Tick == 0) {
		d.swings = append(d.swings, s)
	}
	if s := d.w.Player.Swing; s.Resolved && len(d.swings) > 0 && d.swings[len(d.swings)-1].Tick < s.Tick {
		s.Hits = slices.Clone(s.Hits)
		d.swings[len(d.swings)-1] = s
	}
}

// area returns the map's area named name.
func (d *driver) area(name string) level.Area {
	a, ok := d.w.Map.Area(name)
	if !ok {
		d.failf("the map has no %s", name)
	}
	return a
}

// clone copies a world so a look ahead can't change it.
func clone(w *sim.World) *sim.World {
	c := *w
	c.Monsters = slices.Clone(w.Monsters)
	c.KilledAll = slices.Clone(w.KilledAll)
	c.Player.Swing.Hits = slices.Clone(w.Player.Swing.Hits)
	return &c
}

// evadeDist is how close, in pixels, a monster ahead on the player's level
// must come before the walk jumps it.
const evadeDist = 48

// walkCommand is the walk's command for the next tick toward dir: hold the
// direction, jump when terrain stopped the player on the last tick, and,
// when evading, jump a monster that comes within evadeDist ahead.
func walkCommand(w *sim.World, dir int, blocked, evade bool) sim.Command {
	c := sim.Command{Move: dir, Jump: blocked}
	if !evade || !w.Player.Grounded || blocked {
		return c
	}
	p := w.Player
	for i := range w.Monsters {
		m := &w.Monsters[i]
		dx := (m.X - p.X) * dir / sim.Unit
		if !m.Removed && dx > 0 && dx < evadeDist && abs(m.Y-p.Y) <= 40*sim.Unit {
			c.Jump = true
		}
	}
	return c
}

func abs(v int) int { return max(v, -v) }

// walkResult is how a walk ended.
type walkResult struct {
	ok                         bool
	ticks, toughHits           int
	defeats, respawns, attacks int
}

// walk walks w toward the area to until the player stands in it, as
// sim.World.StandsIn says, for at most limit ticks. Each tick's command goes
// to step. It reports how the walk went.
func walk(w *sim.World, to level.Area, evade bool, limit int, step func(sim.Command)) walkResult {
	dir := 1
	if to.Rect.X+to.Rect.W/2 < w.Player.Feet().X {
		dir = -1
	}
	defeats, respawns := w.Defeats, w.Respawns
	r := walkResult{}
	blocked := false
	for r.ticks = 1; r.ticks <= limit; r.ticks++ {
		last := w.Player
		c := walkCommand(w, dir, blocked, evade)
		step(c)
		if i := w.HitBy; i >= 0 && w.Monsters[i].Kind() == level.KindTough {
			r.toughHits++
		}
		r.defeats, r.respawns = w.Defeats-defeats, w.Respawns-respawns
		if r.defeats > 0 || r.respawns > 0 {
			return r
		}
		// Jump when terrain stops a grounded player, and let the button go
		// up on the next tick so the press after it is fresh.
		blocked = !c.Jump && w.Player.Grounded && w.Player.X == last.X
		if w.StandsIn(to) {
			r.ok = true
			return r
		}
	}
	return r
}

// cross walks to the area to, evading the monsters on the way. Before it
// sets out it stands still, a tick at a time, until a look ahead shows that
// setting out now reaches the area without a touch from the tough monster, a
// defeat, or a fall: a player waits for an opening.
func (d *driver) cross(to string, wait int) {
	d.t.Helper()
	a := d.area(to)
	const limit = 30 * sim.TicksPerSecond
	for range wait {
		w := clone(d.w)
		if r := walk(w, a, true, limit, w.Step); r.ok && r.toughHits == 0 {
			r := walk(d.w, a, true, limit, d.step)
			if !r.ok || r.toughHits > 0 {
				d.failf("the walk to the %s didn't replay its look ahead: %+v", to, r)
			}
			return
		}
		d.step(sim.Command{})
	}
	d.failf("found no opening to the %s in %d ticks", to, wait)
}

// walkTo walks to the area to without evading, failing on a defeat or fall.
func (d *driver) walkTo(to string, limit int) {
	d.t.Helper()
	if r := walk(d.w, d.area(to), false, limit, d.step); !r.ok {
		d.failf("didn't reach the %s: %+v", to, r)
	}
}

// walkToX walks until the player stands on the ground with their center
// within a walk's step of the pixel column x, jumping terrain that stops them
// and monsters ahead. Like cross, it first stands still until a look ahead
// shows a walk that no monster touches.
func (d *driver) walkToX(x, limit int) {
	d.t.Helper()
	walkTo := func(w *sim.World, step func(sim.Command)) (ok bool, hits int) {
		blocked, h := false, w.Hits
		for range limit {
			p := w.Player
			dx := x*sim.Unit - p.X
			if p.Grounded && abs(dx) <= w.Body.WalkSpeed {
				return true, w.Hits - h
			}
			dir := 1
			if dx < 0 {
				dir = -1
			}
			c := walkCommand(w, dir, blocked, true)
			step(c)
			blocked = !c.Jump && w.Player.Grounded && w.Player.X == p.X
		}
		return false, w.Hits - h
	}
	for range limit {
		w := clone(d.w)
		if ok, hits := walkTo(w, w.Step); ok && hits == 0 {
			break
		}
		d.step(sim.Command{})
	}
	if ok, _ := walkTo(d.w, d.step); !ok {
		d.failf("didn't reach x %d", x)
	}
}

// walkCommand walks the way of dx, jumping when terrain stopped the last
// tick's walk.
func (d *driver) walkCommand(dx int) sim.Command {
	dir := 1
	if dx < 0 {
		dir = -1
	}
	return sim.Command{Move: dir, Jump: d.blocked}
}

// press presses c's buttons for one tick, then lets them go for one.
func (d *driver) press(c sim.Command) {
	d.step(c)
	d.step(sim.Command{})
}

// The distances, in pixels between centers, the training keeps from its
// target: it swings from between them, and backs off when the target comes
// closer than near.
const (
	trainNear = 26
	trainFar  = 44
)

// train fights the yard's first ordinary monster with the basic attack until
// the player reaches level 1. It steps back when the monster comes too
// close, so its touches stay rare, and waits for its respawn after each
// defeat.
func (d *driver) train(limit int) {
	d.t.Helper()
	// The ordinary monster whose marker is nearest the spawn roams the
	// spawn's side of the yard, so the training never crosses the yard's
	// block.
	spawnX, _ := d.w.SpawnPoint()
	first, best := -1, 0
	for i := range d.w.Monsters {
		m := &d.w.Monsters[i]
		if dd := abs(m.Marker.At.X*sim.Unit - spawnX); m.Kind() == level.KindOrdinary && m.Marker.Area == level.AreaYard && (first < 0 || dd < best) {
			first, best = i, dd
		}
	}
	for range limit {
		if d.w.Progress.Level >= 1 {
			return
		}
		d.step(d.fightCommand(func(m *sim.Monster) bool { return m == &d.w.Monsters[first] }, sim.NoSkill, true))
		if d.w.Defeats > 0 || d.w.Respawns > 0 {
			d.failf("the training lost all the player's health or fell")
		}
	}
	d.failf("didn't reach level 1 in %d ticks", limit)
}

// fightCommand is the next tick's command against the nearest present
// monster that match accepts: walk to its level, then within swinging
// distance, back off when it comes too close, and swing when the swing can
// start and the monster is in its box, if swing allows. The skill sk swings when it is ready,
// and the basic attack otherwise.
func (d *driver) fightCommand(match func(*sim.Monster) bool, sk sim.Skill, swing bool) sim.Command {
	w := d.w
	p := w.Player
	best, bestD := -1, 0
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed || !match(m) {
			continue
		}
		if dd := abs(m.X - p.X); best < 0 || dd < bestD {
			best, bestD = i, dd
		}
	}
	if best < 0 {
		return sim.Command{}
	}
	m := &w.Monsters[best]
	dir := 1
	if m.X < p.X {
		dir = -1
	}
	dist := abs(m.X-p.X) / sim.Unit
	switch {
	case m.Y != p.Y:
		// Get down, or up, to its level first.
		return d.walkCommand(dir)
	case dist < trainNear:
		return d.walkCommand(-dir)
	case dist > trainFar:
		return d.walkCommand(dir)
	}
	if w.AttackPhase() != sim.AttackReady || !swing {
		return sim.Command{}
	}
	if sk != sim.NoSkill && w.SkillReady() && slices.Contains(w.SwingTargets(sk, dir), best) && !d.prevSkill() {
		return sim.Command{Move: dir, Skill: true}
	}
	if slices.Contains(w.SwingTargets(sim.NoSkill, dir), best) {
		return sim.Command{Move: dir, Attack: true}
	}
	return sim.Command{Move: dir}
}

// prevSkill reports whether the last tick held the skill button down.
func (d *driver) prevSkill() bool {
	return len(d.cmds) > 0 && d.cmds[len(d.cmds)-1].Skill
}

// learn opens the skill choice, selects sk, and confirms it, each with a
// press and a release.
func (d *driver) learn(sk sim.Skill) {
	d.t.Helper()
	d.press(sim.Command{Menu: true})
	if !d.w.Choice.Open {
		d.failf("the menu button didn't open the choice")
	}
	if sk == sim.Sweep {
		d.press(sim.Command{Move: 1})
	}
	d.press(sim.Command{Confirm: true})
	if d.w.Choice.Open || d.w.Progress.Skill != sk {
		d.failf("learned %v with the choice open %v, want %v", d.w.Progress.Skill, d.w.Choice.Open, sk)
	}
}

// restart holds the restart button until the expedition restarts, then lets
// it go for a tick. It checks that the hold took exactly sim.RestartHoldTicks
// ticks, that the restart tick left a fresh expedition, and that the tick
// after it runs as a fresh expedition's first.
func (d *driver) restart() {
	d.t.Helper()
	for k := 1; k <= sim.RestartHoldTicks; k++ {
		d.step(sim.Command{Restart: true})
		if d.w.Restarted != (k == sim.RestartHoldTicks) {
			d.failf("restarted %v on the hold's tick %d", d.w.Restarted, k)
		}
	}
	d.fresh()
	d.step(sim.Command{})
	// One tick after the restart, with every button up, the world is the
	// one a fresh expedition reaches on its first such tick, down to the
	// last field.
	want := sim.New(d.w.Tuning(), d.w.Map)
	want.Step(sim.Command{})
	if !reflect.DeepEqual(*d.w, *want) {
		d.failf("the tick after the restart differs from a fresh expedition's first tick")
	}
}

// usedBasicHit reports whether a basic swing of the route hit a monster.
func (d *driver) usedBasicHit() bool {
	for _, s := range d.swings {
		if s.Skill == sim.NoSkill && s.Hit {
			return true
		}
	}
	return false
}

// fresh checks that the world is a fresh expedition: the same as a newly
// built one in everything a run plays with.
func (d *driver) fresh() {
	d.t.Helper()
	want := sim.New(d.w.Tuning(), d.w.Map)
	got := d.w
	type state struct {
		Player                  sim.Player
		Monsters                []sim.Monster
		Progress                sim.Progress
		Choice                  sim.Choice
		Respawns, Hits, Defeats int
		Kills                   int
		SpringReached           bool
		SpringCue               int
		KilledAll               []int
		HitBy, Killed, Earned   int
	}
	s := func(w *sim.World) state {
		return state{Player: w.Player, Monsters: w.Monsters, Progress: w.Progress, Choice: w.Choice,
			Respawns: w.Respawns, Hits: w.Hits, Defeats: w.Defeats, Kills: w.Kills,
			SpringReached: w.SpringReached, SpringCue: w.SpringCue, KilledAll: w.KilledAll,
			HitBy: w.HitBy, Killed: w.Killed, Earned: w.Earned}
	}
	if g, w := s(got), s(want); !reflect.DeepEqual(g, w) {
		d.failf("the restart isn't a fresh expedition:\n got %+v\nwant %+v", g, w)
	}
}

// TestRoutesLevel0EvadeHeavyStrikeAndSweep plays three runs in one session of
// the game, restarting between them with the restart button. Level 0: from
// the yard, evade the tough monster on the pipe without attacking and stand
// in the spring with no skill and no level. Heavy Strike: approach the pipe,
// retreat to the yard, train to level 1 on ordinary monsters, learn Heavy
// Strike, use it on the tough monster, and reach the spring. Sweep: train
// again from a fresh run, learn the sweep, cross, and sweep a group at the
// spring. Both skill runs also hit with the basic attack after learning. The
// whole session then replays from a fresh start with the same commands to
// the same state.
func TestRoutesLevel0EvadeHeavyStrikeAndSweep(t *testing.T) {
	d := newDriver(t)
	spring, yard := d.area(level.AreaSpring), d.area(level.AreaYard)
	tough := -1
	for i := range d.w.Monsters {
		if d.w.Monsters[i].Kind() == level.KindTough {
			tough = i
		}
	}
	if tough < 0 {
		t.Fatal("the map has no tough monster")
	}

	// Level 0: evade the pipe's monster.
	d.begin("level 0")
	if !d.w.StandsIn(yard) {
		d.failf("the expedition doesn't start in the yard")
	}
	d.cross(level.AreaSpring, 30*sim.TicksPerSecond)
	switch m := d.w.Monsters[tough]; {
	case !d.w.StandsIn(spring) || !d.w.SpringReached:
		d.failf("the player doesn't stand in the spring")
	case d.w.Progress != sim.Progress{}:
		d.failf("reached the spring with %+v, want level 0 with nothing", d.w.Progress)
	case len(d.swings) > 0 || d.w.Kills > 0:
		d.failf("the player swung %d times", len(d.swings))
	case d.toughHits > 0:
		d.failf("the tough monster touched the player %d times", d.toughHits)
	case m.Removed || m.HP != m.Body.MaxHP || m.Chasing:
		d.failf("the tough monster isn't alive and untouched: %+v", m)
	}
	d.end()
	t.Logf("level 0: reached the spring on tick %d", d.tick())

	// Heavy Strike: approach, retreat, train, learn, fight, cross.
	d.restart()
	d.begin("Heavy Strike")
	// The pipe's end stops the walk where the yard ends.
	// It stops a few pixels short, so the walk never jumps onto the pipe.
	edge := d.area(level.AreaPipe).Rect.X - d.w.Body.Width/sim.Unit/2 - 4
	spawnX, _ := d.w.SpawnPoint()
	d.walkToX(edge, 20*sim.TicksPerSecond)
	d.walkToX(spawnX/sim.Unit, 20*sim.TicksPerSecond)
	if !d.w.StandsIn(yard) || d.w.Monsters[tough].Chasing {
		d.failf("didn't retreat to the yard")
	}
	d.train(60 * sim.TicksPerSecond)
	if d.w.Monsters[tough].HP != d.w.Monsters[tough].Body.MaxHP {
		d.failf("the training hit the tough monster")
	}
	d.learn(sim.HeavyStrike)
	d.walkToX(edge, 20*sim.TicksPerSecond)
	strikes := 0
	for range 60 * sim.TicksPerSecond {
		if d.w.Monsters[tough].Removed {
			break
		}
		d.step(d.fightTough(tough, edge))
	}
	for _, s := range d.swings {
		if s.Skill == sim.HeavyStrike && slices.ContainsFunc(s.Hits, func(h sim.SwingHit) bool { return h.Target == tough }) {
			strikes++
		}
	}
	if !d.w.Monsters[tough].Removed || strikes == 0 {
		d.failf("Heavy Strike hit the tough monster %d times and it is removed %v; want a defeat with it", strikes, d.w.Monsters[tough].Removed)
	}
	if !d.usedBasicHit() {
		d.failf("the basic attack never hit after learning Heavy Strike")
	}
	d.cross(level.AreaSpring, 30*sim.TicksPerSecond)
	if !d.w.SpringReached || d.w.Progress.Skill != sim.HeavyStrike {
		d.failf("reached the spring %v with %v", d.w.SpringReached, d.w.Progress.Skill)
	}
	d.end()
	t.Logf("Heavy Strike: struck the tough monster %d times and reached the spring on tick %d", strikes, d.tick())

	// Sweep: train, learn, cross, and sweep a group.
	d.restart()
	d.begin("sweep")
	d.train(60 * sim.TicksPerSecond)
	d.learn(sim.Sweep)
	d.cross(level.AreaSpring, 60*sim.TicksPerSecond)
	group := 0
	for range 60 * sim.TicksPerSecond {
		d.step(d.sweepGroup())
		if s := d.w.Player.Swing; s.Skill == sim.Sweep && s.Resolved && len(s.Hits) >= 2 {
			group = len(s.Hits)
			break
		}
		if d.w.Defeats > 0 {
			d.failf("the player was defeated at the spring")
		}
	}
	if group < 2 {
		d.failf("no sweep hit two monsters at once")
	}
	for range 10 * sim.TicksPerSecond {
		if d.usedBasicHit() {
			break
		}
		d.step(d.fightCommand(func(m *sim.Monster) bool { return m.Marker.Area == spring.Name }, sim.NoSkill, true))
	}
	if !d.usedBasicHit() {
		d.failf("the basic attack never hit after learning the sweep")
	}
	d.end()
	t.Logf("sweep: hit %d monsters at once, finished on tick %d", group, d.tick())

	// The same commands from a fresh start give the same session.
	r := newDriver(t)
	for _, c := range d.cmds {
		r.w.Step(c)
	}
	if !reflect.DeepEqual(*r.w, *d.w) {
		t.Errorf("replaying the %d commands from a fresh start ended in another state", len(d.cmds))
	}
}

// fightTough stands at the yard's edge, x, under the pipe's end and strikes
// the tough monster when it walks into reach: Heavy Strike when ready, the
// basic attack otherwise. An ordinary monster in reach gets the basic attack
// first, and a shove away from the edge walks back to it.
func (d *driver) fightTough(tough, x int) sim.Command {
	w := d.w
	p := w.Player
	ordinary := func(m *sim.Monster) bool { return m.Kind() == level.KindOrdinary }
	// An ordinary monster at the edge has nowhere to be fought from but
	// here: swing at it when it comes into reach.
	for _, dir := range []int{1, -1} {
		for _, i := range w.SwingTargets(sim.NoSkill, dir) {
			if ordinary(&w.Monsters[i]) && w.AttackPhase() == sim.AttackReady {
				return sim.Command{Move: dir, Attack: true}
			}
		}
	}
	if dx := x*sim.Unit - p.X; abs(dx) > w.Body.WalkSpeed || !p.Grounded {
		return d.walkCommand(dx)
	}
	if w.AttackPhase() != sim.AttackReady || !slices.Contains(w.SwingTargets(sim.HeavyStrike, 1), tough) {
		return sim.Command{}
	}
	if w.SkillReady() && !d.prevSkill() {
		return sim.Command{Move: 1, Skill: true}
	}
	return sim.Command{Move: 1, Attack: true}
}

// sweepGroup walks toward the spring's monsters and sweeps when two or more
// stand in the sweep's box.
func (d *driver) sweepGroup() sim.Command {
	w := d.w
	for _, dir := range []int{1, -1} {
		if w.SkillReady() && !d.prevSkill() && len(w.SwingTargets(sim.Sweep, dir)) >= 2 {
			return sim.Command{Move: dir, Skill: true}
		}
	}
	return d.fightCommand(func(m *sim.Monster) bool { return m.Marker.Area == level.AreaSpring }, sim.NoSkill, false)
}
