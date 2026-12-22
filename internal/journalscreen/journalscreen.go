// Package journalscreen lays out the Journal 03 screen: the three categories
// and numbered HUD seals, the quests grouped by region, the quest detail and
// the slot and abandonment dialogs. It draws the approved marks strip and brass
// trim with live text. It reads the Journal and changes nothing, and never
// imports Ebitengine.
package journalscreen

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"strings"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"
)

// marksPNG is a byte copy of docs/art/studies/journal-03-marks/marks.png.
//
//go:embed art/marks.png
var marksPNG []byte

// Marks is the sheet of 20x20 cells the display list names, beside
// invscreen.Trim.
const Marks = "journal-marks"

// The marks strip's cells. Cells 0 to 2 are the tracker's numbers 1 to 3.
const (
	MarkEmpty     = 3
	MarkActive    = 4
	MarkAvailable = 5
	MarkCompleted = 6
	MarkLocation  = 7
	MarkGiver     = 8
)

// Sheets decodes the sheets this screen adds to the shared ones.
func Sheets() (map[string]image.Image, error) {
	img, err := png.Decode(bytes.NewReader(marksPNG))
	if err != nil {
		return nil, fmt.Errorf("marks: %w", err)
	}
	return map[string]image.Image{Marks: img}, nil
}

// The layout's fixed places.
var (
	SidePanel   = image.Rect(4, 34, 127, 314)
	ListPanel   = image.Rect(132, 34, 351, 314)
	DetailPanel = image.Rect(356, 34, 636, 314)
	// Track is the quest list's scrollbar.
	Track         = image.Rect(333, 51, 340, 297)
	TrackButton   = image.Rect(373, 264, 501, 294)
	AbandonButton = image.Rect(509, 264, 618, 294)
	// ViewButton is the empty Active list's way to Available.
	ViewButton  = image.Rect(386, 222, 605, 252)
	KeepButton  = image.Rect(154, 226, 312, 260)
	DropButton  = image.Rect(328, 226, 486, 260)
	AbandonBox  = image.Rect(130, 58, 510, 282)
	SlotsDialog = image.Rect(138, 62, 502, 285)
)

// CategoryButton is the button of status n.
func CategoryButton(n int) image.Rectangle { return image.Rect(15, 92+n*38, 116, 123+n*38) }

// HUDButton is the seal of tracker position n.
func HUDButton(n int) image.Rectangle { return image.Rect(18+n*33, 251, 46+n*33, 279) }

// SlotButton is tracker position n in the slot dialog.
func SlotButton(n int) image.Rectangle { return image.Rect(158, 112+n*40, 482, 145+n*40) }

// The list's rows: a region heading takes headingH and a quest rowH, between
// listTop and listBottom, at most MaxRows quests at once.
const (
	listTop    = 45
	listBottom = 309
	headingH   = 27
	rowH       = 41
	cardH      = 37
	// MaxRows is the most quests the list shows.
	MaxRows = 5
)

// Row is one visible quest: its index in the list, its card and, when it
// starts a region, the heading's top (else 0).
type Row struct {
	Index   int
	Card    image.Rectangle
	Heading int
}

// Rows lays out the quests of es from first.
func Rows(es []quest.Entry, first int) []Row {
	var out []Row
	y, region := listTop, ""
	for i := first; i < len(es) && len(out) < MaxRows; i++ {
		r := Row{Index: i}
		top := y
		if es[i].Quest.Region != region {
			r.Heading, top = y, y+headingH
		}
		if top+cardH > listBottom {
			break
		}
		region = es[i].Quest.Region
		r.Card = image.Rect(144, top, 327, top+cardH)
		out = append(out, r)
		y = top + rowH
	}
	return out
}

// Scroll returns the first visible quest, moved as little as possible from
// scroll so that selected shows and no room is left below the last quest.
func Scroll(es []quest.Entry, selected, scroll int) int {
	shows := func(first, i int) bool {
		r := Rows(es, first)
		return len(r) > 0 && r[len(r)-1].Index >= i
	}
	scroll = max(0, min(scroll, selected))
	for scroll < selected && !shows(scroll, selected) {
		scroll++
	}
	for scroll > 0 && shows(scroll-1, len(es)-1) {
		scroll--
	}
	return scroll
}

