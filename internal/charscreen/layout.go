package charscreen

import (
	"arcanesteampunk/internal/character"
	"fmt"
	"image"
	"image/color"
	"math"
	"strings"
)

// Kind is what an Op draws.
type Kind int

// The kinds of Op.
const (
	// Fill blends Color over At.
	Fill Kind = iota
	// Sprite draws the Src region of Sheet with its top-left at At.Min,
	// enlarged Scale times (0 is once). A Color with alpha replaces the
	// picture's colour.
	Sprite
	// Text draws Text in the bundled serif, centred on At.Min.Y, with Align
	// saying which point At.Min.X is. Text wider than At.Dx is squeezed.
	Text
)

// Align is a text's horizontal anchor.
type Align int

// The anchors.
const (
	Centre Align = iota
	Left
	Right
)

// Op is one drawing step, in logical pixels.
type Op struct {
	Kind  Kind
	At    image.Rectangle
	Sheet string
	Src   image.Rectangle
	Scale int
	Color color.NRGBA
	Text  string
	Size  float64
	Align Align
}

// Prompts are the glyphs of the device in use.
type Prompts struct{ A, B, X, Y, L, R string }

func rgb(v uint32) color.NRGBA  { return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 0xff} }
func rgba(v uint32) color.NRGBA { c := rgb(v >> 8); c.A = uint8(v); return c }

var (
	gold  = rgb(0xffda87)
	cream = rgb(0xfff1d2)
	mint  = rgb(0x94e9d8)
	line  = rgb(0xfff0c8)
)

type painter struct{ ops []Op }

func (p *painter) fill(x, y, w, h int, c color.NRGBA) {
	p.ops = append(p.ops, Op{Kind: Fill, At: image.Rect(x, y, x+w, y+h), Color: c})
}

// part draws the w x h region at (sx, sy) of sheet at (x, y).
func (p *painter) part(sheet string, sx, sy, w, h, x, y int) {
	p.ops = append(p.ops, Op{Kind: Sprite, Sheet: sheet, Src: image.Rect(sx, sy, sx+w, sy+h), At: image.Rect(x, y, x+w, y+h)})
}

func (p *painter) text(s string, x, y, width int, size float64, c color.NRGBA, a Align) {
	p.ops = append(p.ops, Op{Kind: Text, Text: s, At: image.Rect(x, y, x+width, y), Size: size, Color: c, Align: a})
}

func (p *painter) centre(s string, x, y, width int, size float64) {
	p.text(s, x, y, width, size, line, Centre)
}

// box is a rounded rectangle of radius r. A colour with no alpha is skipped.
func (p *painter) box(x, y, w, h, r int, fill, stroke color.NRGBA) {
	inset := func(row int) int {
		d := min(row, h-1-row)
		if d >= r {
			return 0
		}
		dy := float64(r-d) - .5
		return r - int(math.Round(math.Sqrt(float64(r*r)-dy*dy)))
	}
	for row := range h {
		i := inset(row)
		if fill.A > 0 {
			p.fill(x+i, y+row, w-2*i, 1, fill)
		}
		if stroke.A == 0 {
			continue
		}
		if row == 0 || row == h-1 {
			p.fill(x+i, y+row, w-2*i, 1, stroke)
			continue
		}
		run := max(1, max(inset(row-1), inset(row+1))-i)
		p.fill(x+i, y+row, run, 1, stroke)
		p.fill(x+w-i-run, y+row, run, 1, stroke)
	}
}

// tile repeats a piece of the brass sheet's undecorated half over a w x h area.
func (p *painter) tile(sx, sy, sw, sh, x, y, w, h int) {
	for dy := 0; dy < h; dy += sh {
		for dx := 0; dx < w; dx += sw {
			p.part(brassSheet, 640+sx, sy, min(sw, w-dx), min(sh, h-dy), x+dx, y+dy)
		}
	}
}

