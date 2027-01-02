// Package portrait composes the player's Character illustration for a hand
// pairing. Call Figure when the loadout or look changes and cache the result.
package portrait

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"sync"

	"arcanesteampunk/internal/appearance"
)

//go:embed layers.png
var sheet []byte

// The strip order follows pack.py. Each cel has the same origin as the
// guard study, except for the staff stance and its two-handed grip.
const (
	width  = 192
	height = 208
	stance = 0
	vest   = 2
	jaw    = 4
	face   = 6
	hair   = 10
	mantle = 13
	grip   = 15
	pairs  = 3
)

// A curl occupies only a fraction of a full cel. Keep just the opaque
// pixels for each layer while the player cycles through the preview.
type pixel struct {
	x, y uint8
	rgb  uint32
}

var layers = sync.OnceValues(func() ([][]pixel, error) {
	src, err := png.Decode(bytes.NewReader(sheet))
	if err != nil {
		return nil, err
	}
	if src.Bounds() != image.Rect(0, 0, (grip+pairs)*width, height) {
		return nil, fmt.Errorf("portrait: unexpected strip size %v", src.Bounds())
	}
	result := make([][]pixel, grip+pairs)
	for cell := range result {
		for y := range height {
			for x := range width {
				r, g, b, a := src.At(cell*width+x, y).RGBA()
				if a != 0 {
					rgb := (r>>8)<<16 | (g>>8)<<8 | b>>8
					result[cell] = append(result[cell], pixel{uint8(x), uint8(y), rgb})
				}
			}
		}
	}
	return result, nil
})

type dye map[uint32]uint32

// The close-up has more light levels than the field sprite. Interpolate
// between adjacent inks to keep the smaller folds and curls visible.
func middle(a, b uint32) uint32 {
	return (a & b) + (((a ^ b) & 0xfefefe) >> 1)
}

func dyes(look appearance.Look) (skin, neck, head, cloth dye) {
	skin, neck, head, cloth = dye{}, dye{}, dye{}, dye{}
	if look[appearance.Skin] != 0 {
		r := look.Colors(appearance.Skin)
		skin = dye{0x914133: r[0], 0xd98255: r[1], 0xf9aa70: r[2], 0xffcc94: r[3]}
		for key, c := range skin {
			head[key] = c
			neck[key] = c
		}
		// The dark brown under the jaw is also the forelock's shadow.
		// Only the skin layer should dye it with the neck.
		neck[0x74161b] = middle(r[0], 0x352039)
		neck[0xffe3b5] = middle(r[3], 0xffe3b5)
	}
	if look[appearance.HairColor] != 0 {
		r := look.Colors(appearance.HairColor)
		head[0x430f1e], head[0x74161b] = r[0], r[1]
		head[0xab2411], head[0xe04b19] = middle(r[1], r[2]), r[2]
		head[0xff8126], head[0xf4ae63] = r[3], middle(r[3], 0xffe3b5)
	}
	if look[appearance.Outfit] != 0 {
		r := look.Colors(appearance.Outfit)
		cloth = dye{0x220f48: r[0], 0x321463: r[1], 0x491b84: middle(r[1], r[2]), 0x6526ae: r[2], 0x914bdb: r[3]}
	}
	return
}

// Figure returns a transparent 192×208 drawing for guard (0), dual blades (1)
// or staff (2). Place it at (72,76) on the unscaled Character screen.
func Figure(pair int, look appearance.Look) (*image.NRGBA, error) {
	if pair < 0 || pair >= pairs || !look.Valid() {
		return nil, fmt.Errorf("portrait: invalid pair %d or look %v", pair, look)
	}
	src, err := layers()
	if err != nil {
		return nil, err
	}
	dst := image.NewNRGBA(image.Rect(0, 0, width, height))
	paint := func(cell int, offset image.Point, colors dye) {
		for _, px := range src[cell] {
			rgb := px.rgb
			if ink, ok := colors[rgb]; ok {
				rgb = ink
			}
			c := color.NRGBA{uint8(rgb >> 16), uint8(rgb >> 8), uint8(rgb), 255}
			dst.SetNRGBA(int(px.x)+offset.X, int(px.y)+offset.Y, c)
		}
	}
	skin, neck, head, cloth := dyes(look)
	legs, offset := stance, image.Point{}
	if pair == 2 {
		// Guard eye (125,24) to staff eye (118,19). The soles stay put.
		legs, offset = stance+1, image.Pt(-7, -5)
	}
	body := int(look[appearance.Body])
	paint(legs, image.Point{}, cloth)
	paint(vest+body, offset, nil)
	paint(jaw+body, offset, neck)
	paint(face+2*body+int(look[appearance.Face]), offset, head)
	paint(hair+int(look[appearance.Hair]), offset, head)
	paint(mantle+body, offset, cloth)
	paint(grip+pair, image.Point{}, skin)
	return dst, nil
}