// Thumb is the scrollbar's thumb. With nothing to scroll it fills the track.
func Thumb(es []quest.Entry, scroll int) image.Rectangle {
	n, shown := len(es), len(Rows(es, scroll))
	y, h := 0, Track.Dy()
	if shown < n {
		h = max(12, Track.Dy()*shown/n)
		y = min(Track.Dy()*scroll/n, Track.Dy()-h)
		if scroll+shown == n {
			y = Track.Dy() - h
		}
	}
	return image.Rect(Track.Min.X+1, Track.Min.Y+y+1, Track.Max.X-1, Track.Min.Y+y+h-1)
}

// Prompts are the glyphs of the device in use.
type Prompts struct{ A, B, X, Y, L, R, ZL, ZR string }

// Mode is which dialog is open.
type Mode int

// The screen's modes.
const (
	Browse Mode = iota
	// Slots picks a tracker position for the selected quest.
	Slots
	// Abandon asks to confirm abandoning the selected quest.
	Abandon
)

// View is what the screen shows.
type View struct {
	Journal *quest.Journal
	Status  quest.Status
	// Selected is the selected quest in the status's list, and Scroll the
	// first visible one.
	Selected, Scroll int
	Mode             Mode
	// Focus is the dialog's focus: a slot, or 0 Keep quest or 1 Abandon.
	Focus int
	// Direct is set when the HUD opened this entry, so B returns there.
	Direct  bool
	Tabs    []string
	Prompts Prompts
}

func rgb(v uint32) color.NRGBA { return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 0xff} }

var (
	ink   = rgb(0x101029)
	gold  = rgb(0xffda87)
	cream = rgb(0xfff1d2)
	dim   = rgb(0xccbedf)
	mint  = rgb(0x84e7d0)
	brass = rgb(0x986239)
)

type painter struct {
	ops []charscreen.Op
	m   fonts.Metrics
}

func (p *painter) add(ops []charscreen.Op) { p.ops = append(p.ops, ops...) }

func (p *painter) fill(x, y, w, h int, c color.NRGBA) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Fill, At: image.Rect(x, y, x+w, y+h), Color: c})
}

func (p *painter) box(r image.Rectangle, fill, stroke color.NRGBA) {
	p.add(invscreen.Box(r, fill, stroke))
}

func (p *painter) sprite(sheet string, src image.Rectangle, x, y int) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Sprite, Sheet: sheet, Src: src, Scale: 1,
		At: image.Rect(x, y, x+src.Dx(), y+src.Dy())})
}

// mark draws a cell of the marks strip centred on (x, y).
func (p *painter) mark(cell, x, y int) {
	p.sprite(Marks, image.Rect(cell*20, 0, cell*20+20, 20), x-10, y-10)
}

func (p *painter) text(s string, x, y, w int, size float64, c color.NRGBA, a charscreen.Align) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Text, Text: s, At: image.Rect(x, y, x+w, y), Size: size, Color: c, Align: a})
}

func (p *painter) diamond(x, y int) {
	p.sprite(invscreen.Trim, image.Rect(16, 32, 23, 39), x-3, y-3)
}

func (p *painter) rule(x, y, w int) {
	p.fill(x, y, w, 1, brass)
	p.diamond(x+w/2, y)
}

func (p *painter) button(r image.Rectangle, label string, on bool, size float64) {
	fill, edge, c := rgb(0x17152e), rgb(0x916141), cream
	if on {
		fill, edge, c = rgb(0x56314a), gold, gold
	}
	p.box(r, fill, edge)
	p.text(label, (r.Min.X+r.Max.X)/2, (r.Min.Y+r.Max.Y)/2+1, r.Dx()-6, size, c, charscreen.Centre)
}

// paragraph draws s wrapped from (x, y) and returns the next line's y.
func (p *painter) paragraph(s string, x, y, w int, size float64, c color.NRGBA, a charscreen.Align) int {
	for _, l := range fonts.Wrap(p.m, s, size, float64(w)) {
		p.text(l, x, y, w, size, c, a)
		y += int(size) + 4
	}
	return y
}

