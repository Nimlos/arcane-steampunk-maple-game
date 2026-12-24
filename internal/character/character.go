// Package character is the Character screen's model: twelve labelled equipment
// slots, the item in each, and a draft of attribute points that is previewed
// before it is applied. It never imports Ebitengine, reads no device and no
// clock. The items, presets and formulas are samples for the UI study, not
// game rules.
package character

import "fmt"

// Slot is one of the twelve equipment slots.
type Slot int

// The slots, in the order the screen lists them: the left column, then the
// right one.
const (
	Head Slot = iota
	Chest
	Gloves
	Pants
	Boots
	MainHand
	Cape
	Necklace
	Trinket
	Ring1
	Ring2
	OffHand
	SlotCount
)

var slotNames = [SlotCount]string{"Head", "Chest", "Gloves", "Pants", "Boots", "Main hand",
	"Cape", "Necklace", "Trinket", "Ring 1", "Ring 2", "Off hand"}

// String is the slot's label.
func (s Slot) String() string { return slotNames[s] }

// Hands says how an item is held.
type Hands int

// The hand kinds. Worn items use NotHeld.
const (
	NotHeld Hands = iota
	OneHanded
	TwoHanded
	Shield
)

// Item is a sample piece of equipment. The bonuses are sample numbers.
type Item struct {
	Name            string
	Hands           Hands
	Attack, Defence int
}

// Attr is one of the five attributes.
type Attr int

// The attributes.
const (
	Strength Attr = iota
	Dexterity
	Intelligence
	Vitality
	Luck
	AttrCount
)

// AttrNames are the attributes' labels.
var AttrNames = [AttrCount]string{"Strength", "Dexterity", "Intelligence", "Vitality", "Luck"}

// Values is a set of attribute values.
type Values [AttrCount]int

// Effect is one derived value the screen shows.
type Effect struct {
	Name  string
	Value int
	Unit  string
}

// EffectNames are the derived values' labels, in screen order.
var EffectNames = []string{"Attack", "Defence", "Magic", "Speed", "Crit"}

// Preset is a named hand combination.
type Preset struct {
	Name      string
	Main, Off Item
}

// Presets are the prototype's preset combinations. Preset 1 is the start, as the Character screen has always opened.
var Presets = []Preset{
	{"Lantern", Item{Name: "Pipe Wrench", Hands: OneHanded, Attack: 4}, Item{Name: "Lantern", Hands: OneHanded}},
	{"Shield", Item{Name: "Pipe Wrench", Hands: OneHanded, Attack: 4}, Item{Name: "Brass Buckler", Hands: Shield, Defence: 3}},
	{"Dual wield", Item{Name: "Pipe Wrench", Hands: OneHanded, Attack: 4}, Item{Name: "Spanner", Hands: OneHanded, Attack: 2}},
	{"Two-handed", Item{Name: "Quayside Greatwrench", Hands: TwoHanded, Attack: 8}, Item{}},
}

// Sheet is the screen's state.
type Sheet struct {
	// Worn is each slot's item; a zero Item is an empty slot. A two-handed
	// item is stored in MainHand only, and OffHand is linked to it.
	Worn [SlotCount]Item
	// Preset is the index of the hand combination in Presets, or Custom
	// after the hands were changed by equipping or removing an item.
	Preset int
	// Base is the applied attribute allocation, Draft the one being previewed.
	Base, Draft Values
	// Points is the points the player may still spend: those not in Draft.
	Points, Total int
}

// Custom is the Preset value of hands that match no preset.
const Custom = -1

// SamplePoints is the unspent points the sample character starts with.
const SamplePoints = 3

// New returns the sample character: Liora with the study's attributes, three
// points to spend, and the first hand preset.
func New() *Sheet {
	s := &Sheet{Base: Values{12, 10, 8, 14, 6}, Total: SamplePoints, Points: SamplePoints}
	s.Draft = s.Base
	s.Worn[Head] = Item{Name: "Riveted Goggles"}
	s.Worn[Chest] = Item{Name: "Canvas Coat"}
	s.Worn[Gloves] = Item{Name: "Oiled Mitts"}
	s.Worn[Pants] = Item{Name: "Patched Trousers"}
	s.Worn[Boots] = Item{Name: "Hobnail Boots"}
	s.Worn[Trinket] = Item{Name: "Pocket Gauge"}
	s.Worn[Ring2] = Item{Name: "Copper Ring"}
	s.SetPreset(1)
	return s
}

