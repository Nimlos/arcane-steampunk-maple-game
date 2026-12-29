// Package charscreen is the Character 03 screen: a local sample fixture of
// twelve equipment slots, the hand picker, five attributes, the Effects list
// and their dialogs, and the display list that draws them from the approved
// artwork. It is a visual fixture only: no combat formulas, persistence or
// link to the expedition model. It never imports Ebitengine, reads no device
// and no clock.
package charscreen

import (
	"image"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/inventory"
)

// Item IDs, which are also the sprite names.
const (
	Empty  = "empty"
	Linked = "linked"
	Staff  = "staff"
)

// The hand slots, and the number of slots. Slots 0-5 are the left column.
const (
	MainHand = 5
	OffHand  = 11
	Slots    = 12
)

// Labels are the slot names.
var Labels = [Slots]string{"Head", "Chest", "Gloves", "Pants", "Boots", "Main hand",
	"Cape", "Necklace", "Trinket", "Ring 1", "Ring 2", "Off hand"}

var titles = map[string]string{"goggles": "Brass Goggles", "chest": "Courier Jacket", "gloves": "Courier Gloves",
	"pants": "Dockside Trousers", "boots": "Quayside Boots", "blade": "Quayside Blade", "cape": "Traveller’s Mantle",
	"pendant": "Aether Pendant", "bag": "Leather Satchel", "ring": "Violet Ring", Empty: "Empty slot",
	"shield": "Harbour Shield", "knife": "Tideknife", Staff: "Aether Staff", Linked: "Linked to staff"}

// Pairs are the three hand pairings, main then off, and PairNames their names.
var (
	Pairs     = [3][2]string{{"blade", "shield"}, {"blade", "knife"}, {Staff, Linked}}
	PairNames = [3]string{"Blade & shield", "Dual wield", "Two-handed staff"}
)

// Bonus is one sample item bonus.
type Bonus struct {
	Stat  string
	Value int
}

var bonuses = map[string][]Bonus{
	"goggles": {{"Intelligence", 2}, {"Luck", 1}}, "chest": {{"Defence", 6}, {"Vitality", 2}},
	"gloves": {{"Dexterity", 2}, {"Attack", 1}}, "pants": {{"Defence", 3}, {"Vitality", 1}},
	"boots": {{"Defence", 2}, {"Dexterity", 1}}, "blade": {{"Attack", 8}, {"Strength", 2}},
	"cape": {{"Defence", 2}, {"Luck", 1}}, "pendant": {{"Intelligence", 3}, {"Vitality", 1}},
	"bag": {{"Vitality", 2}, {"Luck", 1}}, "ring": {{"Luck", 2}, {"Dexterity", 1}},
	"shield": {{"Defence", 5}, {"Vitality", 2}}, "knife": {{"Attack", 4}, {"Dexterity", 2}},
	Staff: {{"Attack", 6}, {"Intelligence", 5}},
}

// StatNames are the five attributes.
var StatNames = [5]string{"Strength", "Dexterity", "Intelligence", "Vitality", "Luck"}

// StartPoints is the sample's unspent points.
const StartPoints = 3

// Readout is the live character's numbers for the screen: the same values
// combat uses. Level, HP, MP, the basic hit and the gear's defence change.
type Readout struct {
	Level, HP, MaxHP, MP, MaxMP int
	Hit, Guard                  int
}

// StatHints say what one point of each attribute does, in row order.
var StatHints = [5]string{
	"+1 damage on every attack",
	"Recorded only: no effect yet",
	"Recorded only: no effect yet",
	"+5 maximum HP; current HP stays",
	"Recorded only: no effect yet",
}

// Effect is one sample active effect. Seconds is -1 when permanent.
type Effect struct {
	Name, Source, Stat string
	Value, Seconds     int
}

var sampleEffects = []Effect{
	{"Steady hand", "Skill · Self", "Dexterity", 3, 840},
	{"Dented armour", "Enemy · Dewclaw", "Defence", -4, 8},
	{"Violet charm", "Gear · Violet Ring", "Luck", 2, -1},
	{"Aether surge", "Party · Elin", "Intelligence", 5, 45},
	{"Weakened", "Enemy · Dewclaw", "Strength", -2, 12},
	{"Iron resolve", "Skill · Self", "Vitality", 4, 180},
	{"Rally", "Party · Orin", "Attack", 3, 33},
}

