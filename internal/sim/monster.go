package sim

import (
	"fmt"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// MonsterBody is a monster kind's size, roaming, and respawn in simulation
// units and ticks, made from the tuning data.
type MonsterBody struct {
	Width, Height int
	// WalkSpeed is how far the monster walks in one tick.
	WalkSpeed int
	// TurnPause is how many ticks the monster stands at each end of its
	// patrol before it walks back. The stop tells the player it will turn.
	TurnPause int
	// RespawnDelay is how many ticks a removed monster stays away.
	RespawnDelay int
	// ContactDamage is how many hit points its touch costs the player.
	ContactDamage int
	// MaxHP is its full health in hit points.
	MaxHP int
	// ChaseSpeed is how far it walks in one tick while it chases the player.
	ChaseSpeed int
	// XP is the experience points the player earns for defeating it with an
	// attack.
	XP int
}

// NewMonsterBody converts a monster kind's tuning to simulation units.
func NewMonsterBody(m tuning.Monster) MonsterBody {
	return MonsterBody{
		Width:        m.WidthPx * Unit,
		Height:       m.HeightPx * Unit,
		WalkSpeed:    m.WalkSpeed,
		TurnPause:    m.TurnPauseTicks,
		RespawnDelay: m.RespawnTicks,

		ContactDamage: m.ContactDamage,
		MaxHP:         m.HP,
		ChaseSpeed:    m.ChaseSpeed,
		XP:            m.XP,
	}
}

// monsterTuning returns the tuning of the monster kind named kind. The map
// loader accepts only the kinds in level.MonsterKinds.
func monsterTuning(t tuning.Monsters, kind string) tuning.Monster {
	switch kind {
	case level.KindOrdinary:
		return t.Ordinary
	case level.KindTough:
		return t.Tough
	}
	panic(fmt.Sprintf("sim: unknown monster kind %q", kind))
}

// Monster is one roaming monster. It walks back and forth along its patrol,
// standing still for a moment at each end, and never falls: its patrol is
// ground it can stand on all the way. An attack that hits it without
// defeating it makes it chase the player, still inside its patrol.
type Monster struct {
	// lastHit breaks distance ties. Zero means untouched since spawning.
	lastHit uint64
	// Marker is the map placement the monster spawns and respawns at.
	Marker level.Monster
	// Body is its kind's size and movement.
	Body MonsterBody
	// MinX and MaxX bound the monster's center on its patrol: the stretch of
	// ground its marker stands on, inside its area, where its body stands on
	// solid tiles with no wall in the way. They are equal when the monster has
	// no room to walk.
	MinX, MaxX int
	// X is the center of the monster, and Y is the bottom of its feet.
	X, Y int
	// Dir is the direction it walks and faces: -1 is left, 1 is right.
	Dir int
	// Pause counts the ticks it still stands at the end of its patrol.
	Pause int
	// Removed reports whether the monster is gone and waiting to respawn.
	Removed bool
	// RespawnIn counts the ticks until a removed monster comes back.
	RespawnIn int
	// Respawns counts the times it came back after a removal.
	Respawns int
	// HP is its health in hit points, from Body.MaxHP down. An attack that
	// takes the last of it defeats and removes the monster.
	HP int
	// Chasing reports whether it chases the player instead of roaming: after
	// stagger ends, until the player's feet leave its
	// area, the player respawns, or it is removed.
	Chasing bool
	// Stagger counts ticks without pursuit or contact damage, including impact.
	Stagger int
	// Signed total push in simulation units and remaining ease-out ticks.
	push, pushTicks int

	startDir int
}

// Kind is the monster's kind, one of level.MonsterKinds.
func (m *Monster) Kind() string { return m.Marker.Kind }

// Bounds returns the monster's body as a rectangle in units: the left and
// top edges, and the right and bottom edges just past the body.
func (m *Monster) Bounds() (left, top, right, bottom int) {
	return m.X - m.Body.Width/2, m.Y - m.Body.Height, m.X + m.Body.Width/2, m.Y
}

// newMonsters places a monster at each of the map's markers, in the map's
// order. Neighbours start walking in opposite directions, so the monsters of
// an area spread out.
func (w *World) newMonsters(t tuning.Monsters) []Monster {
	ms := make([]Monster, len(w.Map.Monsters))
	for i, mk := range w.Map.Monsters {
		m := &ms[i]
		m.Marker = mk
		m.Body = NewMonsterBody(monsterTuning(t, mk.Kind))
		m.MinX, m.MaxX, m.Y = w.patrol(mk, m.Body)
		m.startDir = 1
		if i%2 == 1 {
			m.startDir = -1
		}
		m.spawn()
	}
	return ms
}

// spawn puts the monster at its marker, kept inside its patrol, facing its
// first direction, or away from the end of the patrol it stands at.
func (m *Monster) spawn() {
	m.lastHit = 0
	m.X = max(m.MinX, min(m.Marker.At.X*Unit, m.MaxX))
	m.Dir = m.startDir
	switch {
	case m.MinX == m.MaxX:
	case m.X == m.MinX:
		m.Dir = 1
	case m.X == m.MaxX:
		m.Dir = -1
	}
	m.Pause, m.Removed, m.RespawnIn = 0, false, 0
	m.Stagger, m.push, m.pushTicks = 0, 0, 0
	m.HP, m.Chasing = m.Body.MaxHP, false
}

// patrol finds the stretch of ground a monster of body b at marker mk walks:
// the run of tile columns around the marker whose floor, under its feet, is
// solid and whose rows the body covers are clear, cut to the marker's area. It
// returns the bounds of the monster's center and the height of its feet. A
// marker that isn't on a tile's top edge, or a body that doesn't fit, gives
// no room to walk: the monster stands at its marker.
func (w *World) patrol(mk level.Monster, b MonsterBody) (minX, maxX, y int) {
	t := w.tile()
	x, y := mk.At.X*Unit, mk.At.Y*Unit
	if y%t != 0 {
		return x, x, y
	}
	floor := y / t
	// Rows above the map are open air, so row -1 stands for all of them, as in
	// Overlap. Comparing before subtracting keeps a huge body from wrapping.
	top, bottom := -1, floorDiv(y-1, t)
	if b.Height <= y {
		top = max(top, floorDiv(y-b.Height, t))
	}
	// A column outside the map is wall, so neither loop below runs past it.
	walkable := func(col int) bool {
		return w.solid(col, floor) && !w.solidColumn(col, top, bottom)
	}
	col := floorDiv(x, t)
	if !walkable(col) {
		return x, x, y
	}
	left, right := col, col
	for walkable(left - 1) {
		left--
	}
	for walkable(right + 1) {
		right++
	}
	a, ok := w.Map.Area(mk.Area)
	if !ok {
		return x, x, y
	}
	minX = max(left*t, a.Rect.X*Unit) + b.Width/2
	maxX = min((right+1)*t, (a.Rect.X+a.Rect.W)*Unit) - b.Width/2
	if minX > maxX {
		return x, x, y
	}
	return minX, maxX, y
}

// stepMonsters runs one tick of every monster: a removed one counts down to
// its respawn, a chasing one walks toward the player, and the rest roam. A
// chasing monster whose area no longer holds the player's feet roams again
// from where it stands.
func (w *World) stepMonsters() {
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed {
			m.RespawnIn--
			if m.RespawnIn <= 0 {
				m.spawn()
				m.Respawns++
			}
			continue
		}
		if m.Chasing && !w.feetIn(m.Marker.Area) {
			m.Chasing = false
		}
		if m.Stagger > 0 {
			m.Stagger--
			if m.pushTicks > 0 {
				// Four displacements weighted 7:5:3:1. Patrol bounds keep feet on solid ground.
				dx := m.push * (2*m.pushTicks - 1) / 16
				m.X = max(m.MinX, min(m.X+dx, m.MaxX))
				m.pushTicks--
			}
			if m.Stagger > 0 {
				continue
			}
		}
		if m.Chasing {
			m.chase(w.Player.X)
			continue
		}
		m.roam()
	}
}

