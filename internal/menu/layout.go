package menu

import (
	"image"
	"strings"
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
	CatPane    = image.Rect(8, 36, 140, 314)
	ListPane   = image.Rect(146, 36, 402, 314)
	DetailPane = image.Rect(408, 36, 632, 314)
	ModalRect  = image.Rect(180, 118, 460, 222)
)

// The list's rows: RowH tall, VisibleRows of them from ListTop.
const (
	RowH        = 18
	ListTop     = 62
	VisibleRows = 13
)

// The list's row box and scrollbar track.
var (
	RowLeft, RowRight = ListPane.Min.X + 4, ListPane.Max.X - 14
	Track             = image.Rect(ListPane.Max.X-10, ListTop, ListPane.Max.X-4, ListTop+VisibleRows*RowH)
)

// Character limits of the text in each place.
var (
	RowChars    = (RowRight - RowLeft - 8) / GlyphW
	CatChars    = (CatPane.Dx() - 12) / GlyphW
	DetailChars = (DetailPane.Dx() - 16) / GlyphW
	ModalChars  = (ModalRect.Dx() - 16) / GlyphW
)

// MinThumb is the shortest the scrollbar's thumb gets.
const MinThumb = 8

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

// OpKind is what an Op draws.
type OpKind int

// The kinds of drawing.
const (
	OpFill    OpKind = iota // fill Rect
	OpOutline               // a one-pixel border inside Rect
	OpText                  // Text with its top-left corner at At
)

// Op is one drawing, in order.
type Op struct {
	Kind OpKind
	Role Role
	Rect image.Rectangle
	Text string
	At   image.Point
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
func ScrollbarFor(n, rows, scroll int) Scrollbar {
	s := Scrollbar{Track: Track, Thumb: Track}
	if n <= rows {
		return s
	}
	s.Active = true
	h := Track.Dy()
	th := max(MinThumb, h*rows/n)
	top := Track.Min.Y + (h-th)*scroll/(n-rows)
	s.Thumb = image.Rect(Track.Min.X, top, Track.Max.X, top+th)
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
		line(r, RoleEdge)
		// Brass corners.
		for _, c := range []image.Point{r.Min, {r.Max.X - 3, r.Min.Y}, {r.Min.X, r.Max.Y - 3}, r.Max.Sub(image.Pt(3, 3))} {
			fill(image.Rectangle{c, c.Add(image.Pt(3, 3))}, RoleEdge)
		}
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
	for i, c := range tab.Categories {
		r := image.Rect(CatPane.Min.X+3, CatPane.Min.Y+4+i*RowH, CatPane.Max.X-3, CatPane.Min.Y+4+(i+1)*RowH)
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

	// The list: the category's name over a brass rule, the visible rows,
	// and the scrollbar, which shows even when everything fits.
	pane(ListPane)
	cat := m.Current()
	p := m.Place(m.Tab, m.Category())
	text(Fit(cat.Name, (ListPane.Dx()-16)/GlyphW), ListPane.Min.X+8, ListPane.Min.Y+4, RoleText)
	fill(image.Rect(ListPane.Min.X+6, ListTop-3, ListPane.Max.X-6, ListTop-2), RoleEdge)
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
	fill(f.Scrollbar.Track, RoleTrack)
	if f.Scrollbar.Active {
		fill(f.Scrollbar.Thumb, RoleGold)
	} else {
		fill(f.Scrollbar.Thumb.Inset(1), RoleGrey)
	}

	// The detail pane: the selected entry's name, wrapped, over a rule, then
	// its lines. It shows the selection whichever column has the focus.
	pane(DetailPane)
	dx, dy := DetailPane.Min.X+8, DetailPane.Min.Y+4
	if it := m.Selected(); it != nil {
		for _, l := range Wrap(it.Name, DetailChars) {
			f.Detail = append(f.Detail, l)
			text(l, dx, dy, RoleText)
			dy += GlyphH
		}
		fill(image.Rect(DetailPane.Min.X+6, dy+3, DetailPane.Max.X-6, dy+4), RoleEdge)
		dy += 8
		lines := it.Detail
		if it.Marked {
			lines = append([]string{"+ Marked"}, lines...)
		}
		for _, d := range lines {
			for _, l := range Wrap(d, DetailChars) {
				f.Detail = append(f.Detail, l)
				role := RoleSecondary
				if d == "+ Marked" {
					role = RoleMint
				}
				text(l, dx, dy, role)
				dy += GlyphH
			}
		}
	} else {
		f.Detail = []string{"No entry selected."}
		text(f.Detail[0], dx, dy, RoleSecondary)
	}

	// The dialog, over everything, with the focus on its option.
	if modal {
		d := m.Modal
		fill(ModalRect, RolePanel)
		line(ModalRect, RoleEdge)
		line(ModalRect.Inset(2), RoleEdge)
		text(Fit(d.Title, ModalChars), ModalRect.Min.X+8, ModalRect.Min.Y+8, RoleText)
		fill(image.Rect(ModalRect.Min.X+6, ModalRect.Min.Y+28, ModalRect.Max.X-6, ModalRect.Min.Y+29), RoleEdge)
		for i, o := range d.Options {
			r := image.Rect(ModalRect.Min.X+8, ModalRect.Min.Y+36+i*RowH, ModalRect.Max.X-8, ModalRect.Min.Y+36+(i+1)*RowH)
			role := RoleText
			if i == d.Selected {
				focus(r)
				role = RoleGold
			}
			text(o, r.Min.X+4, r.Min.Y+1, role)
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
		return "A/Enter Actions   B/Esc Back   LB RB/Q E Tab   Back/Tab Close"
	case len(m.Current().Items) == 0:
		return "B/Esc Close   LB RB/Q E Tab   Back/Tab Close"
	default:
		return "A/Enter Open   B/Esc Close   LB RB/Q E Tab   Back/Tab Close"
	}
}
