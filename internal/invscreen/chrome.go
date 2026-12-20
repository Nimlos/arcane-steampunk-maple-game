package invscreen

import (
	"image"
	"image/color"

	"arcanesteampunk/internal/charscreen"
)

// The frame the menu's assembled screens share, as display lists.

// Bar clears the picture and draws the tab bar with tab active marked and the
// glyphs l and r that change tab.
func Bar(tabs []string, active int, l, r string) []charscreen.Op {
	p := &painter{}
	p.bar(tabs, active, l, r)
	return p.ops
}

// Panel is the framed panel over r.
func Panel(r image.Rectangle) []charscreen.Op {
	p := &painter{}
	p.panel(r)
	return p.ops
}

// FooterFrame is the brass frame of the footer.
func FooterFrame() []charscreen.Op {
	p := &painter{}
	p.footerFrame()
	return p.ops
}

// Box is a rectangle with its corner pixels cut back. A clear fill or stroke
// is left out.
func Box(r image.Rectangle, fill, stroke color.NRGBA) []charscreen.Op {
	p := &painter{}
	p.box(r.Min.X, r.Min.Y, r.Dx(), r.Dy(), fill, stroke)
	return p.ops
}
