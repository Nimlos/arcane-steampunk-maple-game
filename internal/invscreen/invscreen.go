// Package invscreen lays out the Inventory 02 screen: the five category tabs,
// the slot grid and the detail pane of the approved assembly, drawn from the
// approved equipment, goods and brass sheets with live text. It reads the bag
// and the character sheet and changes neither, and never imports Ebitengine.
package invscreen

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"strings"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/uiparts/settings"
)

// goodsPNG is a byte copy of docs/art/studies/inventory-02-goods/goods.png.
//
//go:embed art/goods.png
var goodsPNG []byte

// The sheets the display list names.
const (
	Goods     = "goods"
	Equipment = "character-icons/equipment.png"
	Trim      = "trim"
)

// Sheets decodes the sheets that Character's set does not already hold.
func Sheets() (map[string]image.Image, error) {
	goods, err := png.Decode(bytes.NewReader(goodsPNG))
	if err != nil {
		return nil, fmt.Errorf("goods: %w", err)
	}
	trim, err := settings.Trim()
	if err != nil {
		return nil, fmt.Errorf("trim: %w", err)
	}
	return map[string]image.Image{Goods: goods, Trim: trim}, nil
}

// The grid: Columns x Rows cells are visible.
const (
	Columns = 6
	Rows    = 4
)

// Cell is the frame of the visible cell i, counted row by row.
func Cell(i int) image.Rectangle {
	x, y := 24+i%Columns*50, 85+i/Columns*47
	return image.Rect(x, y, x+44, y+43)
}

// The two panels.
var (
	GridPanel   = image.Rect(4, 34, 340, 314)
	DetailPanel = image.Rect(345, 34, 636, 314)
)

// Prompts are the glyphs of the device in use.
type Prompts struct{ A, B, X, Y, L, R, ZL, ZR string }

// Dialog is the open favourite dialog.
type Dialog struct {
	Title    string
	Options  []string
	Selected int
	// Note is a line under the options, such as why an equip was refused.
	Note string
}

// View is what the screen shows.
type View struct {
	Bag      *inventory.Bag
	Sheet    *character.Sheet
	Category inventory.Category
	Selected int
	// Ring is 0 to compare a ring with Ring 1 and 1 for Ring 2.
	Ring    int
	Tabs    []string
	Prompts Prompts
	Dialog  *Dialog
	// Live is the expedition's kit, or nil on the studies.
	Live *Kit
}

// Kit is what the expedition's Inventory shows besides the bag: the
// Commission journal's counts and the sheet's worn items.
type Kit struct {
	Active, Filed int
}

// goodsCell is the approved goods drawing that depicts an item. Items that are
// not listed have no approved drawing and show their initials.
var goodsCell = map[string]int{"Aether Shard": 3}

// gearCell is the equipment drawing of each slot, as the assembly maps them.
var gearCell = [character.SlotCount]int{
	character.Head: 4, character.Chest: 6, character.Gloves: 9, character.Pants: 7,
	character.Boots: 8, character.MainHand: 0, character.Cape: 5, character.Necklace: 11,
	character.Trinket: 10, character.Ring1: 12, character.Ring2: 12, character.OffHand: 2,
}

const (
	favouriteCell = 12
	categoryCell  = 13
)

// Art names the sheet and cell that draw stack s, or ok false when no approved
// drawing depicts it.
func Art(s inventory.Stack) (sheet string, cell int, ok bool) {
	if s.Wearable {
		return Equipment, gearCell[s.Slot], true
	}
	cell, ok = goodsCell[s.Name]
	return Goods, cell, ok
}

// Initials stands in for a missing drawing.
func Initials(name string) string {
	var out []rune
	for _, w := range strings.Fields(name) {
		if len(out) < 2 {
			out = append(out, []rune(w)[0])
		}
	}
	return string(out)
}

func rgb(v uint32) color.NRGBA { return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 0xff} }

var (
	ink   = rgb(0x100e24)
	gold  = rgb(0xffd581)
	cream = rgb(0xfff1d2)
	dim   = rgb(0xc2b5d4)
	mint  = rgb(0x80edc3)
	rose  = rgb(0xff929d)
	blue  = rgb(0x84cdff)
	brass = rgb(0x986239)
	clear = color.NRGBA{}
)

type painter struct {
	ops []charscreen.Op
	m   fonts.Metrics
}

func (p *painter) fill(x, y, w, h int, c color.NRGBA) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Fill, At: image.Rect(x, y, x+w, y+h), Color: c})
}

func (p *painter) sprite(sheet string, src image.Rectangle, x, y, scale int) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Sprite, Sheet: sheet, Src: src, Scale: scale,
		At: image.Rect(x, y, x+src.Dx()*scale, y+src.Dy()*scale)})
}

