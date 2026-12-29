package menu

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

// liveMenu is the expedition's menu open on the Inventory grid.
func liveMenu(t *testing.T) *Menu {
	t.Helper()
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseInventoryGrid()
	m.UseLiveJournal(quest.New(nil))
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{NextTab: true})
	if !m.InventoryActive() {
		t.Fatal("the live Inventory is not active")
	}
	return m
}

func inventoryTexts(t *testing.T, m *Menu) []string {
	t.Helper()
	var out []string
	for _, o := range m.InventoryOps(newGameFont(t)) {
		if o.Kind == charscreen.Text {
			out = append(out, o.Text)
		}
	}
	return out
}

func gearNames(m *Menu) []string {
	var out []string
	for _, s := range m.Bag.Stacks(inventory.Gear) {
		out = append(out, s.Name)
	}
	return out
}

// Criterion 1: the live kit, contract counts and letter, with no sample stock.
func TestLiveInventoryShowsKitCountsAndLetter(t *testing.T) {
	m := liveMenu(t)
	if !slices.Equal(gearNames(m), []string{"Gauge Ring"}) {
		t.Fatalf("gear %v", gearNames(m))
	}
	for c := inventory.Consumables; c < inventory.CategoryCount; c++ {
		if m.Bag.Used(c) != 0 {
			t.Errorf("sample stock in %s", c)
		}
	}
	sh := m.Sheet
	if sh.Worn[character.MainHand].Name != "" || sh.Worn[character.OffHand].Name != "" || sh.Worn[character.Ring1].Name != "" || sh.Worn[character.Ring2].Name != "" {
		t.Fatalf("the opening is not unarmed and ringless: %+v", sh.Worn)
	}
	if sh.Worn[character.Cape].Name != "Blue cape" || sh.Worn[character.Boots].Name != "Travelling boots" {
		t.Fatalf("cape and boots: %+v", sh.Worn)
	}
	if g := m.Bag.Stacks(inventory.Gear)[0]; g.Attack != 2 || g.Defence != 1 || !g.Loan {
		t.Fatalf("ring %+v", g)
	}
	m.SyncKit(Kit{Active: 1, Filed: 2})
	got := strings.Join(inventoryTexts(t, m), "|")
	for _, want := range []string{"Contracts 1  ·  Reports 2", "Rings  1 empty  ·  2 empty", "Playtest loan  ·  no level needed"} {
		if !strings.Contains(got, want) {
			t.Errorf("screen lacks %q in %q", want, got)
		}
	}
	tap(m, Buttons{ZL: true}) // Junk, then back through Quest Items
	tap(m, Buttons{ZL: true})
	if inventory.Category(m.Category()) != inventory.QuestItems || !slices.Contains(inventoryTexts(t, m), "No letters in your satchel.") {
		t.Fatalf("category %d texts %v", m.Category(), inventoryTexts(t, m))
	}
	m.SyncKit(Kit{Active: 0, Filed: 3, Letter: "Thanks."})
	if it := m.Bag.Stacks(inventory.QuestItems); len(it) != 1 || it[0].Name != LetterName || !strings.Contains(it[0].Note, "Thanks.") {
		t.Fatalf("letter %+v", it)
	}
	m.SyncKit(Kit{Filed: 3})
	if m.Bag.Used(inventory.QuestItems) != 0 {
		t.Error("the letter stayed after its condition went away")
	}
}

// Criterion 2: compare either ring slot, empty or occupied.
func TestLiveCompareEitherRingSlot(t *testing.T) {
	m := liveMenu(t)
	detail := func() string { return strings.Join(m.Selected().Detail, "|") }
	if !strings.Contains(detail(), "Compare with Ring 1: empty") || !strings.Contains(detail(), "Attack +2") {
		t.Fatalf("detail %s", detail())
	}
	tap(m, pressY)
	if !strings.Contains(detail(), "Compare with Ring 2: empty") {
		t.Fatalf("detail %s", detail())
	}
	m.Sheet.Worn[character.Ring2] = character.Item{Name: "Copper Ring", Attack: 1}
	m.refreshInventory()
	if !strings.Contains(detail(), "Compare with Ring 2: Copper Ring") || !strings.Contains(detail(), "Attack +1") {
		t.Fatalf("detail %s", detail())
	}
}

