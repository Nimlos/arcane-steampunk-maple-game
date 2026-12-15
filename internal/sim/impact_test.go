package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

// swingOnce taps the attack and steps the world to the swing's impact tick.
func swingOnce(w *World) {
	w.Step(Command{Attack: true})
	for w.AttackPhase() != AttackImpact {
		w.Step(Command{})
	}
}

// TestImpactPointOfHitMissAndKillingBlow checks where each swing result
// landed: on the hit monster's center, on the attack box's front edge for a
// miss either way, and still on the monster's last center after a killing
// blow removes it.
func TestImpactPointOfHitMissAndKillingBlow(t *testing.T) {
	for _, dir := range []int{-1, 1} {
		w := yardWorld(t)
		w.Player.Facing = dir
		swingOnce(w)
		s := w.Player.Swing
		l, top, r, b := w.AttackBox(dir)
		front := r
		if dir < 0 {
			front = l
		}
		if s.Hit || s.ImpactX != front || s.ImpactY != (top+b)/2 {
			t.Errorf("miss facing %d: impact at (%d, %d), hit %v; want (%d, %d)", dir, s.ImpactX, s.ImpactY, s.Hit, front, (top+b)/2)
		}
	}

	for _, kill := range []bool{false, true} {
		w := yardWorld(t, level.KindOrdinary)
		m := &w.Monsters[0]
		m.X = w.Player.X + w.Body.Width/2 + 4*Unit
		m.MinX, m.MaxX = m.X, m.X
		if kill {
			m.HP = w.Attack.Damage
		}
		swingOnce(w)
		s := w.Player.Swing
		if !s.Hit || s.Killed != kill || m.Removed != kill {
			t.Fatalf("kill %v: swing %+v, removed %v", kill, s, m.Removed)
		}
		if s.ImpactX != m.X || s.ImpactY != m.Y-m.Body.Height/2 {
			t.Errorf("kill %v: impact at (%d, %d), want the monster's center (%d, %d)", kill, s.ImpactX, s.ImpactY, m.X, m.Y-m.Body.Height/2)
		}
	}
}
