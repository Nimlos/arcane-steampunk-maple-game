package menu

import (
	"image"
	"image/color"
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

// nativeFrame reads a game capture made at n times 640x360 and returns its
// native picture. It fails unless every native pixel is one flat block, so the
// picture is exactly what the game drew before its nearest scaling.
func nativeFrame(t *testing.T, path string, n int) *image.RGBA {
	t.Helper()
	src := readPNG(t, path)
	b := src.Bounds()
	// The capture is in physical pixels: n times the host's device scale.
	k := b.Dx() / 640
	if k == 0 || k%n != 0 || b.Dx() != 640*k || b.Dy() != 360*k {
		t.Fatalf("%s is %v, want a whole multiple of %dx%d", path, b, 640*n, 360*n)
	}
	out := image.NewRGBA(image.Rect(0, 0, 640, 360))
	for y := range b.Dy() {
		for x := range b.Dx() {
			c := color.RGBAModel.Convert(src.At(b.Min.X+x, b.Min.Y+y)).(color.RGBA)
			if x%k == 0 && y%k == 0 {
				out.SetRGBA(x/k, y/k, c)
			} else if out.RGBAAt(x/k, y/k) != c {
				t.Fatalf("%s: pixel %d,%d is not nearest-scaled", path, x, y)
			}
		}
	}
	return out
}

func readPNG(t *testing.T, path string) image.Image {
	t.Helper()
	f, err := os.Open(path)
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	return img
}

func writePNG(t *testing.T, path string, img image.Image) {
	t.Helper()
	f, err := os.Create(path)
	if err != nil {
		t.Fatal(err)
	}
	if err := png.Encode(f, img); err != nil {
		t.Fatal(err)
	}
	if err := f.Close(); err != nil {
		t.Fatal(err)
	}
}

// enlarge scales img n times with nearest sampling.
func enlarge(img image.Image, n int) *image.RGBA {
	b := img.Bounds()
	out := image.NewRGBA(image.Rect(0, 0, b.Dx()*n, b.Dy()*n))
	for y := range b.Dy() * n {
		for x := range b.Dx() * n {
			out.Set(x, y, img.At(b.Min.X+x/n, b.Min.Y+y/n))
		}
	}
	return out
}

// Criterion 4, as a separate review test. The assembly shows Gear with the
// first cell focused. The game captures that state at 1x, as card-259-heavy's
// inventory-gear-first, and at 2x, as ui-menu-lists' fits. The only 3x
// scenario has no free snapshot slot, so the test checks that both captures
// hold the same native frame, and that the game's 3x capture of another cell
// agrees with it wherever the state is the same. It writes the frame at 1x, 2x
// and 3x, each also beside the assembly (game left, assembly right).
// See internal/invscreen/README.md; the paths must be absolute:
//
//	INVENTORY_FRAMES=<round>/frames INVENTORY_REFERENCE=<inventory-02-1x.png> \
//	  INVENTORY_REVIEW_DIR=/some/dir go test ./internal/menu -run TestInventoryReviewScales -count=1
func TestInventoryReviewScales(t *testing.T) {
	for _, c := range []struct {
		scenario, snapshot string
		n                  int
	}{{"card-259-heavy", "inventory-gear-first", 1}, {"ui-menu-lists", "fits", 2}} {
		screen, s := replayScenario(t, c.scenario)
		v := s[c.snapshot]
		if screen != [2]int{640 * c.n, 360 * c.n} || !v.Menu.Open || v.Menu.Tab != tabInventory || v.Menu.Cat != catGear ||
			v.Menu.Focus != List || v.Menu.Modal != nil || v.Place.Selected != 0 {
			t.Fatalf("%s: screen %v state %+v %+v, want Gear's first cell focused", c.snapshot, screen, v.Menu, v.Place)
		}
	}
	for _, n := range []int{1, 2, 3} {
		if scale, x, y := gameview.Fit(640*n, 360*n); scale != n || x != 0 || y != 0 {
			t.Errorf("Fit %dx: scale %d at %d,%d", n, scale, x, y)
		}
	}
	frames, ref, dir := os.Getenv("INVENTORY_FRAMES"), os.Getenv("INVENTORY_REFERENCE"), os.Getenv("INVENTORY_REVIEW_DIR")
	if frames == "" || ref == "" || dir == "" {
		t.Skip("set INVENTORY_FRAMES, INVENTORY_REFERENCE and INVENTORY_REVIEW_DIR to check captures")
	}
	frame := nativeFrame(t, filepath.Join(frames, "card-259-heavy", "inventory-gear-first.png"), 1)
	// The 3x capture is on the next cell and uses the controller: it matches
	// outside the focused row, the detail pane and the prompts.
	body := []image.Rectangle{image.Rect(40, 0, 600, 33), image.Rect(4, 34, 340, 82), image.Rect(24, 132, 340, 314)}
	for _, c := range []struct {
		path string
		n    int
		same []image.Rectangle
	}{
		{"ui-menu-lists/fits.png", 2, []image.Rectangle{image.Rect(0, 0, 640, 360)}},
		{"ui-menu-sizes/inventory-long-name.png", 3, body},
	} {
		other := nativeFrame(t, filepath.Join(frames, c.path), c.n)
		for _, r := range c.same {
			for y := r.Min.Y; y < r.Max.Y; y++ {
				for x := r.Min.X; x < r.Max.X; x++ {
					if a, b := frame.RGBAAt(x, y), other.RGBAAt(x, y); a != b {
						t.Fatalf("%s: native pixel %d,%d is %v, the 1x capture has %v", c.path, x, y, b, a)
					}
				}
			}
		}
	}
	assembly := readPNG(t, ref)
	if assembly.Bounds().Size() != image.Pt(640, 360) {
		t.Fatalf("reference is %v, want the 640x360 assembly", assembly.Bounds())
	}
	pair := image.NewRGBA(image.Rect(0, 0, 1280, 360))
	draw.Draw(pair, image.Rect(0, 0, 640, 360), frame, image.Point{}, draw.Src)
	draw.Draw(pair, image.Rect(640, 0, 1280, 360), assembly, assembly.Bounds().Min, draw.Src)
	for _, n := range []int{1, 2, 3} {
		scale := strconv.Itoa(n) + "x.png"
		writePNG(t, filepath.Join(dir, "inventory-gear-first-"+scale), enlarge(frame, n))
		writePNG(t, filepath.Join(dir, "inventory-beside-assembly-"+scale), enlarge(pair, n))
	}
}
