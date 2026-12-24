// Package inventory is the Inventory screen's model: five independent
// categories of stacks with counts, favourites, per-category sorting, the
// equipment comparison and the Junk sale preview. It never imports
// Ebitengine and reads no device or clock. The items, prices and capacities
// are samples for the UI study, not game rules.
package inventory

import (
	"fmt"
	"sort"

	"arcanesteampunk/internal/character"
)

// Category is one of the five inventory tabs.
type Category int

// The categories, in tab order.
const (
	Gear Category = iota
	Consumables
	Materials
	QuestItems
	Junk
	CategoryCount
)

var names = [CategoryCount]string{"Gear", "Consumables", "Materials", "Quest Items", "Junk"}

// String is the category's label.
func (c Category) String() string { return names[c] }

// Stack is one inventory entry: an item and how many are carried.
type Stack struct {
	Name   string
	Qty    int
	Rarity string
	// Require is the requirement line, such as "Level 3", or "".
	Require string
	// Loan marks a playtest item whose level requirement is waived.
	Loan bool
	// Note is a line of description.
	Note string
	// Unit is the sale value of one item. It is shown only for sale-only
	// items in Junk.
	Unit int
	// Slot is the equipment slot of a piece of gear; Wearable marks gear.
	Slot            character.Slot
	Wearable        bool
	Hands           character.Hands
	Attack, Defence int
	// Favourite stacks float up when sorted and stay out of bulk sales.
	Favourite bool
}

// Bag is the character's inventory.
type Bag struct {
	stacks [CategoryCount][]Stack
	// Capacity is each category's slot count.
	Capacity [CategoryCount]int
	// FavouritesFirst is each category's sort: favourites first, or the
	// natural order.
	FavouritesFirst [CategoryCount]bool
	// known remembers each piece of gear that was equipped, by name, so it
	// returns to the bag with its own values.
	known map[string]Stack
}

// Sample returns the study's inventory. Gear has a ring to compare, Junk has
// a favourite that a bulk sale must skip, and Quest Items is empty.
func Sample() *Bag {
	b := &Bag{Capacity: [CategoryCount]int{20, 20, 40, 10, 20}}
	b.stacks[Gear] = []Stack{
		{Name: "Riveted Goggles", Qty: 1, Rarity: "Common", Require: "Level 1", Wearable: true, Slot: character.Head, Defence: 1},
		{Name: "Aetherwrought Chronometric Gyroscope of the Seventh Undercity Foundry", Qty: 1, Rarity: "Rare", Require: "Level 8", Wearable: true, Slot: character.Trinket, Attack: 1, Defence: 2,
			Note: "A long name that must wrap in the detail pane and shorten in the list."},
		{Name: "Gauge Ring", Qty: 1, Rarity: "Uncommon", Require: "Level 2", Wearable: true, Slot: character.Ring1, Attack: 2, Defence: 1},
		{Name: "Canvas Coat", Qty: 1, Rarity: "Common", Require: "Level 1", Wearable: true, Slot: character.Chest, Defence: 2},
		{Name: "Pipe Wrench", Qty: 1, Rarity: "Common", Require: "Level 1", Wearable: true, Slot: character.MainHand, Hands: character.OneHanded, Attack: 4},
	}
	b.stacks[Consumables] = []Stack{
		{Name: "Mint Tonic", Qty: 5, Rarity: "Common", Note: "Restores a little health."},
		{Name: "Ferry Biscuit", Qty: 12, Rarity: "Common", Note: "A dry snack."},
		{Name: "Lamp Oil Flask", Qty: 3, Rarity: "Common", Note: "Fuel for lanterns."},
	}
	materials := []string{
		"Brass Cog", "Copper Rivet", "Glass Lens", "Aether Shard", "Reed Fibre",
		"Koi Scale", "Iron Spring", "Tin Plate", "Lamp Oil", "Silk Thread",
		"Quartz Chip", "Coal Lump", "Tar Resin", "Bone Dust", "Salt Crystal",
		"Moss Tuft", "Wax Seal", "Pearl Grit", "Steam Valve", "Fern Spore",
		"Clay Bead", "Ash Powder", "Rust Flake", "Mica Sheet",
	}
	for i, n := range materials {
		b.stacks[Materials] = append(b.stacks[Materials], Stack{Name: n, Qty: 3 + i*7%20, Rarity: "Common", Note: "Used in crafting."})
	}
	b.stacks[Junk] = []Stack{
		{Name: "Bent Spoon", Qty: 4, Unit: 3, Rarity: "Junk"},
		{Name: "Cracked Lens", Qty: 2, Unit: 8, Rarity: "Junk"},
		{Name: "Tarnished Locket", Qty: 1, Unit: 40, Rarity: "Junk", Favourite: true},
		{Name: "Chipped Saucer", Qty: 6, Unit: 2, Rarity: "Junk"},
	}
	return b
}

