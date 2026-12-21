package inventory

import (
	"errors"

	"arcanesteampunk/internal/character"
)

// The reasons an equip or a removal changes nothing.
var (
	ErrNoItem   = errors.New("nothing to equip")
	ErrSlot     = errors.New("that item does not fit that slot")
	ErrBagFull  = errors.New("the bag is full")
	ErrNotWorn  = errors.New("nothing is worn there")
	ErrTwoHands = errors.New("a two-handed item cannot go in the off hand")
)

// ItemOf is the sheet item a piece of gear becomes when it is worn.
func ItemOf(s Stack) character.Item {
	return character.Item{Name: s.Name, Hands: s.Hands, Attack: s.Attack, Defence: s.Defence}
}

// CanEquip reports whether gear s may be worn in slot.
func CanEquip(s Stack, slot character.Slot) error {
	ok := false
	for _, t := range Compare(s) {
		ok = ok || t == slot
	}
	switch {
	case !ok:
		return ErrSlot
	case slot == character.OffHand && s.Hands == character.TwoHanded:
		return ErrTwoHands
	}
	return nil
}

// Targets lists the slots gear s can be equipped to, in dialog order.
func Targets(s Stack) []character.Slot {
	var out []character.Slot
	for _, t := range Compare(s) {
		if CanEquip(s, t) == nil {
			out = append(out, t)
		}
	}
	return out
}

// stackOf is the bag stack for a worn item. Gear that was equipped from the
// bag returns with its own values; other items come back as plain gear.
func (b *Bag) stackOf(it character.Item, slot character.Slot) Stack {
	if s, ok := b.known[it.Name]; ok {
		s.Qty, s.Favourite = 1, false
		return s
	}
	return Stack{Name: it.Name, Qty: 1, Rarity: "Common", Wearable: true, Slot: slot,
		Hands: it.Hands, Attack: it.Attack, Defence: it.Defence}
}

// Equip wears gear stack i in slot, moves what that displaces into the bag
// and sorts the bag. It changes nothing and returns an error when the stack
// does not fit the slot or the bag has no room for the displaced items.
func (b *Bag) Equip(sh *character.Sheet, i int, slot character.Slot) error {
	gear := b.stacks[Gear]
	if i < 0 || i >= len(gear) {
		return ErrNoItem
	}
	s := gear[i]
	if err := CanEquip(s, slot); err != nil {
		return err
	}
	trial := *sh
	displaced := trial.Equip(slot, ItemOf(s))
	next := append([]Stack(nil), gear...)
	if s.Qty > 1 {
		next[i].Qty--
	} else {
		next = append(next[:i], next[i+1:]...)
	}
	// Worn slot of each displaced item, for items the bag never held.
	was := func(n string) character.Slot {
		for sl := character.Slot(0); sl < character.SlotCount; sl++ {
			if sh.Worn[sl].Name == n {
				return sl
			}
		}
		return slot
	}
	for _, it := range displaced {
		next = b.put(next, b.stackOf(it, was(it.Name)))
	}
	if len(next) > b.Capacity[Gear] {
		return ErrBagFull
	}
	if b.known == nil {
		b.known = map[string]Stack{}
	}
	b.known[s.Name] = s
	*sh = trial
	b.stacks[Gear] = next
	b.resort(Gear, "", 0)
	return nil
}

// Unequip takes the item out of slot and puts it in the bag. The linked off
// hand removes the two-handed item once.
func (b *Bag) Unequip(sh *character.Sheet, slot character.Slot) error {
	trial := *sh
	it, ok := trial.Unwear(slot)
	if !ok {
		return ErrNotWorn
	}
	if slot == character.OffHand && sh.Linked() {
		slot = character.MainHand
	}
	next := b.put(append([]Stack(nil), b.stacks[Gear]...), b.stackOf(it, slot))
	if len(next) > b.Capacity[Gear] {
		return ErrBagFull
	}
	*sh = trial
	b.stacks[Gear] = next
	b.resort(Gear, "", 0)
	return nil
}

// put adds one stack to gear, joining an existing stack of the same name.
func (b *Bag) put(gear []Stack, s Stack) []Stack {
	for i := range gear {
		if gear[i].Name == s.Name {
			gear[i].Qty += s.Qty
			return gear
		}
	}
	return append(gear, s)
}

// Carried counts every piece of gear called name, in the bag and worn.
func (b *Bag) Carried(sh *character.Sheet, name string) int {
	n := 0
	for _, s := range b.stacks[Gear] {
		if s.Name == name {
			n += s.Qty
		}
	}
	for sl := character.Slot(0); sl < character.SlotCount; sl++ {
		if it, linked := sh.Occupant(sl); !linked && it.Name == name {
			n++
		}
	}
	return n
}

// EquipPreset sets both hands to hand combination p. The items now in the
// hands go back to the bag, and the new ones come out of it when it holds
// them. A combination's item the bag never held is issued with the set, as
// the sample's hand sets always did. It changes nothing when the bag has no
// room.
func (b *Bag) EquipPreset(sh *character.Sheet, p int) error {
	p = (p%len(character.Presets) + len(character.Presets)) % len(character.Presets)
	set := character.Presets[p]
	trial := *sh
	next := append([]Stack(nil), b.stacks[Gear]...)
	for _, slot := range []character.Slot{character.MainHand, character.OffHand} {
		if it, linked := trial.Occupant(slot); !linked && it.Name != "" {
			next = b.put(next, b.stackOf(it, slot))
		}
	}
	for _, it := range []character.Item{set.Main, set.Off} {
		for i := range next {
			if it.Name != "" && next[i].Name == it.Name {
				if next[i].Qty > 1 {
					next[i].Qty--
				} else {
					next = append(next[:i], next[i+1:]...)
				}
				break
			}
		}
	}
	if len(next) > b.Capacity[Gear] {
		return ErrBagFull
	}
	trial.SetPreset(p)
	*sh = trial
	b.stacks[Gear] = next
	b.resort(Gear, "", 0)
	return nil
}