func (p *painter) frame(x, y, w, h int) {
	stops := []color.NRGBA{rgb(0x1c1734), rgb(0x100e24), rgb(0x211634)}
	for row := range h - 2 {
		t := float64(row+1) / float64(h)
		a, b, u := stops[0], stops[1], t/.55
		if t > .55 {
			a, b, u = stops[1], stops[2], (t-.55)/.45
		}
		mix := func(m, n uint8) uint8 { return uint8(math.Round(float64(m) + (float64(n)-float64(m))*u)) }
		p.fill(x+1, y+1+row, w-2, 1, color.NRGBA{mix(a.R, b.R), mix(a.G, b.G), mix(a.B, b.B), 0xff})
	}
	for i := range 2 {
		for j := range 2 {
			p.part(brassSheet, 640+4+i*282, 34+j*202, 20, 20, x+i*(w-20), y+j*(h-20))
		}
		p.tile(24, 34+i*217, 262, 5, x+20, y+i*(h-5), w-40, 5)
		p.tile(4+i*297, 54, 5, 182, x+i*(w-5), y+20, 5, h-40)
	}
}

func (p *painter) diamond(x, y, r int) {
	for i := -r; i <= r; i++ {
		a := r - max(i, -i)
		c := rgb(0xb67e46)
		if i < 0 {
			c = rgb(0xffe192)
		}
		p.fill(x-a, y+i, 2*a+1, 1, c)
	}
	p.fill(x-1, y-1, 3, 3, rgb(0x4b2937))
	p.fill(x, y, 1, 1, rgb(0xffda87))
}

// The atlas cells.
var equipment = map[string]int{"blade": 0, "knife": 1, "shield": 2, Staff: 3, "goggles": 4, "cape": 5, "chest": 6,
	"pants": 7, "boots": 8, "gloves": 9, "bag": 10, "pendant": 11, "ring": 12}

var insignia = map[string]int{"Strength": 0, "Dexterity": 1, "Intelligence": 2, "Vitality": 3, "Luck": 4}

var marks = map[string]byte{"blade": 'b', "ring": 'a', "pendant": 'b', Staff: 'b', "goggles": 'a', "shield": 'a', "knife": 'a'}

func (p *painter) stat(name string, x, y int) {
	switch name {
	case "Defence":
		p.part("character-icons/combat.png", 0, 0, 20, 20, x, y)
	case "Attack":
		p.part("character-icons/combat.png", 20, 0, 20, 20, x, y)
	case "Crit":
		p.part("character-crit/crit.png", 0, 0, 20, 20, x, y)
	default:
		p.part("character-icons/insignia.png", insignia[name]*20, 0, 20, 20, x, y)
	}
}

// icon is an item in its slot frame, size 38 or 35, with its rarity gem.
func (p *painter) icon(id string, size, x, y int, focus bool) {
	sheet := "character-slot/slot.png"
	if size == 35 {
		sheet = "character-slot/picker.png"
	}
	fx := 0
	if focus {
		fx = size
	}
	p.part(sheet, fx, 0, size, size, x, y)
	in := (size - 28) / 2
	switch id {
	case Empty:
		p.part("character-icons/states.png", 0, 0, 28, 28, x+in, y+in)
		p.ops[len(p.ops)-1].Color = rgb(0xa1cbec)
		if focus {
			p.ops[len(p.ops)-1].Color = rgb(0xffedaa)
		}
	case Linked:
		p.part("character-icons/states.png", 28, 0, 28, 28, x+in, y+in)
	default:
		p.part("character-icons/equipment.png", equipment[id]*28, 0, 28, 28, x+in, y+in)
	}
	gem := marks[id]
	if gem == 0 {
		return
	}
	gx, gy := x+size-7, y+size-7
	if id == Staff || id == "knife" {
		gy += 14 - size
	}
	mark := func(c uint32, pts ...int) {
		for i := 0; i < len(pts); i += 2 {
			p.fill(gx+pts[i], gy+pts[i+1], 1, 1, rgb(c))
		}
	}
	if gem == 'a' {
		p.fill(gx-4, gy-4, 8, 8, rgb(0x160d24))
		p.fill(gx-3, gy-3, 6, 6, rgb(0xc98542))
		p.fill(gx-2, gy-2, 4, 4, rgb(0x60cdcb))
		mark(0xeeffff, -2, -2, -1, -2, -2, -1)
		mark(0x197887, 0, 1, 1, 0, 1, 1)
		return
	}
	for dy := -5; dy <= 5; dy++ {
		for dx := -5; dx <= 5; dx++ {
			d := max(dx, -dx) + max(dy, -dy)
			c := uint32(0x8c4ac9)
			switch {
			case d > 5:
				continue
			case d == 5:
				c = 0x150d22
			case d == 4:
				c = 0xecb867
			case dy < 0:
				c = 0xdca3ff
			}
			mark(c, dx, dy)
		}
	}
	mark(0xffdc83, -6, -1, -5, 0, -1, -6, 0, -5, -7, -2, -2, -7)
	mark(0xfff3ff, -1, -1, 0, -2, -2, 0)
}

