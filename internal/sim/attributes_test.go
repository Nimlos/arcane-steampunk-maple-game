package sim

import (
	"testing"

	"arcanesteampunk/internal/tuning"
)

func testBase(t *testing.T) Base {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return Base{
		MaxHP:         tu.Player.MaxHP,
		AttackDamage:  tu.Attack.Damage,
		HeavyDamage:   tu.Skills.HeavyStrike.Damage,
		SweepDamage:   tu.Skills.Sweep.Damage,
		OrdinaryTouch: tu.Monsters.Ordinary.ContactDamage,
		ToughTouch:    tu.Monsters.Tough.ContactDamage,
		ReferenceGear: StartingGear,
	}
}

func TestAttributesZeroPreservesTunedValues(t *testing.T) {
	b := testBase(t)
	e := Calculate(b, Allocation{}, StartingGear)
	if e.MaxHP != 100 || e.AttackDamage != 10 || e.HeavyDamage != 20 || e.SweepDamage != b.SweepDamage ||
		e.OrdinaryTouch != 10 || e.ToughTouch != 25 {
		t.Fatalf("starting values changed: %+v", e)
	}
	if e.Spent != 0 || e.Unspent != AttributePoints {
		t.Fatalf("spent %d unspent %d", e.Spent, e.Unspent)
	}
}

func TestAttributesSplitAndAllFive(t *testing.T) {
	b := testBase(t)
	split := Calculate(b, Allocation{Strength: 2, Constitution: 1, Dexterity: 1, Wisdom: 1}, StartingGear)
	if split.AttackDamage != 12 || split.HeavyDamage != 22 || split.SweepDamage != b.SweepDamage+2 || split.MaxHP != 105 {
		t.Fatalf("split: %+v", split)
	}
	if split.Spent != 5 || split.Unspent != 0 || split.Alloc[Dexterity] != 1 || split.Alloc[Wisdom] != 1 {
		t.Fatalf("tracking: %+v", split)
	}
	str := Calculate(b, Allocation{Strength: 5}, StartingGear)
	if str.AttackDamage != 15 || str.MaxHP != 100 {
		t.Fatalf("all strength: %+v", str)
	}
	con := Calculate(b, Allocation{Constitution: 5}, StartingGear)
	if con.MaxHP != 125 || con.AttackDamage != 10 {
		t.Fatalf("all constitution: %+v", con)
	}
	for _, a := range []Attribute{Dexterity, Intelligence, Wisdom, Charisma} {
		var al Allocation
		al[a] = 5
		e := Calculate(b, al, StartingGear)
		z := Calculate(b, Allocation{}, StartingGear)
		e.Alloc, e.Spent, e.Unspent = z.Alloc, z.Spent, z.Unspent
		if e != z {
			t.Fatalf("attribute %d changed combat values", a)
		}
	}
}

func TestAttributesNegativeAndOverspend(t *testing.T) {
	b := testBase(t)
	neg := Calculate(b, Allocation{Strength: -3, Constitution: 2}, StartingGear)
	if neg.AttackDamage != 10 || neg.MaxHP != 110 || neg.Alloc[Strength] != 0 {
		t.Fatalf("negative: %+v", neg)
	}
	over := Calculate(b, Allocation{Strength: 4, Constitution: 4, Charisma: 4}, StartingGear)
	if over.Spent != AttributePoints || over.Alloc != (Allocation{Strength: 4, Constitution: 1}) {
		t.Fatalf("overspend: %+v", over)
	}
	big := Calculate(b, Allocation{Strength: 100}, StartingGear)
	if big.Spent != AttributePoints || big.AttackDamage != 15 {
		t.Fatalf("huge: %+v", big)
	}
}

func TestAttributesSkillPointIndependent(t *testing.T) {
	b := testBase(t)
	b.SkillPoints = 1
	e := Calculate(b, Allocation{Strength: 5}, StartingGear)
	if e.SkillPoints != 1 || e.Unspent != 0 {
		t.Fatalf("skill point mixed with attributes: %+v", e)
	}
}

func TestAttributesPreviewDoesNotMutate(t *testing.T) {
	b := testBase(t)
	al := Allocation{Strength: -1, Constitution: 9}
	base := b
	Calculate(b, al, Gear{Attack: 100})
	if al != (Allocation{Strength: -1, Constitution: 9}) || b != base {
		t.Fatal("caller values changed")
	}
}

func TestAttributesEquipmentFixtures(t *testing.T) {
	b := testBase(t)
	// Ring swap: Gauge Ring (+2 Attack, +1 Defence) replaces the plain Copper Ring.
	ring := Calculate(b, Allocation{}, Gear{Attack: 6, Defence: 4})
	if ring.AttackDamage != 12 || ring.HeavyDamage != 22 || ring.OrdinaryTouch != 9 || ring.ToughTouch != 24 {
		t.Fatalf("ring swap: %+v", ring)
	}
	// Shield removal: Brass Buckler (+3 Defence) leaves.
	noShield := Calculate(b, Allocation{}, Gear{Attack: 4, Defence: 0})
	if noShield.AttackDamage != 10 || noShield.OrdinaryTouch != 13 || noShield.ToughTouch != 28 {
		t.Fatalf("shield removal: %+v", noShield)
	}
	// Two-handed: Quayside Greatwrench (+8 Attack) replaces wrench and buckler;
	// the linked off hand is not a second item, so the totals are 8 and 0.
	two := Calculate(b, Allocation{}, Gear{Attack: 8, Defence: 0})
	if two.AttackDamage != 14 || two.SweepDamage != b.SweepDamage+4 || two.OrdinaryTouch != 13 {
		t.Fatalf("two-handed: %+v", two)
	}
	// Reversibility: swapping gear and returning to the starting loadout
	// restores every value, with a non-empty allocation and after a floored total.
	alloc := Allocation{}
	alloc[Strength] = 2
	alloc[Constitution] = 1
	before := Calculate(b, alloc, StartingGear)
	for _, g := range []Gear{{Attack: 2, Defence: 1}, {Attack: 4, Defence: 8}, {Attack: 8}, {Attack: -500, Defence: 500}} {
		if Calculate(b, alloc, g) == before && g != StartingGear {
			t.Fatalf("gear %+v changed nothing", g)
		}
		if back := Calculate(b, alloc, StartingGear); back != before {
			t.Fatalf("not reversible after %+v: %+v != %+v", g, back, before)
		}
	}
}

func TestAttributesDamageFloor(t *testing.T) {
	b := testBase(t)
	e := Calculate(b, Allocation{}, Gear{Attack: -500, Defence: 500})
	if e.AttackDamage != MinDamage || e.HeavyDamage != MinDamage || e.SweepDamage != MinDamage ||
		e.OrdinaryTouch != MinDamage || e.ToughTouch != MinDamage {
		t.Fatalf("floor: %+v", e)
	}
}