func (p *painter) trim(sx, sy, w, h, x, y int) {
	p.sprite(Trim, image.Rect(sx, sy, sx+w, sy+h), x, y, 1)
}

func (p *painter) tile(sx, sy, sw, sh, x, y, w, h int) {
	for dy := 0; dy < h; dy += sh {
		for dx := 0; dx < w; dx += sw {
			p.trim(sx, sy, min(sw, w-dx), min(sh, h-dy), x+dx, y+dy)
		}
	}
}

// icon draws a whole 28x28 cell centred on (cx, cy), at a whole scale.
func (p *painter) icon(sheet string, cell, cx, cy, scale int) {
	p.sprite(sheet, image.Rect(cell*28, 0, cell*28+28, 28), cx-14*scale, cy-14*scale, scale)
}

// symbol draws the central 14x14 of a goods cell, centred on (cx, cy).
func (p *painter) symbol(cell, cx, cy int) {
	p.sprite(Goods, image.Rect(cell*28+7, 7, cell*28+21, 21), cx-7, cy-7, 1)
}

func (p *painter) text(s string, x, y, w int, size float64, c color.NRGBA, a charscreen.Align) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Text, Text: s, At: image.Rect(x, y, x+w, y), Size: size, Color: c, Align: a})
}

// box is a rectangle with its corner pixels cut back.
func (p *painter) box(x, y, w, h int, fill, stroke color.NRGBA) {
	if fill.A > 0 {
		p.fill(x+1, y+1, w-2, h-2, fill)
	}
	if stroke.A > 0 {
		p.fill(x+2, y, w-4, 1, stroke)
		p.fill(x+2, y+h-1, w-4, 1, stroke)
		p.fill(x, y+2, 1, h-4, stroke)
		p.fill(x+w-1, y+2, 1, h-4, stroke)
		for _, c := range [][2]int{{1, 1}, {w - 2, 1}, {1, h - 2}, {w - 2, h - 2}} {
			p.fill(x+c[0], y+c[1], 1, 1, stroke)
		}
	}
}

// panel is the assembly's framed panel: a gradient under the brass trim.
func (p *painter) panel(r image.Rectangle) {
	x, y, w, h := r.Min.X, r.Min.Y, r.Dx(), r.Dy()
	stops := []color.NRGBA{rgb(0x2b1d3e), rgb(0x17152e), ink}
	for row := 2; row < h-2; row++ {
		t := float64(row) / float64(h)
		a, b, u := stops[0], stops[1], t/.68
		if t > .68 {
			a, b, u = stops[1], stops[2], (t-.68)/.32
		}
		mix := func(m, n uint8) uint8 { return uint8(float64(m) + (float64(n)-float64(m))*u + .5) }
		p.fill(x+2, y+row, w-4, 1, color.NRGBA{mix(a.R, b.R), mix(a.G, b.G), mix(a.B, b.B), 0xff})
	}
	for i := range 4 {
		right, low := i%2, i/2
		p.trim(i*16, 0, 12, 12, x+right*(w-12), y+low*(h-12))
		p.trim(0, 32, 7, 7, x+6+right*(w-19), y+7+low*(h-21))
	}
	p.tile(64, 0, 8, 4, x+12, y, w-24, 4)
	p.tile(80, 0, 8, 4, x+12, y+h-4, w-24, 4)
	p.tile(96, 0, 4, 8, x, y+12, 4, h-24)
	p.tile(112, 0, 4, 8, x+w-4, y+12, 4, h-24)
}

var (
	tabX       = []int{83, 167, 241, 300, 357, 432, 511, 573}
	separators = []int{126, 208, 273, 329, 386, 479, 537}
	// categoryEdges bound the five category tabs.
	categoryEdges = []int{15, 58, 143, 207, 285, 329}
)

func (p *painter) bar(tabs []string, active int, l, r string) {
	p.fill(0, 0, 640, 360, ink)
	p.trim(0, 64, 26, 16, 10, 4)
	p.trim(32, 64, 26, 16, 609, 4)
	p.text(l, 23, 12, 18, 12, gold, charscreen.Centre)
	p.text(r, 622, 12, 18, 12, gold, charscreen.Centre)
	for i, t := range tabs {
		c := cream
		if i == active {
			c = gold
		}
		p.text(t, tabX[i], 11, 76, 13, c, charscreen.Centre)
	}
	for _, x := range separators {
		p.trim(48, 32, 1, 15, x, 4)
	}
	p.tile(80, 32, 8, 1, tabX[active]-24, 23, 48, 1)
	p.trim(32, 32, 7, 7, tabX[active]-3, 20)
}

