package fonts

import (
	"fmt"
	"image"
	"image/color"
	"sync"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/font/sfnt"
	"golang.org/x/image/math/fixed"
)

var (
	parseOnce sync.Once
	parsed    *sfnt.Font
	parseErr  error
)

func parse() (*sfnt.Font, error) {
	parseOnce.Do(func() { parsed, parseErr = sfnt.Parse(fontData) })
	return parsed, parseErr
}

// Missing returns the distinct runes of s that the font has no glyph for, in
// order of first use. Control characters and spaces are not reported. A caller
// must report these and never substitute another face.
func Missing(s string) ([]rune, error) {
	f, err := parse()
	if err != nil {
		return nil, err
	}
	var b sfnt.Buffer
	seen := map[rune]bool{}
	var out []rune
	for _, r := range s {
		if r < 0x20 || r == 0x7f || seen[r] {
			continue
		}
		seen[r] = true
		idx, err := f.GlyphIndex(&b, r)
		if err != nil {
			return nil, err
		}
		if idx == 0 {
			out = append(out, r)
		}
	}
	return out, nil
}

func face(size float64) (font.Face, error) {
	f, err := parse()
	if err != nil {
		return nil, err
	}
	// 72 dpi makes the size in pixels. No hinting keeps ink independent of host.
	return opentype.NewFace(f, &opentype.FaceOptions{Size: size, DPI: 72, Hinting: font.HintingNone})
}

// Ink returns the outline bounds of s drawn from origin (0,0) on the baseline,
// with y growing downward, so a glyph above the baseline has negative Y. Bounds
// are whole pixels that contain every painted pixel. An empty ink gives the
// zero rectangle.
func Ink(s string, size float64) (image.Rectangle, error) {
	fc, err := face(size)
	if err != nil {
		return image.Rectangle{}, err
	}
	defer fc.Close()
	b, _ := font.BoundString(fc, s)
	if b.Empty() {
		return image.Rectangle{}, nil
	}
	return image.Rect(b.Min.X.Floor(), b.Min.Y.Floor(), b.Max.X.Ceil(), b.Max.Y.Ceil()), nil
}

// Render rasterises s in pure Go, with the baseline at the returned origin
// (the image's coordinates) and 1 px of margin around the ink. It uses only the
// embedded face and reads no host font.
func Render(s string, size float64) (*image.Alpha, image.Point, error) {
	fc, err := face(size)
	if err != nil {
		return nil, image.Point{}, err
	}
	defer fc.Close()
	ink, err := Ink(s, size)
	if err != nil {
		return nil, image.Point{}, err
	}
	if ink.Empty() {
		return nil, image.Point{}, fmt.Errorf("fonts: %q has no ink", s)
	}
	r := ink.Inset(-1)
	img := image.NewAlpha(image.Rect(0, 0, r.Dx(), r.Dy()))
	origin := image.Pt(-r.Min.X, -r.Min.Y)
	d := font.Drawer{
		Dst:  alphaDst{img},
		Src:  image.NewUniform(color.Alpha{A: 255}),
		Face: fc,
		Dot:  fixed.P(origin.X, origin.Y),
	}
	d.DrawString(s)
	return img, origin, nil
}

// alphaDst adapts *image.Alpha to draw.Image for the font drawer.
type alphaDst struct{ *image.Alpha }

func (a alphaDst) Set(x, y int, c color.Color) { a.Alpha.Set(x, y, c) }