// feetIn reports whether the player's feet are in the map's area named name.
func (w *World) feetIn(name string) bool {
	a, ok := w.Map.Area(name)
	return ok && a.Rect.Contains(w.Player.Feet())
}

// chase walks the monster one tick, at its chase speed, toward the point of
// its patrol nearest x, facing the way it walks. It never leaves its patrol.
func (m *Monster) chase(x int) {
	d := max(m.MinX, min(x, m.MaxX)) - m.X
	switch {
	case d < 0:
		m.Dir = -1
	case d > 0:
		m.Dir = 1
	}
	m.X += clamp(d, m.Body.ChaseSpeed)
}

// roam walks the monster one tick toward the end of its patrol it faces. On
// reaching the end it turns around and stands still for its turn pause.
func (m *Monster) roam() {
	if m.Pause > 0 {
		m.Pause--
		return
	}
	if m.MinX == m.MaxX {
		return
	}
	end := m.MaxX
	if m.Dir < 0 {
		end = m.MinX
	}
	if abs(end-m.X) <= m.Body.WalkSpeed {
		m.X, m.Dir, m.Pause = end, -m.Dir, m.Body.TurnPause
		return
	}
	m.X += m.Dir * m.Body.WalkSpeed
}

// RemoveMonster takes the monster at index i in Monsters off the map. It comes
// back at its marker after its kind's respawn delay: on the last of that many
// Steps after this call. It reports false, and changes nothing, when there is
// no such monster or it is already removed. A removal this way never counts
// as a defeat; the game's debug key uses it.
func (w *World) RemoveMonster(i int) bool {
	if i < 0 || i >= len(w.Monsters) || w.Monsters[i].Removed {
		return false
	}
	m := &w.Monsters[i]
	m.Stagger, m.push, m.pushTicks = 0, 0, 0
	m.Removed, m.RespawnIn, m.Chasing = true, m.Body.RespawnDelay, false
	return true
}

// NearestMonster returns the index of the present monster whose center is
// nearest the player's, measured along x and y together. The lower index wins
// a tie. ok is false when every monster is removed.
func (w *World) NearestMonster() (i int, ok bool) {
	px, py := w.Player.X, w.Player.Y-w.Body.Height/2
	best := 0
	for j := range w.Monsters {
		m := &w.Monsters[j]
		if m.Removed {
			continue
		}
		d := abs(m.X-px) + abs(m.Y-m.Body.Height/2-py)
		if !ok || d < best {
			i, best, ok = j, d, true
		}
	}
	return i, ok
}

// stagger keeps the monster targetable while interrupting movement and contact.
// The swing direction stays fixed even if the player turned during wind-up.
func (m *Monster) stagger(dir int, sequence uint64) {
	m.lastHit = sequence
	m.Chasing, m.Pause = true, 0
	m.pushTicks = 4
	m.Stagger, m.push = 12, dir*8*Unit
	if m.Kind() == level.KindTough {
		m.Stagger, m.push = 8, dir*4*Unit
	}
}
