package inventory

import (
	"testing"

	"arcanesteampunk/internal/character"
)

// totals counts every piece of gear by name, in the bag and worn.
func totals(b *Bag, sh *character.Sheet) map[string]int {
	out := map[string]int{}
	for _, s := range b.Stacks(Gear) {
		out[s.Name] += s.Qty
	}
	for sl := character.Slot(0); sl < character.SlotCount; sl++ {
		if it, linked := sh.Occupant(sl); !linked && it.Name != "" {
			out[it.Name]++
		}
	}
	return out
}

func same(t *testing.T, got, want map[string]int) {
	t.Helper()
	for n, c := range want {
		if got[n] != c {
			t.Errorf("%s: %d carried, want %d", n, got[n], c)
		}
	}
	for n, c := range got {
		if want[n] != c {
			t.Errorf("%s: %d carried, want %d", n, c, want[n])
		}
	}
}

func index(b *Bag, name string) int {
	for i, s := range b.Stacks(Gear) {
		if s.Name == name {
			return i
		}
	}
	return -1
}

func TestEquipIntoEitherRingReturnsDisplacedItems(t *testing.T) {
	for _, slot := range []character.Slot{character.Ring1, character.Ring2} {
		b, sh := Sample(), character.New()
		before := totals(b, sh)
		old := sh.Worn[slot].Name
		if err := b.Equip(sh, index(b, "Gauge Ring"), slot); err != nil {
			t.Fatal(err)
		}
		if sh.Worn[slot].Name != "Gauge Ring" {
			t.Errorf("%s holds %q", slot, sh.Worn[slot].Name)
		}
		if old != "" && index(b, old) < 0 {
			t.Errorf("displaced %q did not reach the bag", old)
		}
		same(t, totals(b, sh), before)
	}
}

func TestEquipMovesNothingWhenItDoesNotFit(t *testing.T) {
	b, sh := Sample(), character.New()
	before, worn := totals(b, sh), *sh
	if err := b.Equip(sh, index(b, "Gauge Ring"), character.Head); err != ErrSlot {
		t.Fatalf("ring in head: %v", err)
	}
	if err := b.Equip(sh, 99, character.Head); err != ErrNoItem {
		t.Fatalf("missing stack: %v", err)
	}
	if *sh != worn {
		t.Error("a refused equip changed the sheet")
	}
	same(t, totals(b, sh), before)
}

func TestEquipRefusesWhenTheBagCannotHoldTheDisplacedItems(t *testing.T) {
	b, sh := Sample(), character.New() // Pipe Wrench and Brass Buckler worn
	b.EquipPreset(sh, 3)
	b.EquipPreset(sh, 1)
	// Drop the bag's wrench stack so both hands would need a new stack, and
	// fill the bag.
	b.stacks[Gear] = append(b.stacks[Gear][:index(b, "Pipe Wrench")], b.stacks[Gear][index(b, "Pipe Wrench")+1:]...)
	b.Capacity[Gear] = b.Used(Gear)
	before, worn, stacks := totals(b, sh), *sh, append([]Stack(nil), b.Stacks(Gear)...)
	if err := b.Equip(sh, index(b, "Quayside Greatwrench"), character.MainHand); err != ErrBagFull {
		t.Fatalf("got %v, want a full bag", err)
	}
	if *sh != worn || len(b.Stacks(Gear)) != len(stacks) {
		t.Error("a refused equip changed something")
	}
	same(t, totals(b, sh), before)
}

func TestTwoHandedItemCountsOnceAndClearsTheOffHand(t *testing.T) {
	b, sh := Sample(), character.New() // Pipe Wrench and Brass Buckler
	if err := b.EquipPreset(sh, 3); err != nil {
		t.Fatal(err)
	}
	b.EquipPreset(sh, 1) // the greatwrench is now in the bag
	i := index(b, "Quayside Greatwrench")
	if i < 0 {
		t.Fatal("the greatwrench was lost")
	}
	if err := b.Equip(sh, i, character.MainHand); err != nil {
		t.Fatal(err)
	}
	if !sh.Linked() || sh.Worn[character.OffHand].Name != "" {
		t.Fatalf("off hand not cleared: %+v", sh.Worn[character.OffHand])
	}
	if index(b, "Brass Buckler") < 0 || index(b, "Pipe Wrench") < 0 {
		t.Error("the displaced hands did not return to the bag")
	}
	if n := b.Carried(sh, "Quayside Greatwrench"); n != 1 {
		t.Errorf("the two-handed weapon counts %d times", n)
	}
	if err := b.Equip(sh, index(b, "Brass Buckler"), character.OffHand); err != nil {
		t.Fatal(err)
	}
	if sh.Linked() || sh.Worn[character.OffHand].Name != "Brass Buckler" || index(b, "Quayside Greatwrench") < 0 {
		t.Error("an off hand item must displace the two-handed weapon")
	}
}

func TestUnequipLinkedOffHandRemovesTheTwoHandedItemOnce(t *testing.T) {
	b, sh := Sample(), character.New()
	b.EquipPreset(sh, 3)
	before := totals(b, sh)
	if err := b.Unequip(sh, character.OffHand); err != nil {
		t.Fatal(err)
	}
	if sh.Worn[character.MainHand].Name != "" || b.Carried(sh, "Quayside Greatwrench") != 1 {
		t.Errorf("main hand %q, carried %d", sh.Worn[character.MainHand].Name, b.Carried(sh, "Quayside Greatwrench"))
	}
	same(t, totals(b, sh), before)
	if err := b.Unequip(sh, character.OffHand); err != ErrNotWorn {
		t.Errorf("empty slot: %v", err)
	}
}

func TestEquipKeepsTheNaturalSortAndFavouriteSort(t *testing.T) {
	b, sh := Sample(), character.New()
	b.ToggleSort(Gear, 0)
	b.Toggle(Gear, index(b, "Pipe Wrench"))
	if err := b.Equip(sh, index(b, "Gauge Ring"), character.Ring2); err != nil {
		t.Fatal(err)
	}
	if got := b.Stacks(Gear)[0].Name; got != "Pipe Wrench" {
		t.Errorf("favourite sort lost: first is %q", got)
	}
	b.ToggleSort(Gear, 0)
	last := b.Stacks(Gear)[b.Used(Gear)-1].Name
	if last != "Copper Ring" {
		t.Errorf("natural order puts the returned ring last, got %q", last)
	}
}
