package combathud

import (
	"image"
	"image/color"
	"math"
)

// The pixel drawing the assembly needs beyond blitting its sheets. Shapes are
// smoothed by how much of each logical pixel they cover, with source-over, as
// the assembly's canvas smooths its plates.

func rgb(v uint32) color.NRGBA {
	return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 255}
}

func rgba(v uint32, a uint8) color.NRGBA {
	c := rgb(v)
	c.A = a
	return c
}

// over composites the premultiplied pixel src onto dst at (x, y).
func over(dst *image.RGBA, x, y int, src color.RGBA) {
	if src.A == 0 || !(image.Point{x, y}).In(dst.Rect) {
		return
	}
	d := dst.RGBAAt(x, y)
	k := 255 - uint32(src.A)
	mix := func(s, d uint8) uint8 { return uint8(uint32(s) + (uint32(d)*k+127)/255) }
	dst.SetRGBA(x, y, color.RGBA{mix(src.R, d.R), mix(src.G, d.G), mix(src.B, d.B), mix(src.A, d.A)})
}

// samples is the number of points tested along each side of a pixel.
const samples = 4

// paint colours the pixels of r by the share of each that in covers.
func paint(dst *image.RGBA, r image.Rectangle, c color.NRGBA, in func(x, y float64) bool) {
	src := color.RGBAModel.Convert(c).(color.RGBA)
	const all = samples * samples
	for y := r.Min.Y; y < r.Max.Y; y++ {
		for x := r.Min.X; x < r.Max.X; x++ {
			n := all
			if in != nil {
				n = 0
				for k := range all {
					if in(float64(x)+(float64(k%samples)+0.5)/samples, float64(y)+(float64(k/samples)+0.5)/samples) {
						n++
					}
				}
			}
			part := func(v uint8) uint8 { return uint8((int(v)*n + all/2) / all) }
			over(dst, x, y, color.RGBA{part(src.R), part(src.G), part(src.B), part(src.A)})
		}
	}
}

func fill(dst *image.RGBA, r image.Rectangle, c color.NRGBA) { paint(dst, r, c, nil) }

// rounded reports whether (x, y) is inside the w by h rectangle at (left, top)
// with corners of the radius.
func rounded(left, top, w, h, radius float64) func(x, y float64) bool {
	radius = max(0, min(radius, w/2, h/2))
	return func(x, y float64) bool {
		if x < left || x > left+w || y < top || y > top+h {
			return false
		}
		dx := max(left+radius-x, x-(left+w-radius), 0)
		dy := max(top+radius-y, y-(top+h-radius), 0)
		return dx*dx+dy*dy <= radius*radius
	}
}

// plate fills a rounded rectangle and, unless border is clear, strokes its
// edge one pixel wide, half inside and half outside.
func plate(dst *image.RGBA, left, top, w, h, radius float64, back, border color.NRGBA) {
	area := image.Rect(int(math.Floor(left-0.5)), int(math.Floor(top-0.5)), int(math.Ceil(left+w+0.5)), int(math.Ceil(top+h+0.5)))
	paint(dst, area, back, rounded(left, top, w, h, radius))
	if border.A > 0 {
		outer := rounded(left-0.5, top-0.5, w+1, h+1, radius+0.5)
		inner := rounded(left+0.5, top+0.5, w-1, h-1, radius-0.5)
		paint(dst, area, border, func(x, y float64) bool { return outer(x, y) && !inner(x, y) })
	}
}

// panel is plate on whole pixels.
func panel(dst *image.RGBA, r image.Rectangle, radius float64, back, border color.NRGBA) {
	plate(dst, float64(r.Min.X), float64(r.Min.Y), float64(r.Dx()), float64(r.Dy()), radius, back, border)
}

// around is the square of pixels within radius of (cx, cy).
func around(cx, cy, radius float64) image.Rectangle {
	return image.Rect(int(math.Floor(cx-radius)), int(math.Floor(cy-radius)), int(math.Ceil(cx+radius)), int(math.Ceil(cy+radius)))
}

// sector paints the ring between radii r0 and r1, clockwise from the top,
// from the fraction from of a turn to the fraction to.
func sector(dst *image.RGBA, cx, cy, r0, r1, from, to float64, c color.NRGBA) {
	paint(dst, around(cx, cy, r1), c, func(x, y float64) bool {
		d := math.Hypot(x-cx, y-cy)
		turn := math.Mod(math.Atan2(x-cx, cy-y)/(2*math.Pi)+1, 1)
		return d >= r0 && d <= r1 && turn >= from && turn < to
	})
}

func disc(dst *image.RGBA, cx, cy, r float64, c color.NRGBA) { sector(dst, cx, cy, 0, r, 0, 1, c) }

// blit draws the from rectangle of src scaled onto to, nearest neighbour, at
// alpha percent, only where clip, if any, reports the pixel's centre. A centre
// on a source pixel boundary takes the lower pixel, as the assembly's canvas does.
func blit(dst, src *image.RGBA, from, to image.Rectangle, alpha int, clip func(x, y float64) bool) {
	for y := to.Min.Y; y < to.Max.Y; y++ {
		sy := from.Min.Y + ((2*(y-to.Min.Y)+1)*from.Dy()-1)/(2*to.Dy())
		for x := to.Min.X; x < to.Max.X; x++ {
			if clip != nil && !clip(float64(x)+0.5, float64(y)+0.5) {
				continue
			}
			p := src.RGBAAt(from.Min.X+((2*(x-to.Min.X)+1)*from.Dx()-1)/(2*to.Dx()), sy)
			if alpha < 100 {
				scale := func(v uint8) uint8 { return uint8(int(v) * alpha / 100) }
				p = color.RGBA{scale(p.R), scale(p.G), scale(p.B), scale(p.A)}
			}
			over(dst, x, y, p)
		}
	}
}
