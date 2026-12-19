package combathud

import (
	"image"
	"image/color"
	"image/draw"
	"math"
	"slices"
	"strconv"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/skills"
)

func itoa(n int) string { return strconv.Itoa(n) }

// The assembly's places on the 640x360 screen, from the approved HUD 06
// assembly (docs/production/art-studio-seven) and the console's placement
// notes.
var (
	Screen = image.Rect(0, 0, 640, 360)
	// Combat is the area the tracker, effects and actions keep clear.
	Combat = image.Rect(130, 96, 510, 262)

	// WarningAt is where the enemy warning layer is drawn.
	WarningAt = image.Pt(0, 148)
	// DewclawAt is the enemy, at twice its native size.
	DewclawAt = image.Rect(116, 145, 244, 273)
	// TravellerAt is the player's 64 pixel canvas.
	TravellerAt = image.Rect(53, 201, 117, 265)
	// PalmAt is the player effect over the traveller's foot anchor.
	PalmAt = image.Rect(29, 185, 157, 281)

	// GoodsAt are the square sockets' centres, SocketAt the round sockets'
	// centres for X, Y and A.
	GoodsAt  = [4]image.Point{{236, 320}, {261, 320}, {379, 320}, {404, 320}}
	SocketAt = [3]image.Point{{320, 306}, {304, 319}, {334, 319}}
	// Portals are the map's two portal dots.
	Portals = [2]image.Point{{17, 41}, {116, 26}}
)

// The source frames: the traveller's standing attack pose, and the Palm Wave
// pose that reaches across the warning.
const (
	travellerFrame = 146
	palmFrame      = 8
)

// mainCells are the action cells the assembly shows in the X, Y and A
// sockets on the main layer.
var mainCells = [3]int{0, 4, 2}

// socketCell is the action cell in socket i on layer l, and whether there is
// one. A modifier layer shows the skills bound to it in the Skills tab. The
// strip holds four cells a job, in the order of the jobs and their skills.
func socketCell(l Layer, i int, sk *skills.State) (int, bool) {
	if l == Main {
		return mainCells[i], true
	}
	slot := (int(l)-1)*len(mainCells) + i
	if slot >= len(sk.Slots) {
		return 0, false
	}
	s, job, err := sk.Find(sk.Slots[slot])
	if err != nil {
		return 0, false
	}
	n := slices.IndexFunc(sk.Jobs[job].Skills, func(o skills.Skill) bool { return o.ID == s.ID })
	return job*len(sk.Jobs[job].Skills) + n, true
}

var accents = [...]color.NRGBA{Main: rgb(0xffda78), ZL: rgb(0x78f7ff), ZR: rgb(0xffad54), Both: rgb(0xe7a1ff)}

// QuestRow is the rectangle of tracker position i.
func QuestRow(i int) image.Rectangle { return image.Rect(7, 60+i*20, 46, 77+i*20) }

// Part names what an Element or Label belongs to.
type Part int

// The parts.
const (
	Scene Part = iota
	Map
	Quest
	Effect
	Action
	Meter
)

// Element is where one interface piece was drawn.
type Element struct {
	Part Part
	Rect image.Rectangle
}

// Label is live text drawn over the composed picture, centred on (X, Y) in
// the bundled bold serif at Size pixels, with a one-pixel Edge unless clear.
type Label struct {
	Part        Part
	Text        string
	X, Y, Size  float64
	Color, Edge color.NRGBA
}

// Frame is one composed study: its labels and interface rectangles.
type Frame struct {
	Labels   []Label
	Elements []Element
}

type composer struct {
	Frame
	dst  *image.RGBA
	art  *sheets
	part Part
}

func (c *composer) element(r image.Rectangle) {
	c.Elements = append(c.Elements, Element{c.part, r})
}

func (c *composer) label(s string, x, y, size float64, ink, edge color.NRGBA) {
	c.Labels = append(c.Labels, Label{c.part, s, x, y, size, ink, edge})
}

// cell draws cell i of a strip of w-wide cells, size wide, centred on at.
func (c *composer) cell(sheet *image.RGBA, i, w int, at image.Point, size int, clip func(x, y float64) bool) {
	to := image.Rect(0, 0, size, size).Add(at.Sub(image.Pt(size/2, size/2)))
	blit(c.dst, sheet, image.Rect(i*w, 0, (i+1)*w, w), to, 100, clip)
	c.element(to)
}