func (p *painter) categories(v View) {
	for i := range inventory.CategoryCount {
		x, w := categoryEdges[i], categoryEdges[i+1]-categoryEdges[i]
		fill, edge, c := rgb(0x17152f), rgb(0x56405c), rgb(0xe3d8e6)
		if i == v.Category {
			fill, edge, c = rgb(0x60384a), gold, gold
		}
		p.box(x, 42, w-2, 35, fill, edge)
		p.symbol(categoryCell+int(i), x+w/2-1, 51)
		p.text(i.String(), x+w/2-1, 67, w-6, 11, c, charscreen.Centre)
		if i == v.Category {
			p.trim(16, 32, 7, 7, x+w/2-4, 74)
		}
	}
}

// TopRow is the first grid row shown when stack selected has the focus.
func TopRow(selected int) int { return max(0, selected/Columns-(Rows-1)) }

func (p *painter) grid(v View) {
	stacks, capacity := v.Bag.Stacks(v.Category), v.Bag.Capacity[v.Category]
	first := TopRow(v.Selected) * Columns
	for n := 0; n < Columns*Rows && first+n < max(capacity, len(stacks)); n++ {
		i, r := first+n, Cell(n)
		x, y := r.Min.X, r.Min.Y
		p.box(x, y, 44, 43, rgb(0x0c0c21), rgb(0x503954))
		if i >= len(stacks) {
			p.fill(x+22, y+19, 1, 5, rgb(0x4d3a64))
			p.fill(x+20, y+21, 5, 1, rgb(0x4d3a64))
			continue
		}
		s := stacks[i]
		if i == v.Selected {
			p.box(x-2, y-2, 48, 47, clear, rgb(0x8a6030))
			p.box(x-1, y-1, 46, 45, clear, rgb(0xffdd75))
			p.box(x, y, 44, 43, rgb(0x35261f), rgb(0xffba40))
			for k := range 4 {
				p.fill(x-8+k, y+18+k, 1, 7-2*k, gold)
			}
		}
		if sheet, cell, ok := Art(s); ok {
			p.icon(sheet, cell, x+22, y+21, 1)
		} else {
			p.text(Initials(s.Name), x+22, y+22, 36, 14, dim, charscreen.Centre)
		}
		if s.Qty > 1 {
			p.fill(x+22, y+28, 20, 13, rgb(0x0b0925))
			p.text(fmt.Sprint(s.Qty), x+41, y+35, 19, 12, cream, charscreen.Right)
		}
		if s.Favourite {
			p.symbol(favouriteCell, x+6, y+5)
		}
	}
	p.text(fmt.Sprintf("%d / %d slots", v.Bag.Used(v.Category), capacity), 25, 288, 120, 13, gold, charscreen.Left)
	if k := v.Live; k != nil {
		p.text(fmt.Sprintf("Contracts %d  ·  Reports %d", k.Active, k.Filed), 322, 288, 170, 12, cream, charscreen.Right)
		p.text("Rings  "+wornRings(v.Sheet), 25, 302, 300, 11, dim, charscreen.Left)
	}
}

// kitWorn lists the worn items outside the ring slots.
func kitWorn(sh *character.Sheet) string {
	out := ""
	for _, sl := range []character.Slot{character.Cape, character.Boots} {
		if n := sh.Worn[sl].Name; n != "" {
			if out != "" {
				out += ", "
			}
			out += n
		}
	}
	return out
}

// wornRings names what each ring slot holds.
func wornRings(sh *character.Sheet) string {
	out := ""
	for i, sl := range []character.Slot{character.Ring1, character.Ring2} {
		name := sh.Worn[sl].Name
		if name == "" {
			name = "empty"
		}
		if i > 0 {
			out += "  ·  "
		}
		out += fmt.Sprintf("%d %s", i+1, name)
	}
	return out
}

// wrap breaks s into lines of at most width, at the largest of sizes that
// needs no more than lines of them.
func (p *painter) wrap(s string, width float64, lines int, sizes ...float64) ([]string, float64) {
	var out []string
	var size float64
	for _, size = range sizes {
		out = fonts.Wrap(p.m, s, size, width)
		if len(out) <= lines {
			break
		}
	}
	return out, size
}

func (p *painter) rule(y int) {
	p.fill(364, y, 252, 1, brass)
	p.trim(16, 32, 7, 7, 487, y-3)
}

