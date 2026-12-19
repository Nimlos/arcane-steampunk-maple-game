package menu

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
)

const catJunk = 4

var (
	pressX = Buttons{SettingsInput: settings.Input{Held: settings.X}}
	pressY = Buttons{SettingsInput: settings.Input{Held: settings.Y}}
)

func detail(m *Menu) string { return strings.Join(Layout(m).Detail, "|") }

// Criterion 1: each tab remembers its selection.
func TestInventoryRemembersSelectionPerTab(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Left: true})
	tap(m, Buttons{Down: true}) // Consumables
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Left: true})
	tap(m, Buttons{Up: true})
	if got := m.Place(tabInventory, catGear).Selected; got != 2 {
		t.Errorf("Gear selection %d, want 2", got)
	}
	if got := m.Place(tabInventory, 1).Selected; got != 1 {
		t.Errorf("Consumables selection %d, want 1", got)
	}
}

// Criterion 1: Y compares either ring, including the empty slot.
func TestInventoryComparesEitherRing(t *testing.T) {
	m := toInventory(t, catGear)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	if d := detail(m); !strings.Contains(d, "Compare with Ring 1: empty") {
		t.Fatalf("detail %s, want the empty Ring 1", d)
	}
	tap(m, pressY)
	if d := detail(m); !strings.Contains(d, "Compare with Ring 2: Copper Ring") {
		t.Errorf("detail %s, want Ring 2", d)
	}
	tap(m, pressY)
	if m.Compare != 0 {
		t.Error("Y did not switch back to Ring 1")
	}
	if f := Layout(m); !strings.Contains(f.Footer, "Y Ring") {
		t.Errorf("footer %q does not offer the ring switch", f.Footer)
	}
}

// Criterion 2: Safe to sell and prices show only in Junk, and favourites stay
// out of the bulk sale.
func TestInventoryJunkSaleLines(t *testing.T) {
	m := toInventory(t, catJunk)
	tap(m, Buttons{Right: true})
	if d := detail(m); !strings.Contains(d, "Safe to sell: yes") || !strings.Contains(d, "Stack value 12") || !strings.Contains(d, "Bulk sale: 3 stacks, 40") {
		t.Errorf("Junk detail %s", d)
	}
	for _, c := range []int{catGear, 1, catMaterials} {
		m2 := toInventory(t, c)
		tap(m2, Buttons{Right: true})
		if d := detail(m2); strings.Contains(d, "Safe to sell") || strings.Contains(d, "value") {
			t.Errorf("category %d shows sale lines: %s", c, d)
		}
	}
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Confirm: true}) // Favourite Bent Spoon
	if d := detail(m); !strings.Contains(d, "Safe to sell: no, favourite") || !strings.Contains(d, "Bulk sale: 2 stacks, 28") {
		t.Errorf("after favouriting: %s", d)
	}
}

// X sorts favourites first and the selection follows the stack.
func TestInventorySortKeepsSelection(t *testing.T) {
	m := toInventory(t, catJunk)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true}) // Chipped Saucer
	tap(m, pressX)
	names := []string{}
	for _, it := range m.Current().Items {
		names = append(names, it.Name)
	}
	if names[0] != "* Tarnished Locket"[2:] || m.Selected().Name != "Chipped Saucer x6" || m.Place(tabInventory, catJunk).Selected != 3 {
		t.Errorf("sorted %v, selected %q at %d", names, m.Selected().Name, m.Place(tabInventory, catJunk).Selected)
	}
	if !slices.Contains(Layout(m).Detail, "+ Favourite") && m.Selected().Marked {
		t.Error("marked entry lacks its label")
	}
	if m.Bag.FavouritesFirst[inventory.Gear] {
		t.Error("the sort leaked into Gear")
	}
}

func TestInventoryStackCounts(t *testing.T) {
	m := toInventory(t, 1)
	if got := m.Tabs[tabInventory].Categories[1].Items[1].Name; got != "Ferry Biscuit x12" {
		t.Errorf("stack row %q", got)
	}
}

// Criteria 1 and 2, through scenarios/hud-attack-ordinary.json (inventory-*
// snapshots at 640x360).
func TestInventoryScenario(t *testing.T) {
	screen, s := replayScenario(t, "hud-attack-ordinary")
	if screen != [2]int{640, 360} {
		t.Fatalf("screen %v", screen)
	}
	has := func(name, want string) {
		t.Helper()
		if d := strings.Join(s[name].Frame.Detail, "|"); !strings.Contains(d, want) {
			t.Errorf("%s: detail %s lacks %q", name, d, want)
		}
	}
	has("inventory-ring-1-empty", "Compare with Ring 1: empty")
	has("inventory-ring-2-worn", "Compare with Ring 2: Copper Ring")
	has("inventory-junk-sale", "Safe to sell: yes")
	has("inventory-junk-sale", "Bulk sale: 3 stacks, 40")
	has("inventory-junk-favourite", "Safe to sell: no, favourite")
	has("inventory-junk-favourite", "Bulk sale: 2 stacks, 28")
	if f := s["inventory-sorted"].Frame; f.Rows[0].Text != "* Bent Spoon x4" || !f.Rows[0].Focused {
		t.Errorf("sorted rows %+v, want the favourite first and still selected", f.Rows[0])
	}
}