// Compose paints the study's picture into dst, which is Screen sized, and
// returns the live text to draw over it. sk gives the skills bound to the
// modifier layers. The order is the approved
// assembly's: backdrop, actors, warning, enemy, console, then the live
// interface. The player's effect goes under the warning.
func Compose(dst *image.RGBA, s *State, j *quest.Journal, sk *skills.State) Frame {
	c := &composer{dst: dst, art: art()}
	c.scene(s.Effects)
	c.minimap()
	c.actions(s.Layer, sk)
	c.meters()
	c.effects(s)
	c.damage()
	c.quests(s, j)
	return c.Frame
}

func (c *composer) layer(src *image.RGBA, at image.Point) {
	draw.Draw(c.dst, src.Bounds().Add(at), src, image.Point{}, draw.Over)
}

func (c *composer) scene(effects int) {
	draw.Draw(c.dst, Screen, c.art.reedbank, image.Point{}, draw.Src)
	blit(c.dst, c.art.traveller, image.Rect(travellerFrame*64, 0, (travellerFrame+1)*64, 64), TravellerAt, 100, nil)
	if effects > 0 {
		blit(c.dst, c.art.palm, image.Rect(palmFrame*128, 0, (palmFrame+1)*128, 96), PalmAt, effects, nil)
	}
	c.layer(c.art.warning, WarningAt)
	blit(c.dst, c.art.dewclaw, image.Rect(0, 0, 64, 64), DewclawAt, 100, nil)
	c.layer(c.art.console, image.Point{})
}

// keycap is a small dark plate under a button name.
func (c *composer) keycap(x, y, w int) {
	fill(c.dst, image.Rect(x-w/2, y-6, x-w/2+w, y+6), rgb(0x151329))
}

var (
	mapEdge = rgb(0x120c24)
	cream   = rgb(0xfff4d9)
	none    color.NRGBA
)

// minimap draws the console's map: ledges, the player and the portals, which
// are identical dots.
func (c *composer) minimap() {
	c.part = Map
	box := image.Rect(12, 11, 123, 51)
	fill(c.dst, box, rgb(0x182038))
	c.element(box)
	for _, l := range [][3]int{{15, 44, 36}, {51, 41, 12}, {63, 38, 12}, {75, 35, 12}, {87, 32, 12}, {99, 29, 21}, {33, 33, 20}, {65, 26, 10}} {
		fill(c.dst, image.Rect(l[0], l[1], l[0]+l[2], l[1]+2), rgb(0x83bfae))
	}
	for _, p := range Portals {
		disc(c.dst, float64(p.X), float64(p.Y), 2.6, rgb(0x7bf9ff))
	}
	fill(c.dst, image.Rect(27, 39, 31, 44), rgb(0xffcf70))
	c.label("Reedbank Trail", 53, 19, 10, cream, mapEdge)
}

// arrow draws a seven pixel arrow toward (dx, dy), centred on the pixel at.
func (c *composer) arrow(at image.Point, dx, dy int) {
	dot := func(along, across int) {
		p := at.Add(image.Pt(dx*along-dy*across, dy*along+dx*across))
		fill(c.dst, image.Rectangle{p, p.Add(image.Pt(1, 1))}, cream)
	}
	for along := -3; along <= 3; along++ {
		dot(along, 0)
	}
	for k := 1; k <= 2; k++ {
		dot(3-k, k)
		dot(3-k, -k)
	}
}

// actions draws the quick goods, the face buttons' sockets and the layer
// plate. Modifier layers cover the sockets with their bound skills' cells,
// leaving an unbound socket empty.
func (c *composer) actions(l Layer, sk *skills.State) {
	c.part = Action
	for i, at := range GoodsAt {
		c.cell(c.art.goods, i, 28, at, 18, nil)
		c.keycap(at.X, 339, 17)
		d := [4]image.Point{{-1, 0}, {0, -1}, {0, 1}, {1, 0}}[i]
		c.arrow(image.Pt(at.X, 339), d.X, d.Y)
	}
	for i, at := range SocketAt {
		var clip func(x, y float64) bool
		if l != Main {
			x, y := float64(at.X), float64(at.Y)
			disc(c.dst, x, y, 10.5, accents[l])
			disc(c.dst, x, y, 9.5, rgb(0x171329))
			clip = func(px, py float64) bool { return (px-x)*(px-x)+(py-y)*(py-y) <= 90 }
		}
		if n, ok := socketCell(l, i, sk); ok {
			c.cell(c.art.actions, n, 24, at, 18, clip)
		}
	}
	for _, k := range []struct {
		s       string
		x, y, w int
	}{{"X", 320, 289, 13}, {"Y", 284, 319, 13}, {"A", 354, 319, 13}, {"B   Jump", 320, 339, 49}} {
		c.keycap(k.x, k.y, k.w)
		c.label(k.s, float64(k.x), float64(k.y), 10, cream, mapEdge)
	}
	plate := image.Rect(301, 270, 339, 282)
	panel(c.dst, plate, 4, rgba(0x151326, 0xf5), rgb(0x281c30))
	panel(c.dst, plate.Inset(1), 3, rgb(0x211736), accents[l])
	c.element(plate)
	c.label(l.String(), 320, 276.5, 8, accents[l], none)
}