// LiveRingName is the one item the expedition's bag starts with.
const LiveRingName = "Gauge Ring"

// Live returns the expedition's bag: the playtest Gauge Ring on loan, with
// its +2 Attack and +1 Defence and the sample's level requirement waived, and
// nothing else. The categories have the sample's capacities.
func Live() *Bag {
	b := &Bag{Capacity: [CategoryCount]int{20, 20, 40, 10, 20}}
	b.stacks[Gear] = []Stack{{Name: LiveRingName, Qty: 1, Rarity: "Uncommon", Wearable: true, Slot: character.Ring1,
		Attack: 2, Defence: 1, Loan: true, Note: "Playtest loan: the level requirement is waived."}}
	return b
}

// SetQuestItems replaces the Quest Items stacks, such as a letter the
// expedition unlocked.
func (b *Bag) SetQuestItems(s []Stack) { b.stacks[QuestItems] = s }

// Stacks returns the category's stacks in display order. The slice is the
// bag's own: do not change it.
func (b *Bag) Stacks(c Category) []Stack { return b.stacks[c] }

// Remove takes stack i out of the category. It is for tests and fixtures.
func (b *Bag) Remove(c Category, i int) {
	b.stacks[c] = append(b.stacks[c][:i], b.stacks[c][i+1:]...)
}

// Add puts stack s in its category's list unsorted. It is for tests and
// fixtures.
func (b *Bag) Add(c Category, s Stack) { b.stacks[c] = append(b.stacks[c], s) }

// Used is how many slots the category fills.
func (b *Bag) Used(c Category) int { return len(b.stacks[c]) }

// Toggle flips the favourite mark on stack i, re-sorts if the category is
// sorted, and returns the stack's new index.
func (b *Bag) Toggle(c Category, i int) int {
	if i < 0 || i >= len(b.stacks[c]) {
		return i
	}
	name := b.stacks[c][i].Name
	b.stacks[c][i].Favourite = !b.stacks[c][i].Favourite
	return b.resort(c, name, i)
}

// ToggleSort switches the category between the natural order and favourites
// first, and returns the new index of the stack that was at i.
func (b *Bag) ToggleSort(c Category, i int) int {
	name := ""
	if i >= 0 && i < len(b.stacks[c]) {
		name = b.stacks[c][i].Name
	}
	b.FavouritesFirst[c] = !b.FavouritesFirst[c]
	return b.resort(c, name, i)
}

// resort orders the category and returns where the stack called name went,
// or fallback when there is none.
func (b *Bag) resort(c Category, name string, fallback int) int {
	s := b.stacks[c]
	if b.FavouritesFirst[c] {
		sort.SliceStable(s, func(x, y int) bool { return s[x].Favourite && !s[y].Favourite })
	} else {
		sample := Sample().stacks[c]
		rank := map[string]int{}
		for i, st := range sample {
			rank[st.Name] = i
		}
		at := func(n string) int {
			if r, ok := rank[n]; ok {
				return r
			}
			return len(sample)
		}
		sort.SliceStable(s, func(x, y int) bool { return at(s[x].Name) < at(s[y].Name) })
	}
	for i := range s {
		if s[i].Name == name {
			return i
		}
	}
	return fallback
}

