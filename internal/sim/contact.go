package sim

// overlaps reports whether two rectangles, each given as its left, top,
// right, and bottom edges, share an area. Rectangles that only touch along an
// edge or at a corner don't.
func overlaps(l1, t1, r1, b1, l2, t2, r2, b2 int) bool {
	return l1 < r2 && l2 < r1 && t1 < b2 && t2 < b1
}

// Touching returns the index in Monsters of the first present, unstaggered monster, in the
// map's order, whose body overlaps the player's damage box. ok is
// false when none does.
func (w *World) Touching() (i int, ok bool) {
	pl, pt, pr, pb := w.Bounds()
	// Only monster contact gets a margin. Keep at least one pixel on tiny custom bodies.
	const inset = 2 * Unit
	dx := min(inset, (pr-pl-Unit)/2)
	dy := min(inset, (pb-pt-Unit)/2)
	pl, pt, pr, pb = pl+dx, pt+dy, pr-dx, pb-dy
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed || m.Stagger > 0 {
			continue
		}
		ml, mt, mr, mb := m.Bounds()
		if overlaps(pl, pt, pr, pb, ml, mt, mr, mb) {
			return i, true
		}
	}
	return 0, false
}

// contact lets the first monster touching an unprotected player hit them: the
// hit costs its kind's damage, starts a shove away from its center, and
// protects the player. A protected player takes nothing, and the touch never
// changes the monster. A hit that takes the last of the player's health
// defeats them instead.
func (w *World) contact() {
	w.contactWithShield(nil)
}

// The shield absorbs damage only. Protection and the contact shove still apply.
func (w *World) contactWithShield(b *Bubble) {
	w.HitBy = -1
	p := &w.Player
	if p.Protected > 0 {
		return
	}
	i, ok := w.Touching()
	if !ok {
		return
	}
	w.monsterHit(i, b)
}

// A reaching claw and direct contact share armour, protection and shove.
// The caller has already checked protection and the attack shape.
func (w *World) monsterHit(i int, b *Bubble) {
	p := &w.Player
	m := &w.Monsters[i]
	w.Hits++
	w.HitBy = i
	p.Protected = w.Body.Protection
	damage := w.Touch(m.Body.ContactDamage)
	if b != nil {
		damage = b.absorb(damage)
	}
	p.HP -= damage
	if p.HP <= 0 {
		w.defeat()
		return
	}
	p.Knockback, p.KnockbackDir = w.Body.KnockbackTicks, shoveDir(p.X, m)
}

// shoveDir is the direction that shoves a player whose center is at x away
// from the monster m's center. When the centers line up, the monster shoves
// the player the way it faces.
func shoveDir(x int, m *Monster) int {
	switch {
	case x < m.X:
		return -1
	case x > m.X:
		return 1
	}
	if m.Dir < 0 {
		return -1
	}
	return 1
}

// defeat sends a player who lost all their health back to the spawn with full
// health and no shove. They keep the protection of the hit that defeated them,
// and the monsters stay as they are.
func (w *World) defeat() {
	w.Defeats++
	w.Player.HP = w.MaxHP()
	w.spawn()
}
