package sim

// Glasswater attribute and equipment arithmetic. It is a pure calculation on
// plain numbers: it imports no menu, inventory or artwork package, and it
// changes nothing it is given. Playtest values only.

// Attribute is one of the five design attributes.
type Attribute int

// The five attributes, in the Character screen's row order. Dexterity,
// Intelligence and Luck record the investment and change nothing yet.
const (
	Strength Attribute = iota
	Dexterity
	Intelligence
	Vitality
	Luck
	AttributeCount
)

// AttributePoints is how many attribute points a level-up awards in total.
const AttributePoints = 5

// HPPerVitality is the maximum HP each Vitality point adds.
const HPPerVitality = 5

// DamagePerStrength is the damage each Strength point adds to a hit.
const DamagePerStrength = 1

// MinDamage is the least damage a hit does or a contact hit costs.
const MinDamage = 1

// Allocation is the points invested in each attribute. The zero value is the
// start: nothing invested.
type Allocation [AttributeCount]int

// Gear is the numeric total of worn equipment. A two-handed weapon's linked
// off hand must be counted once by whoever builds the total.
type Gear struct {
	Attack, Defence int
}

// StartingGear is the pumping station's reference total (Pipe Wrench and
// Brass Buckler): its tuned values already include it. Caelbridge starts bare
// handed, so its reference is the zero Gear.
var StartingGear = Gear{Attack: 4, Defence: 3}

// Base holds the tuned values the calculation starts from, measured with
// StartingGear worn and nothing invested.
type Base struct {
	MaxHP         int
	AttackDamage  int
	HeavyDamage   int
	SweepDamage   int
	OrdinaryTouch int
	ToughTouch    int
	ReferenceGear Gear
	SkillPoints   int
}

// Effects are the calculated values for one allocation and one set of gear.
type Effects struct {
	Alloc         Allocation // the allocation used, after Normalize
	Spent         int        // attribute points invested
	Unspent       int        // attribute points left of AttributePoints
	SkillPoints   int        // passed through; independent of attributes
	MaxHP         int
	AttackDamage  int
	HeavyDamage   int
	SweepDamage   int
	OrdinaryTouch int
	ToughTouch    int
}

// Normalize returns a with negatives raised to zero and, when the total is
// over budget, the excess removed from the last attributes first. It never
// changes a.
func (a Allocation) Normalize(budget int) Allocation {
	total := 0
	for i := range a {
		a[i] = max(a[i], 0)
		total += a[i]
	}
	for i := len(a) - 1; i >= 0 && total > budget; i-- {
		cut := min(a[i], total-budget)
		a[i] -= cut
		total -= cut
	}
	return a
}

// Total is the points invested.
func (a Allocation) Total() int {
	n := 0
	for _, v := range a {
		n += v
	}
	return n
}

// hit is a base hit with the Strength and attack changes, floored at MinDamage.
// An unchanged tuned value is returned as it is, so a tuning of zero stays zero.
func hit(base, str, dAtk int) int {
	d := str*DamagePerStrength + dAtk
	if d == 0 {
		return base
	}
	return max(MinDamage, base+d)
}

// touch is a base contact hit lowered by the defence change, floored at
// MinDamage.
// An unchanged tuned value is returned as it is.
func touch(base, dDef int) int {
	if dDef == 0 {
		return base
	}
	return max(MinDamage, base-dDef)
}

// maxHP is the base maximum HP with the Vitality bonus.
func maxHP(base, vit int) int { return max(1, base+vit*HPPerVitality) }

// Calculate returns the effects of alloc and worn gear on base. Attack above
// base.ReferenceGear adds to hits and Defence above it lowers contact damage;
// swapping back restores the earlier numbers. It does not mutate its inputs,
// so it doubles as the preview.
func Calculate(base Base, alloc Allocation, worn Gear) Effects {
	alloc = alloc.Normalize(AttributePoints)
	dAtk := worn.Attack - base.ReferenceGear.Attack
	dDef := worn.Defence - base.ReferenceGear.Defence
	str := alloc[Strength]
	spent := alloc.Total()
	return Effects{
		Alloc:         alloc,
		Spent:         spent,
		Unspent:       AttributePoints - spent,
		SkillPoints:   base.SkillPoints,
		MaxHP:         maxHP(base.MaxHP, alloc[Vitality]),
		AttackDamage:  hit(base.AttackDamage, str, dAtk),
		HeavyDamage:   hit(base.HeavyDamage, str, dAtk),
		SweepDamage:   hit(base.SweepDamage, str, dAtk),
		OrdinaryTouch: touch(base.OrdinaryTouch, dDef),
		ToughTouch:    touch(base.ToughTouch, dDef),
	}
}