// meters labels the console's painted liquid levels and experience fill,
// which are a fixed comparison fixture.
func (c *composer) meters() {
	c.part = Meter
	for _, t := range []struct {
		s          string
		x, y, size float64
	}{
		{"HP", 48, 304, 10}, {"94 / 120", 48, 318, 12}, {"MP", 592, 304, 10}, {"52 / 80", 592, 318, 12},
		{"Lv. 5", 154, 353, 10}, {"67%", 486, 353, 10},
	} {
		c.label(t.s, t.x, t.y, t.size, cream, mapEdge)
	}
}

// effects draws each running effect in its own place: a framed action cell,
// darkened clockwise as time runs out, over its time left.
func (c *composer) effects(s *State) {
	c.part = Effect
	for _, e := range s.Running() {
		x, y := e.At.X, e.At.Y
		fx, fy := float64(x), float64(y)
		glow, ink, frame := rgb(0xf9cd72), rgb(0xfff2cb), rgb(0x251c39)
		ring := rgb(0xffeba0)
		if e.Debuff {
			glow, ink, frame, ring = rgb(0xff665c), rgb(0xffaca0), rgb(0x530f29), rgb(0xff8773)
		}
		outer := image.Rect(x-10, y-10, x+10, y+10)
		if e.Left <= 5*second {
			panel(c.dst, outer.Inset(-2), 6, rgba(uint32(glow.R)<<16|uint32(glow.G)<<8|uint32(glow.B), 0x60), none)
		}
		panel(c.dst, outer, 4, rgb(0x140e25), rgb(0x1c1027))
		panel(c.dst, outer.Inset(1), 3, frame, glow)
		clip := func(px, py float64) bool { return (px-fx)*(px-fx)+(py-fy)*(py-fy) <= 7.8*7.8 }
		c.cell(c.art.actions, e.Cell, 24, e.At, 15, clip)
		if e.Debuff {
			disc(c.dst, fx, fy, 7.8, rgba(0xff2535, 0x41))
		}
		spent := float64(e.Left) / float64(e.Total)
		sector(c.dst, fx, fy, 0, 8, spent, 1, rgba(0x09051e, 0xb3))
		sector(c.dst, fx, fy, 7.35, 8.65, 0, spent, ring)
		if e.Debuff {
			paint(c.dst, image.Rect(x-3, y+8, x+3, y+11), rgb(0xff7366), func(px, py float64) bool {
				return py >= fy+8 && math.Abs(px-fx) <= fy+11-py
			})
		}
		plate(c.dst, fx-10.5, fy+10, 21, 10, 2, rgba(0x130d24, 0xea), none)
		c.element(outer.Union(image.Rect(x-11, y+10, x+11, y+20)))
		c.label(TimeLeft(e.Left), fx, fy+15.2, 9, ink, none)
	}
}

// damage is the fixed hit: the enemy's health and the number over it.
func (c *composer) damage() {
	c.part = Scene
	panel(c.dst, image.Rect(162, 218, 205, 224), 2, rgb(0x17101e), rgb(0x211323))
	fill(c.dst, image.Rect(163, 219, 204, 223), rgb(0x563145))
	fill(c.dst, image.Rect(163, 219, 187, 223), rgb(0xf14342))
	fill(c.dst, image.Rect(163, 219, 187, 220), rgb(0xffac72))
	c.label("38", 180, 207, 16, rgb(0xffe178), rgb(0x1b1229))
}

// quests draws the Journal tracker's filled positions, each with the seal of
// its number. The focused row has a second, brighter frame.
func (c *composer) quests(s *State, j *quest.Journal) {
	c.part = Quest
	for i, l := range j.TrackerModel() {
		if l.ID == "" {
			continue
		}
		r := QuestRow(i)
		back, edge := rgba(0x121329, 0xed), rgb(0xffc369)
		if i == s.Focus {
			panel(c.dst, r.Inset(-2), 6, none, rgb(0xfff1c8))
			c.element(r.Inset(-2))
			back = rgb(0x44303a)
		}
		panel(c.dst, r, 4, back, edge)
		c.element(r)
		c.cell(c.art.marks, i, 20, image.Pt(r.Min.X+9, r.Min.Y+9), 20, nil)
		c.label(itoa(l.Progress)+"/"+itoa(l.Goal), float64(r.Min.X+27), float64(r.Min.Y+9), 9, rgb(0xffefd2), none)
	}
}
