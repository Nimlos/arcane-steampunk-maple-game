package menu

import (
	"fmt"
	"image"
	"image/color"
	"strings"

	"arcanesteampunk/internal/uiparts"
)

// GlyphW and GlyphH are the size of one character of the debug font the menu
// draws text with.
const (
	GlyphW = 6
	GlyphH = 16
)

// The menu's layout on the 640x360 picture: the tab bar in the top 30 rows,
// the footer in the bottom 40, and the three panes between them.
var (
	Screen     = image.Rect(0, 0, 640, 360)
	TabBar     = image.Rect(0, 0, 640, 30)
	Footer     = image.Rect(0, 320, 640, 360)
	CatPane    = image.Rect(8, 36, 140, 316)
	ListPane   = image.Rect(146, 36, 402, 316)
	DetailPane = image.Rect(408, DetailTop, 632, 316)
	ModalRect  = image.Rect(180, 118, 460, 222)
	// CharModalRect is the Attributes dialog, inside the list pane.
	CharModalRect = image.Rect(ListPane.Min.X+4, 118, ListPane.Max.X-4, 222)
)

// MeterTop is the top of the first row of globes in the detail pane.
const MeterTop = DetailTop + 96

// DetailTop is the top of the detail pane.
const DetailTop = 36

// The list's rows: RowH tall, VisibleRows of them from ListTop.
const (
	RowH        = 18
	ListTop     = 62
	VisibleRows = 13
)

// The list's row box and scrollbar track.
var (
	RowLeft, RowRight = ListPane.Min.X + 6, ListPane.Max.X - 16
	Track             = image.Rect(ListPane.Max.X-14, ListTop, ListPane.Max.X-7, ListTop+VisibleRows*RowH)
)

// Character limits of the text in each place.
var (
	RowChars    = (RowRight - RowLeft - 8) / GlyphW
	CatChars    = (CatPane.Dx() - 16) / GlyphW
	DetailChars = (DetailPane.Dx() - 16) / GlyphW
	HeadChars   = (DetailPane.Dx() - 2*headX) / GlyphW // a heading clear of both corner ornaments
	ModalChars  = (ModalRect.Dx() - 2*headX) / GlyphW
)

// headX is how far a heading starts from its pane's edge: past the corner
// ornament, which covers the first 20 pixels of the top row.
// headY is where the first row under a corner ornament starts.
const headY = uiparts.CornerSize

// headTextY is where a heading's text starts: under the frame's top rule.
const headTextY = uiparts.PanelInset + 1

const headX = uiparts.CornerSize + 2

// MinThumb is the shortest the scrollbar's thumb gets.
const MinThumb = uiparts.MinThumbHeight

// Role names what a shape or a text is, which sets its colour.
type Role int

// The roles. Each pairs a colour with a second cue: an outline, a fill, a
// marker or a position.
const (
	RolePanel     Role = iota // deep indigo panel
	RoleEdge                  // brass edge and rules
	RoleText                  // warm ivory text
	RoleSecondary             // secondary text and quiet outlines
	RoleGold                  // gold focus: outline and text
	RolePlum                  // the focused row's fill
	RoleMint                  // status: a mark
	RoleTrack                 // the scrollbar's track
	RoleGrey                  // a disabled scrollbar's thumb
)

// Palette is each role's colour, from the UI style guide.
var Palette = map[Role]color.RGBA{
	RolePanel:     {0x10, 0x10, 0x29, 0xff},
	RoleEdge:      {0xb0, 0x8a, 0x4a, 0xff},
	RoleText:      {0xff, 0xf1, 0xd2, 0xff},
	RoleSecondary: {0xcc, 0xbe, 0xdf, 0xff},
	RoleGold:      {0xff, 0xda, 0x87, 0xff},
	RolePlum:      {0x49, 0x30, 0x4b, 0xff},
	RoleMint:      {0x84, 0xe7, 0xd0, 0xff},
	RoleTrack:     {0x26, 0x24, 0x3f, 0xff},
	RoleGrey:      {0x7a, 0x76, 0x88, 0xff},
}

// OpKind is what an Op draws.
type OpKind int