// fit shortens s with an ellipsis until it is no wider than w at size.
func (p *painter) fit(s string, w int, size float64) string {
	if p.m.Advance(s, size) <= float64(w) {
		return s
	}
	r := []rune(s)
	for len(r) > 0 && p.m.Advance(string(r)+"…", size) > float64(w) {
		r = r[:len(r)-1]
	}
	return strings.TrimRight(string(r), " ") + "…"
}

func (p *painter) side(v View) {
	p.text("Journal", 65, 60, 100, 18, gold, charscreen.Centre)
	p.rule(18, 79, 94)
	for i, st := range []quest.Status{quest.Active, quest.Available, quest.Completed} {
		p.button(CategoryButton(i), "", st == v.Status, 13)
		c := cream
		if st == v.Status {
			c = gold
		}
		p.text(st.String(), 74, 108+i*38, 74, 13, c, charscreen.Centre)
		p.mark(MarkActive+i, 26, 107+i*38)
	}
	p.rule(18, 216, 94)
	p.text("ON HUD", 65, 235, 100, 10, gold, charscreen.Centre)
	for n, id := range v.Journal.Tracker() {
		r, cell := HUDButton(n), n
		fill, edge := rgb(0x56314a), gold
		if id == "" {
			cell, fill, edge = MarkEmpty, rgb(0x17152e), rgb(0x494159)
		}
		p.box(r, fill, edge)
		p.mark(cell, r.Min.X+14, r.Min.Y+14)
	}
}

func (p *painter) list(v View, es []quest.Entry, scroll int) {
	for _, row := range Rows(es, scroll) {
		e := es[row.Index]
		if y := row.Heading; y > 0 {
			p.text(e.Quest.Region, 146, y+9, 170, 13, gold, charscreen.Left)
			p.fill(145, y+19, 181, 1, rgb(0xa67a48))
			p.diamond(325, y+19)
		}
		fill, edge, c := ink, rgb(0x57425b), cream
		if row.Index == v.Selected {
			fill, edge, c = rgb(0x4b3049), gold, gold
		}
		r := row.Card
		p.box(r, fill, edge)
		slot := v.Journal.Slot(e.ID)
		w := r.Dx() - 11
		if slot >= 0 {
			w -= 24
		}
		size := 12.0
		if p.m.Advance(e.Quest.Title, size) > float64(w) {
			size = 11
		}
		p.text(p.fit(e.Quest.Title, w, size), 151, r.Min.Y+11, w, size, c, charscreen.Left)
		p.text(p.fit(e.Quest.Location, w, 10.5), 151, r.Min.Y+26, w, 10.5, dim, charscreen.Left)
		if slot >= 0 {
			p.mark(slot, 312, r.Min.Y+18)
		}
	}
	if len(es) == 0 {
		p.text("No "+strings.ToLower(v.Status.String())+" quests", 234, 162, 190, 15, gold, charscreen.Centre)
	}
	edge, thumb, grip := rgb(0x494759), rgb(0x595769), rgb(0x373543)
	if len(Rows(es, scroll)) < len(es) {
		edge, thumb, grip = rgb(0x99693c), rgb(0xedb75d), rgb(0x835434)
	}
	p.box(Track, rgb(0x0c0b1c), edge)
	r := Thumb(es, scroll)
	p.box(r, thumb, thumb)
	for i := -1; i <= 1; i++ {
		p.fill(335, (r.Min.Y+r.Max.Y)/2+3*i, 3, 1, grip)
	}
}

// title draws a quest's title, on up to two lines, and returns how far the
// second line pushes what follows.
func (p *painter) title(s string, x, y, w int, size float64, c color.NRGBA, a charscreen.Align) int {
	if p.m.Advance(s, size) <= float64(w) {
		p.text(s, x, y, w, size, c, a)
		return 0
	}
	lines := fonts.Wrap(p.m, s, 13, float64(w))
	if len(lines) > 2 {
		lines = []string{lines[0], p.fit(strings.Join(lines[1:], " "), w, 13)}
	}
	for i, l := range lines {
		p.text(l, x, y-4+i*15, w, 13, c, a)
	}
	return 4
}