// The sample Effects lists the review key cycles through.
const (
	ListAll = iota
	ListLast
	ListEmpty
	ListMissing
	listCount
)

// Dialog is which confirmation is open.
type Dialog int

// The dialogs.
const (
	NoDialog Dialog = iota
	// CancelDialog asks before X discards changes on several attributes.
	CancelDialog
	// LeaveDialog protects a draft on the way out.
	LeaveDialog
)

// Exit is where a press leads out of the screen.
type Exit int

// The exits.
const (
	Stay Exit = iota
	Close
	PrevTab
	NextTab
)

// leave is what a LeaveDialog continues to.
type leave struct {
	exit Exit
	// slot is the slot a pointer chose, or -1.
	slot int
}

// Input is one tick's fresh presses.
type Input struct {
	Up, Down, Left, Right bool
	A, B, X, Y            bool
	PrevTab, NextTab      bool
	Toggle                bool
	// Click is a pointer press at a logical pixel, or nil.
	Click *image.Point
	// The review fixtures: fail the next commit, pass ten seconds of effect
	// time, and show the next sample Effects list.
	FailNext, Skip, CycleList bool
}

// State is the screen's state.
type State struct {
	// Slot is the focused slot. Selected is false after a pointer deselects,
	// and Detail while the item popup is open.
	Slot             int
	Selected, Detail bool
	// Pair is the equipped hand pairing; Picking and Pick the hand picker.
	Pair    int
	Picking bool
	Pick    int
	// Editing is the attributes pane having the focus, on Row.
	Editing bool
	Row     int
	// Base is the applied allocation, Delta the draft on top of it and Pool
	// the points not yet applied.
	Base, Delta [5]int
	Pool        int
	Dialog      Dialog
	Choice      int
	// Failed is set after a failed commit until the next press.
	Failed   bool
	failNext bool
	to       leave
	// Effects overlay.
	Effects           bool
	Entries           []Effect
	Missing           bool
	Focused, ScrollAt int
	list              int
	// Sheet and Bag, when set, are the loadout the Inventory tab shares: the
	// slots show what the sheet wears, the hand picker and Remove change it
	// and move items to and from the bag.
	Sheet *character.Sheet
	Bag   *inventory.Bag
	// Read, when set, makes the screen show the live character: it returns
	// the numbers for an attribute allocation, and Commit spends a draft in
	// the world, reporting whether it was accepted. Apply fails, and keeps the
	// draft, when Commit refuses.
	Read   func(alloc [5]int) Readout
	Commit func(delta [5]int) bool
	// pressed is the adjust button shown down (2*row+add), for pressTicks.
	pressed, pressTicks int
}

// New returns the sample screen, on the main hand.
func New() *State {
	s := &State{Slot: MainHand, Selected: true, Base: [5]int{12, 10, 8, 14, 6}, Pool: StartPoints}
	s.load(ListAll)
	return s
}

func (s *State) load(list int) {
	s.list, s.Missing, s.Entries = list, list == ListMissing, nil
	switch list {
	case ListAll:
		s.Entries = append(s.Entries, sampleEffects...)
	case ListLast:
		s.Entries = append(s.Entries, sampleEffects[1])
	}
	s.Focused, s.ScrollAt = 0, 0
}

// SetLive shows the live character: its applied attributes and points to
// spend, with no sample effects. It drops any draft. A nil read goes back to
// the sample screen, whose own values the caller keeps through Study.
func (s *State) SetLive(base [5]int, pool int) {
	s.Base, s.Pool, s.Delta = base, pool, [5]int{}
	s.Dialog, s.Failed = NoDialog, false
	s.load(ListEmpty)
}

// Study is the sample screen's attributes, points and effects list.
type Study struct {
	Base, Delta [5]int
	Pool, List  int
}

// Study returns the sample values to bring back after a live view.
func (s *State) Study() Study { return Study{s.Base, s.Delta, s.Pool, s.list} }