// Layout is the screen's display list, drawn in order. tabs are the menu's
// eight tab names, the first being this one.
func Layout(s *State, tabs []string, g Prompts) []Op {
	p := &painter{}
	rd, live := s.Readout()
	p.shell(tabs, g, rd, live)
	p.scene(s.Pair, rd, live)
	for i := range Slots {
		r := slotRect(i)
		p.icon(s.Item(i), 38, r.Min.X, r.Min.Y, s.Selected && !s.Editing && !s.Picking && i == s.Slot)
	}
	name := "Select an item"
	if s.Selected {
		p.box(154, 269, 48, 16, 4, rgb(0x17122b), rgb(0xfec46a))
		p.centre(Labels[s.Slot], 178, 277, 44, 10)
		name = s.Title(s.Slot)
	}
	p.part("character-plaque/plaque.png", 0, 0, 146, 24, 105, 283)
	p.text(name, 178, 296, 136, 12, cream, Centre)
	hpText, mpText := "HP  90/120", "MP  48/80"
	if live {
		hpText, mpText = fmt.Sprintf("HP  %d/%d", rd.HP, rd.MaxHP), fmt.Sprintf("MP  %d/%d", rd.MP, rd.MaxMP)
	}
	for _, v := range []struct {
		sheet, reading string
		x              int
	}{{vesselHP, hpText, 384}, {vesselMP, mpText, 521}} {
		p.box(v.x+10, 56, 94, 22, 8, color.NRGBA{}, rgb(0xe3a650))
		p.centre(v.reading, v.x+64, 67, 73, 13)
		p.part(v.sheet, 0, 0, 60, 60, v.x-30, 37)
	}
	p.attributes(s, g)
	p.footer(s, g)
	if s.Detail && !s.Editing && !s.Picking {
		p.detail(s, g)
	}
	if s.Picking {
		p.picker(s, g)
	}
	if s.Dialog != NoDialog {
		p.dialog(s, g)
	}
	if s.Effects {
		p.effects(s, g)
	}
	return p.ops
}

func (p *painter) shell(tabs []string, g Prompts, rd Readout, live bool) {
	p.fill(0, 0, 640, 360, rgb(0x0c091b))
	for i, t := range tabs {
		x, c := 40+70*i, rgb(0xe7d8c6)
		if i == 0 {
			c = gold
		} else {
			p.fill(x, 6, 1, 13, rgb(0x735038))
		}
		p.text(t, x+35, 13, 68, 13, c, Centre)
	}
	for _, v := range []struct {
		x     int
		glyph string
	}{{8, g.L}, {603, g.R}} {
		p.box(v.x, 4, 29, 18, 6, rgb(0x211837), rgb(0xb67e46))
		p.text(v.glyph, v.x+14, 14, 25, 12, gold, Centre)
	}
	p.fill(0, 25, 640, 1, rgb(0x73432e))
	p.fill(42, 24, 66, 2, rgb(0xffcd68))
	p.diamond(75, 25, 4)
	p.frame(5, 33, 336, 280)
	p.frame(345, 33, 290, 280)
	p.frame(5, 318, 630, 41)
	for _, y := range []int{100, 257} {
		p.fill(360, y, 260, 1, rgb(0x97603a))
		for _, x := range []int{360, 490, 620} {
			p.diamond(x, y, 3)
		}
	}
	stats := [][2]string{{"Attack", "Attack  24"}, {"Defence", "Defence  18"}, {"Crit", "Crit  5%"}}
	if live {
		stats = [][2]string{{"Attack", fmt.Sprintf("Attack  %d", rd.Hit)}, {"Defence", fmt.Sprintf("Defence  +%d", rd.Guard)}, {"Crit", "Crit  0%"}}
	}
	for i, v := range stats {
		x := []int{355, 449, 549}[i]
		if i > 0 {
			p.fill(x-5, 270, 1, 17, rgb(0x84512f))
		}
		p.stat(v[0], x, 268)
		p.text(v[1], x+23, 279, 70, 13, cream, Left)
	}
	p.fill(366, 295, 250, 1, rgb(0x744638))
}