// The kinds of drawing.
const (
	OpFill    OpKind = iota // fill Rect
	OpOutline               // a one-pixel border inside Rect
	OpText                  // Text with its top-left corner at At
	OpPanel                 // the brass panel frame over Rect
	OpTrack                 // the scrollbar track over Rect
	OpThumb                 // the scrollbar thumb over Rect; Role gold when it scrolls, grey when the list fits
	OpMeter                 // the globe of Meter at Level, its top-left corner at At
)

// Op is one drawing, in order.
type Op struct {
	Kind OpKind
	Role Role
	Rect image.Rectangle
	Text string
	At   image.Point
	// Meter and Level are the globe an OpMeter draws.
	Meter uiparts.Kind
	Level uiparts.Level
}

// Scrollbar is the list's scrollbar. Active reports whether the list scrolls:
// its thumb is gold and shows the visible fraction and position. Otherwise
// the thumb is grey and fills the track.
type Scrollbar struct {
	Track, Thumb image.Rectangle
	Active       bool
}

// Row is one visible list row.
type Row struct {
	Index   int
	Rect    image.Rectangle
	Text    string
	Focused bool // the selection, in the focused list
	Kept    bool // the remembered selection, in an unfocused list
}

// Frame is the menu's picture, laid out from its state. Ops draws it; the
// other fields name its parts for tests.
type Frame struct {
	Ops       []Op
	Tab       string
	Rows      []Row
	Scrollbar Scrollbar
	// FocusRect is the box with the gold focus outline.
	FocusRect image.Rectangle
	Detail    []string
	Footer    string
	// Empty reports whether the current list has no entries.
	Empty bool
	// Meters are the globes the category shows in its detail pane.
	Meters []MeterView
	// Jobs are the visible rows of the Skills tab's job history, and JobBar
	// its scrollbar. Both are empty on other tabs.
	Jobs   []Row
	JobBar Scrollbar
}

// The Skills tab's job history: its rows start at JobTop in the category
// pane, with a scrollbar to their right.
var (
	JobTop   = CatPane.Min.Y + headY + 8
	JobTrack = image.Rect(CatPane.Max.X-14, JobTop, CatPane.Max.X-7, JobTop+JobRows*RowH)
	JobChars = (CatPane.Dx() - 28) / GlyphW
)

// MeterView is one globe laid out in the detail pane.
type MeterView struct {
	At    image.Point
	Kind  uiparts.Kind
	Level uiparts.Level
	Text  string
}

// Fit returns s cut to at most n characters, ending in "..." when it was cut.
func Fit(s string, n int) string {
	if len(s) <= n {
		return s
	}
	if n <= 3 {
		return s[:max(n, 0)]
	}
	return s[:n-3] + "..."
}

// Wrap breaks s into lines of at most n characters, between words where it
// can, and splits a word longer than a line.
func Wrap(s string, n int) []string {
	var lines []string
	line := ""
	for _, w := range strings.Fields(s) {
		for len(w) > n {
			if line != "" {
				lines = append(lines, line)
				line = ""
			}
			lines = append(lines, w[:n])
			w = w[n:]
		}
		switch {
		case line == "":
			line = w
		case len(line)+1+len(w) <= n:
			line += " " + w
		default:
			lines = append(lines, line)
			line = w
		}
	}
	if line != "" {
		lines = append(lines, line)
	}
	return lines
}

// ScrollbarFor lays out the scrollbar of an n-entry list showing rows rows
// from scroll.
func ScrollbarFor(n, rows, scroll int) Scrollbar { return scrollbarIn(Track, n, rows, scroll) }

// scrollbarIn lays out a scrollbar in track.
func scrollbarIn(track image.Rectangle, n, rows, scroll int) Scrollbar {
	inner := track.Inset(1)
	s := Scrollbar{Track: track, Thumb: inner}
	if n <= rows {
		return s
	}
	s.Active = true
	h := inner.Dy()
	th := max(MinThumb, h*rows/n)
	top := inner.Min.Y + (h-th)*scroll/(n-rows)
	s.Thumb = image.Rect(inner.Min.X, top, inner.Max.X, top+th)
	return s
}