func (p *painter) detail(v View) {
	stacks := v.Bag.Stacks(v.Category)
	if v.Selected < 0 || v.Selected >= len(stacks) {
		if v.Live != nil && v.Category == inventory.QuestItems {
			p.text("No letters in your satchel.", 490, 160, 250, 16, cream, charscreen.Centre)
			p.text(v.Category.String(), 490, 184, 250, 12, dim, charscreen.Centre)
			return
		}
		p.text("Nothing carried", 490, 160, 250, 16, cream, charscreen.Centre)
		p.text(v.Category.String(), 490, 184, 250, 12, dim, charscreen.Centre)
		if v.Live != nil && v.Category == inventory.Gear {
			p.text("Worn: "+kitWorn(v.Sheet), 490, 214, 250, 12, cream, charscreen.Centre)
			p.text("Bare hands", 490, 232, 250, 12, dim, charscreen.Centre)
		}
		return
	}
	s := stacks[v.Selected]
	if sheet, cell, ok := Art(s); ok {
		p.icon(sheet, cell, 391, 82, 2)
	} else {
		p.box(363, 54, 56, 56, rgb(0x0c0c21), rgb(0x503954))
		p.text(Initials(s.Name), 391, 82, 50, 22, dim, charscreen.Centre)
	}
	name, size := p.wrap(s.Name, 188, 3, 16, 14, 13, 12)
	y := 70 - (len(name)-1)*8
	for _, l := range name {
		p.text(l, 427, y, 189, size, cream, charscreen.Left)
		y += 16
	}
	sub, sc := s.Rarity, dim
	switch s.Rarity {
	case "Rare":
		sc = blue
	case "Uncommon":
		sc = mint
	}
	if s.Wearable {
		kind := s.Slot.String()
		if len(inventory.Compare(s)) > 1 {
			kind = "Ring"
		}
		sub += "  ·  " + kind
	}
	p.text(sub, 427, y+6, 189, 12, sc, charscreen.Left)
	p.rule(122)
	p.rule(265)
	switch {
	case s.Wearable:
		p.gear(v, s)
	case v.Category == inventory.Junk:
		p.junk(v, s)
	default:
		note, size := p.wrap(s.Note, 250, 3, 13, 12)
		for i, l := range note {
			p.text(l, 365, 148+i*18, 251, size, cream, charscreen.Left)
		}
		p.text("Carried", 365, 235, 100, 13, gold, charscreen.Left)
		p.text(fmt.Sprint(s.Qty), 615, 235, 60, 14, cream, charscreen.Right)
	}
	label, w := "Mark as favourite", "Mark as favourite"
	if s.Favourite {
		label, w = "Favourite", "Favourite"
	}
	half := int(p.m.Advance(w, 13)/2) + 1
	p.text(label, 498, 286, 200, 13, gold, charscreen.Centre)
	if s.Favourite {
		p.symbol(favouriteCell, 498-half-10, 286)
	} else {
		p.box(498-half-14, 282, 8, 8, clear, gold)
	}
}

func (p *painter) gear(v View, s inventory.Stack) {
	targets := inventory.Compare(s)
	slot := targets[v.Ring%len(targets)]
	worn, _ := v.Sheet.Occupant(slot)
	req := s.Require
	if s.Loan {
		req = "Playtest loan  ·  no level needed"
	}
	p.text(req, 365, 139, 250, 12, dim, charscreen.Left)
	p.text(slot.String(), 365, 165, 70, 12, gold, charscreen.Left)
	name := worn.Name
	if name == "" {
		name = "Empty slot"
	}
	if worn.Name == s.Name {
		// The sheet's sample items carry no stats: a worn item changes nothing.
		worn.Attack, worn.Defence = s.Attack, s.Defence
	}
	p.text(name, 615, 165, 175, 13, cream, charscreen.Right)
	for i, st := range []struct {
		name      string
		now, next int
	}{{"Attack", worn.Attack, s.Attack}, {"Defence", worn.Defence, s.Defence}} {
		y := 192 + i*22
		delta, c := "—", dim
		switch d := st.next - st.now; {
		case d > 0:
			delta, c = fmt.Sprintf("+%d", d), mint
		case d < 0:
			delta, c = fmt.Sprintf("−%d", -d), rose
		}
		p.text(st.name, 365, y, 90, 13, cream, charscreen.Left)
		p.text(fmt.Sprintf("%d   →   %d", st.now, st.next), 539, y, 90, 14, cream, charscreen.Right)
		p.text(delta, 614, y, 50, 14, c, charscreen.Right)
	}
	switch {
	case len(targets) > 1:
		other := targets[(v.Ring+1)%len(targets)]
		p.text(fmt.Sprintf("%s   Compare with %s", v.Prompts.Y, other), 365, 246, 250, 12, gold, charscreen.Left)
	case worn.Name == s.Name:
		p.text("Already equipped.", 365, 246, 250, 12, dim, charscreen.Left)
	default:
		note, size := p.wrap(s.Note, 250, 2, 12, 11)
		for i, l := range note {
			p.text(l, 365, 238+i*14, 251, size, dim, charscreen.Left)
		}
	}
}