var shadows = []struct {
	x, y, w int
	c       uint32
}{
	{64, 196, 20, 0x29123740}, {59, 197, 30, 0x29123755}, {57, 198, 34, 0x29123788}, {60, 199, 28, 0x29123770}, {66, 200, 16, 0x29123744},
	{132, 192, 20, 0x29123740}, {127, 193, 30, 0x29123755}, {125, 194, 34, 0x29123788}, {128, 195, 28, 0x29123770}, {134, 196, 16, 0x29123744},
}

// Figures are the approved still for each hand pairing.
var Figures = [3]string{"character-guard/guard.png", "character-dual/dual.png", "character-staff/staff.png"}

// scene is the Caelbridge terrace and Liora's still pose.
func (p *painter) scene(pair int, rd Readout, live bool) {
	p.part("character-caelbridge/caelbridge.png", 0, 0, 232, 232, 57, 54)
	for _, s := range shadows {
		p.fill(57+15+s.x, 54+22+s.y, s.w, 1, rgba(s.c))
	}
	p.part(Figures[pair], 0, 0, 192, 208, 57+15, 54+22)
	p.part("character-surround/surround.png", 0, 0, 326, 270, 10, 38)
	p.part("character-nameplate/nameplate.png", 0, 0, 138, 46, 112, 31)
	name := "Liora"
	if live {
		name = "Traveller"
	}
	p.centre(name, 181, 50, 100, 18)
	level := "Lv. 8   ·   Beginner"
	if live {
		level = fmt.Sprintf("Lv. %d   ·   Beginner", rd.Level)
	}
	p.text(level, 181, 66, 130, 11, rgb(0xf6deae), Centre)
}

func (p *painter) attributes(s *State, g Prompts) {
	p.fill(357, 102, 270, 151, rgb(0x110e25))
	p.text("Attributes", 360, 116, 72, 16, cream, Left)
	p.box(434, 105, 54, 22, 6, rgb(0x251935), rgb(0xa87443))
	p.text(g.Y+"  Effects", 461, 117, 50, 11, gold, Centre)
	if s.Spent() > 0 {
		p.text("Preview", 514, 117, 48, 12, mint, Centre)
	}
	p.box(540, 105, 84, 22, 6, rgb(0x251935), rgb(0xa87443))
	left, c := fmt.Sprintf("%d points left", s.Left()), gold
	switch s.Left() {
	case 0:
		left, c = "No points left", cream
	case 1:
		left = "1 point left"
	}
	p.text(left, 582, 117, 80, 12, c, Centre)
	for i, name := range StatNames {
		y := 130 + i*24
		focus := s.Editing && s.Dialog == NoDialog && s.Row == i
		changed := s.Delta[i] > 0
		cell := 0
		if focus {
			cell = 1
		}
		if changed {
			cell += 2
		}
		p.part("character-attribute-row/row.png", cell*264, 0, 264, 24, 360, y)
		p.stat(name, 366, y+2)
		nc := cream
		if focus {
			nc = gold
		}
		p.text(name, 394, y+13, 96, 15, nc, Left)
		base := fmt.Sprint(s.Base[i])
		if changed {
			p.text(base, 529, y+13, 30, 14, cream, Centre)
			p.text("→", 553, y+12, 18, 15, mint, Centre)
			p.text(fmt.Sprint(s.Base[i]+s.Delta[i]), 578, y+13, 30, 15, mint, Centre)
		} else {
			p.text(base, 553, y+13, 40, 15, cream, Centre)
		}
		for add, x := range []int{494, 601} {
			frame := add
			switch {
			case s.pressTicks > 0 && s.pressed == 2*i+add:
				frame += 2
			case !s.Editing || !s.canAdjust(i, add == 1):
				frame += 4
			}
			p.part("character-adjust/adjust.png", frame*17, 0, 17, 17, x, y+4)
		}
	}
	if s.Read != nil && s.Editing && s.Dialog == NoDialog && !s.Failed {
		p.text(StatHints[s.Row], 491, 304, 250, 12, cream, Centre)
	}
	if s.Failed && s.Editing && s.Dialog == NoDialog {
		p.text(fmt.Sprintf("Apply failed.  %s  Retry    %s  Back", g.A, g.B), 491, 304, 260, 12, rgb(0xffb39e), Centre)
	}
}

