package sim

import "slices"

// GrenadeTuning uses pixels for distances and updates for durations.
type GrenadeTuning struct {
	Cost, Cooldown, Range, Flight, Fuse  int
	Radius, Damage, Recovery, Pull, Hold int
}

// Grenade holds a fixed landing point, independent of the player's later
// movement. Only the flight or the fuse can be active at any one time.
type Grenade struct {
	X, Y, FromX, FromY     int
	Flight, Fuse, Cooldown int
	// Events last one update. A grounded drop throws and arms together.
	Thrown, Armed, Burst, Blocked bool
	Hits                          []SwingHit

	landingFuse int
	pullTicks   int
	sequence    uint64
	slides      []grenadeSlide
}

type grenadeSlide struct {
	target, endX int
}

func (g *Grenade) tick() {
	g.Thrown, g.Armed, g.Burst, g.Blocked, g.Hits = false, false, false, false, nil
	g.Cooldown = max(0, g.Cooldown-1)
	switch {
	case g.Flight > 0:
		g.Flight--
		if g.Flight == 0 {
			g.Armed, g.Fuse = true, g.landingFuse
		}
	case g.Fuse > 0:
		g.Fuse--
		g.Burst = g.Fuse == 0
	}
}

// Position returns the pod's foot anchor in simulation units. A lob
// keeps its original arc over the line from release to landing. An
// airborne drop accelerates straight down from the same release height.
func (g *Grenade) Position(total int) (x, y int) {
	if g.Flight == 0 {
		return g.X, g.Y
	}
	i := total - g.Flight
	if g.FromX == g.X {
		start := g.FromY - 14*Unit
		return g.X, start + (g.Y-start)*i*i/(total*total)
	}
	lift := 14*g.Flight/total + 120*i*g.Flight/(total*total)
	return g.FromX + (g.X-g.FromX)*i/total, g.FromY + (g.Y-g.FromY)*i/total - lift*Unit
}

// Aim at the first floor or one-way shelf at or below the thrower's
// feet in the landing column. Check the same path the player sees,
// just above the pod's feet so the landing tile itself stays legal.
func (g Grenade) airLanding(w *World, flight int) (int, bool) {
	tile := w.tile()
	col := floorDiv(g.X, tile)
	if col < 0 || col >= w.Map.W {
		return 0, false
	}
	for row := max(0, (g.FromY+tile-1)/tile); row < w.Map.H; row++ {
		if !w.rowBlocks(row, col, col, true) {
			continue
		}
		g.Y, g.Flight = row*tile, flight
		x, y := g.Position(flight)
		for g.Flight > 0 {
			g.Flight--
			nextX, nextY := g.Position(flight)
			if !snapClear(w, x, y-1, nextX, nextY-1) {
				return 0, false
			}
			x, y = nextX, nextY
		}
		return g.Y, true
	}
	return 0, false
}

// A free second press can collapse the field on its landing tick. An
// expiring fuse already owns the burst even if a press arrives with it.
func (g *Grenade) cast(w *World, t GrenadeTuning, drop bool) bool {
	if g.Fuse > 0 {
		g.Fuse, g.Burst = 0, true
		return true
	}
	p := &w.Player
	if g.Burst || g.Flight > 0 || g.Cooldown > 0 || p.MP < t.Cost {
		return false
	}
	x := p.X
	if !drop {
		x += p.Facing * t.Range * Unit
	}
	next := Grenade{X: x, Y: p.Y, FromX: p.X, FromY: p.Y, Cooldown: t.Cooldown, Thrown: true}
	if !p.Grounded {
		y, ok := next.airLanding(w, t.Flight)
		if !ok {
			g.Blocked = true
			return false
		}
		next.Y = y
	} else if !clearFloor(w, p.X, x, p.Y) {
		return false
	}
	p.MP -= t.Cost
	*g = next
	if drop && p.Grounded {
		g.Armed, g.Fuse = true, t.Fuse
	} else {
		g.Flight, g.landingFuse = t.Flight, t.Fuse
	}
	return true
}

// Resolve before the claw aims. Damage and rewards happen only on collapse.
// Later hits take over the victim's motion, as does a fresh respawn.
func (g *Grenade) resolve(w *World, t GrenadeTuning) (xp int) {
	if g.Burst {
		targets := floorTargets(w, g.X, g.Y, t.Radius*Unit, 4)
		if len(targets) > 0 {
			g.Hits, xp = w.damageTargets(targets, 0, t.Damage)
			g.gather(w, t, targets)
		}
	}
	if g.pullTicks > 0 {
		for _, slide := range g.slides {
			m := &w.Monsters[slide.target]
			if !m.Removed && m.lastHit == g.sequence {
				m.X += (slide.endX - m.X) / g.pullTicks
			}
		}
		g.pullTicks--
	}
	return xp
}

// Pack survivors in their existing left-to-right order with the same four
// pixels of air as spaceMonsters. Patrol bounds already exclude walls and
// ledges. A practice target with no patrol width stays planted.
func (g *Grenade) gather(w *World, t GrenadeTuning, targets []int) {
	live := slices.DeleteFunc(targets, func(i int) bool { return w.Monsters[i].Removed })
	slices.SortStableFunc(live, func(i, j int) int { return w.Monsters[i].X - w.Monsters[j].X })
	const gap = 4 * Unit
	width := -gap
	for _, i := range live {
		width += w.Monsters[i].Body.Width + gap
	}

	g.sequence, g.pullTicks = w.hitSequence, t.Pull
	left := g.X - width/2
	for _, i := range live {
		m := &w.Monsters[i]
		m.push, m.pushTicks, m.Stagger = 0, 0, t.Hold
		x := max(m.MinX, min(left+m.Body.Width/2, m.MaxX))
		g.slides = append(g.slides, grenadeSlide{i, x})
		left += m.Body.Width + gap
	}
}