func (p *painter) junk(v View, s inventory.Stack) {
	if inventory.SafeToSell(v.Category, s) {
		p.text("Safe to sell", 365, 142, 250, 16, mint, charscreen.Left)
		p.text("No crafting or quest use.", 365, 164, 250, 12, dim, charscreen.Left)
	} else {
		p.text("Kept: favourite", 365, 142, 250, 16, gold, charscreen.Left)
		p.text("Excluded from the bulk sale.", 365, 164, 250, 12, dim, charscreen.Left)
	}
	p.text("Price per item", 365, 190, 150, 13, cream, charscreen.Left)
	p.text(fmt.Sprint(s.Unit), 614, 190, 60, 14, gold, charscreen.Right)
	p.text(fmt.Sprintf("Stack of %d", s.Qty), 365, 212, 150, 14, cream, charscreen.Left)
	p.text(fmt.Sprint(inventory.StackValue(s)), 614, 212, 60, 17, gold, charscreen.Right)
	sold, total := v.Bag.BulkSale()
	p.text(fmt.Sprintf("Bulk sale preview: %d stacks, %d", len(sold), total), 365, 238, 250, 12, cream, charscreen.Left)
	p.text("Favourites are kept.", 365, 253, 250, 11, dim, charscreen.Left)
}

func (p *painter) footerFrame() {
	p.trim(0, 96, 20, 32, 4, 323)
	p.trim(48, 96, 20, 32, 616, 323)
	p.tile(32, 96, 8, 3, 24, 323, 592, 3)
	p.tile(32, 125, 8, 3, 24, 352, 592, 3)
}

func (p *painter) footer(v View) {
	p.footerFrame()
	a := "Favourite"
	if s := v.Bag.Stacks(v.Category); v.Selected < len(s) && s[v.Selected].Favourite {
		a = "Unmark"
	} else if v.Selected >= len(s) && v.Live != nil {
		a = "Rings"
	}
	g := v.Prompts
	for i, f := range [][2]string{{g.A, a}, {g.X, "Sort"}, {g.ZL + "  " + g.ZR, "Category"}, {g.B, "Character"}} {
		x, w := 26+i*150, max(24, int(p.m.Advance(f[0], 11))+14)
		p.box(x, 330, w, 19, rgb(0x21152f), rgb(0xd69243))
		p.text(f[0], x+w/2, 340, w-4, 11, gold, charscreen.Centre)
		p.text(f[1], x+w+8, 340, 150-w-12, 13, cream, charscreen.Left)
	}
}

func (p *painter) dialog(d *Dialog) {
	title, size := p.wrap(d.Title, 260, 3, 14, 13, 12)
	h := 24 + len(title)*17 + len(d.Options)*24
	if d.Note != "" {
		h += 18
	}
	y := 180 - h/2
	p.fill(0, 32, 640, 290, color.NRGBA{0x08, 0x08, 0x23, 0x9c})
	p.box(170, y, 300, h, rgb(0x191833), rgb(0xffd175))
	cy := y + 18
	for _, l := range title {
		p.text(l, 320, cy, 270, size, cream, charscreen.Centre)
		cy += 17
	}
	for i, o := range d.Options {
		fill, edge, c := rgb(0x12132b), rgb(0x453757), cream
		if i == d.Selected {
			fill, edge, c = rgb(0x44304a), rgb(0xffcd72), gold
		}
		p.box(190, cy-4+i*24, 260, 21, fill, edge)
		p.text(o, 320, cy+7+i*24, 240, 13, c, charscreen.Centre)
	}
	if d.Note != "" {
		p.text(d.Note, 320, cy+7+len(d.Options)*24+4, 270, 12, rgb(0xffb39e), charscreen.Centre)
	}
}

// Layout is the screen's display list, drawn in order over the whole picture.
// Text is measured with m.
func Layout(v View, m fonts.Metrics) []charscreen.Op {
	p := &painter{m: m}
	p.bar(v.Tabs, 1, v.Prompts.L, v.Prompts.R)
	p.panel(GridPanel)
	p.panel(DetailPanel)
	p.categories(v)
	p.grid(v)
	p.detail(v)
	p.footer(v)
	if v.Dialog != nil {
		p.dialog(v.Dialog)
	}
	return p.ops
}
