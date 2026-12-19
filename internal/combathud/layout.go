package combathud

import (
	"image"
	"image/color"
	"strconv"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/uiparts"
)

func itoa(n int) string { return strconv.Itoa(n) }

// The overlay's places on the 640x360 screen.
var (
	Screen = image.Rect(0, 0, 640, 360)
	// Combat is the area the overlay keeps clear.
	Combat  = image.Rect(130, 96, 510, 262)
	Minimap = image.Rect(6, 6, 126, 54)
	HPAt    = image.Pt(6, 278)
	MPAt    = image.Pt(562, 278)
	XPBar   = image.Rect(122, 347, 514, 353)
)

// Sizes of the tracker rows and effect cells.
const (
	GlyphW, GlyphH = 6, 16
	rowTop         = 58
	rowPitch       = 21
	effectBox      = 22
	effectPitch    = 27
)

// QuestRow is the rectangle of tracker position i.
func QuestRow(i int) image.Rectangle {
	return image.Rect(6, rowTop+i*rowPitch, 62, rowTop+i*rowPitch+18)
}

// OpKind is what an Op draws.
type OpKind int

// The kinds of drawing.
const (
	OpFill    OpKind = iota // fill Rect
	OpOutline               // a one-pixel border inside Rect
	OpText                  // Text with its top-left corner at Rect.Min
	OpIcon                  // Icon scaled to fill Rect
	OpGlobe                 // the globe of Meter, its top-left corner at Rect.Min
)

// Part names what an Op belongs to, so tests can find it.
type Part int

// The parts.
const (
	Scene Part = iota
	PlayerEffect
	Warning
	Map
	Portal
	Quest
	Effect
	Action
	Meter
	Hint
)

// Op is one drawing, in order.
type Op struct {
	Kind  OpKind
	Part  Part
	Rect  image.Rectangle
	Color color.NRGBA
	Text  string
	Icon  Icon
	Meter uiparts.Kind
}

func rgb(v uint32) color.NRGBA {
	return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 255}
}

var (
	panel  = color.NRGBA{0x10, 0x10, 0x29, 0xf0}
	edge   = rgb(0xb08a4a)
	ivory  = rgb(0xfff1d2)
	quiet  = rgb(0xccbedf)
	gold   = rgb(0xffda87)
	plum   = rgb(0x49304b)
	mint   = rgb(0x84e7d0)
	loss   = rgb(0xffad9b)
	danger = rgb(0x6a1830)
	portal = rgb(0x5ff0ff)
	alarm  = rgb(0xff5a3c)
)

type frame struct {
	ops  []Op
	part Part
}

func (f *frame) fill(r image.Rectangle, c color.NRGBA) {
	f.ops = append(f.ops, Op{Kind: OpFill, Part: f.part, Rect: r, Color: c})
}

func (f *frame) line(r image.Rectangle, c color.NRGBA) {
	f.ops = append(f.ops, Op{Kind: OpOutline, Part: f.part, Rect: r, Color: c})
}

func (f *frame) box(r image.Rectangle, back, border color.NRGBA) {
	f.fill(r, back)
	f.line(r, border)
}

func (f *frame) text(s string, x, y int, c color.NRGBA) {
	r := image.Rect(x, y, x+len(s)*GlyphW, y+GlyphH)
	f.ops = append(f.ops, Op{Kind: OpText, Part: f.part, Rect: r, Color: c, Text: s})
}

func (f *frame) centred(s string, cx, y int, c color.NRGBA) {
	f.text(s, cx-len(s)*GlyphW/2, y, c)
}

func (f *frame) icon(i Icon, r image.Rectangle, c color.NRGBA) {
	f.ops = append(f.ops, Op{Kind: OpIcon, Part: f.part, Rect: r, Color: c, Icon: i})
}

// Layout draws the study: the still combat picture, then the overlay, then
// the enemy's warning, which no player effect can cover.
func Layout(s *State, j *quest.Journal, sk *skills.State) []Op {
	f := &frame{}
	f.scene()
	f.playerEffects(s.Effects)
	f.warning()
	f.minimap()
	f.quests(s, j)
	f.effects(s)
	f.actions(s.Layer, sk)
	f.meters()
	f.hints(s)
	return f.ops
}

