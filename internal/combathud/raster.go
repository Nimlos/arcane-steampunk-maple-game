package combathud

import (
	"image"
	"image/color"
	"math"
)

// The pixel drawing the assembly needs beyond blitting its sheets. It paints
// whole logical pixels, testing each pixel's centre, with source-over.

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

// paint colours every pixel of r whose centre in reports.
func paint(dst *image.RGBA, r image.Rectangle, c color.NRGBA, in func(x, y float64) bool) {
	src := color.RGBAModel.Convert(c).(color.RGBA)
	for y := r.Min.Y; y < r.Max.Y; y++ {
		for x := r.Min.X; x < r.Max.X; x++ {
			if in == nil || in(float64(x)+0.5, float64(y)+0.5) {
				over(dst, x, y, src)
			}
		}
	}
}

func fill(dst *image.RGBA, r image.Rectangle, c color.NRGBA) { paint(dst, r, c, nil) }

// rounded reports whether (x, y) is inside r with corners of the radius.
func rounded(r image.Rectangle, radius float64) func(x, y float64) bool {
	return func(x, y float64) bool {
		if x < float64(r.Min.X) || x > float64(r.Max.X) || y < float64(r.Min.Y) || y > float64(r.Max.Y) {
			return false
		}
		dx := max(float64(r.Min.X)+radius-x, x-(float64(r.Max.X)-radius), 0)
		dy := max(float64(r.Min.Y)+radius-y, y-(float64(r.Max.Y)-radius), 0)
		return dx*dx+dy*dy <= radius*radius
	}
}

// panel fills a rounded rectangle and, unless border is clear, its one-pixel
// edge.
func panel(dst *image.RGBA, r image.Rectangle, radius float64, back, border color.NRGBA) {
	outer, inner := rounded(r, radius), rounded(r.Inset(1), max(radius-1, 0))
	paint(dst, r, back, outer)
	if border.A > 0 {
		paint(dst, r, border, func(x, y float64) bool { return outer(x, y) && !inner(x, y) })
	}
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