// Live returns the expedition's starting loadout: the blue cape and the
// travelling boots, bare hands and both ring slots empty. Its attributes are
// the sample's. The expedition fights unarmed.
func Live() *Sheet {
	s := &Sheet{Base: Values{12, 10, 8, 14, 6}, Total: SamplePoints, Points: SamplePoints, Preset: Custom}
	s.Draft = s.Base
	s.Worn[Cape] = Item{Name: "Blue cape"}
	s.Worn[Boots] = Item{Name: "Travelling boots"}
	return s
}

// SetPreset equips preset i, wrapping.
func (s *Sheet) SetPreset(i int) {
	s.Preset = (i%len(Presets) + len(Presets)) % len(Presets)
	p := Presets[s.Preset]
	s.Worn[MainHand], s.Worn[OffHand] = p.Main, p.Off
}

// NextPreset equips the next hand combination.
func (s *Sheet) NextPreset() { s.SetPreset(s.Preset + 1) }

// PresetName is the hand combination's name, or "Custom".
func (s *Sheet) PresetName() string {
	if s.Preset < 0 || s.Preset >= len(Presets) {
		return "Custom"
	}
	return Presets[s.Preset].Name
}

// Equip puts it in slot and returns every item it displaced, so the caller
// can keep them. A two-handed item in the main hand clears the off hand, and
// anything in the off hand while a two-handed item is held displaces that
// item. Equipping a hand slot makes the hands Custom.
func (s *Sheet) Equip(slot Slot, it Item) []Item {
	var out []Item
	keep := func(old Item) {
		if old.Name != "" {
			out = append(out, old)
		}
	}
	switch {
	case slot == MainHand && it.Hands == TwoHanded:
		keep(s.Worn[MainHand])
		keep(s.Worn[OffHand])
		s.Worn[OffHand] = Item{}
	case slot == OffHand && s.Linked():
		keep(s.Worn[MainHand])
		s.Worn[MainHand] = Item{}
	default:
		keep(s.Worn[slot])
	}
	s.Worn[slot] = it
	if slot == MainHand || slot == OffHand {
		s.Preset = Custom
	}
	return out
}

// Unwear takes the item out of slot and returns it. Removing the linked off
// hand removes the two-handed item once. It returns false for an empty slot.
func (s *Sheet) Unwear(slot Slot) (Item, bool) {
	if slot == OffHand && s.Linked() {
		slot = MainHand
	}
	it := s.Worn[slot]
	if it.Name == "" {
		return Item{}, false
	}
	s.Worn[slot] = Item{}
	if slot == MainHand || slot == OffHand {
		s.Preset = Custom
	}
	return it, true
}

// Linked reports whether the off hand is occupied by the main hand's
// two-handed item.
func (s *Sheet) Linked() bool { return s.Worn[MainHand].Hands == TwoHanded }

// Occupant returns the item that fills slot, and whether the slot is only
// occupied through the two-handed link.
func (s *Sheet) Occupant(slot Slot) (it Item, linked bool) {
	if slot == OffHand && s.Linked() {
		return s.Worn[MainHand], true
	}
	return s.Worn[slot], false
}

// Label is the slot's list text, such as "Ring 1: (empty)".
func (s *Sheet) Label(slot Slot) string {
	it, linked := s.Occupant(slot)
	switch {
	case linked:
		return fmt.Sprintf("%s: (linked)", slot)
	case it.Name == "":
		return fmt.Sprintf("%s: (empty)", slot)
	}
	return fmt.Sprintf("%s: %s", slot, it.Name)
}