// Criterion 2: equip, replace and remove through the live dialogs, with the
// bag and the sheet agreeing, and the same ring never duplicated.
func TestLiveEquipReplaceRemove(t *testing.T) {
	m := liveMenu(t)
	tap(m, Buttons{Confirm: true})
	if want := []string{OptionFavourite, "Equip to Ring 1", "Equip to Ring 2", OptionClose}; !slices.Equal(m.Modal.Options, want) {
		t.Fatalf("options %v", m.Modal.Options)
	}
	choose(t, m, "Equip to Ring 2")
	if m.Sheet.Worn[character.Ring2].Name != "Gauge Ring" || m.Bag.Used(inventory.Gear) != 0 || carried(m, "Gauge Ring") != 1 {
		t.Fatalf("equip: %+v bag %v", m.Sheet.Worn, gearNames(m))
	}
	// An empty Gear grid still reaches the worn ring.
	if !slices.Contains(inventoryTexts(t, m), "Nothing carried") || !slices.Contains(inventoryTexts(t, m), "Rings") {
		t.Fatalf("texts %v", inventoryTexts(t, m))
	}
	tap(m, Buttons{Confirm: true})
	if want := []string{"Remove Ring 2: Gauge Ring", OptionClose}; m.Modal == nil || !slices.Equal(m.Modal.Options, want) {
		t.Fatalf("dialog %+v", m.Modal)
	}
	choose(t, m, "Remove Ring 2: Gauge Ring")
	if m.Modal != nil || m.Sheet.Worn[character.Ring2].Name != "" || !slices.Equal(gearNames(m), []string{"Gauge Ring"}) {
		t.Fatalf("remove: %+v bag %v", m.Sheet.Worn, gearNames(m))
	}
	if got := carried(m, "Gauge Ring"); got != 1 {
		t.Fatalf("%d Gauge Rings", got)
	}
}

// Criterion 2: two occupied slots, with both rings in the bag's reach.
func TestLiveTwoOccupiedRingSlots(t *testing.T) {
	m := liveMenu(t)
	m.Sheet.Worn[character.Ring1] = character.Item{Name: "Gauge Ring", Attack: 2, Defence: 1}
	m.Sheet.Worn[character.Ring2] = character.Item{Name: "Copper Ring"}
	m.Bag.Remove(inventory.Gear, 0)
	m.syncLoadout()
	tap(m, Buttons{Confirm: true})
	want := []string{"Remove Ring 1: Gauge Ring", "Remove Ring 2: Copper Ring", OptionClose}
	if m.Modal == nil || !slices.Equal(m.Modal.Options, want) {
		t.Fatalf("dialog %+v", m.Modal)
	}
	choose(t, m, "Remove Ring 1: Gauge Ring")
	if m.Sheet.Worn[character.Ring1].Name != "" || m.Sheet.Worn[character.Ring2].Name != "Copper Ring" || !slices.Equal(gearNames(m), []string{"Gauge Ring"}) {
		t.Fatalf("%+v %v", m.Sheet.Worn, gearNames(m))
	}
	// Equipping the loan over the Copper Ring replaces it and returns it.
	tap(m, Buttons{Confirm: true})
	choose(t, m, "Equip to Ring 2")
	if m.Sheet.Worn[character.Ring2].Name != "Gauge Ring" || !slices.Equal(gearNames(m), []string{"Copper Ring"}) {
		t.Fatalf("replace: %+v %v", m.Sheet.Worn, gearNames(m))
	}
	if !strings.Contains(strings.Join(m.Selected().Detail, "|"), "Compare with Ring 1: empty") {
		t.Errorf("detail %v", m.Selected().Detail)
	}
}

// Criterion 2: cancel and a full bag change no counts.
func TestLiveCancelAndFullBagPreserveCounts(t *testing.T) {
	m := liveMenu(t)
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Cancel: true})
	if m.Modal != nil || !slices.Equal(gearNames(m), []string{"Gauge Ring"}) || m.Sheet.Worn[character.Ring1].Name != "" {
		t.Fatal("cancel changed the kit")
	}
	m.Sheet.Worn[character.Ring2] = character.Item{Name: "Copper Ring"}
	fill(m)
	m.syncLoadout()
	before, worn := slices.Clone(gearNames(m)), m.Sheet.Worn
	m.place().Selected = 0
	tap(m, Buttons{Confirm: true})
	i := slices.Index(m.Modal.Options, "Remove Ring 2: Copper Ring")
	if i < 0 {
		t.Fatalf("options %v", m.Modal.Options)
	}
	for range i {
		tap(m, Buttons{Down: true})
	}
	tap(m, Buttons{Confirm: true})
	if m.Modal == nil || len(m.Modal.Lines) == 0 || m.Modal.Lines[0] != inventory.ErrBagFull.Error() {
		t.Fatalf("modal %+v", m.Modal)
	}
	if !slices.Equal(slices.Sorted(slices.Values(gearNames(m))), slices.Sorted(slices.Values(before))) || m.Sheet.Worn != worn {
		t.Error("a full bag changed the counts")
	}
	if !slices.Contains(inventoryTexts(t, m), inventory.ErrBagFull.Error()) {
		t.Error("the full bag is not explained on screen")
	}
}