// SafeToSell reports whether the stack is sale-only Junk the player has not
// favourited.
func SafeToSell(c Category, s Stack) bool { return c == Junk && !s.Favourite }

// StackValue is the stack's total sale value.
func StackValue(s Stack) int { return s.Unit * s.Qty }

// BulkSale previews selling the whole of Junk: the stacks it would sell,
// never a favourite, and their total.
func (b *Bag) BulkSale() (sold []Stack, total int) {
	for _, s := range b.stacks[Junk] {
		if SafeToSell(Junk, s) {
			sold = append(sold, s)
			total += StackValue(s)
		}
	}
	return sold, total
}

// Compare lists the target slots a piece of gear can be compared with: both
// rings for a ring, the one slot otherwise.
func Compare(s Stack) []character.Slot {
	switch {
	case !s.Wearable:
		return nil
	case s.Slot == character.Ring1 || s.Slot == character.Ring2:
		return []character.Slot{character.Ring1, character.Ring2}
	}
	return []character.Slot{s.Slot}
}

// CompareLines compares gear stack s with what the sheet wears in slot,
// which may be empty.
func CompareLines(s Stack, sh *character.Sheet, slot character.Slot) []string {
	worn, _ := sh.Occupant(slot)
	if worn.Name == "" {
		out := []string{fmt.Sprintf("Compare with %s: empty", slot)}
		return append(out, deltas(s.Attack, s.Defence, 0, 0)...)
	}
	out := []string{fmt.Sprintf("Compare with %s: %s", slot, worn.Name)}
	if worn.Name == s.Name {
		return append(out, "Already equipped.")
	}
	return append(out, deltas(s.Attack, s.Defence, worn.Attack, worn.Defence)...)
}

func deltas(atk, def, wAtk, wDef int) []string {
	line := func(label string, d int) string {
		if d == 0 {
			return label + " no change"
		}
		return fmt.Sprintf("%s %+d", label, d)
	}
	return []string{line("Attack", atk-wAtk), line("Defence", def-wDef)}
}

// Detail is the detail pane's lines for stack i of category c. cmp picks the
// ring slot to compare with, 0 for the first and 1 for the second.
func (b *Bag) Detail(c Category, i int, sh *character.Sheet, cmp int) []string {
	s := b.stacks[c][i]
	var out []string
	out = append(out, s.Rarity)
	if s.Require != "" {
		out = append(out, "Requires "+s.Require)
	}
	if s.Loan {
		out = append(out, "Playtest loan: no level needed")
	}
	if s.Qty > 1 {
		out = append(out, fmt.Sprintf("Stack %d", s.Qty))
	}
	out = append(out, fmt.Sprintf("%s %d/%d", c, b.Used(c), b.Capacity[c]))
	if s.Note != "" {
		out = append(out, s.Note)
	}
	if s.Wearable {
		out = append(out, s.Slot.String())
		slots := Compare(s)
		out = append(out, CompareLines(s, sh, slots[cmp%len(slots)])...)
		if len(slots) > 1 {
			out = append(out, "Y compares the other ring.")
		}
	}
	if c == Junk {
		safe := "Safe to sell: yes"
		if !SafeToSell(c, s) {
			safe = "Safe to sell: no, favourite"
		}
		out = append(out, safe, fmt.Sprintf("Unit value %d", s.Unit), fmt.Sprintf("Stack value %d", StackValue(s)))
		sold, total := b.BulkSale()
		out = append(out, fmt.Sprintf("Bulk sale: %d stacks, %d", len(sold), total), "Favourites are kept.")
	}
	return out
}
