package sim

// Glasswater attribute and equipment arithmetic. It is a pure calculation on
// plain numbers: it imports no menu, inventory or artwork package, and it
// changes nothing it is given. Playtest values only.

// Attribute is one of the six design attributes.
type Attribute int

// The six attributes, in presentation order.
const (
	Strength Attribute = iota
	Constitution
	Dexterity
	Intelligence
	Wisdom
	Charisma
	AttributeCount
)

// AttributePoints is how many attribute points a level-up awards in total.
const AttributePoints = 5

// HPPerConstitution is the maximum HP each Constitution point adds.
const HPPerConstitution = 5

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

// StartingGear is the reference total of the starting loadout (Pipe Wrench and
// Brass Buckler): the tuned values already include it.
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
func hit(base, str, dAtk int) int { return max(MinDamage, base+str*DamagePerStrength+dAtk) }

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
		MaxHP:         max(1, base.MaxHP+alloc[Constitution]*HPPerConstitution),
		AttackDamage:  hit(base.AttackDamage, str, dAtk),
		HeavyDamage:   hit(base.HeavyDamage, str, dAtk),
		SweepDamage:   hit(base.SweepDamage, str, dAtk),
		OrdinaryTouch: max(MinDamage, base.OrdinaryTouch-dDef),
		ToughTouch:    max(MinDamage, base.ToughTouch-dDef),
	}
}