// fill puts filler gear in the bag until it holds exactly its capacity.
func fill(m *Menu) {
	for n := 0; m.Bag.Used(inventory.Gear) < m.Bag.Capacity[inventory.Gear]; n++ {
		m.Bag.Add(inventory.Gear, inventory.Stack{Name: "Filler " + string(rune('A'+n)), Qty: 1, Wearable: true, Slot: character.Head})
	}
}

// Criterion 3: the kit survives reopening and travel, and a restart gives the
// starting kit again, leaving the studies' sample bag alone.
func TestLiveKitSurvivesReopenAndRestartResets(t *testing.T) {
	m := liveMenu(t)
	tap(m, Buttons{Confirm: true})
	choose(t, m, "Equip to Ring 1")
	m.SyncKit(Kit{Active: 2, Filed: 1, Letter: "Hi"})
	journal := m.Quests
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{Toggle: true})
	m.UseLiveJournal(journal) // travel and defeat keep the run's journal
	if m.Sheet.Worn[character.Ring1].Name != "Gauge Ring" || m.Bag.Used(inventory.QuestItems) != 1 {
		t.Fatal("reopening or travel lost the kit")
	}
	m.UseLiveJournal(quest.New(nil)) // restart
	if m.Sheet.Worn[character.Ring1].Name != "" || !slices.Equal(gearNames(m), []string{"Gauge Ring"}) || m.Bag.Used(inventory.QuestItems) != 0 {
		t.Fatalf("restart: %+v %v", m.Sheet.Worn, gearNames(m))
	}
	study := New(Fixture())
	if study.Bag.Used(inventory.Gear) != 5 || study.Sheet.Worn[character.MainHand].Name == "" {
		t.Error("the study's sample bag changed")
	}
}

// Criterion 4: a button held through the dialog stays hidden from the world
// once the menu closes.
func TestLiveInventoryNeutralRelease(t *testing.T) {
	m := liveMenu(t)
	g := NewGate(m)
	tap(m, Buttons{Confirm: true})
	g.Route(sim.Command{}, Buttons{Cancel: true})
	g.Route(sim.Command{}, Buttons{})
	g.Route(sim.Command{Jump: true}, Buttons{Toggle: true})
	if c, play := g.Route(sim.Command{Jump: true}, Buttons{}); !play || c.Jump {
		t.Fatalf("jump leaked: %+v %v", c, play)
	}
}

// Criterion 4: the kit's lines fit their boxes and the grid panel at the
// smallest size, with long counts and a two-digit ring list.
func TestLiveKitTextFits(t *testing.T) {
	m := liveMenu(t)
	m.Sheet.Worn[character.Ring1] = character.Item{Name: "Gauge Ring"}
	m.Sheet.Worn[character.Ring2] = character.Item{Name: "Copper Ring"}
	m.SyncKit(Kit{Active: 3, Filed: 3, Letter: "Thank you for giving us time to save the trees."})
	f := newGameFont(t)
	for c := range inventory.CategoryCount {
		m.category[m.Tab] = int(c)
		for _, o := range m.InventoryOps(f) {
			if o.Kind != charscreen.Text || o.At.Min.Y < 280 || o.At.Min.Y > 305 || o.At.Min.X > 335 {
				continue
			}
			w := f.Advance(o.Text, o.Size)
			if w > float64(o.At.Dx()) || (o.Align == charscreen.Left && float64(o.At.Min.X)+w > 336) || (o.Align == charscreen.Right && float64(o.At.Min.X)-w < 110) {
				t.Errorf("%s: %q is %.0f wide in %d", c, o.Text, w, o.At.Dx())
			}
		}
	}
}