func (p *painter) detail(v View, es []quest.Entry) {
	if len(es) == 0 {
		p.text("Explore the region", 496, 125, 240, 18, gold, charscreen.Centre)
		p.paragraph("Visit a quest giver to begin a new adventure.", 496, 165, 224, 13, dim, charscreen.Centre)
		if v.Status == quest.Active {
			p.button(ViewButton, "View available quests", true, 13)
		}
		return
	}
	e := es[v.Selected]
	q := e.Quest
	p.text(strings.ToUpper(q.Region), 373, 56, 240, 10, gold, charscreen.Left)
	down := p.title(q.Title, 373, 81, 247, 15, cream, charscreen.Left)
	p.rule(372, 101+down, 248)
	switch v.Status {
	case quest.Available:
		p.text("Speak with", 373, 126+down, 90, 12, dim, charscreen.Left)
		p.mark(MarkGiver, 449, 126+down)
		p.title(q.Giver, 373, 149+down, 244, 16, gold, charscreen.Left)
		p.text("Area", 373, 184+down, 40, 12, dim, charscreen.Left)
		p.mark(MarkLocation, 413, 184+down)
		p.title(q.Location, 373, 207+down, 244, 16, cream, charscreen.Left)
		p.rule(372, 235+down, 248)
		note := "Meet them in person to hear their request."
		if v.Journal.Abandoned(e.ID) {
			note = "Speak with them again to restart this quest from the beginning."
		}
		p.paragraph(note, 373, 260+down, 233, 13, mint, charscreen.Left)
	case quest.Completed:
		p.paragraph(q.Summary(), 373, 122+down, 244, 13, cream, charscreen.Left)
		p.rule(372, 209, 248)
		p.text("Rewards received", 373, 236, 244, 13, mint, charscreen.Left)
		p.paragraph(q.Reward, 373, 264, 244, 16, gold, charscreen.Left)
	default:
		p.paragraph(q.Story, 373, 122+down, 244, 13, cream, charscreen.Left)
		n := v.Journal.Progress(e.ID)
		objective := v.Journal.ActiveObjective(e.ID)
		if p.m.Advance(objective, 13) <= 190 {
			p.text(objective, 373, 200, 190, 13, gold, charscreen.Left)
		} else {
			p.title(objective, 373, 194, 190, 13, gold, charscreen.Left)
		}
		p.text(fmt.Sprintf("%d/%d", n, q.Goal), 616, 200, 50, 14, mint, charscreen.Right)
		p.fill(374, 214, 242, 5, rgb(0x392b47))
		if n > 0 {
			p.fill(374, 214, 242*n/q.Goal, 5, mint)
		}
		p.text("Rewards", 373, 241, 70, 12, dim, charscreen.Left)
		p.text(q.Reward, 616, 241, 170, 13, gold, charscreen.Right)
		label := "Track on HUD"
		if sl := v.Journal.Slot(e.ID); sl >= 0 {
			label = fmt.Sprintf("Untrack   ·   Slot %d", sl+1)
		}
		p.button(TrackButton, label, true, 12)
		p.box(AbandonButton, rgb(0x341d30), rgb(0xbc7565))
		p.text("Abandon", 563, 280, 100, 13, rgb(0xffb59b), charscreen.Centre)
	}
}

type prompt struct{ key, label string }

// footer is the footer's prompts, as key and label.
func footer(v View, es []quest.Entry) []prompt {
	g := v.Prompts
	switch v.Mode {
	case Abandon:
		return []prompt{{"← →", "Choose"}, {g.A, "Confirm"}, {g.B, "Cancel"}}
	case Slots:
		return []prompt{{"↑ ↓", "Slot"}, {g.A, "Assign"}, {g.B, "Cancel"}}
	}
	list := []prompt{{g.ZL + " / " + g.ZR, "Category"}}
	if len(es) > 0 {
		list = append(list, prompt{"↑ ↓", "Quest"})
		if v.Status == quest.Active {
			a := "Track"
			if v.Journal.Slot(es[v.Selected].ID) >= 0 {
				a = "Untrack"
			}
			list = append(list, prompt{g.A, a}, prompt{g.Y, "Abandon"})
		}
	} else if v.Status == quest.Active {
		list = append(list, prompt{g.A, "Available"})
	}
	if v.Direct {
		return append(list, prompt{g.B, "HUD"})
	}
	return append(list, prompt{g.X, "View HUD"})
}

