// Package travellermap is an isolated proof: it maps the runtime traveller
// atlas (Idle and PalmWave poses) onto the world palette without touching the
// shared atlas. It never imports Ebitengine and nothing in the game uses it.
package travellermap

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"sort"

	"arcanesteampunk/internal/travellerframes"
)

// AuditedSHA256 is the audited hash of internal/travellerframes/atlas.png.
const AuditedSHA256 = "57238164891e2fc1a43ae8535386ec1779c69b78f582221e3e0f63818954f153"

// Frame geometry the mapped poses must keep.
const (
	Size   = 64
	PivotX = 32
	PivotY = 56
)

// RGB is an opaque colour.
type RGB [3]uint8

func (c RGB) String() string { return fmt.Sprintf("#%02x%02x%02x", c[0], c[1], c[2]) }

// World is assets/palette.lua, transcribed by name. A test checks it against the file.
var World = []struct {
	Name string
	C    RGB
}{
	{"outline", RGB{0x1b, 0x14, 0x20}},
	{"skin_d", RGB{0xb0, 0x71, 0x5a}}, {"skin", RGB{0xe0, 0xa7, 0x82}}, {"skin_l", RGB{0xf4, 0xcb, 0xa3}},
	{"hair_d", RGB{0x3b, 0x23, 0x30}}, {"hair", RGB{0x6b, 0x3a, 0x3a}}, {"hair_l", RGB{0x9a, 0x5b, 0x44}},
	{"pants_d", RGB{0x2c, 0x2b, 0x3f}}, {"pants", RGB{0x45, 0x44, 0x5e}}, {"pants_l", RGB{0x64, 0x63, 0x81}},
	{"linen_d", RGB{0x9c, 0x8b, 0x74}}, {"linen", RGB{0xcb, 0xb9, 0x9a}}, {"linen_l", RGB{0xe8, 0xdc, 0xc0}},
	{"leather_d", RGB{0x4a, 0x2c, 0x22}}, {"leather", RGB{0x7a, 0x4a, 0x32}}, {"leather_l", RGB{0xa3, 0x6d, 0x48}},
	{"brass_d", RGB{0x7a, 0x5a, 0x24}}, {"brass", RGB{0xb8, 0x8a, 0x3a}}, {"brass_l", RGB{0xe6, 0xc5, 0x6a}},
	{"iron_d", RGB{0x3c, 0x42, 0x50}}, {"iron", RGB{0x6b, 0x73, 0x84}}, {"iron_l", RGB{0xa7, 0xaf, 0xbd}},
	{"coat_d", RGB{0x3d, 0x2a, 0x4f}}, {"coat", RGB{0x5e, 0x3f, 0x73}}, {"coat_l", RGB{0x86, 0x60, 0x9a}},
	{"rune_d", RGB{0x2a, 0x6b, 0x7a}}, {"rune", RGB{0x3f, 0xc1, 0xc9}}, {"rune_l", RGB{0xb5, 0xff, 0xf4}},
}

// InWorld reports whether c is a world palette colour.
func InWorld(c RGB) bool {
	_, ok := WorldName(c)
	return ok
}

// WorldName returns the palette name of c.
func WorldName(c RGB) (string, bool) {
	for _, w := range World {
		if w.C == c {
			return w.Name, true
		}
	}
	return "", false
}

// Entry maps one out-of-palette colour to a world colour, by role.
type Entry struct {
	From   RGB
	To     string // world palette name
	Role   string
	Reason string
}