// RestoreStudy brings the sample values back.
func (s *State) RestoreStudy(v Study) {
	s.Base, s.Delta, s.Pool = v.Base, v.Delta, v.Pool
	s.Dialog, s.Failed = NoDialog, false
	s.load(v.List)
}

// Readout is the numbers to show for the draft, and whether the screen is live.
func (s *State) Readout() (Readout, bool) {
	if s.Read == nil {
		return Readout{}, false
	}
	var a [5]int
	for i := range a {
		a[i] = s.Base[i] + s.Delta[i]
	}
	return s.Read(a), true
}

// Reopen closes every overlay when the menu opens again. The slot, row,
// equipment and applied points are kept.
func (s *State) Reopen() {
	s.Detail, s.Picking, s.Effects, s.Editing, s.Failed, s.Selected = false, false, false, false, false, true
	s.Dialog = NoDialog
}

// Attach makes the screen show and change the shared loadout.
func (s *State) Attach(sh *character.Sheet, b *inventory.Bag) {
	s.Sheet, s.Bag = sh, b
	s.sync()
}

// sync follows the sheet's hands: the scene shows the stance that fits them.
func (s *State) sync() {
	if s.Sheet == nil {
		return
	}
	switch {
	case s.Sheet.Linked():
		s.Pair = 2
	case s.Sheet.Worn[character.OffHand].Hands == character.Shield:
		s.Pair = 0
	default:
		s.Pair = 1
	}
}

// Equipped is the hand pairing that is worn, or -1 when the hands match none
// of the picker's pairings.
func (s *State) Equipped() int {
	if s.Sheet == nil {
		return s.Pair
	}
	if p := s.Sheet.Preset; p >= 1 && p <= len(Pairs) {
		return p - 1
	}
	return -1
}

// sprite is the art for an item worn in slot.
func sprite(slot int, it character.Item) string {
	if it.Name == "" {
		return Empty
	}
	switch character.Slot(slot) {
	case character.Head:
		return "goggles"
	case character.Chest:
		return "chest"
	case character.Gloves:
		return "gloves"
	case character.Pants:
		return "pants"
	case character.Boots:
		return "boots"
	case character.Cape:
		return "cape"
	case character.Necklace:
		return "pendant"
	case character.Trinket:
		return "bag"
	case character.Ring1, character.Ring2:
		return "ring"
	case character.MainHand:
		if it.Hands == character.TwoHanded {
			return Staff
		}
		return "blade"
	}
	if it.Hands == character.Shield {
		return "shield"
	}
	return "knife"
}

// Title is the name of what slot i shows.
func (s *State) Title(i int) string {
	if s.Sheet == nil {
		return titles[s.Item(i)]
	}
	it, _ := s.Sheet.Occupant(character.Slot(i))
	if it.Name == "" {
		return titles[Empty]
	}
	return it.Name
}

// pairTitle names the items of hand pairing i.
func (s *State) pairTitle(i int) string {
	if s.Sheet == nil {
		return pairTitles(i)
	}
	p := character.Presets[i+1]
	if p.Off.Name == "" {
		return p.Main.Name
	}
	return p.Main.Name + "  /  " + p.Off.Name
}

// slotBonuses are the bonuses slot i's item gives.
func (s *State) slotBonuses(i int) []Bonus {
	if s.Sheet == nil {
		return bonuses[s.Item(i)]
	}
	it, _ := s.Sheet.Occupant(character.Slot(i))
	var out []Bonus
	if it.Attack != 0 {
		out = append(out, Bonus{"Attack", it.Attack})
	}
	if it.Defence != 0 {
		out = append(out, Bonus{"Defence", it.Defence})
	}
	return out
}

// Removable reports whether slot i holds an item that Remove can take off.
func (s *State) Removable(i int) bool {
	if s.Sheet == nil || s.Bag == nil {
		return false
	}
	it, _ := s.Sheet.Occupant(character.Slot(i))
	return it.Name != ""
}

// remove takes slot i's item off and into the bag, keeping the focus.
func (s *State) remove(i int) {
	s.Failed = false
	if !s.Removable(i) {
		return
	}
	if err := s.Bag.Unequip(s.Sheet, character.Slot(i)); err != nil {
		s.Failed = true
		return
	}
	s.sync()
}