// Detail is the inspect pane's lines for slot.
func (s *Sheet) Detail(slot Slot) []string {
	it, linked := s.Occupant(slot)
	out := []string{slot.String()}
	switch {
	case linked:
		out = append(out, it.Name, "Occupied: the two-handed main hand item fills both hands.")
	case it.Name == "":
		out = append(out, "Empty", "Nothing is worn here.")
	default:
		out = append(out, it.Name)
		switch it.Hands {
		case OneHanded:
			out = append(out, "One-handed")
		case TwoHanded:
			out = append(out, "Two-handed: also fills the off hand")
		case Shield:
			out = append(out, "Shield")
		}
		if it.Attack != 0 {
			out = append(out, fmt.Sprintf("Attack +%d", it.Attack))
		}
		if it.Defence != 0 {
			out = append(out, fmt.Sprintf("Defence +%d", it.Defence))
		}
	}
	if slot == MainHand || slot == OffHand {
		out = append(out, "Hands: "+s.PresetName(), "Select to try the next hand set.")
	}
	return out
}

// effects computes the derived values for attribute values v and the worn
// gear. The formulas are samples.
func (s *Sheet) effects(v Values) []Effect {
	atk, def := 2*v[Strength], v[Vitality]+4
	for sl := Slot(0); sl < SlotCount; sl++ {
		it, linked := s.Occupant(sl)
		if !linked {
			atk += it.Attack
			def += it.Defence
		}
	}
	return []Effect{
		{"Attack", atk, ""}, {"Defence", def, ""},
		{"Magic", 2 * v[Intelligence], ""}, {"Speed", v[Dexterity], ""},
		{"Crit", v[Luck] - 1, "%"},
	}
}

// Effects are the applied effects, and Preview those with the draft.
func (s *Sheet) Effects() []Effect { return s.effects(s.Base) }

// Preview returns the effects the draft would give.
func (s *Sheet) Preview() []Effect { return s.effects(s.Draft) }

// Dirty reports whether the draft differs from the applied allocation.
func (s *Sheet) Dirty() bool { return s.Draft != s.Base }

// Add puts one point of the draft into a, if any is left.
func (s *Sheet) Add(a Attr) bool {
	if s.Points == 0 {
		return false
	}
	s.Draft[a]++
	s.Points--
	return true
}

// Remove takes back one drafted point of a. It never goes below the applied
// value.
func (s *Sheet) Remove(a Attr) bool {
	if s.Draft[a] <= s.Base[a] {
		return false
	}
	s.Draft[a]--
	s.Points++
	return true
}

// Apply commits the draft.
func (s *Sheet) Apply() {
	s.Base = s.Draft
	s.Total = s.Points
}

// Cancel restores the applied allocation.
func (s *Sheet) Cancel() {
	s.Draft = s.Base
	s.Points = s.Total
}

func effectText(e Effect) string { return fmt.Sprintf("%d%s", e.Value, e.Unit) }

// AttrLabel is attribute a's list text: its draft value, and the applied
// value when they differ.
func (s *Sheet) AttrLabel(a Attr) string {
	if s.Draft[a] != s.Base[a] {
		return fmt.Sprintf("%s %d (was %d)", AttrNames[a], s.Draft[a], s.Base[a])
	}
	return fmt.Sprintf("%s %d", AttrNames[a], s.Draft[a])
}

// AttrDetail is the pane for attribute a: points, the draft's state and what
// the draft does to each effect.
func (s *Sheet) AttrDetail(a Attr) []string {
	state := "Applied"
	if s.Dirty() {
		state = "Draft: not applied yet"
	}
	out := []string{
		fmt.Sprintf("%s %d -> %d", AttrNames[a], s.Base[a], s.Draft[a]),
		fmt.Sprintf("Points left: %d of %d", s.Points, s.Total),
		state,
	}
	return append(out, s.EffectLines()...)
}

// EffectLines shows each effect, with the draft's change when there is one.
func (s *Sheet) EffectLines() []string {
	cur, pre := s.Effects(), s.Preview()
	out := make([]string, len(cur))
	for i := range cur {
		out[i] = fmt.Sprintf("%s %s", cur[i].Name, effectText(cur[i]))
		if pre[i] != cur[i] {
			out[i] = fmt.Sprintf("%s %s -> %s", cur[i].Name, effectText(cur[i]), effectText(pre[i]))
		}
	}
	return out
}