// Layout lays out the open menu's picture.
func Layout(m *Menu) Frame {
	var f Frame
	fill := func(r image.Rectangle, role Role) { f.Ops = append(f.Ops, Op{Kind: OpFill, Role: role, Rect: r}) }
	line := func(r image.Rectangle, role Role) { f.Ops = append(f.Ops, Op{Kind: OpOutline, Role: role, Rect: r}) }
	text := func(s string, x, y int, role Role) {
		f.Ops = append(f.Ops, Op{Kind: OpText, Role: role, Text: s, At: image.Pt(x, y)})
	}
	focus := func(r image.Rectangle) {
		fill(r, RolePlum)
		line(r, RoleGold)
		line(r.Inset(1), RoleGold)
		f.FocusRect = r
	}
	pane := func(r image.Rectangle) {
		fill(r, RolePanel)
		f.Ops = append(f.Ops, Op{Kind: OpPanel, Role: RoleEdge, Rect: r})
	}
	modal := m.Modal != nil

	fill(Screen, RolePanel)

	// The tab bar: every tab in order, the current one gold with an
	// underline and a small central glint.
	tab := m.Tabs[m.Tab]
	f.Tab = tab.Name
	w := 0
	for _, t := range m.Tabs {
		w += len(t.Name) * GlyphW
	}
	const tabGap = 16
	w += tabGap * (len(m.Tabs) - 1)
	x := (Screen.Dx() - w) / 2
	text("LB/Q", 4, 7, RoleSecondary)
	text("RB/E", Screen.Dx()-4-4*GlyphW, 7, RoleSecondary)
	for i, t := range m.Tabs {
		tw := len(t.Name) * GlyphW
		if i == m.Tab {
			text(t.Name, x, 5, RoleGold)
			fill(image.Rect(x, 23, x+tw, 24), RoleGold)
			mid := x + tw/2
			fill(image.Rect(mid-1, 22, mid+2, 26), RoleGold)
			fill(image.Rect(mid-2, 23, mid+3, 25), RoleGold)
		} else {
			text(t.Name, x, 5, RoleSecondary)
		}
		x += tw + tabGap
	}
	fill(image.Rect(0, TabBar.Max.Y-1, Screen.Dx(), TabBar.Max.Y), RoleEdge)

	// Categories.
	pane(CatPane)
	if m.onSkills() {
		layoutJobs(m, &f, focus, line, fill, text, modal)
	} else {
		for i, c := range tab.Categories {
			r := image.Rect(CatPane.Min.X+6, CatPane.Min.Y+headY+i*RowH, CatPane.Max.X-6, CatPane.Min.Y+headY+(i+1)*RowH)
			role := RoleSecondary
			if i == m.Category() {
				role = RoleText
				if m.Focus == Categories && !modal {
					focus(r)
					role = RoleGold
				} else {
					line(r, RoleSecondary)
				}
			}
			text(Fit(c.Name, CatChars), r.Min.X+3, r.Min.Y+1, role)
		}
	}

	// The list: the category's name over a brass rule, the visible rows,
	// and the scrollbar, which shows even when everything fits.
	pane(ListPane)
	cat := m.Current()
	p := m.Place(m.Tab, m.Category())
	text(Fit(cat.Name, (ListPane.Dx()-2*headX)/GlyphW), ListPane.Min.X+headX, ListPane.Min.Y+headTextY, RoleText)
	fill(image.Rect(ListPane.Min.X+8, ListTop-3, ListPane.Max.X-8, ListTop-2), RoleEdge)
	f.Empty = len(cat.Items) == 0
	if f.Empty {
		text("Nothing here yet.", RowLeft+4, ListTop+2, RoleSecondary)
	}
	for i := p.Scroll; i < min(len(cat.Items), p.Scroll+VisibleRows); i++ {
		it := cat.Items[i]
		y := ListTop + (i-p.Scroll)*RowH
		r := image.Rect(RowLeft, y, RowRight, y+RowH)
		name := it.Name
		if it.Marked {
			name = "* " + name
		}
		row := Row{Index: i, Rect: r, Text: Fit(name, RowChars)}
		role := RoleText
		if i == p.Selected {
			if m.Focus == List {
				row.Focused = true
				if modal {
					line(r, RoleSecondary)
				} else {
					focus(r)
					role = RoleGold
				}
			} else {
				row.Kept = true
				line(r, RoleSecondary)
			}
		}
		if it.Marked {
			fill(image.Rect(r.Max.X-8, r.Min.Y+7, r.Max.X-4, r.Min.Y+11), RoleMint)
		}
		text(row.Text, r.Min.X+4, r.Min.Y+1, role)
		f.Rows = append(f.Rows, row)
	}
	f.Scrollbar = ScrollbarFor(len(cat.Items), VisibleRows, p.Scroll)
	f.Ops = append(f.Ops, Op{Kind: OpTrack, Role: RoleTrack, Rect: f.Scrollbar.Track})
	thumb := RoleGrey
	if f.Scrollbar.Active {
		thumb = RoleGold
	}
	f.Ops = append(f.Ops, Op{Kind: OpThumb, Role: thumb, Rect: f.Scrollbar.Thumb})

	// The detail pane: the selected entry's name, wrapped, over a rule, then
	// its lines. It shows the selection whichever column has the focus.
	pane(DetailPane)
	dx, dy := DetailPane.Min.X+8, DetailPane.Min.Y+headTextY
	if it := m.Selected(); it != nil {
		for _, l := range Wrap(it.Name, HeadChars) {
			f.Detail = append(f.Detail, l)
			text(l, DetailPane.Min.X+headX, dy, RoleText)
			dy += GlyphH
		}
		fill(image.Rect(DetailPane.Min.X+8, dy+3, DetailPane.Max.X-8, dy+4), RoleEdge)
		dy += 8
		lines := it.Detail
		if it.Marked {
			lines = append([]string{"+ " + it.markLabel()}, lines...)
		}
		for _, d := range lines {
			for _, l := range Wrap(d, DetailChars) {
				f.Detail = append(f.Detail, l)
				role := RoleSecondary
				if it.Marked && d == "+ "+it.markLabel() {
					role = RoleMint
				}
				text(l, dx, dy, role)
				dy += GlyphH
			}
		}
	} else {
		f.Detail = []string{"No entry selected."}
		text(f.Detail[0], DetailPane.Min.X+headX, dy, RoleSecondary)
	}
	for i, ms := range cat.Meters {
		at := image.Pt(DetailPane.Min.X+3+(i%3)*(uiparts.GlobeSize.X+1), MeterTop+(i/3)*(uiparts.GlobeSize.Y+4))
		lv := uiparts.LevelOf(ms.Cur, ms.Max)
		f.Ops = append(f.Ops, Op{Kind: OpMeter, Role: RoleEdge, At: at, Meter: ms.Kind, Level: lv})
		f.Meters = append(f.Meters, MeterView{At: at, Kind: ms.Kind, Level: lv, Text: ms.Text()})
		pt := uiparts.PlateText(at)
		text(ms.Text(), pt.Min.X+(pt.Dx()-len(ms.Text())*GlyphW)/2, pt.Min.Y-3, RoleText)
	}

	// The dialog, over everything, with the focus on its option.
	if modal {
		d := m.Modal
		base := ModalRect
		if m.charModal() {
			// Over the list only, so the detail pane's effect lines stay readable.
			base = CharModalRect
		}
		h := max(base.Dy(), 44+len(d.Options)*RowH+len(d.Lines)*GlyphH)
		if d.Kind >= ModalSkill {
			// A tall Skills dialog grows both ways from the centre.
			base.Min.Y = ModalRect.Min.Y + ModalRect.Dy()/2 - h/2
		}
		mr := base
		mr.Max.Y = mr.Min.Y + h
		pane(mr)
		text(Fit(d.Title, (base.Dx()-2*headX)/GlyphW), base.Min.X+headX, base.Min.Y+8, RoleText)
		fill(image.Rect(base.Min.X+8, base.Min.Y+28, base.Max.X-8, base.Min.Y+29), RoleEdge)
		for i, o := range d.Options {
			r := image.Rect(base.Min.X+8, base.Min.Y+36+i*RowH, base.Max.X-8, base.Min.Y+36+(i+1)*RowH)
			role := RoleText
			if i == d.Selected {
				focus(r)
				role = RoleGold
			}
			text(o, r.Min.X+4, r.Min.Y+1, role)
		}
		for i, l := range d.Lines {
			text(Fit(l, (base.Dx()-2*headX)/GlyphW), base.Min.X+headX, base.Min.Y+40+len(d.Options)*RowH+i*GlyphH, RoleText)
		}
	}

	// The footer: the actions available now.
	fill(image.Rect(0, Footer.Min.Y, Screen.Dx(), Footer.Min.Y+1), RoleEdge)
	f.Footer = footer(m)
	text(f.Footer, (Screen.Dx()-len(f.Footer)*GlyphW)/2, Footer.Min.Y+12, RoleText)
	return f
}

