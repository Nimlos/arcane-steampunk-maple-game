package sim

// Rank I tuning for the Machinist trial, in updates and simulation units.
const (
	snapCloseTicks = 3
	snapThrowTicks = 12
	snapGuard      = 10
	glassExtension = 6
	glassPush      = 24 * Unit
	SnapRecovery   = 19
	snapCloseCost  = 3
	snapThrowCost  = 5
	snapClosePct   = 130
	snapThrowPct   = 165
	snapNear       = 48 * Unit
	snapFar        = 144 * Unit
	snapHalfWidth  = 24 * Unit
	snapHalfHeight = 8 * Unit
)

// SnapClosure records the gap once on the update it closes, even for a miss.
type SnapClosure struct {
	X, Y int
	Hits []SwingHit
}

// SnapTrial belongs to the Machinist trial. World.Step never equips it.
// Age counts updates from the press, independent of the button after that.
type SnapTrial struct {
	Kit                       *Machinist
	X, Y, Dir                 int
	Locked                    bool
	Age, Recovery, GuardTicks int
	reach                     int
	holdingGlass              bool
	// These events live for one update. NeedMP is the rejected price.
	Close             *SnapClosure
	NeedMP            int
	Blocked, Recalled bool
}

func (s *SnapTrial) Flying() bool { return s.Age > 0 && s.reach == snapFar }

func (s *SnapTrial) enhancedGlass() bool {
	return s.Kit != nil && s.Kit.Full && s.Kit.EnhancedGlass
}

// Bounds gives the same positive-area collision box used for drawing the hooks.
func (s *SnapTrial) Bounds() (left, top, right, bottom int) {
	return s.X - snapHalfWidth, s.Y - snapHalfHeight, s.X + snapHalfWidth, s.Y + snapHalfHeight
}

// Interrupt drops active hooks and one-update cues. Pausing cannot skip
// recovery or refund a throw. The caller filters held input on resume.
func (s *SnapTrial) Interrupt() {
	if s.Kit != nil {
		s.Kit.Assembly.Interrupt()
	}
	*s = SnapTrial{Recovery: s.Recovery, Kit: s.Kit}
}

func (s *SnapTrial) Step(w *World, c Command) {
	c.Menu, c.Restart, c.RemoveNearest = false, false, false
	s.Close, s.NeedMP, s.Blocked, s.Recalled, s.Locked = nil, 0, false, false, false
	defeats, falls := w.Defeats, w.Respawns
	w.step(c, combatStep{
		prepare: s.prepare,
		resolve: func() int {
			xp := w.resolveSwing()
			if s.Kit != nil {
				// The grenade can pull a survivor into the closing jaws.
				xp += s.Kit.resolve(w)
			}
			return xp + s.advance(w)
		},
		contact: func() {
			s.guard(w)
			if s.Kit != nil {
				s.Kit.defend(w, s)
			} else {
				w.contact()
			}
		},
	})
	if defeats != w.Defeats || falls != w.Respawns {
		*s = SnapTrial{}
	}
}

// prepare runs before the basic swing. An in-progress cast owns even its
// last update. A held button cannot rearm after a denial, cancel or bite.
func (s *SnapTrial) prepare(w *World, c Command) bool {
	s.Recovery = max(0, s.Recovery-1)
	s.GuardTicks = max(0, s.GuardTicks-1)
	// First release gives up only the optional tail. Pressing again
	// during the original window cannot restore it.
	if s.holdingGlass && (!c.Guard || s.GuardTicks == 0) {
		s.GuardTicks = max(0, s.GuardTicks-glassExtension)
		s.holdingGlass = false
	}
	if s.Kit != nil && s.Kit.prepare(w, s, c) {
		return false
	}
	if s.Recovery+s.GuardTicks > 0 {
		return false
	}
	if s.Age > 0 {
		switch {
		case s.Flying() && c.Guard && !w.prev.Guard:
			s.GuardTicks, s.Age, s.Recalled = snapGuard, 0, true
			if s.enhancedGlass() {
				s.GuardTicks += glassExtension
				s.holdingGlass = true
			}
		case c.ZL || c.ZR:
			s.Age, s.Recalled = 0, true
		default:
			s.Age++
		}
		return false
	}
	if c.Skill && !w.prev.Skill && !c.ZL && !c.ZR && w.SwingRecovered() {
		s.Age, s.reach = 1, snapFar
		return false
	}
	return true
}