type action struct {
	key, name string
	on        bool
}

func (p *painter) footer(s *State, g Prompts) {
	var as []action
	if s.Editing {
		as = []action{{"← →", "Adjust", s.Left() > 0 || s.Delta[s.Row] > 0}, {g.A, "Apply", s.Spent() > 0},
			{g.X, "Cancel", s.Spent() > 0}, {g.B, "Back", true}}
	} else {
		a := "Inspect"
		if s.Detail {
			a = "Deselect"
			if hand(s.Slot) {
				a = "Change hands"
			}
		}
		x := action{g.X, "Attributes", true}
		if s.Detail && s.Sheet != nil {
			x = action{g.X, "Remove", s.Removable(s.Slot)}
		}
		as = []action{{g.A, a, true}, x, {g.Y, "Effects", true}}
		if s.Detail {
			as = append(as, action{g.B, "Close", true})
		}
	}
	for i, a := range as {
		x := 27 + 154*i
		if len(as) == 3 {
			x = 85 + 180*i
		}
		if i > 0 {
			p.fill(x-14, 330, 1, 18, rgb(0x785337))
		}
		edge, kc, nc := rgb(0xd69849), gold, cream
		if !a.on {
			edge, kc, nc = rgb(0x574861), rgb(0x988caa), rgb(0x988caa)
		}
		p.box(x, 329, 32, 20, 6, rgb(0x251934), edge)
		p.text(a.key, x+16, 340, 28, 12, kc, Centre)
		p.text(a.name, x+40, 340, 96, 14, nc, Left)
	}
}

func (p *painter) detail(s *State, g Prompts) {
	id := s.Item(s.Slot)
	status := "Equipped"
	switch id {
	case Empty:
		status = "Empty slot"
	case Linked:
		status, id = "Linked to main hand", Staff
	}
	p.fill(355, 96, 272, 210, rgb(0x0b0818))
	// The confirmation panel's ornamental corners.
	for side := range 2 {
		for bottom := range 2 {
			p.part("character-confirm/confirm.png", side*(332-138), bottom*(218-104), 138, 104, 353+side*138, 97+bottom*104)
		}
	}
	p.centre(Labels[s.Slot], 491, 120, 165, 16)
	p.centre(status, 491, 141, 200, 12)
	p.icon(id, 38, 374, 165, false)
	title := titles[id]
	if s.Sheet != nil {
		title = s.Title(s.Slot)
	}
	p.text(title, 422, 178, 180, 16, gold, Left)
	note := "Item bonuses"
	switch id {
	case Staff:
		note = title + " uses both hands"
	case Empty:
		note = "No ring equipped"
	}
	p.text(note, 422, 196, 185, 12, rgb(0xddcdea), Left)
	if id == Empty {
		p.centre("No bonuses", 491, 231, 180, 13)
	}
	for i, b := range s.slotBonuses(s.Slot) {
		y := 220 + 21*i
		p.stat(b.Stat, 380, y-10)
		p.text(b.Stat, 405, y, 140, 14, cream, Left)
		p.text(fmt.Sprintf("+%d", b.Value), 594, y, 40, 14, mint, Right)
	}
	if s.Item(s.Slot) == Linked {
		p.centre("Staff bonuses count once", 491, 256, 215, 11)
	}
	r := buttons(s.Sheet != nil, s.Slot)
	if hand(s.Slot) {
		p.box(r.change.Min.X, 272, r.change.Dx(), 24, 6, rgb(0x49304b), rgb(0xb67e46))
		p.centre("Change hands", r.change.Min.X+r.change.Dx()/2, 284, r.change.Dx()-10, 13)
	}
	if s.Sheet != nil {
		edge, c := rgb(0x704e45), rgb(0xb9a5c4)
		if s.Removable(s.Slot) {
			edge, c = rgb(0xb67e46), cream
		}
		p.box(r.remove.Min.X, 272, r.remove.Dx(), 24, 6, rgb(0x211832), edge)
		p.text(g.X+" Remove", r.remove.Min.X+r.remove.Dx()/2, 284, r.remove.Dx()-6, 13, c, Centre)
		if s.Failed {
			p.text("The bag is full", 491, 262, 215, 11, rgb(0xffb39e), Centre)
		}
	}
	p.box(r.close.Min.X, 272, r.close.Dx(), 24, 6, rgb(0x211832), rgb(0xb67e46))
	p.centre(g.B+"   Close", r.close.Min.X+r.close.Dx()/2, 284, r.close.Dx()-6, 13)
}

