package charscreen

import (
	"embed"
	"fmt"
	"image"
	"image/draw"
	"image/png"
	"math"

	"arcanesteampunk/internal/uiparts"
)

// files are unchanged copies of the approved stills in docs/art/studies; a
// test checks each against the approved manifest.
//
//go:embed art
var files embed.FS

// The sheets the display list draws from, by name.
const (
	brassSheet = "brass"
	vesselHP   = "vessel-hp"
	vesselMP   = "vessel-mp"
)

var sheetPaths = []string{
	"character-adjust/adjust.png", "character-attribute-row/row.png", "character-caelbridge/caelbridge.png",
	"character-confirm/confirm.png", "character-crit/crit.png", "character-dual/dual.png",
	"character-duration/duration.png", "character-effect-marks/marks.png", "character-effects/effects.png",
	"character-guard/guard.png", "character-hand-row/row.png", "character-hands/hands.png",
	"character-icons/combat.png", "character-icons/equipment.png", "character-icons/insignia.png",
	"character-icons/states.png", "character-nameplate/nameplate.png", "character-plaque/plaque.png",
	"character-slot/picker.png", "character-slot/slot.png", "character-staff/staff.png",
	"character-surround/surround.png",
}

// Sheets decodes every picture the display list names, and composes the two
// resource vessels at the sample levels.
func Sheets() (map[string]image.Image, error) {
	out := map[string]image.Image{}
	load := func(path string) (image.Image, error) {
		f, err := files.Open("art/" + path)
		if err != nil {
			return nil, err
		}
		defer f.Close()
		img, err := png.Decode(f)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", path, err)
		}
		return img, nil
	}
	for _, p := range sheetPaths {
		img, err := load(p)
		if err != nil {
			return nil, err
		}
		out[p] = img
	}
	brass, err := uiparts.Sheet()
	if err != nil {
		return nil, err
	}
	out[brassSheet] = brass
	for _, v := range []struct {
		name, path string
		level      float64
	}{{vesselHP, "character-hp/hp.png", .75}, {vesselMP, "character-mp/mp.png", .6}} {
		img, err := load(v.path)
		if err != nil {
			return nil, err
		}
		out[v.name] = vessel(img, v.level)
	}
	return out, nil
}

// vessel composes a 60x60 glass at fill level f from the six-frame strip, as
// the approved assembly does with the bubbles at rest.
func vessel(strip image.Image, f float64) image.Image {
	b := image.Rect(0, 0, 60, 60)
	out, liquid := image.NewNRGBA(b), image.NewNRGBA(b)
	layer := func(dst *image.NRGBA, frame, x, y int) {
		draw.Draw(dst, image.Rect(x, y, x+60, y+60), strip, image.Pt(frame*60, 0), draw.Over)
	}
	y := int(math.Round(48 - 36*f))
	layer(out, 0, 0, 0)
	draw.Draw(liquid, image.Rect(0, y, 60, 60), strip, image.Pt(60, y), draw.Over)
	// Bubbles show only over the liquid.
	bubbles := image.NewNRGBA(b)
	for i, x := range []int{-8, 4, -3, 9} {
		if by := 46 - (i*9)%34; by > y+2 {
			layer(bubbles, 5, x, by-30)
		}
	}
	for py := range 60 {
		for px := range 60 {
			under, over := liquid.NRGBAAt(px, py), bubbles.NRGBAAt(px, py)
			if under.A == 0 || over.A == 0 {
				continue
			}
			a := int(over.A)
			mix := func(o, u uint8) uint8 { return uint8((int(o)*a + int(u)*(255-a)) / 255) }
			under.R, under.G, under.B = mix(over.R, under.R), mix(over.G, under.G), mix(over.B, under.B)
			liquid.SetNRGBA(px, py, under)
		}
	}
	// The surface, stretched to the glass's width at this height, then the
	// whole liquid clipped to the glass.
	r := int(math.Round(math.Sqrt(324 - float64((y-30)*(y-30)))))
	for py := max(0, y-30); py < min(60, y+30); py++ {
		for px := 30 - r; px < 30+r; px++ {
			sx := 252 + (px-30+r)*36/(2*r)
			pix := image.NewUniform(strip.At(sx, py-(y-30)))
			draw.Draw(liquid, image.Rect(px, py, px+1, py+1), pix, image.Point{}, draw.Over)
		}
	}
	for py := range 60 {
		for px := range 60 {
			c := liquid.NRGBAAt(px, py)
			_, _, _, a := strip.At(60+px, py).RGBA()
			c.A = uint8(int(c.A) * int(a>>8) / 255)
			liquid.SetNRGBA(px, py, c)
		}
	}
	draw.Draw(out, b, liquid, image.Point{}, draw.Over)
	layer(out, 2, 0, 0)
	layer(out, 3, 20, y-30)
	return out
}