// advance aims after movement and spacing, before contact. The first update
// sets the price and reach. Each later update aims within that same reach,
// including the one that closes the hooks.
func (s *SnapTrial) advance(w *World) int {
	if s.Age == 0 {
		return 0
	}
	p := &w.Player
	target, distanceSq := s.nearest(w, -1)
	if s.Age == 1 {
		cost := snapThrowCost
		if target < 0 || distanceSq <= snapNear*snapNear {
			s.reach, cost = snapNear, snapCloseCost
		}
		if p.MP < cost {
			s.NeedMP, s.Age = cost, 0
			return 0
		}
		p.MP -= cost
	}
	s.Dir = p.Facing
	if target >= 0 {
		m := &w.Monsters[target]
		s.X, s.Y, s.Locked = m.X, m.Y-m.Body.Height/2, true
		if s.X != p.X {
			s.Dir = (s.X - p.X) / abs(s.X-p.X)
		}
	} else {
		s.X, s.Y = p.X+s.Dir*snapHalfWidth, p.Y-snapHalfHeight
	}

	ticks, damagePct := snapCloseTicks, snapClosePct
	if s.Flying() {
		ticks, damagePct = snapThrowTicks, snapThrowPct
	}
	if s.Age < ticks {
		return 0
	}
	s.Age, s.Recovery = 0, SnapRecovery
	s.Close = &SnapClosure{X: s.X, Y: s.Y}
	if target < 0 {
		return 0
	}
	targets := []int{target}
	if other, _ := s.nearest(w, target); other >= 0 {
		targets = append(targets, other)
	}
	damage := (w.Attack.Damage*damagePct + 50) / 100
	hits, xp := w.damageTargets(targets, s.Dir, damage)
	s.Close.Hits = hits
	return xp
}

// nearest measures from the player's low casting point in either direction.
// With a primary target, only a neighbour overlapping its centred bite can join.
func (s *SnapTrial) nearest(w *World, primary int) (int, int) {
	x, y := w.Player.X, w.Player.Y-snapHalfHeight
	l, t, r, b := s.Bounds()
	best, distance := -1, s.reach*s.reach
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if i == primary || m.Removed || m.HP <= 0 {
			continue
		}
		mx, my := m.X, m.Y-m.Body.Height/2
		dx, dy := mx-x, my-y
		if abs(dx) > s.reach || abs(dy) > s.reach {
			continue
		}
		d := dx*dx + dy*dy
		if d > distance || (d == distance && best >= 0 && m.Marker.ID >= w.Monsters[best].Marker.ID) {
			continue
		}
		if primary >= 0 {
			ml, mt, mr, mb := m.Bounds()
			if !overlaps(l, t, r, b, ml, mt, mr, mb) || !snapClear(w, s.X, s.Y, mx, my) {
				continue
			}
		}
		if snapClear(w, x, y, mx, my) {
			best, distance = i, d
		}
	}
	return best, distance
}

// snapClear tests the rows crossed by the tether in each tile column.
// A jumping player can aim down, but never through solid ground.
func snapClear(w *World, x, y, endX, endY int) bool {
	if x > endX {
		x, endX, y, endY = endX, x, endY, y
	}
	tile := w.tile()
	entry := y
	for col := floorDiv(x, tile); col <= floorDiv(endX, tile); col++ {
		exit := endY
		if edge := (col + 1) * tile; edge < endX {
			exit = y + (endY-y)*(edge-x)/(endX-x)
		}
		if w.solidColumn(col, floorDiv(min(entry, exit), tile), floorDiv(max(entry, exit), tile)) {
			return false
		}
		entry = exit
	}
	return true
}

// Check the same first blow as contact. Only that body recoils, leaving
// another monster free to land its own hit, even on this update.
func (s *SnapTrial) guard(w *World) {
	if s.GuardTicks == 0 || w.Player.Protected > 0 {
		return
	}
	if i, ok := w.Touching(); ok {
		m := &w.Monsters[i]
		if (m.X-w.Player.X)*w.Player.Facing >= 0 {
			m.Stagger = snapGuard
			if s.enhancedGlass() {
				// Reuse the four-tick slide without registering an attack or pursuit.
				m.push, m.pushTicks = w.Player.Facing*glassPush, 4
			}
			s.GuardTicks, s.holdingGlass, s.Blocked = 0, false, true
		}
	}
}
