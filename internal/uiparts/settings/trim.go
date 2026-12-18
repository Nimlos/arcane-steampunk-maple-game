package settings

import (
	"bytes"
	_ "embed"
	"image"
	"image/draw"
	"image/png"
	"sync"
)

// trim.png is a byte copy of docs/art/studies/settings-01-trim/trim.png (#201),
// a static 256 x 128 sheet of brass fittings in palette B. A test compares it
// with the study and the approved hash.
//
//go:embed trim.png
var trimPNG []byte

var (
	trimOnce sync.Once
	trimImg  *image.NRGBA
	trimErr  error
)

// Trim decodes the embedded trim sheet once. Callers must not modify it.
func Trim() (*image.NRGBA, error) {
	trimOnce.Do(func() {
		img, err := png.Decode(bytes.NewReader(trimPNG))
		if err != nil {
			trimErr = err
			return
		}
		n := image.NewNRGBA(img.Bounds())
		draw.Draw(n, n.Bounds(), img, img.Bounds().Min, draw.Src)
		trimImg = n
	})
	return trimImg, trimErr
}

// TrimSize is the side of the sheet.
var TrimSize = image.Pt(256, 128)

// Slice is one named source rectangle of the trim sheet. Its top-left pixel is
// the pivot.
type Slice struct {
	Name string
	Rect image.Rectangle
}

func sl(name string, x, y, w, h int) Slice { return Slice{name, image.Rect(x, y, x+w, y+h)} }

// The 24 disjoint slices of the S11 slice map in the trim README.
var (
	CornerTL     = sl("corner-tl", 0, 0, 12, 12)
	CornerTR     = sl("corner-tr", 16, 0, 12, 12)
	CornerBL     = sl("corner-bl", 32, 0, 12, 12)
	CornerBR     = sl("corner-br", 48, 0, 12, 12)
	RailTop      = sl("rail-top", 64, 0, 8, 4)
	RailBottom   = sl("rail-bottom", 80, 0, 8, 4)
	RailLeft     = sl("rail-left", 96, 0, 4, 8)
	RailRight    = sl("rail-right", 112, 0, 4, 8)
	Star         = sl("star", 0, 32, 7, 7)
	Diamond      = sl("diamond", 16, 32, 7, 7)
	Glint        = sl("glint", 32, 32, 7, 7)
	TabSeparator = sl("tab-separator", 48, 32, 1, 15)
	TitleRule    = sl("title-rule", 64, 32, 8, 1)
	TabUnderline = sl("tab-underline", 80, 32, 8, 1)
	KeycapLeft   = sl("keycap-left", 96, 32, 4, 16)
	KeycapMid    = sl("keycap-mid", 112, 32, 8, 16)
	KeycapRight  = sl("keycap-right", 128, 32, 4, 16)
	ChoiceLeft   = sl("choice-left", 144, 32, 4, 7)
	ChoiceRight  = sl("choice-right", 160, 32, 4, 7)
	ShoulderL    = sl("shoulder-left", 0, 64, 26, 16)
	ShoulderR    = sl("shoulder-right", 32, 64, 26, 16)
	FooterLeft   = sl("footer-left", 0, 96, 20, 32)
	FooterMid    = sl("footer-mid", 32, 96, 8, 32)
	FooterRight  = sl("footer-right", 48, 96, 20, 32)
)

// Slices lists every slice in README order.
var Slices = []Slice{
	CornerTL, CornerTR, CornerBL, CornerBR, RailTop, RailBottom, RailLeft, RailRight,
	Star, Diamond, Glint, TabSeparator, TitleRule, TabUnderline,
	KeycapLeft, KeycapMid, KeycapRight, ChoiceLeft, ChoiceRight,
	ShoulderL, ShoulderR, FooterLeft, FooterMid, FooterRight,
}

// Native measurements from the trim README.
const (
	CornerSize   = 12 // fixed corner square; outer radius 11, inner 9 plus 3 inset
	RailThick    = 4  // two 1 px rules around a transparent gap
	MinFrame     = 24 // smallest bare frame
	ContentInset = 14 // text and controls stay this far inside a frame edge
	FooterH      = 32
	FooterCap    = 20
	KeycapH      = 16
	MinKeycap    = 8  // both caps with no middle
	StdKeycap    = 22 // 4 + 14 + 4: 16 px of lettering with 3 px side insets
	ShoulderW    = 26
	ShoulderH    = 16
)

// Piece copies Src from the trim sheet to Dst, unscaled. Src and Dst are the
// same size.
type Piece struct{ Src, Dst image.Rectangle }

func at(s Slice, x, y int) Piece {
	return Piece{s.Rect, image.Rect(x, y, x+s.Rect.Dx(), y+s.Rect.Dy())}
}

// tile repeats s across dst, starting with the first source pixel at the left
// and top of dst and cropping the last repetition.
func tile(s Slice, dst image.Rectangle) []Piece {
	if dst.Empty() {
		return nil
	}
	var out []Piece
	sw, sh := s.Rect.Dx(), s.Rect.Dy()
	for y := dst.Min.Y; y < dst.Max.Y; y += sh {
		for x := dst.Min.X; x < dst.Max.X; x += sw {
			w, h := min(sw, dst.Max.X-x), min(sh, dst.Max.Y-y)
			out = append(out, Piece{
				image.Rect(s.Rect.Min.X, s.Rect.Min.Y, s.Rect.Min.X+w, s.Rect.Min.Y+h),
				image.Rect(x, y, x+w, y+h),
			})
		}
	}
	return out
}

