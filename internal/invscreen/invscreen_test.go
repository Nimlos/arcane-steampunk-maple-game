package invscreen

import (
	"bytes"
	"image"
	"os"
	"slices"
	"strings"
	"testing"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/uiparts/fonts"
)

// serif measures with the bundled face, without Ebitengine.
type serif struct{ t *testing.T }

func (s serif) face(size float64) font.Face {
	f, err := opentype.Parse(fonts.Bold())
	if err != nil {
		s.t.Fatal(err)
	}
	face, err := opentype.NewFace(f, &opentype.FaceOptions{Size: size, DPI: 72})
	if err != nil {
		s.t.Fatal(err)
	}
	return face
}

func (s serif) Advance(v string, size float64) float64 {
	return float64(font.MeasureString(s.face(size), v)) / 64
}
func (s serif) Ascent(size float64) float64     { return float64(s.face(size).Metrics().Ascent) / 64 }
func (s serif) Descent(size float64) float64    { return float64(s.face(size).Metrics().Descent) / 64 }
func (s serif) LineHeight(size float64) float64 { return float64(s.face(size).Metrics().Height) / 64 }

func view(bag *inventory.Bag, c inventory.Category, i int) View {
	return View{Bag: bag, Sheet: character.New(), Category: c, Selected: i,
		Tabs:    []string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"},
		Prompts: Prompts{A: "Enter", B: "Esc", X: "X", Y: "Y", L: "Q", R: "E", ZL: "C", ZR: "Space"}}
}

func texts(ops []charscreen.Op) string {
	var out []string
	for _, op := range ops {
		if op.Kind == charscreen.Text {
			out = append(out, op.Text)
		}
	}
	return strings.Join(out, "|")
}

// The goods strip is the approved study's, unchanged.
func TestGoodsIsTheApprovedStrip(t *testing.T) {
	want, err := os.ReadFile("../../docs/art/studies/inventory-02-goods/goods.png")
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(goodsPNG, want) {
		t.Error("art/goods.png differs from the study")
	}
}

// Criterion 2: no text is squeezed or clipped, on any stack, ring or dialog.
func TestNoTextIsSqueezedOrClipped(t *testing.T) {
	m := serif{t}
	bag := inventory.Sample()
	for c := range inventory.CategoryCount {
		for i := range max(1, len(bag.Stacks(c))) {
			for ring := range 2 {
				v := view(bag, c, i)
				v.Ring = ring
				if i < len(bag.Stacks(c)) {
					v.Dialog = &Dialog{Title: bag.Stacks(c)[i].Name, Options: []string{"Favourite", "Close"}}
				}
				for _, op := range Layout(v, m) {
					if op.Kind != charscreen.Text {
						if !op.At.In(image.Rect(0, 0, 640, 360)) {
							t.Errorf("%v %d: op outside the screen at %v", c, i, op.At)
						}
						continue
					}
					if w := m.Advance(op.Text, op.Size); w > float64(op.At.Dx()) {
						t.Errorf("%v %d: %q is %.0f wide, room for %d", c, i, op.Text, w, op.At.Dx())
					}
				}
			}
		}
	}
}

// Criterion 2: the long name, the target slot and the deltas show together.
func TestComparisonShowsNameSlotAndDeltas(t *testing.T) {
	bag := inventory.Sample()
	long := bag.Stacks(inventory.Gear)[1].Name
	got := texts(Layout(view(bag, inventory.Gear, 1), serif{t}))
	if !strings.Contains(strings.ReplaceAll(got, "|", " "), long) {
		t.Errorf("the whole name is not shown: %s", got)
	}
	for _, want := range []string{"Trinket", "Pocket Gauge", "+1", "+2"} {
		if !strings.Contains(got, want) {
			t.Errorf("lacks %q: %s", want, got)
		}
	}
	for ring, want := range [][]string{{"Ring 1", "Empty slot", "0   →   2", "0   →   1", "Compare with Ring 2"},
		{"Ring 2", "Copper Ring", "Compare with Ring 1"}} {
		v := view(bag, inventory.Gear, 2)
		v.Ring = ring
		got := texts(Layout(v, serif{t}))
		for _, w := range want {
			if !strings.Contains(got, w) {
				t.Errorf("ring %d lacks %q: %s", ring+1, w, got)
			}
		}
	}
}

// Criterion 2: an item that is already worn shows no gain over itself.
func TestEquippedItemHasNoDelta(t *testing.T) {
	got := texts(Layout(view(inventory.Sample(), inventory.Gear, 0), serif{t}))
	if !strings.Contains(got, "Already equipped.") || !strings.Contains(got, "1   →   1") || strings.Contains(got, "+") {
		t.Errorf("worn goggles: %s", got)
	}
}

// Criterion 3: only sale-only Junk shows values, and the bulk preview leaves
// favourites out.
func TestOnlyJunkShowsSaleValues(t *testing.T) {
	bag := inventory.Sample()
	for c := range inventory.CategoryCount {
		got := texts(Layout(view(bag, c, 0), serif{t}))
		if has := strings.Contains(got, "Price per item"); has != (c == inventory.Junk) {
			t.Errorf("%v: price shown %v: %s", c, has, got)
		}
	}
	got := texts(Layout(view(bag, inventory.Junk, 0), serif{t}))
	for _, w := range []string{"Safe to sell", "Stack of 4", "12", "Bulk sale preview: 3 stacks, 40"} {
		if !strings.Contains(got, w) {
			t.Errorf("lacks %q: %s", w, got)
		}
	}
	got = texts(Layout(view(bag, inventory.Junk, 2), serif{t}))
	if !strings.Contains(got, "Excluded from the bulk sale.") {
		t.Errorf("favourite junk: %s", got)
	}
}

// Criterion 1: every category has its icon, stacks show counts and
// favourites, and the focused cell is marked.
func TestGridShowsCountsFavouritesIconsAndFocus(t *testing.T) {
	bag := inventory.Sample()
	ops := Layout(view(bag, inventory.Junk, 2), serif{t})
	var cells []int
	for _, op := range ops {
		if op.Kind == charscreen.Sprite && op.Sheet == Goods {
			cells = append(cells, op.Src.Min.X/28)
		}
	}
	for c := categoryCell; c < categoryCell+int(inventory.CategoryCount); c++ {
		if !slices.Contains(cells, c) {
			t.Errorf("category icon %d is missing", c)
		}
	}
	if !slices.Contains(cells, favouriteCell) {
		t.Error("the favourite star is missing")
	}
	got := texts(ops)
	for _, w := range []string{"Gear", "Consumables", "Materials", "Quest Items", "Junk", "4|", "6|", "4 / 20 slots"} {
		if !strings.Contains(got, w) {
			t.Errorf("lacks %q: %s", w, got)
		}
	}
	focus := Cell(2).Inset(-2)
	if !slices.ContainsFunc(ops, func(op charscreen.Op) bool {
		return op.Kind == charscreen.Fill && op.At.Min.Y == focus.Min.Y && op.At.Min.X == focus.Min.X+2
	}) {
		t.Error("the focus ring is missing")
	}
}