// Table is the explicit mapping for the 16 out-of-palette colours.
var Table = []Entry{
	{RGB{0x21, 0x18, 0x2f}, "outline", "outline", "darkest ink, 9472 px, nearest by value"},
	{RGB{0x29, 0x20, 0x52}, "coat_d", "cape shade", "darkest cape violet"},
	{RGB{0x43, 0x31, 0x97}, "coat", "cape body", "mid cape violet"},
	{RGB{0x66, 0x54, 0xcc}, "coat_l", "cape light", "light cape violet"},
	{RGB{0xac, 0x88, 0xff}, "coat_l", "cape highlight", "no lighter violet exists; merges with the cape light"},
	{RGB{0xb7, 0x3a, 0xff}, "coat_l", "cape glint", "saturated magenta accent; no equivalent, merges with the cape light"},
	{RGB{0xff, 0xd2, 0xff}, "linen_l", "pale sparkle", "pink-white spark becomes the palest warm neutral"},
	{RGB{0x43, 0x26, 0x3a}, "hair_d", "hair shade", "darkest hair"},
	{RGB{0xa7, 0x6c, 0x63}, "hair_l", "hair light", "light hair rose"},
	{RGB{0xe8, 0xaf, 0x83}, "skin", "skin", "nearest skin ramp step"},
	{RGB{0x87, 0x40, 0x39}, "leather", "boot and belt", "warm brown mid"},
	{RGB{0xfc, 0xd5, 0x98}, "skin_l", "palm and face light", "warm light, matches the skin highlight"},
	{RGB{0xff, 0xdd, 0x8a}, "brass_l", "collar gold", "bright gold stays the brightest brass"},
	{RGB{0xff, 0xf1, 0xce}, "linen_l", "collar highlight", "near white becomes the palest neutral"},
	{RGB{0xc3, 0x5b, 0x39}, "leather_l", "orange trim", "orange brown to the lightest leather"},
	{RGB{0xf3, 0x92, 0x48}, "brass", "orange accent", "orange to the nearest warm metal"},
}

// MapColour returns the world colour for c: itself when already in the palette.
func MapColour(c RGB) (RGB, bool) {
	if InWorld(c) {
		return c, true
	}
	for _, e := range Table {
		if e.From == c {
			for _, w := range World {
				if w.Name == e.To {
					return w.C, true
				}
			}
		}
	}
	return c, false
}

// PoseSet lists the atlas frames audited: 24 Idle then 16 PalmWave.
type PoseSet struct {
	Idle, Wave []int
}

// Poses reads the Idle and PalmWave tags.
func Poses(a *travellerframes.Atlas) (PoseSet, error) {
	var ps PoseSet
	for _, n := range []string{"Idle", "PalmWave"} {
		t, ok := a.Tag(n)
		if !ok {
			return ps, fmt.Errorf("travellermap: no tag %s", n)
		}
		for i := t.First; i <= t.Last; i++ {
			if n == "Idle" {
				ps.Idle = append(ps.Idle, i)
			} else {
				ps.Wave = append(ps.Wave, i)
			}
		}
	}
	return ps, nil
}

// All returns Idle then PalmWave indices.
func (p PoseSet) All() []int { return append(append([]int{}, p.Idle...), p.Wave...) }

// HashPNG is the SHA-256 of raw atlas bytes, hex encoded.
func HashPNG(b []byte) string {
	h := sha256.Sum256(b)
	return hex.EncodeToString(h[:])
}

// Frame copies atlas frame i into its own 64x64 NRGBA image.
func Frame(a *travellerframes.Atlas, img image.Image, i int) *image.NRGBA {
	r := a.Rect(i)
	out := image.NewNRGBA(image.Rect(0, 0, r.Dx(), r.Dy()))
	draw.Draw(out, out.Bounds(), img, r.Min, draw.Src)
	return out
}

// Inventory counts visible pixels per colour over the frames.
func Inventory(a *travellerframes.Atlas, img image.Image, frames []int) map[RGB]int {
	m := map[RGB]int{}
	for _, i := range frames {
		f := Frame(a, img, i)
		for y := 0; y < f.Rect.Dy(); y++ {
			for x := 0; x < f.Rect.Dx(); x++ {
				c := f.NRGBAAt(x, y)
				if c.A != 0 {
					m[RGB{c.R, c.G, c.B}]++
				}
			}
		}
	}
	return m
}

// OutOfPalette returns the inventory colours that are not in the world palette, sorted.
func OutOfPalette(inv map[RGB]int) []RGB {
	var out []RGB
	for c := range inv {
		if !InWorld(c) {
			out = append(out, c)
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].String() < out[j].String() })
	return out
}