// Item is the ID of what slot i shows.
func (s *State) Item(i int) string {
	if s.Sheet != nil {
		it, linked := s.Sheet.Occupant(character.Slot(i))
		if linked {
			return Linked
		}
		return sprite(i, it)
	}
	return [Slots]string{"goggles", "chest", "gloves", "pants", "boots", Pairs[s.Pair][0],
		"cape", "pendant", "bag", "ring", Empty, Pairs[s.Pair][1]}[i]
}

// Bonuses totals the sample bonuses of the equipped items. The linked off
// hand is the main hand's item, so it adds nothing.
func (s *State) Bonuses() map[string]int {
	out := map[string]int{}
	for i := range Slots {
		if s.Sheet != nil {
			if _, linked := s.Sheet.Occupant(character.Slot(i)); linked {
				continue
			}
		}
		for _, b := range s.slotBonuses(i) {
			out[b.Stat] += b.Value
		}
	}
	return out
}

// Spent is the number of drafted points.
func (s *State) Spent() int {
	n := 0
	for _, d := range s.Delta {
		n += d
	}
	return n
}

// Left is the points still to spend.
func (s *State) Left() int { return s.Pool - s.Spent() }

func (s *State) editedRows() int {
	n := 0
	for _, d := range s.Delta {
		if d != 0 {
			n++
		}
	}
	return n
}

// Options are the open dialog's choices.
func (s *State) Options() []string {
	switch s.Dialog {
	case CancelDialog:
		return []string{"Keep editing", "Discard changes"}
	case LeaveDialog:
		return []string{"Keep editing", "Apply and leave", "Discard and leave"}
	}
	return nil
}

// apply commits the draft, unless a failure is armed.
func (s *State) apply() bool {
	if s.failNext {
		s.failNext, s.Failed = false, true
		return false
	}
	if s.Commit != nil && !s.Commit(s.Delta) {
		s.Failed = true
		return false
	}
	s.Pool = s.Left()
	for i, d := range s.Delta {
		s.Base[i] += d
	}
	s.Delta = [5]int{}
	return true
}

// Step advances the screen by one tick and reports whether it leaves.
func (s *State) Step(in Input) Exit {
	if s.pressTicks > 0 {
		s.pressTicks--
	}
	if in.FailNext {
		s.failNext = true
	}
	if in.Skip && s.Effects {
		s.advance(10)
	}
	if in.CycleList {
		s.load((s.list + 1) % listCount)
	}
	// One axis per tick: vertical wins.
	dir := 0
	if in.Up != in.Down {
		dir = 1
		if in.Up {
			dir = -1
		}
		in.Left, in.Right = false, false
	}
	if in.Toggle || in.PrevTab || in.NextTab {
		return s.requestLeave(in)
	}
	if in.Click != nil {
		return s.click(*in.Click)
	}
	if !(in.A || in.B || in.X || in.Y || in.Left || in.Right || dir != 0) {
		return Stay
	}
	switch {
	case s.Effects:
		s.stepEffects(in, dir)
	case s.Dialog != NoDialog:
		return s.stepDialog(in, dir)
	case s.Picking:
		s.stepPicker(in, dir)
	case in.Y:
		s.Effects, s.Failed = true, false
	case s.Editing:
		s.stepAttributes(in, dir)
	default:
		return s.stepGear(in, dir)
	}
	return Stay
}

func (s *State) requestLeave(in Input) Exit {
	exit := Close
	switch {
	case in.Toggle:
	case in.PrevTab:
		exit = PrevTab
	default:
		exit = NextTab
	}
	if s.Dialog != NoDialog {
		return Stay
	}
	if s.Spent() > 0 {
		s.Effects, s.Picking = false, false
		s.ask(LeaveDialog, leave{exit, -1})
		return Stay
	}
	s.Reopen()
	return exit
}

func (s *State) ask(d Dialog, to leave) {
	s.Dialog, s.Choice, s.to, s.Failed = d, 0, to, false
}

func (s *State) stepDialog(in Input, dir int) Exit {
	switch {
	case in.B:
		s.Dialog, s.Failed = NoDialog, false
	case in.A:
		return s.choose()
	case dir != 0:
		s.Choice = max(0, min(s.Choice+dir, len(s.Options())-1))
		s.Failed = false
	}
	return Stay
}

