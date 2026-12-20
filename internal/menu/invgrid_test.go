package menu

import (
	"image"
	"image/draw"
	"image/png"
	"os"
	"path/filepath"
	"strconv"
	"testing"

	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	gameview "arcanesteampunk/internal/view"
)

var (
	nextCategory = Buttons{SettingsInput: settings.Input{Held: settings.ZR}}
	prevCategory = Buttons{ZL: true}
)

// gridMenu opens the menu on the Inventory 02 screen.
func gridMenu(t *testing.T) *Menu {
	t.Helper()
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseInventoryGrid()
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{NextTab: true})
	if !m.InventoryActive() || m.Focus != List {
		t.Fatalf("tab %d focus %d, want the grid focused", m.Tab, m.Focus)
	}
	return m
}

// Criterion 1: the grid keeps each category's stack through sorting, category
// changes and leaving the tab.
func TestGridRetainsSelection(t *testing.T) {
	m := gridMenu(t)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Right: true})
	tap(m, prevCategory) // wraps to Junk
	if m.Category() != int(inventory.Junk) {
		t.Fatalf("category %d, want Junk", m.Category())
	}
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Right: true})
	name := m.Selected().Name
	tap(m, pressX)
	if m.Selected().Name != name || m.Place(tabInventory, catJunk).Selected != 0 {
		t.Errorf("after sorting: %q at %d, want %q first", m.Selected().Name, m.Place(tabInventory, catJunk).Selected, name)
	}
	tap(m, nextCategory)
	if got := m.Place(tabInventory, catGear).Selected; m.Category() != catGear || got != 2 {
		t.Errorf("Gear: category %d selected %d, want 2", m.Category(), got)
	}
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{PrevTab: true})
	if !m.InventoryActive() || m.Place(tabInventory, catGear).Selected != 2 || m.Focus != List {
		t.Errorf("after returning: %+v", m.Place(tabInventory, catGear))
	}
}

// Criterion 5: the arrows move by stack and row, A opens the favourite dialog,
// B returns to the Character screen and an empty category takes no action.
func TestGridControls(t *testing.T) {
	m := gridMenu(t)
	tap(m, nextCategory)
	tap(m, nextCategory) // Materials
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Right: true})
	if got := m.place().Selected; got != 7 {
		t.Fatalf("selected %d, want 7", got)
	}
	tap(m, Buttons{Up: true})
	tap(m, Buttons{Up: true})
	if got := m.place().Selected; got != 1 {
		t.Errorf("selected %d, want the top row to hold at 1", got)
	}
	tap(m, Buttons{Confirm: true})
	if m.Modal == nil || m.Modal.Options[0] != OptionFavourite {
		t.Fatalf("modal %+v", m.Modal)
	}
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil || !m.Selected().Marked || m.place().Selected != 1 {
		t.Errorf("after marking: %+v at %d", m.Selected(), m.place().Selected)
	}
	tap(m, nextCategory) // Quest Items, empty
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Down: true})
	if m.Modal != nil || !m.InventoryActive() {
		t.Error("an empty category took an action")
	}
	tap(m, Buttons{Cancel: true})
	if !m.Open || m.Tab != 0 {
		t.Errorf("B: open %v tab %d, want the Character screen", m.Open, m.Tab)
	}
}

// Criterion 5: after a reconnect, a held button does nothing until every
// button is let go.
func TestGridReconnectWaitsForRelease(t *testing.T) {
	m := gridMenu(t)
	r := NewRouter(m)
	step := func(b Buttons, connected bool) { r.Route(sim.Command{}, b, connected) }
	step(Buttons{}, false)
	for _, held := range []Buttons{nextCategory, prevCategory} {
		step(held, true)
		step(held, true)
		if m.Category() != catGear || !r.Holding() {
			t.Fatalf("held %+v acted: category %d", held, m.Category())
		}
	}
	step(Buttons{}, true)
	step(nextCategory, true)
	if m.Category() != 1 {
		t.Errorf("category %d after release, want Consumables", m.Category())
	}
	if p := r.Owner().Prompts; p[0].Label != "Character" || p[2].Glyph != "ZL/ZR" {
		t.Errorf("prompts %+v", p)
	}
}

// Criterion 4, as a separate review test: every scenario file and most
// snapshot slots are in use, so the 2x and 3x pictures are enlargements of the
// 1x game capture. The game draws everything, live text included, on its
// 640x360 screen and presents it at whole scales with nearest filtering.
// INVENTORY_CAPTURE is the factory's 1x frame of hud-attack-ordinary's
// inventory-ring-1-empty:
//
//	INVENTORY_CAPTURE=/frames/hud-attack-ordinary/inventory-ring-1-empty.png \
//	  INVENTORY_REVIEW_DIR=/some/dir go test ./internal/menu -run TestInventoryReviewScales -count=1
func TestInventoryReviewScales(t *testing.T) {
	_, s := replayScenario(t, "hud-attack-ordinary")
	v := s["inventory-ring-1-empty"]
	if v.Menu.Tab != tabInventory || v.Menu.Cat != catGear || v.Place.Selected != 2 {
		t.Fatalf("capture state %+v %+v", v.Menu, v.Place)
	}
	for _, n := range []int{1, 2, 3} {
		if scale, x, y := gameview.Fit(640*n, 360*n); scale != n || x != 0 || y != 0 {
			t.Errorf("Fit %dx: scale %d at %d,%d", n, scale, x, y)
		}
	}
	in, dir := os.Getenv("INVENTORY_CAPTURE"), os.Getenv("INVENTORY_REVIEW_DIR")
	if in == "" || dir == "" {
		return
	}
	f, err := os.Open(in)
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	src, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	// The capture is in physical pixels: take one per logical pixel.
	b := src.Bounds()
	step := b.Dx() / 640
	if step < 1 || b.Dx() != 640*step || b.Dy() != 360*step {
		t.Fatalf("capture is %v, want a whole multiple of 640x360", b)
	}
	for _, n := range []int{1, 2, 3} {
		out := image.NewRGBA(image.Rect(0, 0, 640*n, 360*n))
		for y := range 360 * n {
			for x := range 640 * n {
				at := b.Min.Add(image.Pt(x/n*step, y/n*step))
				draw.Draw(out, image.Rect(x, y, x+1, y+1), src, at, draw.Src)
			}
		}
		w, err := os.Create(filepath.Join(dir, "inventory-"+strconv.Itoa(n)+"x.png"))
		if err != nil {
			t.Fatal(err)
		}
		if err := png.Encode(w, out); err != nil {
			t.Fatal(err)
		}
		if err := w.Close(); err != nil {
			t.Fatal(err)
		}
	}
}
