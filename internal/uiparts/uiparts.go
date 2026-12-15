// Package uiparts holds the geometry of the shared brass interface parts, cut
// from the approved study docs/art/studies/brass-ui (card 117). It never
// imports Ebitengine: the game turns a Piece into one image draw.
package uiparts

import (
	"bytes"
	_ "embed"
	"image"
	"image/png"
)

//go:embed brass-ui.png
var sheetPNG []byte

// Sheet decodes the study's strip: two 640x360 frames side by side. Frame 2,
// offset by FrameW, holds the parts without backing or lettering.
func Sheet() (image.Image, error) { return png.Decode(bytes.NewReader(sheetPNG)) }

// FrameW is the width of one frame of the sheet.
const FrameW = 640

// Piece copies Src from the sheet to Dst, unscaled.
type Piece struct{ Src, Dst image.Rectangle }

func part(x, y, w, h int) image.Rectangle { return image.Rect(FrameW+x, y, FrameW+x+w, y+h) }

// Source rectangles in the sheet, from the study's stretch contract.
var (
	PanelSrc      = part(4, 34, 302, 222)
	RowSrc        = part(20, 76, 254, 36)
	TrackSrc      = part(282, 76, 7, 118)
	GoldThumbSrc  = part(283, 96, 5, 36)
	GreyThumbSrc  = part(295, 77, 5, 116)
	ValuePlateOff = image.Rect(12, 67, 12+49, 67+11) // safe text rectangle inside a globe
	GlobeSize     = image.Pt(72, 80)
	panelCorner   = 20
	trackCap      = 1
	gripFirst     = 111 - 96 // grip rows inside the gold thumb
	gripRows      = 7
)

// Smallest sizes of a panel and of a gold thumb.
const (
	MinPanel       = 40
	MinThumbHeight = 12
)

// Panel returns the pieces that draw a panel over r: fixed 20x20 corners and
// straight rules repeated between them. The centre is transparent. A r
// smaller than MinPanel gets no pieces.
func Panel(r image.Rectangle) []Piece {
	if r.Dx() < MinPanel || r.Dy() < MinPanel {
		return nil
	}
	s, c := PanelSrc, panelCorner
	xs := [4]int{r.Min.X, r.Min.X + c, r.Max.X - c, r.Max.X}
	ys := [4]int{r.Min.Y, r.Min.Y + c, r.Max.Y - c, r.Max.Y}
	sx := [4]int{s.Min.X, s.Min.X + c, s.Max.X - c, s.Max.X}
	sy := [4]int{s.Min.Y, s.Min.Y + c, s.Max.Y - c, s.Max.Y}
	var out []Piece
	for j := 0; j < 3; j++ {
		for i := 0; i < 3; i++ {
			if i == 1 && j == 1 {
				continue
			}
			src := image.Rect(sx[i], sy[j], sx[i+1], sy[j+1])
			dst := image.Rect(xs[i], ys[j], xs[i+1], ys[j+1])
			out = append(out, tile(src, dst)...)
		}
	}
	return out
}

// tile repeats src across dst without scaling. A src that does not divide dst
// ends in a cropped copy.
func tile(src, dst image.Rectangle) []Piece {
	var out []Piece
	for y := dst.Min.Y; y < dst.Max.Y; y += src.Dy() {
		for x := dst.Min.X; x < dst.Max.X; x += src.Dx() {
			w, h := min(src.Dx(), dst.Max.X-x), min(src.Dy(), dst.Max.Y-y)
			out = append(out, Piece{image.Rect(src.Min.X, src.Min.Y, src.Min.X+w, src.Min.Y+h), image.Rect(x, y, x+w, y+h)})
		}
	}
	return out
}

// Track returns the pieces of a scrollbar track over r, which is 7 wide: the
// middle repeats and the ends are one pixel.
func Track(r image.Rectangle) []Piece {
	s := TrackSrc
	if r.Dy() < 2*trackCap+1 {
		return nil
	}
	top := image.Rect(s.Min.X, s.Min.Y, s.Max.X, s.Min.Y+trackCap)
	bot := image.Rect(s.Min.X, s.Max.Y-trackCap, s.Max.X, s.Max.Y)
	mid := image.Rect(s.Min.X, s.Min.Y+trackCap, s.Max.X, s.Min.Y+trackCap+1)
	out := []Piece{{top, image.Rect(r.Min.X, r.Min.Y, r.Max.X, r.Min.Y+trackCap)}}
	out = append(out, tile(mid, image.Rect(r.Min.X, r.Min.Y+trackCap, r.Max.X, r.Max.Y-trackCap))...)
	return append(out, Piece{bot, image.Rect(r.Min.X, r.Max.Y-trackCap, r.Max.X, r.Max.Y)})
}

// Thumb returns the pieces of a thumb over r, 5 wide. A gold thumb keeps its
// one-pixel caps and a central grip and repeats a solid body. A grey thumb
// repeats its solid body, with its caps.
func Thumb(r image.Rectangle, active bool) []Piece {
	if r.Dy() < 2 {
		return nil
	}
	s := GreyThumbSrc
	if active {
		s = GoldThumbSrc
	}
	top := image.Rect(s.Min.X, s.Min.Y, s.Max.X, s.Min.Y+1)
	bot := image.Rect(s.Min.X, s.Max.Y-1, s.Max.X, s.Max.Y)
	body := image.Rect(s.Min.X, s.Min.Y+1, s.Max.X, s.Min.Y+2)
	out := []Piece{{top, image.Rect(r.Min.X, r.Min.Y, r.Max.X, r.Min.Y+1)}}
	out = append(out, tile(body, image.Rect(r.Min.X, r.Min.Y+1, r.Max.X, r.Max.Y-1))...)
	out = append(out, Piece{bot, image.Rect(r.Min.X, r.Max.Y-1, r.Max.X, r.Max.Y)})
	if active && r.Dy() >= gripRows+2 {
		g := image.Rect(s.Min.X, s.Min.Y+gripFirst, s.Max.X, s.Min.Y+gripFirst+gripRows)
		y := r.Min.Y + (r.Dy()-gripRows)/2
		out = append(out, Piece{g, image.Rect(r.Min.X, y, r.Max.X, y+gripRows)})
	}
	return out
}

// Kind is which meter a globe is.
type Kind int

// The two meters.
const (
	HP Kind = iota
	MP
)

// Level is how full a globe is, one of the three states the study draws.
type Level int

// The three fill levels.
const (
	Empty Level = iota
	Half
	Full
)

func (l Level) String() string { return [...]string{"empty", "half", "full"}[l] }

// LevelOf is the globe state for cur of max: empty at zero or less, full at
// max or more, otherwise half. The study draws only these three states.
func LevelOf(cur, max int) Level {
	switch {
	case cur <= 0 || max <= 0:
		return Empty
	case cur >= max:
		return Full
	}
	return Half
}

// GlobeSrc is the sheet rectangle of the globe of kind k at level l.
func GlobeSrc(k Kind, l Level) image.Rectangle {
	y := 77
	if k == MP {
		y = 163
	}
	return part(330+int(l)*96, y, 72, 80)
}

// Globe returns the piece that draws a globe at its top-left corner at.
func Globe(k Kind, l Level, at image.Point) Piece {
	return Piece{GlobeSrc(k, l), image.Rectangle{Min: at, Max: at.Add(GlobeSize)}}
}

// PlateText is the rectangle for a globe's value text when the globe is drawn
// at at.
func PlateText(at image.Point) image.Rectangle { return ValuePlateOff.Add(at) }
