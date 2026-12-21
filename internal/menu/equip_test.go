package menu

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/sim"
)

// ringDialog opens the equip dialog on the Gauge Ring in the grid.
func ringDialog(t *testing.T) *Menu {
	t.Helper()
	m := gridMenu(t)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	want := []string{OptionFavourite, "Equip to Ring 1", "Equip to Ring 2", OptionClose}
	if m.Modal == nil || !slices.Equal(m.Modal.Options, want) {
		t.Fatalf("dialog %+v, want options %v", m.Modal, want)
	}
	return m
}

func choose(t *testing.T, m *Menu, option string) {
	t.Helper()
	i := slices.Index(m.Modal.Options, option)
	if i < 0 {
		t.Fatalf("no option %q in %v", option, m.Modal.Options)
	}
	for range i {
		tap(m, Buttons{Down: true})
	}
	tap(m, Buttons{Confirm: true})
}

func carried(m *Menu, name string) int { return m.Bag.Carried(m.Sheet, name) }

// Criterion 1: equip from Inventory into either ring slot, losing and
// duplicating nothing.
func TestEquipFromInventoryIntoEitherRing(t *testing.T) {
	for _, c := range []struct {
		option string
		slot   character.Slot
		item   int
	}{{"Equip to Ring 1", character.Ring1, 9}, {"Equip to Ring 2", character.Ring2, 10}} {
		m := ringDialog(t)
		rings := carried(m, "Gauge Ring") + carried(m, "Copper Ring")
		choose(t, m, c.option)
		if m.Modal != nil || m.Sheet.Worn[c.slot].Name != "Gauge Ring" {
			t.Fatalf("%s: modal %v, worn %q", c.option, m.Modal, m.Sheet.Worn[c.slot].Name)
		}
		if got := carried(m, "Gauge Ring") + carried(m, "Copper Ring"); got != rings {
			t.Errorf("%s: %d rings carried, want %d", c.option, got, rings)
		}
		if c.slot == character.Ring2 && !slices.ContainsFunc(m.Bag.Stacks(inventory.Gear), func(s inventory.Stack) bool { return s.Name == "Copper Ring" }) {
			t.Error("the displaced Copper Ring is not in the bag")
		}
		if m.Char.Item(c.item) != "ring" || m.Char.Title(c.item) != "Gauge Ring" {
			t.Errorf("%s: Character shows %q %q", c.option, m.Char.Item(c.item), m.Char.Title(c.item))
		}
		if n := len(m.Current().Items); n != m.Bag.Used(inventory.Gear) {
			t.Errorf("%s: the list has %d entries for %d stacks", c.option, n, m.Bag.Used(inventory.Gear))
		}
	}
}

// Criterion 1: cancelling changes nothing.
func TestEquipCancelChangesNothing(t *testing.T) {
	for _, cancel := range []func(*Menu){
		func(m *Menu) { choose(t, m, OptionClose) },
		func(m *Menu) { tap(m, Buttons{Cancel: true}) },
	} {
		m := ringDialog(t)
		worn, stacks := m.Sheet.Worn, slices.Clone(m.Bag.Stacks(inventory.Gear))
		cancel(m)
		if m.Modal != nil || m.Sheet.Worn != worn || !slices.Equal(m.Bag.Stacks(inventory.Gear), stacks) {
			t.Error("cancel changed the loadout")
		}
	}
}

// Criterion 2: both tabs refresh after an equip, a removal, sorting and
// reopening.
func TestBothTabsFollowTheLoadout(t *testing.T) {
	m := ringDialog(t)
	choose(t, m, "Equip to Ring 2")
	tap(m, pressX) // sort favourites first
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{Toggle: true}) // close and reopen
	tap(m, Buttons{PrevTab: true})
	if !m.CharacterActive() || m.Char.Title(10) != "Gauge Ring" {
		t.Fatalf("Character shows %q after reopening", m.Char.Title(10))
	}
	// Remove the ring on the Character screen.
	m.Char.Slot = 10
	tap(m, Buttons{Confirm: true}) // inspect
	if !m.Char.Detail {
		t.Fatalf("no popup: %+v", m.Char.Slot)
	}
	tap(m, pressX)
	if m.Sheet.Worn[character.Ring2].Name != "" || m.Char.Item(10) != charscreen.Empty {
		t.Fatalf("ring 2 still holds %q", m.Sheet.Worn[character.Ring2].Name)
	}
	tap(m, Buttons{NextTab: true})
	if !m.InventoryActive() {
		t.Fatal("not on the Inventory tab")
	}
	if n := len(m.Current().Items); n != m.Bag.Used(inventory.Gear) || carried(m, "Gauge Ring") != 1 || carried(m, "Copper Ring") != 1 {
		t.Errorf("Inventory has %d entries, %d Gauge Rings, %d Copper Rings", n, carried(m, "Gauge Ring"), carried(m, "Copper Ring"))
	}
	if !slices.ContainsFunc(m.Current().Items, func(it Item) bool { return it.Name == "Gauge Ring" }) {
		t.Error("the removed ring is not listed in the Inventory")
	}
}

