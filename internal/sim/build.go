package sim

import "errors"

// ErrOverspend is returned when a spend asks for more points than the player
// has, or for a negative number of them.
var ErrOverspend = errors.New("not enough attribute points")

// Build is what the player earned and wears in one world: the attribute points
// already spent, the worn gear total, and the gear total the mode started
// with. The zero Build changes nothing, so a world nobody equips keeps its
// tuned numbers. Combat reads it through the same arithmetic as Calculate.
type Build struct {
	// Alloc is the committed attribute investment.
	Alloc Allocation
	// Worn is the numeric total of the worn gear, a two-handed weapon and its
	// linked off hand counted once by whoever builds it.
	Worn Gear
	// Reference is the gear total the mode's tuned values already include:
	// the pumping station's Pipe Wrench and Buckler, or Caelbridge's bare hands.
	Reference Gear
}

// SpendAttributes commits delta, the points added to each attribute, from the
// unspent Progress.AttributePoints. It changes nothing and returns
// ErrOverspend when delta is negative anywhere or costs more than the player
// has. Raising Vitality raises the maximum HP and leaves current HP as it is.
func (w *World) SpendAttributes(delta Allocation) error {
	n := 0
	for _, d := range delta {
		if d < 0 {
			return ErrOverspend
		}
		n += d
	}
	if n > w.Progress.AttributePoints {
		return ErrOverspend
	}
	for i, d := range delta {
		w.Build.Alloc[i] += d
	}
	w.Progress.AttributePoints -= n
	w.clampHP()
	return nil
}

// SetGear sets the worn gear total and the mode's reference total. It never
// heals the player.
func (w *World) SetGear(worn, reference Gear) {
	w.Build.Worn, w.Build.Reference = worn, reference
	w.clampHP()
}

// clampHP keeps current HP within the maximum.
func (w *World) clampHP() { w.Player.HP = min(w.Player.HP, w.MaxHP()) }

// MaxHP is the player's maximum health: the tuned value and Vitality.
func (w *World) MaxHP() int { return maxHP(w.Body.MaxHP, w.Build.Alloc[Vitality]) }

// Hit is a tuned hit of base damage with the Strength and attack differences
// applied once, never below MinDamage.
func (w *World) Hit(base int) int {
	return hit(base, w.Build.Alloc[Strength], w.Build.Worn.Attack-w.Build.Reference.Attack)
}

// Touch is a monster's tuned contact damage of base with the defence
// difference applied once, never below MinDamage.
func (w *World) Touch(base int) int {
	return touch(base, w.Build.Worn.Defence-w.Build.Reference.Defence)
}

// Preview is the effects of alloc on this world's tuned values and worn gear.
// It is the calculation the committed numbers come from, so a draft shows
// what committing it gives.
func (w *World) Preview(alloc Allocation) Effects {
	base := Base{
		MaxHP:         w.Body.MaxHP,
		AttackDamage:  w.Attack.Damage,
		HeavyDamage:   w.Skills.HeavyStrike.Damage,
		SweepDamage:   w.Skills.Sweep.Damage,
		ReferenceGear: w.Build.Reference,
	}
	return Calculate(base, alloc, w.Build.Worn)
}