// Frame returns the pieces of a bare panel frame over r: four fixed corners and
// four rails tiled between them. The interior stays transparent. A frame
// smaller than MinFrame on either side gets no pieces.
func Frame(r image.Rectangle) []Piece {
	if r.Dx() < MinFrame || r.Dy() < MinFrame {
		return nil
	}
	c, t := CornerSize, RailThick
	out := []Piece{
		at(CornerTL, r.Min.X, r.Min.Y),
		at(CornerTR, r.Max.X-c, r.Min.Y),
		at(CornerBL, r.Min.X, r.Max.Y-c),
		at(CornerBR, r.Max.X-c, r.Max.Y-c),
	}
	out = append(out, tile(RailTop, image.Rect(r.Min.X+c, r.Min.Y, r.Max.X-c, r.Min.Y+t))...)
	out = append(out, tile(RailBottom, image.Rect(r.Min.X+c, r.Max.Y-t, r.Max.X-c, r.Max.Y))...)
	out = append(out, tile(RailLeft, image.Rect(r.Min.X, r.Min.Y+c, r.Min.X+t, r.Max.Y-c))...)
	out = append(out, tile(RailRight, image.Rect(r.Max.X-t, r.Min.Y+c, r.Max.X, r.Max.Y-c))...)
	return out
}

// FrameContent is the rectangle inside a frame where text and controls may
// go, clear of the corner stars. It is empty when the frame is too small.
func FrameContent(r image.Rectangle) image.Rectangle {
	in := r.Inset(ContentInset)
	if in.Empty() {
		return image.Rectangle{}
	}
	return in
}

// center returns a piece of s whose local (3,3) pivot sits on (cx,cy).
func center(s Slice, cx, cy int) Piece {
	return at(s, cx-s.Rect.Dx()/2, cy-s.Rect.Dy()/2)
}

// StarAt, DiamondAt and GlintAt place a 7 x 7 ornament centred on (cx,cy).
func StarAt(cx, cy int) Piece    { return center(Star, cx, cy) }
func DiamondAt(cx, cy int) Piece { return center(Diamond, cx, cy) }
func GlintAt(cx, cy int) Piece   { return center(Glint, cx, cy) }

// TitleRuleAt returns a 1 px title rule from (x,y) of length w with a diamond
// centred on (diamondCX, y). A negative diamondCX leaves the diamond out.
func TitleRuleAt(x, y, w, diamondCX int) []Piece {
	out := tile(TitleRule, image.Rect(x, y, x+w, y+1))
	if diamondCX >= 0 {
		out = append(out, DiamondAt(diamondCX, y))
	}
	return out
}

// UnderlineAt returns the 1 px gold tab underline from (x,y) of length w.
func UnderlineAt(x, y, w int) []Piece { return tile(TabUnderline, image.Rect(x, y, x+w, y+1)) }

// SeparatorAt returns the 1 x 15 tab separator with its top at (x,y).
func SeparatorAt(x, y int) Piece { return at(TabSeparator, x, y) }

// Keycap returns the pieces of a blank keycap at (x,y), w wide and KeycapH
// high. The middle repeats. A w below MinKeycap gets no pieces.
func Keycap(x, y, w int) []Piece {
	if w < MinKeycap {
		return nil
	}
	out := []Piece{at(KeycapLeft, x, y), at(KeycapRight, x+w-KeycapRight.Rect.Dx(), y)}
	return append(out, tile(KeycapMid, image.Rect(x+4, y, x+w-4, y+KeycapH))...)
}

// KeycapLegend is where lettering goes in the keycap at (x,y) of width w: 3 px
// side insets and local rows 2 through 13.
func KeycapLegend(x, y, w int) image.Rectangle { return image.Rect(x+3, y+2, x+w-3, y+14) }

// ChoiceArrows returns the small left and right arrows, 4 x 7, vertically
// centred on cy, with the left arrow at x0 and the right arrow ending at x1.
func ChoiceArrows(x0, x1, cy int) []Piece {
	return []Piece{at(ChoiceLeft, x0, cy-3), at(ChoiceRight, x1-ChoiceRight.Rect.Dx(), cy-3)}
}

// ShoulderAt returns the shoulder mount whose top-left is (x,y). Right chooses
// the right-handed mount.
func ShoulderAt(x, y int, right bool) Piece {
	if right {
		return at(ShoulderR, x, y)
	}
	return at(ShoulderL, x, y)
}

// ShoulderContent is the safe rectangle inside a shoulder mount at (x,y):
// 6 px each side and 2 px above and below.
func ShoulderContent(x, y int) image.Rectangle {
	return image.Rect(x+6, y+2, x+ShoulderW-6, y+ShoulderH-2)
}

// Footer returns the footer at (x,y), w wide and FooterH high: a left cap, a
// repeating middle and a right cap. A w below two caps gets no pieces.
func Footer(x, y, w int) []Piece {
	if w < 2*FooterCap {
		return nil
	}
	out := []Piece{at(FooterLeft, x, y), at(FooterRight, x+w-FooterCap, y)}
	return append(out, tile(FooterMid, image.Rect(x+FooterCap, y, x+w-FooterCap, y+FooterH))...)
}

// FooterContent is where prompts go: 14 px inside each side and 4 px
// vertically.
func FooterContent(x, y, w int) image.Rectangle {
	return image.Rect(x+ContentInset, y+4, x+w-ContentInset, y+FooterH-4)
}

// Paint draws pieces over dst, source over, from the trim sheet.
func Paint(dst *image.NRGBA, ps ...[]Piece) error {
	t, err := Trim()
	if err != nil {
		return err
	}
	for _, list := range ps {
		for _, p := range list {
			draw.Draw(dst, p.Dst, t, p.Src.Min, draw.Over)
		}
	}
	return nil
}

// PaintPiece draws single pieces.
func PaintPiece(dst *image.NRGBA, ps ...Piece) error { return Paint(dst, ps) }