// Criterion 2: a two-handed weapon counts once and clears the off hand.
func TestTwoHandedWeaponAcrossTabs(t *testing.T) {
	m := gridMenu(t)
	m.Bag.EquipPreset(m.Sheet, 3)
	m.Bag.EquipPreset(m.Sheet, 1)
	m.syncLoadout()
	i := slices.IndexFunc(m.Bag.Stacks(inventory.Gear), func(s inventory.Stack) bool { return s.Name == "Quayside Greatwrench" })
	if i < 0 {
		t.Fatal("no two-handed weapon in the bag")
	}
	m.place().Selected = i
	tap(m, Buttons{Confirm: true})
	choose(t, m, OptionEquip)
	if !m.Sheet.Linked() || m.Sheet.Worn[character.OffHand].Name != "" {
		t.Fatalf("hands %+v", m.Sheet.Worn)
	}
	if m.Char.Item(11) != charscreen.Linked || m.Char.Item(5) != charscreen.Staff || carried(m, "Quayside Greatwrench") != 1 {
		t.Errorf("Character shows %q and %q, %d carried", m.Char.Item(5), m.Char.Item(11), carried(m, "Quayside Greatwrench"))
	}
	if got, want := m.Char.Bonuses()["Attack"], 8; got != want {
		t.Errorf("Attack bonus %d, want %d: the weapon counts once", got, want)
	}
	if n := len(m.Current().Items); n != m.Bag.Used(inventory.Gear) {
		t.Errorf("Inventory lists %d entries for %d stacks", n, m.Bag.Used(inventory.Gear))
	}
}

// A full bag refuses an equip, says why and changes nothing.
func TestEquipInAFullBagExplainsAndChangesNothing(t *testing.T) {
	m := gridMenu(t)
	m.Bag.EquipPreset(m.Sheet, 3)
	m.Bag.EquipPreset(m.Sheet, 1)
	stacks := m.Bag.Stacks(inventory.Gear)
	i := slices.IndexFunc(stacks, func(s inventory.Stack) bool { return s.Name == "Pipe Wrench" })
	m.Bag.Remove(inventory.Gear, i) // both hands now need a new stack
	_ = stacks
	m.syncLoadout()
	m.Bag.Capacity[inventory.Gear] = m.Bag.Used(inventory.Gear)
	m.place().Selected = slices.IndexFunc(m.Bag.Stacks(inventory.Gear), func(s inventory.Stack) bool { return s.Name == "Quayside Greatwrench" })
	tap(m, Buttons{Confirm: true})
	worn, stacks := m.Sheet.Worn, slices.Clone(m.Bag.Stacks(inventory.Gear))
	choose(t, m, OptionEquip)
	if m.Modal == nil || len(m.Modal.Lines) == 0 {
		t.Fatalf("no explanation: %+v", m.Modal)
	}
	if m.Sheet.Worn != worn || !slices.Equal(m.Bag.Stacks(inventory.Gear), stacks) {
		t.Error("a refused equip changed the loadout")
	}
}

// Criterion 3: the dialog survives a controller drop and waits for every
// button to be released before it acts again.
func TestEquipDialogHoldsThroughReconnect(t *testing.T) {
	m := ringDialog(t)
	r := NewRouter(m)
	step := func(b Buttons, connected bool) { r.Route(sim.Command{}, b, connected) }
	tap(m, Buttons{Down: true})
	sel := m.Modal.Selected
	step(Buttons{}, false)
	step(Buttons{Confirm: true}, true)
	step(Buttons{Confirm: true}, true)
	if m.Modal == nil || m.Modal.Selected != sel || m.Sheet.Worn[character.Ring1].Name == "Gauge Ring" || !r.Holding() {
		t.Fatalf("a held button acted after the reconnect: modal %+v", m.Modal)
	}
	step(Buttons{}, true)
	if r.Holding() || m.Modal == nil || m.Modal.Selected != sel {
		t.Fatalf("after release: holding %v modal %+v", r.Holding(), m.Modal)
	}
	step(Buttons{Confirm: true}, true)
	step(Buttons{}, true)
	if m.Sheet.Worn[character.Ring1].Name != "Gauge Ring" {
		t.Errorf("Ring 1 holds %q after the confirmed equip", m.Sheet.Worn[character.Ring1].Name)
	}
}