func (s *State) choose() Exit {
	s.Failed = false
	if s.Choice == 0 {
		s.Dialog = NoDialog
		return Stay
	}
	if s.Dialog == CancelDialog {
		s.Delta, s.Dialog = [5]int{}, NoDialog
		return Stay
	}
	if s.Choice == 1 {
		if !s.apply() {
			return Stay
		}
	} else {
		s.Delta = [5]int{}
	}
	s.Dialog, s.Editing = NoDialog, false
	if s.to.slot >= 0 {
		s.selectSlot(s.to.slot)
	}
	if s.to.exit != Stay {
		s.Reopen()
	}
	return s.to.exit
}

func (s *State) stepPicker(in Input, dir int) {
	switch {
	case in.B:
		s.Picking, s.Failed = false, false
	case in.A:
		s.equip()
	case dir != 0:
		s.Pick = max(0, min(s.Pick+dir, len(Pairs)-1))
		s.Failed = false
	}
}

// equip changes both hands at once, keeping the focus on the invoking hand.
func (s *State) equip() {
	if s.Pick == s.Equipped() {
		return
	}
	s.Failed = false
	if s.failNext {
		s.failNext, s.Failed = false, true
		return
	}
	if s.Sheet != nil {
		if s.Bag.EquipPreset(s.Sheet, s.Pick+1) != nil {
			s.Failed = true
			return
		}
		s.sync()
		s.Picking, s.Detail = false, false
		return
	}
	s.Pair, s.Picking, s.Detail = s.Pick, false, false
}

func (s *State) stepAttributes(in Input, dir int) {
	switch {
	case dir != 0:
		s.Row, s.Failed = max(0, min(s.Row+dir, 4)), false
	case in.Left || in.Right:
		s.adjust(in.Right)
	case in.A:
		s.Failed = false
		if s.Spent() > 0 {
			s.apply()
		}
	case in.X:
		s.Failed = false
		if s.editedRows() > 1 {
			s.ask(CancelDialog, leave{Stay, -1})
		} else {
			s.Delta = [5]int{}
		}
	case in.B:
		s.Failed = false
		if s.Spent() > 0 {
			s.ask(LeaveDialog, leave{Stay, -1})
		} else {
			s.Editing = false
		}
	}
}

func (s *State) canAdjust(row int, add bool) bool {
	if add {
		return s.Left() > 0
	}
	return s.Delta[row] > 0
}

func (s *State) adjust(add bool) {
	s.Failed = false
	if !s.canAdjust(s.Row, add) {
		return
	}
	d := -1
	s.pressed = 2 * s.Row
	if add {
		d, s.pressed = 1, s.pressed+1
	}
	s.Delta[s.Row] += d
	s.pressTicks = 7
}

func hand(slot int) bool { return slot == MainHand || slot == OffHand }

func (s *State) selectSlot(i int) { s.Slot, s.Selected, s.Detail = i, true, true }

func (s *State) stepGear(in Input, dir int) Exit {
	switch {
	case in.X && s.Detail && s.Sheet != nil:
		// With the loadout shared, X in the item popup removes the item.
		s.remove(s.Slot)
	case in.X:
		s.Editing, s.Detail, s.Selected = true, false, true
	case in.B:
		if !s.Detail {
			s.Reopen()
			return Close
		}
		s.Detail = false
	case in.A:
		switch {
		case s.Detail && hand(s.Slot):
			s.openPicker()
		case s.Detail:
			s.Detail, s.Selected = false, false
		default:
			s.Detail, s.Selected = true, true
		}
	default:
		row, col := s.Slot%6, s.Slot/6*6
		if in.Left {
			col = 0
		}
		if in.Right {
			col = 6
		}
		s.Slot, s.Selected = col+max(0, min(row+dir, 5)), true
	}
	return Stay
}

func (s *State) openPicker() {
	if !hand(s.Slot) {
		s.Slot = MainHand
	}
	s.Pick, s.Picking, s.Failed = max(0, s.Equipped()), true, false
}

func (s *State) stepEffects(in Input, dir int) {
	switch {
	case in.B || in.Y:
		s.Effects = false
	case in.A && s.Missing:
		s.load(ListAll)
	case dir != 0:
		s.Focused += dir
		s.showFocused()
	}
}

