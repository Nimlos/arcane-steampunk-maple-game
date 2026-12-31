//go:build combatstudy

package sim

// Trial values. The palm releases high, then the disc drops into reach
// of ordinary monsters. The faster return rewards drawing a second path.
const (
	DiscRadius       = 8 * Unit // half the width and height of the live box
	discReleaseX     = 20 * Unit
	discHeight       = 16 * Unit
	discOutTicks     = 20
	discSpeed        = 7 * Unit
	discReturnSpeed  = 8 * Unit
	discDamage       = 8
	discReturnDamage = 12
	// DiscReach is the far edge relative to the caster's centre at
	// release, on an unobstructed horizontal throw.
	DiscReach = discReleaseX + discOutTicks*discSpeed + DiscRadius
)

// Height above the release footing during the first four flight ticks.
var discHeights = [...]int{29 * Unit, 22 * Unit, 18 * Unit, discHeight}

// Disc belongs to one study world. Its zero value puts it in hand.
type Disc struct {
	X, Y, Dir         int // center in simulation units and horizontal direction
	Flying, Returning bool

	// Cues and confirmed impacts for this step only. Turned is the last
	// outbound step. Returning includes the catch or a blocked return.
	Started, Released, Turned, Caught, Blocked bool
	Hits                                       []SwingHit

	out      int
	contacts []discContact
}

type discContact struct {
	touching bool // continuous overlap across the turn is still one pass
	hit      bool // once per leg
}

// Cost shares Palm's price and its wind-up without learning the skill.
func (d *Disc) Cost(w *World) int { return w.Skills.Sweep.MPCost }

// Affordable counts the mana recovered at the start of the next step.
func (d *Disc) Affordable(w *World) bool { return w.mpNextTick() >= d.Cost(w) }

// Ready reports whether a fresh skill press next step can start a throw.
func (d *Disc) Ready(w *World) bool {
	return !d.Flying && w.SwingRecovered() && d.Affordable(w)
}

// Step replaces World.Step in the disc study. The throw occupies Palm's
// normal miss recovery. Basic swings can then land during the flight.
func (d *Disc) Step(w *World, c Command) {
	d.Started, d.Released, d.Turned, d.Caught, d.Blocked = false, false, false, false, false
	d.Hits = nil
	pose := Sweep
	if d.Flying {
		pose = NoSkill
	} else {
		d.Returning = false
	}
	falls, defeats := w.Respawns, w.Defeats
	resolve := func() int {
		if w.Respawns != falls {
			return 0
		}
		s := &w.Player.Swing
		xp := 0
		if s.Active && s.Skill == Sweep {
			d.Started = s.Tick == 0
			if s.Tick == w.Skills.Sweep.Impact {
				// Resolve the pose. Only the disc can hit.
				s.Resolved, s.ResolvedAt = true, s.Tick
				d.Released, d.Flying = true, true
				d.X, d.Y, d.Dir = w.Player.X, w.Player.Y-discHeights[0], s.Dir
				d.out, d.contacts = 0, make([]discContact, len(w.Monsters))
			}
		} else {
			xp = w.resolveSwing()
		}
		if d.Flying {
			xp += d.fly(w)
		}
		return xp
	}
	w.step(c, combatStep{skill: pose, resolve: resolve, contact: w.contact})
	if w.Restarted || w.Respawns != falls || w.Defeats != defeats {
		// Lethal contact comes after damage. Keep only confirmed impacts.
		if len(d.Hits) == 0 {
			*d = Disc{}
		} else {
			*d = Disc{Hits: d.Hits, Returning: d.Returning, Dir: d.Dir}
		}
	}
}

func (d *Disc) fly(w *World) int {
	damage := discDamage
	switch {
	case d.Released:
		d.move(w, d.Dir*discReleaseX, 0)
	case d.out < discOutTicks:
		d.out++
		dy := 0
		if d.out < len(discHeights) {
			dy = discHeights[d.out-1] - discHeights[d.out]
		}
		d.move(w, d.Dir*discSpeed, dy)
	default:
		d.Returning = true
		damage = discReturnDamage
		dx, dy := w.Player.X-d.X, w.Player.Y-discHeight-d.Y
		if dx != 0 {
			d.Dir = dx / abs(dx)
		}
		// Follow the moving player, limiting travel on the longer axis.
		dist := max(abs(dx), abs(dy))
		if dist > discReturnSpeed {
			dx, dy = dx*discReturnSpeed/dist, dy*discReturnSpeed/dist
		}
		d.move(w, dx, dy)
		d.Caught = !d.Blocked && dist <= discReturnSpeed
		d.Flying = !d.Blocked && !d.Caught
	}
	if !d.Returning && (d.Blocked || d.out == discOutTicks) {
		d.out, d.Turned = discOutTicks, true
	}
	return d.impact(w, damage)
}

// move checks the full box from the hand through each pixel of travel.
// Solid tiles turn an outbound throw early and break a cut-off return.
func (d *Disc) move(w *World, dx, dy int) {
	x, y, tile := d.X, d.Y, w.tile()
	steps := (max(abs(dx), abs(dy)) + Unit - 1) / Unit
	for i := 1; i <= steps; i++ {
		nx, ny := x+dx*i/steps, y+dy*i/steps
		left, right := floorDiv(min(d.X, nx)-DiscRadius, tile), floorDiv(max(d.X, nx)+DiscRadius-1, tile)
		top, bottom := floorDiv(min(d.Y, ny)-DiscRadius, tile), floorDiv(max(d.Y, ny)+DiscRadius-1, tile)
		for col := left; col <= right; col++ {
			if w.solidColumn(col, top, bottom) {
				d.Blocked = true
				return
			}
		}
		d.X, d.Y = nx, ny
	}
}

func (d *Disc) impact(w *World, damage int) int {
	var targets []int
	for i := range w.Monsters {
		m, c := &w.Monsters[i], &d.contacts[i]
		l, t, r, b := m.Bounds()
		touch := !m.Removed && overlaps(d.X-DiscRadius, d.Y-DiscRadius, d.X+DiscRadius, d.Y+DiscRadius, l, t, r, b)
		if touch && !c.touching && !c.hit {
			targets = append(targets, i)
			c.hit = true
		}
		c.touching = touch
		if d.Turned {
			c.hit = false
		}
	}
	if len(targets) == 0 {
		return 0
	}
	w.orderTargets(targets, d.Dir)
	var xp int
	d.Hits, xp = w.damageTargets(targets, d.Dir, w.Hit(damage))
	return xp
}