// Criterion 3: the capture scenarios reach the equip, removal and refresh
// states they are named for, at native size, 2x and 3x.
func TestEquipScenarios(t *testing.T) {
	for _, c := range []struct {
		name   string
		screen [2]int
	}{{"ui-menu-navigation", [2]int{640, 360}}, {"ui-menu-lists", [2]int{1280, 720}}, {"ui-menu-sizes", [2]int{1920, 1080}}} {
		screen, s := replayScenario(t, c.name)
		if screen != c.screen {
			t.Errorf("%s is %v, want %v", c.name, screen, c.screen)
		}
		gauge := func(v shot) bool { return slices.Contains(v.Gear, "Gauge Ring x1") }
		a, d, e, ec, rc, ri := s["equip-select-gauge-ring"], s["equip-dialog"], s["equip-ring2-inventory"], s["equip-ring2-character"], s["remove-ring2-character"], s["remove-ring2-inventory"]
		switch {
		case a.Menu.Tab != tabInventory || a.Menu.Cat != catGear || !gauge(a) || a.Worn[character.Ring2].Name != "Copper Ring":
			t.Errorf("%s select: %+v", c.name, a.Menu)
		case d.Menu.Modal == nil || !slices.Contains(d.Menu.Modal.Options, "Equip to Ring 2"):
			t.Errorf("%s dialog: %+v", c.name, d.Menu.Modal)
		case e.Worn[character.Ring2].Name != "Gauge Ring" || gauge(e) || !slices.Contains(e.Gear, "Copper Ring x1"):
			t.Errorf("%s equipped: %v %v", c.name, e.Worn[character.Ring2], e.Gear)
		case ec.Menu.Tab != 0 || ec.Worn[character.Ring2].Name != "Gauge Ring" || ec.Char.Slot != 10 || !ec.Char.Detail:
			t.Errorf("%s character after equip: %+v", c.name, ec.Char)
		case rc.Worn[character.Ring2].Name != "" || rc.Char.Item(10) != charscreen.Empty || !gauge(rc):
			t.Errorf("%s removed: %v %v", c.name, rc.Worn[character.Ring2], rc.Gear)
		case ri.Menu.Tab != tabInventory || !gauge(ri) || !slices.Contains(ri.Gear, "Copper Ring x1"):
			t.Errorf("%s inventory after removal: %v", c.name, ri.Gear)
		}
	}
}

// The Character screen's hand picker changes the shared hands and keeps every
// item: the ones it sets aside go to the bag.
func TestHandPickerKeepsTheSharedLoadout(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	tap(m, Buttons{Toggle: true})
	c := m.Char
	c.Slot, c.Detail = charscreen.MainHand, true
	before := map[string]int{}
	for _, n := range []string{"Pipe Wrench", "Brass Buckler", "Quayside Greatwrench"} {
		before[n] = carried(m, n)
	}
	tap(m, Buttons{Confirm: true}) // Change hands
	if !c.Picking {
		t.Fatal("the picker did not open")
	}
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Confirm: true}) // Two-handed
	if !m.Sheet.Linked() || c.Item(charscreen.OffHand) != charscreen.Linked || c.Pair != 2 {
		t.Fatalf("two-handed not worn: %+v %d", m.Sheet.Worn[character.MainHand], c.Pair)
	}
	if carried(m, "Brass Buckler") != 1 || carried(m, "Pipe Wrench") != before["Pipe Wrench"] {
		t.Errorf("hands lost items: %d buckler, %d wrench", carried(m, "Brass Buckler"), carried(m, "Pipe Wrench"))
	}
	if n := len(m.Tabs[tabInventory].Categories[catGear].Items); n != m.Bag.Used(inventory.Gear) {
		t.Errorf("Inventory lists %d entries for %d stacks", n, m.Bag.Used(inventory.Gear))
	}
}