func (p *painter) footer(v View, es []quest.Entry) {
	p.add(invscreen.FooterFrame())
	list := footer(v, es)
	w := 600 / len(list)
	for i, f := range list {
		x := 20 + i*w + w/2
		// The key sits left of its label; a long one, such as "C / Space",
		// moves the label right.
		kw := int(p.m.Advance(f.key, 12) + .5)
		lw := int(p.m.Advance(f.label, 13) + .5)
		key, label := x-35, x-9
		if len(list) > 3 || label-key < kw/2+6 {
			left := x - (kw+8+lw)/2
			key, label = left+kw/2, left+kw+8
		}
		p.text(f.key, key, 340, kw+4, 12, gold, charscreen.Centre)
		p.text(f.label, label, 340, lw+4, 13, cream, charscreen.Left)
	}
}

func (p *painter) shade() { p.fill(0, 0, 640, 318, color.NRGBA{0x07, 0x06, 0x1a, 0xc9}) }

func (p *painter) abandon(v View, e quest.Entry) {
	p.shade()
	p.box(AbandonBox, ink, gold)
	p.text("Abandon quest?", 320, 87, 340, 19, rgb(0xffbc9b), charscreen.Centre)
	p.title(e.Quest.Title, 320, 115, 340, 16, gold, charscreen.Centre)
	p.rule(154, 138, 332)
	lost := fmt.Sprintf("Progress %d/%d will reset", v.Journal.Progress(e.ID), e.Quest.Goal)
	if sl := v.Journal.Slot(e.ID); sl >= 0 {
		lost += fmt.Sprintf(" and HUD slot %d will clear", sl+1)
	}
	p.text(lost+".", 320, 158, 360, 13, cream, charscreen.Centre)
	p.restart(e.Quest)
	p.button(KeepButton, "Keep quest", v.Focus == 0, 14)
	p.button(DropButton, "Abandon quest", v.Focus == 1, 14)
}

// restart says where an abandoned quest starts over, above the buttons: on
// two lines, or wrapped onto up to three smaller ones for long names.
func (p *painter) restart(q quest.Quest) {
	const w = 360
	who, where := "To start over, speak with "+q.Giver, "at "+q.Location+"."
	lines, size, y := []string{who, where}, 13.0, 183
	if p.m.Advance(who, size) > w || p.m.Advance(where, size) > w {
		size, y = 12, 178
		lines = fonts.Wrap(p.m, who+" "+where, size, w)
		if len(lines) > 3 {
			lines = append(lines[:2], p.fit(strings.Join(lines[2:], " "), w, size))
		}
	}
	for i, l := range lines {
		p.text(l, 320, y+i*15, w, size, dim, charscreen.Centre)
	}
}

func (p *painter) slots(v View, e quest.Entry) {
	p.shade()
	p.box(SlotsDialog, ink, gold)
	p.text(p.fit("Track "+e.Quest.Title, 330, 16), 320, 89, 330, 16, gold, charscreen.Centre)
	for n, id := range v.Journal.Tracker() {
		name := "Empty"
		if q, ok := v.Journal.Quest(id); ok {
			name = q.Title
		}
		p.button(SlotButton(n), p.fit(fmt.Sprintf("%d.   %s", n+1, name), 310, 13), n == v.Focus, 13)
	}
	p.text("Only the HUD changes. Your quest stays active.", 320, 253, 340, 12, dim, charscreen.Centre)
}

// Layout is the screen's display list, drawn in order over the whole picture.
// Text is measured with m.
func Layout(v View, m fonts.Metrics) []charscreen.Op {
	p := &painter{m: m}
	es := v.Journal.Flat(v.Status)
	v.Selected = max(0, min(v.Selected, len(es)-1))
	scroll := Scroll(es, v.Selected, v.Scroll)
	p.add(invscreen.Bar(v.Tabs, 3, v.Prompts.L, v.Prompts.R))
	for _, r := range []image.Rectangle{SidePanel, ListPanel, DetailPanel} {
		p.add(invscreen.Panel(r))
	}
	p.side(v)
	p.list(v, es, scroll)
	p.detail(v, es)
	if len(es) > 0 {
		switch v.Mode {
		case Slots:
			p.slots(v, es[v.Selected])
		case Abandon:
			p.abandon(v, es[v.Selected])
		}
	}
	p.footer(v, es)
	return p.ops
}