// handTitles names what the hands hold.
func (s *State) handTitles() string {
	if s.Sheet == nil {
		return pairTitles(s.Pair)
	}
	main, off := s.Title(MainHand), s.Title(OffHand)
	if s.Sheet.Linked() {
		return main
	}
	return main + "  /  " + off
}

func pairTitles(i int) string {
	return strings.Join([]string{titles[Pairs[i][0]], titles[Pairs[i][1]]}, "  /  ")
}

func (p *painter) picker(s *State, g Prompts) {
	p.fill(0, 0, 640, 360, rgba(0x060414bc))
	p.part("character-hands/hands.png", 0, 0, 416, 284, 112, 38)
	p.centre("Hand equipment", 320, 61, 225, 18)
	p.centre("Equipped   ·   "+s.handTitles(), 320, 85, 375, 12)
	for i := range Pairs {
		y, hot := 100+i*55, i == s.Pick
		sx, c := 0, rgb(0xf1e2d4)
		if hot {
			sx, c = 382, rgb(0xffe096)
		}
		p.part("character-hand-row/row.png", sx, 0, 382, 50, 129, y)
		for j, k := range Pairs[i] {
			slot := MainHand
			if j == 1 {
				slot = OffHand
			}
			p.icon(k, 35, 138+j*39, y+7, hot && s.Slot == slot)
		}
		p.text(PairNames[i], 226, y+16, 210, 14, c, Left)
		sub := s.pairTitle(i)
		if i == 2 {
			sub = "Aether Staff uses both hands"
			if s.Sheet != nil {
				sub = character.Presets[3].Main.Name + " uses both hands"
			}
		}
		p.text(sub, 226, y+34, 270, 12, rgb(0xf0daec), Left)
		if i == s.Equipped() {
			p.text("Equipped", 494, y+16, 60, 11, mint, Right)
		}
	}
	p.centre("Preview   ·   "+s.pairTitle(s.Pick), 320, 276, 370, 12)
	equip := g.A + "   Equip       "
	if s.Pick == s.Equipped() {
		equip = ""
	}
	if s.Failed {
		p.text(fmt.Sprintf("Equip failed.  %s  Retry    %s  Back", g.A, g.B), 320, 300, 370, 13, rgb(0xffb39e), Centre)
		return
	}
	p.centre("↑ ↓   Choose       "+equip+g.B+"   Cancel", 320, 300, 370, 13)
}

func plural(n int, word string) string {
	if n == 1 {
		return "1 " + word
	}
	return fmt.Sprintf("%d %ss", n, word)
}

func (p *painter) dialog(s *State, g Prompts) {
	p.fill(0, 0, 640, 360, rgba(0x070419be))
	p.part("character-confirm/confirm.png", 0, 0, 332, 218, 154, 71)
	title := "Leave attributes?"
	if s.Dialog == CancelDialog {
		title = "Discard changes?"
	}
	p.centre(title, 320, 95, 230, 18)
	p.centre(plural(s.Spent(), "point")+" pending · "+plural(s.editedRows(), "attribute"), 320, 119, 296, 13)
	for i, label := range s.Options() {
		y, hot := s.buttonY(i), i == s.Choice
		fill, edge, c := rgb(0x211832), rgb(0x704e45), cream
		if strings.HasPrefix(label, "Discard") {
			c = rgb(0xffc0ac)
		}
		if hot {
			fill, edge, c = rgb(0x49304b), gold, gold
		}
		p.box(171, y, 298, 32, 6, fill, edge)
		if hot {
			p.diamond(187, y+16, 4)
			p.diamond(453, y+16, 4)
		}
		p.text(label, 320, y+17, 240, 15, c, Centre)
	}
	if s.Failed {
		p.text(fmt.Sprintf("Apply failed.  %s  Retry    %s  Back", g.A, g.B), 320, 266, 290, 12, rgb(0xffb39e), Centre)
		return
	}
	p.centre(fmt.Sprintf("↑ ↓   Choose      %s   Confirm      %s   Back", g.A, g.B), 320, 266, 264, 12)
}