// Map returns a copy of f with every colour mapped. Alpha is copied unchanged.
// It reports an error for a colour the table does not cover.
func Map(f *image.NRGBA) (*image.NRGBA, error) {
	out := image.NewNRGBA(f.Rect)
	for y := f.Rect.Min.Y; y < f.Rect.Max.Y; y++ {
		for x := f.Rect.Min.X; x < f.Rect.Max.X; x++ {
			c := f.NRGBAAt(x, y)
			if c.A == 0 {
				out.SetNRGBA(x, y, c)
				continue
			}
			m, ok := MapColour(RGB{c.R, c.G, c.B})
			if !ok {
				return nil, fmt.Errorf("travellermap: no mapping for %v", RGB{c.R, c.G, c.B})
			}
			out.SetNRGBA(x, y, color.NRGBA{m[0], m[1], m[2], c.A})
		}
	}
	return out, nil
}

// Bounds is the box of non-transparent pixels, empty when there are none.
func Bounds(f *image.NRGBA) image.Rectangle {
	var r image.Rectangle
	for y := 0; y < f.Rect.Dy(); y++ {
		for x := 0; x < f.Rect.Dx(); x++ {
			if f.NRGBAAt(x, y).A != 0 {
				r = r.Union(image.Rect(x, y, x+1, y+1))
			}
		}
	}
	return r
}

// Check compares an original and mapped pose: same size, same alpha at every
// pixel (so the same silhouette and bounds), and only world colours.
func Check(orig, mapped *image.NRGBA) error {
	if orig.Rect != mapped.Rect || orig.Rect.Dx() != Size || orig.Rect.Dy() != Size {
		return fmt.Errorf("size %v and %v, want %dx%d", orig.Rect, mapped.Rect, Size, Size)
	}
	for y := 0; y < Size; y++ {
		for x := 0; x < Size; x++ {
			o, m := orig.NRGBAAt(x, y), mapped.NRGBAAt(x, y)
			if o.A != m.A {
				return fmt.Errorf("alpha changed at (%d,%d)", x, y)
			}
			if m.A != 0 && !InWorld(RGB{m.R, m.G, m.B}) {
				return fmt.Errorf("pixel (%d,%d) %v outside the world palette", x, y, RGB{m.R, m.G, m.B})
			}
		}
	}
	return nil
}

// Region is a named box of a pose that needs a close look.
type Region struct {
	Name string
	Box  image.Rectangle
}

// Regions are boxes in frame 146 (PalmWave pose 7), local pixels.
var Regions = []Region{
	{"profile", image.Rect(37, 11, 49, 22)},
	{"collar", image.Rect(33, 19, 45, 26)},
	{"palm", image.Rect(42, 20, 57, 29)},
	{"cape", image.Rect(8, 22, 36, 38)},
	{"boots", image.Rect(24, 42, 48, 56)},
}

// RegionStats is the detail kept and lost in a region.
type RegionStats struct {
	Region
	Pixels         int // visible pixels
	ColoursBefore  int
	ColoursAfter   int
	Changed        int // pixels whose colour changed
	MeanAbsDelta   float64
	BrightnessLost int // largest drop in 0-255 luma of one pixel's colour (0 if none)
}

func luma(c RGB) int { return (299*int(c[0]) + 587*int(c[1]) + 114*int(c[2])) / 1000 }

// Compare measures every Region of a pose pair.
func Compare(orig, mapped *image.NRGBA) []RegionStats {
	var out []RegionStats
	for _, r := range Regions {
		s := RegionStats{Region: r}
		before, after := map[RGB]bool{}, map[RGB]bool{}
		sum := 0
		for y := r.Box.Min.Y; y < r.Box.Max.Y; y++ {
			for x := r.Box.Min.X; x < r.Box.Max.X; x++ {
				o, m := orig.NRGBAAt(x, y), mapped.NRGBAAt(x, y)
				if o.A == 0 {
					continue
				}
				s.Pixels++
				co, cm := RGB{o.R, o.G, o.B}, RGB{m.R, m.G, m.B}
				before[co], after[cm] = true, true
				if co != cm {
					s.Changed++
				}
				for k := 0; k < 3; k++ {
					d := int(co[k]) - int(cm[k])
					if d < 0 {
						d = -d
					}
					sum += d
				}
				if d := luma(co) - luma(cm); d > s.BrightnessLost {
					s.BrightnessLost = d
				}
			}
		}
		s.ColoursBefore, s.ColoursAfter = len(before), len(after)
		if s.Pixels > 0 {
			s.MeanAbsDelta = float64(sum) / float64(3*s.Pixels)
		}
		out = append(out, s)
	}
	return out
}