// scene is the placeholder combat picture: sky, ledges, the player, two
// enemies, a damage number and the hit enemy's health.
func (f *frame) scene() {
	f.part = Scene
	f.fill(Screen, rgb(0x3b4a78))
	f.fill(image.Rect(0, 200, 640, 262), rgb(0x2f5d7a))
	f.fill(image.Rect(0, 262, 640, 360), rgb(0x2b2336))
	f.fill(image.Rect(0, 262, 640, 266), rgb(0x8fae5a))
	for _, r := range []image.Rectangle{image.Rect(250, 190, 340, 198), image.Rect(400, 150, 480, 158)} {
		f.fill(r, rgb(0x6d5a48))
		f.fill(image.Rect(r.Min.X, r.Min.Y, r.Max.X, r.Min.Y+2), rgb(0x8fae5a))
	}
	// The player, then the enemies.
	f.fill(image.Rect(186, 230, 204, 262), rgb(0xd8b08a))
	f.fill(image.Rect(180, 238, 188, 258), rgb(0x6b3fa0))
	for _, x := range []int{248, 384} {
		f.fill(image.Rect(x, 246, x+34, 262), rgb(0x8a3a4a))
		f.fill(image.Rect(x+4, 250, x+10, 255), ivory)
	}
	f.box(image.Rect(248, 236, 282, 241), rgb(0x17101e), rgb(0x000000))
	f.fill(image.Rect(249, 237, 270, 240), rgb(0xf14342))
	f.text("38", 259, 218, gold)
}

// playerEffects draws the player's own attack glow, faded to strength
// percent and left out at zero.
func (f *frame) playerEffects(strength int) {
	f.part = PlayerEffect
	if strength <= 0 {
		return
	}
	a := func(base int) uint8 { return uint8(base * strength / 100) }
	for i, r := range []image.Rectangle{
		image.Rect(208, 228, 232, 262), image.Rect(232, 220, 268, 262), image.Rect(268, 214, 312, 262),
		image.Rect(312, 224, 392, 262),
	} {
		f.fill(r, color.NRGBA{0xc8, 0x8c, 0xff, a(110 - i*14)})
		f.line(r, color.NRGBA{0xf0, 0xd8, 0xff, a(230)})
	}
}

// warning is the enemy's telegraph: a striped floor zone and a marked sign.
func (f *frame) warning() {
	f.part = Warning
	zone := image.Rect(300, 254, 384, 266)
	f.box(zone, rgb(0x2a0d10), alarm)
	for x := zone.Min.X + 4; x+5 < zone.Max.X; x += 12 {
		f.fill(image.Rect(x, zone.Min.Y+2, x+5, zone.Max.Y-2), alarm)
	}
	sign := image.Rect(392, 222, 410, 242)
	f.box(sign, alarm, ivory)
	f.centred("!", 401, 224, rgb(0x10101a))
}

// minimap shows the ledges, the player and the portals, which are identical
// dots: the atlas explains where each one leads.
func (f *frame) minimap() {
	f.part = Map
	f.box(Minimap, panel, edge)
	f.line(Minimap.Inset(2), plum)
	for _, r := range []image.Rectangle{
		image.Rect(12, 44, 120, 46), image.Rect(44, 33, 62, 35), image.Rect(72, 25, 90, 27), image.Rect(96, 16, 116, 18),
	} {
		f.fill(r, quiet)
	}
	f.fill(image.Rect(40, 39, 44, 44), gold)
	f.part = Portal
	for _, p := range []image.Point{{14, 39}, {113, 39}, {106, 11}} {
		f.fill(image.Rectangle{p, p.Add(image.Pt(4, 4))}, portal)
	}
}

// quests draws the Journal tracker's filled positions, keeping each one's
// number. The focused row has a second outline and an arrow.
func (f *frame) quests(s *State, j *quest.Journal) {
	f.part = Quest
	for i, l := range j.TrackerModel() {
		if l.ID == "" {
			continue
		}
		r := QuestRow(i)
		if i == s.Focus {
			f.box(r, plum, gold)
			f.line(r.Inset(1), gold)
			f.text(">", r.Max.X+3, r.Min.Y+1, gold)
		} else {
			f.box(r, panel, edge)
		}
		f.text(itoa(l.Number)+".", r.Min.X+5, r.Min.Y+1, gold)
		f.text(itoa(l.Progress)+"/"+itoa(l.Goal), r.Min.X+23, r.Min.Y+1, ivory)
	}
}