// Duration is an effect's remaining time as shown.
func Duration(seconds int) string {
	if seconds < 0 {
		return "Permanent"
	}
	return fmt.Sprintf("%02d:%02d", seconds/60, seconds%60)
}

func (p *painter) effects(s *State, g Prompts) {
	p.fill(0, 0, 640, 360, rgba(0x070419be))
	p.part("character-effects/effects.png", 0, 0, 456, 284, 92, 38)
	p.centre("Active effects", 320, 64, 220, 19)
	n := len(s.Entries)
	if n > 0 {
		p.text(fmt.Sprintf("%d / %d", s.Focused+1, n), 482, 64, 60, 12, rgb(0xe3bf91), Right)
	} else if s.Missing {
		p.centre("Effects unavailable", 320, 157, 370, 18)
		p.box(258, 184, 124, 32, 6, rgb(0x49304b), gold)
		p.centre(g.A+"   Retry", 320, 201, 110, 14)
	} else {
		p.centre("No active effects", 320, 157, 370, 18)
		p.text("No buffs or debuffs are active.", 320, 188, 370, 13, rgb(0xccbedf), Centre)
	}
	for i := 0; i < 4 && s.ScrollAt+i < n; i++ {
		e, y := s.Entries[s.ScrollAt+i], 86+49*i
		hot, buff, perm := s.ScrollAt+i == s.Focused, e.Value > 0, e.Seconds < 0
		soon := !perm && e.Seconds <= 10
		fill, edge, name := rgb(0x211832), rgb(0x53384e), cream
		if hot {
			fill, edge, name = rgb(0x49304b), gold, rgb(0xffdf95)
		}
		p.box(108, y, 422, 45, 6, fill, edge)
		tone, word, sign, mx, v := rgb(0x97ebd8), "Buff", "+", 0, e.Value
		if !buff {
			tone, word, sign, mx, v = rgb(0xffb39e), "Debuff", "−", 24, -e.Value
		}
		p.part("character-effect-marks/marks.png", mx, 0, 24, 24, 116, y+10)
		p.text(e.Name, 148, y+14, 130, 15, name, Left)
		p.text(e.Source, 148, y+32, 130, 12, rgb(0xdfcdea), Left)
		p.fill(284, y+8, 1, 29, rgb(0x644357))
		p.stat(e.Stat, 296, y+12)
		p.text(word, 323, y+14, 80, 12, tone, Left)
		p.text(fmt.Sprintf("%s %s%d", e.Stat, sign, v), 323, y+31, 100, 13, cream, Left)
		cx, c, size := 0, cream, 12.0
		if perm {
			cx = 36
		} else {
			size = 14
			if soon {
				cx, c = 18, rgb(0xffcc83)
			}
		}
		p.part("character-duration/duration.png", cx, 0, 18, 18, 429, y+13)
		p.text(Duration(e.Seconds), 519, y+23, 68, size, c, Right)
	}
	p.scrollbar(s)
	back := Labels[s.Slot]
	if s.Editing {
		back = StatNames[s.Row]
	}
	browse := ""
	if n > 0 {
		browse = "↑ ↓   Browse         "
	}
	p.centre(browse+g.B+"   Back to "+back, 320, 299, 363, 13)
}

func (p *painter) scrollbar(s *State) {
	n := len(s.Entries)
	if n == 0 {
		return
	}
	const x, y, h = 532, 86, 192
	p.tile(282, 76, 7, 1, x, y, 7, 1)
	p.tile(282, 77, 7, 1, x, y+1, 7, h-2)
	p.tile(282, 193, 7, 1, x, y+h-1, 7, 1)
	sh, top, sx, sy, foot := h, y, 295, 77, 115
	if n > 4 {
		sh = int(math.Round(float64(h*4) / float64(n)))
		top = y + int(math.Round(float64((h-sh)*s.ScrollAt)/float64(n-4)))
		sx, sy, foot = 283, 96, 35
	}
	p.tile(sx, sy, 5, 1, x+1, top, 5, 1)
	p.tile(sx, sy+1, 5, 1, x+1, top+1, 5, sh-2)
	p.tile(sx, sy+foot, 5, 1, x+1, top+sh-1, 5, 1)
	if n > 4 {
		p.tile(283, 111, 5, 7, x+1, top+(sh-7)/2, 5, 7)
	}
}