func (s *State) showFocused() {
	n := len(s.Entries)
	s.Focused = max(0, min(s.Focused, n-1))
	s.ScrollAt = max(0, min(s.ScrollAt, s.Focused, n-4))
	s.ScrollAt = max(s.ScrollAt, s.Focused-3)
}

// advance passes seconds of sample effect time. An expired focus moves to the
// next effect, or the previous one when it was last.
func (s *State) advance(seconds int) {
	var kept []Effect
	target := -1
	for i, e := range s.Entries {
		if e.Seconds >= 0 {
			if e.Seconds -= seconds; e.Seconds <= 0 {
				continue
			}
		}
		if i >= s.Focused && target < 0 {
			target = len(kept)
		}
		kept = append(kept, e)
	}
	if target < 0 {
		target = len(kept) - 1
	}
	s.Entries, s.Focused = kept, target
	s.showFocused()
}

func (s *State) click(p image.Point) Exit {
	in := func(x0, y0, x1, y1 int) bool { return p.In(image.Rect(x0, y0, x1, y1)) }
	switch {
	case s.Effects:
		for i := range 4 {
			if n := s.ScrollAt + i; n < len(s.Entries) && in(108, 86+49*i, 530, 131+49*i) {
				s.Focused = n
			}
		}
		if in(108, 286, 530, 312) {
			s.Effects = false
		} else if s.Missing && in(258, 184, 382, 217) {
			s.load(ListAll)
		}
	case s.Dialog != NoDialog:
		for i := range s.Options() {
			if y := s.buttonY(i); in(171, y, 469, y+32) {
				s.Choice = i
				return s.choose()
			}
		}
	case s.Picking:
		for i := range Pairs {
			if in(129, 100+55*i, 511, 150+55*i) {
				s.Pick = i
				s.equip()
			}
		}
	case s.Detail && !s.Editing && in(353, 97, 629, 305):
		r := buttons(s.Sheet != nil, s.Slot)
		if hand(s.Slot) && p.In(r.change) {
			s.openPicker()
		} else if s.Sheet != nil && p.In(r.remove) {
			s.remove(s.Slot)
		} else if p.In(r.close) {
			s.Detail = false
		}
	case in(434, 105, 488, 127):
		s.Effects = true
	case in(360, 130, 624, 250):
		s.Editing, s.Detail, s.Selected, s.Row = true, false, true, (p.Y-130)/24
		if p.X >= 494 && p.X < 511 {
			s.adjust(false)
		} else if p.X >= 601 && p.X < 618 {
			s.adjust(true)
		}
	default:
		for i := range Slots {
			if !p.In(slotRect(i)) {
				continue
			}
			if s.Editing && s.Spent() > 0 {
				s.ask(LeaveDialog, leave{Stay, i})
				break
			}
			s.Editing = false
			// Choosing the inspected item again clears the inspection and
			// leaves it equipped.
			if s.Detail && s.Slot == i {
				s.Detail, s.Selected = false, false
			} else {
				s.selectSlot(i)
			}
		}
	}
	return Stay
}

// The popup's buttons. With a shared loadout there is a Remove button too,
// and the hand slots' Change hands button gives it room.
type popupButtons struct{ change, remove, close image.Rectangle }

func buttons(shared bool, slot int) popupButtons {
	box := func(x, w int) image.Rectangle { return image.Rect(x, 272, x+w, 296) }
	switch {
	case shared && hand(slot):
		return popupButtons{box(372, 102), box(478, 68), box(550, 70)}
	case shared:
		return popupButtons{remove: box(371, 70), close: box(448, 86)}
	case hand(slot):
		return popupButtons{change: box(375, 138), close: box(524, 86)}
	}
	return popupButtons{close: box(448, 86)}
}

func slotRect(i int) image.Rectangle {
	x, y := 20, 45+i%6*42
	if i >= 6 {
		x = 288
	}
	return image.Rect(x, y, x+38, y+38)
}

func (s *State) buttonY(i int) int {
	y := 136 + 38*i
	if s.Dialog == CancelDialog {
		y += 19
	}
	return y
}