// effects draws buffs in the top row and harmful effects in the row under
// it, each from the right edge. A harmful effect also has a double border
// and an exclamation mark.
func (f *frame) effects(s *State) {
	f.part = Effect
	var n [2]int
	for _, e := range s.Running() {
		row := 0
		if e.Debuff {
			row = 1
		}
		x := Screen.Max.X - 4 - effectBox - n[row]*effectPitch
		y := 4 + row*43
		n[row]++
		r := image.Rect(x, y, x+effectBox, y+effectBox)
		ink := mint
		if e.Debuff {
			ink = loss
			f.box(r, danger, loss)
			f.line(r.Inset(1), loss)
		} else {
			f.box(r, panel, edge)
		}
		f.icon(e.Icon, r.Inset(3), ink)
		label := TimeLeft(e.Left)
		w := len(label) * GlyphW
		lx := x + (effectBox-w)/2
		f.fill(image.Rect(lx-1, r.Max.Y+1, lx+w+1, r.Max.Y+15), panel)
		f.centred(label, x+effectBox/2, r.Max.Y, ivory)
		if e.Debuff {
			f.text("!", x-7, y+3, loss)
		}
	}
}

// slot draws one action icon box.
func (f *frame) slot(at image.Point, i Icon, border color.NRGBA) {
	r := image.Rectangle{at, at.Add(image.Pt(20, 20))}
	f.box(r, panel, border)
	f.icon(i, r.Inset(2), ivory)
}

// Diamond is the face buttons' slots, in the order X, Y, A, B.
var Diamond = [4]image.Point{{310, 284}, {290, 302}, {330, 302}, {310, 320}}

// LayerIcons is what the face buttons X, Y, A and B show on layer l. A
// modifier layer shows the skills bound to it in the Skills tab.
func LayerIcons(l Layer, sk *skills.State) [4]Icon {
	if l == Main {
		return [4]Icon{Gauntlet, Blade, Wave, Boot}
	}
	out := [4]Icon{NoIcon, NoIcon, NoIcon, Boot}
	first := (int(l) - 1) * 3
	for i := range 3 {
		if first+i < len(sk.Slots) {
			out[i] = SkillIcon(sk.Slots[first+i])
		}
	}
	return out
}

func (f *frame) actions(l Layer, sk *skills.State) {
	f.part = Action
	border := [...]color.NRGBA{gold, rgb(0x78f7ff), rgb(0xffad54), rgb(0xe7a1ff)}[l]
	name := l.String()
	w := len(name)*GlyphW + 12
	f.box(image.Rect(320-w/2, 265, 320+w/2, 282), panel, border)
	f.centred(name, 320, 265, border)
	for i, ic := range LayerIcons(l, sk) {
		f.slot(Diamond[i], ic, border)
	}
	for _, p := range []struct {
		s    string
		x, y int
	}{{"X", 333, 285}, {"Y", 281, 304}, {"A", 353, 304}, {"B", 333, 322}} {
		f.text(p.s, p.x, p.y, ivory)
	}
	for _, p := range []struct {
		s    string
		x    int
		icon Icon
	}{{"L", 224, Potion}, {"ZL", 250, Scroll}, {"ZR", 370, Spark}, {"R", 396, Potion}} {
		f.slot(image.Pt(p.x, 314), p.icon, edge)
		f.centred(p.s, p.x+10, 297, quiet)
	}
}

// meters draws the health and mana globes at the bottom edges and the
// experience strip between them.
func (f *frame) meters() {
	f.part = Meter
	for _, g := range []struct {
		kind  uiparts.Kind
		at    image.Point
		value string
	}{{uiparts.HP, HPAt, "90/120"}, {uiparts.MP, MPAt, "48/80"}} {
		f.ops = append(f.ops, Op{Kind: OpGlobe, Part: Meter, Meter: g.kind, Rect: image.Rectangle{g.at, g.at.Add(uiparts.GlobeSize)}})
		plate := uiparts.PlateText(g.at)
		f.fill(plate.Inset(-1), panel)
		f.centred(g.value, (plate.Min.X+plate.Max.X)/2, plate.Min.Y-2, ivory)
	}
	f.box(image.Rect(82, 342, 118, 358), panel, edge)
	f.text("Lv 12", 85, 342, ivory)
	f.box(XPBar, panel, edge)
	in := XPBar.Inset(1)
	in.Max.X = in.Min.X + in.Dx()*67/100
	f.fill(in, gold)
	f.box(image.Rect(520, 342, 546, 358), panel, edge)
	f.text("67%", 524, 342, ivory)
}

// hints are the study's own controls.
func (f *frame) hints(s *State) {
	f.part = Hint
	for i, line := range []string{
		"UP/DOWN quest  A open  B close study",
		"ZL ZR layer  Y busy  X effects " + itoa(s.Effects) + "%",
	} {
		w := len(line)*GlyphW + 8
		y := 58 + i*GlyphH
		f.fill(image.Rect(320-w/2, y, 320+w/2, y+GlyphH), panel)
		f.centred(line, 320, y, quiet)
	}
}