// footer lists the actions available now, with their buttons and keys.
func footer(m *Menu) string {
	switch {
	case m.Modal != nil:
		return "A/Enter Choose   B/Esc Cancel   Back/Tab Close menu"
	case m.Focus == List:
		if m.direct {
			return "A/Enter Actions   B/Esc HUD   LB RB/Q E Tab   Back/Tab Close"
		}
		if m.onSkills() {
			return "A/Enter Skill   X Bindings   B/Esc Back   LB RB/Q E Tab"
		}
		if m.onInventory() {
			return "A/Enter Favourite   X Sort   Y Ring   B/Esc Back   LB RB/Q E Tab"
		}
		return "A/Enter Actions   B/Esc Back   LB RB/Q E Tab   Back/Tab Close"
	case len(m.Current().Items) == 0:
		return "B/Esc Close   LB RB/Q E Tab   Back/Tab Close"
	default:
		return "A/Enter Open   B/Esc Close   LB RB/Q E Tab   Back/Tab Close"
	}
}

// layoutJobs lays out the Skills tab's job history in the category pane:
// a heading, up to JobRows jobs oldest first with no position counter, a
// scrollbar that is grey when every job fits, and the points left.
func layoutJobs(m *Menu, f *Frame, focus func(image.Rectangle), line func(image.Rectangle, Role), fill func(image.Rectangle, Role), text func(string, int, int, Role), modal bool) {
	head := "JOB HISTORY"
	text(head, CatPane.Min.X+(CatPane.Dx()-len(head)*GlyphW)/2, CatPane.Min.Y+headTextY, RoleGold)
	fill(image.Rect(CatPane.Min.X+8, JobTop-4, CatPane.Max.X-8, JobTop-3), RoleEdge)
	cats := m.Tabs[m.Tab].Categories
	for i := m.jobScroll; i < min(len(cats), m.jobScroll+JobRows); i++ {
		y := JobTop + (i-m.jobScroll)*RowH
		r := image.Rect(CatPane.Min.X+6, y, CatPane.Max.X-18, y+RowH)
		role := RoleSecondary
		row := Row{Index: i, Rect: r, Text: Fit(cats[i].Name, JobChars)}
		if i == m.Category() {
			role = RoleText
			if m.Focus == Categories && !modal {
				focus(r)
				role = RoleGold
				row.Focused = true
			} else {
				line(r, RoleSecondary)
				row.Kept = true
			}
		}
		text(row.Text, r.Min.X+3, r.Min.Y+1, role)
		f.Jobs = append(f.Jobs, row)
	}
	f.JobBar = scrollbarIn(JobTrack, len(cats), JobRows, m.jobScroll)
	f.Ops = append(f.Ops, Op{Kind: OpTrack, Role: RoleTrack, Rect: f.JobBar.Track})
	thumb := RoleGrey
	if f.JobBar.Active {
		thumb = RoleGold
	}
	f.Ops = append(f.Ops, Op{Kind: OpThumb, Role: thumb, Rect: f.JobBar.Thumb})
	label := "SKILL POINTS"
	by := CatPane.Max.Y - 60
	fill(image.Rect(CatPane.Min.X+8, by-4, CatPane.Max.X-8, by-3), RoleEdge)
	text(label, CatPane.Min.X+(CatPane.Dx()-len(label)*GlyphW)/2, by, RoleSecondary)
	pts := fmt.Sprint(m.Skills.Points)
	text(pts, CatPane.Min.X+(CatPane.Dx()-len(pts)*GlyphW)/2, by+GlyphH+2, RoleText)
}
