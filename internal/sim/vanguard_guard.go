package sim

import "arcanesteampunk/internal/level"

// GuardReady reports whether the next press can raise the blade. A free
// swing can yield to guard on any tick, but a paid skill must finish.
func (v *Vanguard) GuardReady() bool {
	return !v.prev.Guard && v.Guard == 0 && v.BraceWait <= 1 &&
		(v.Action == 0 || v.Age+1 >= v.Recovery)
}

// Reaches is the strike shape at the actors' current positions. During the
// wind-up it lets the trial hide a guard prompt after a jump or retreat.
func (b VanguardBlow) Reaches(w *World) bool {
	m := &w.Monsters[b.Monster]
	end := m.X + b.Dir*b.Range*Unit
	pl, pt, pr, pb := w.Bounds()
	return !m.Removed && m.Stagger == 0 &&
		overlaps(pl, pt, pr, pb, min(m.X, end), m.Y-m.Body.Height, max(m.X, end), m.Y) &&
		!w.hidden(-b.Dir, m)
}

// A facing guard catches one blow. A short tap keeps the opening beat.
// Holding extends only the ordinary block. The slab has its own facing and
// capacity and stays up while the player moves, jumps or counters.
func (v *Vanguard) intercept(w *World, i int) bool {
	m, p := &w.Monsters[i], &w.Player
	toward := shoveDir(p.X, m) * -1
	switch {
	case v.Guard > 0 && v.GuardDir == toward:
		v.Events.Guarded = true
		if v.Guard <= CatchWindow {
			v.Weight = BallastTicks
			v.Events.Caught = true
			v.Events.Vented = false
			if !v.Opening && v.RefundWait == 0 && p.MP < w.Body.MaxMP {
				v.Events.Refunded = min(2, w.Body.MaxMP-p.MP)
				p.MP += v.Events.Refunded
				v.RefundWait = 4 * TicksPerSecond
			}
		}
		v.Guard = 0
		v.BraceWait = 12
	case v.Slab > 0 && v.SlabDir == toward:
		v.Slab--
		if v.Slab == 0 {
			v.SlabTicks = 0
		}
	default:
		return false
	}
	v.Events.Blocked++
	// Open a little room without inflicting damage, awarding XP, waking
	// a roaming shell or granting invulnerability against a rear attack.
	m.Stagger, m.pushTicks, m.push = 12, 4, toward*10*Unit
	return true
}

func (v *Vanguard) defend(w *World, blows []VanguardBlow) {
	w.HitBy = -1
	// Committing a heavy claw braces its shell. A free swing still hurts
	// and can kill it, but only a skill can knock it out of the wind-up.
	// Keep this local to the trial, including on the strike tick itself.
	if v.Action == 0 && len(v.Events.Hits) > 0 {
		for _, b := range blows {
			m := &w.Monsters[b.Monster]
			if b.Monster == v.Events.Hits[0].Target && !m.Removed && m.Kind() == level.KindTough {
				m.Stagger, m.pushTicks, m.push = 0, 0, 0
			}
		}
	}
	if w.Player.Protected > 0 {
		return
	}
	for _, b := range blows {
		if b.Until > 0 || !b.Reaches(w) {
			continue
		}
		if !v.intercept(w, b.Monster) {
			w.monsterHit(b.Monster, nil)
			return
		}
	}
	// The blocked shell is staggered, so Touching can still find a second
	// body in the same frame. Nothing can use the same guard twice.
	for {
		i, ok := w.Touching()
		if !ok {
			return
		}
		if !v.intercept(w, i) {
			w.monsterHit(i, nil)
			return
		}
	}
}
