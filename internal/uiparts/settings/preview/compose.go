package preview

import (
	"image"
	"image/color"

	"arcanesteampunk/internal/uiparts/settings"
)

// Veil is the study's #100b28 at alpha 168 over the daylight plate. It never
// touches the actors, effects, labels or warning.
var Veil = color.NRGBA{0x10, 0x0B, 0x28, 168}

// Label plate geometry: opaque 58 x 18 plates, centred on each lane, y 7.
const (
	LabelW, LabelH = 58, 18
	LabelY         = 7
	LaneCentre     = 40 // lane 0 centre x in the window; lanes step by LaneStep
)

// Inside reports whether window pixel (x,y) is inside the rounded clip. The
// corners outside the radius stay transparent so the cabinet shows through.
func Inside(x, y int) bool {
	if x < 0 || y < 0 || x >= Width || y >= Height {
		return false
	}
	dx, dy := 0, 0
	switch {
	case x < Radius:
		dx = 2*(Radius-x) - 1
	case x >= Width-Radius:
		dx = 2*(x-(Width-Radius)) + 1
	}
	switch {
	case y < Radius:
		dy = 2*(Radius-y) - 1
	case y >= Height-Radius:
		dy = 2*(y-(Height-Radius)) + 1
	}
	return dx*dx+dy*dy <= 4*Radius*Radius
}

// LaneRegion is the window columns lane l owns: its actor, orbit and wave
// paint nowhere else.
func LaneRegion(l int) image.Rectangle {
	return image.Rect(l*LaneStep, 0, (l+1)*LaneStep, Height)
}

// LabelRect is the opaque plate of lane l.
func LabelRect(l int) image.Rectangle {
	x := LaneCentre + l*LaneStep - LabelW/2
	return image.Rect(x, LabelY, x+LabelW, LabelY+LabelH)
}

func div255(v int) uint8 { return uint8((v + 127) / 255) }

// over blends straight colour c at alpha a onto the opaque pixel at i.
func over(pix []uint8, i int, r, g, b, a uint8) {
	if a == 0 {
		return
	}
	ia := 255 - int(a)
	pix[i] = div255(int(r)*int(a) + int(pix[i])*ia)
	pix[i+1] = div255(int(g)*int(a) + int(pix[i+1])*ia)
	pix[i+2] = div255(int(b)*int(a) + int(pix[i+2])*ia)
	pix[i+3] = 255
}

// blit draws src with its top-left at at, scaling its alpha by pct once, and
// clips to the window. The destination under it is opaque.
func blit(dst, src *image.NRGBA, at image.Point, pct int) {
	r := image.Rectangle{Min: at, Max: at.Add(src.Rect.Size())}.Intersect(dst.Rect)
	for y := r.Min.Y; y < r.Max.Y; y++ {
		for x := r.Min.X; x < r.Max.X; x++ {
			s := src.PixOffset(x-at.X, y-at.Y)
			a := src.Pix[s+3]
			if pct != 100 {
				a = uint8((int(a)*pct + 50) / 100)
			}
			over(dst.Pix, dst.PixOffset(x, y), src.Pix[s], src.Pix[s+1], src.Pix[s+2], a)
		}
	}
}

// fillRect sets an opaque rectangle.
func fillRect(dst *image.NRGBA, r image.Rectangle, c color.NRGBA) {
	r = r.Intersect(dst.Rect)
	for y := r.Min.Y; y < r.Max.Y; y++ {
		for x := r.Min.X; x < r.Max.X; x++ {
			i := dst.PixOffset(x, y)
			dst.Pix[i], dst.Pix[i+1], dst.Pix[i+2], dst.Pix[i+3] = c.R, c.G, c.B, 255
		}
	}
}

// Layers selects what Compose draws, for tests and the crossing search.
type Layers struct {
	Warning bool
}

// Render composites the window at native size into a new image.
func Render(in Inputs) (*image.NRGBA, error) {
	dst := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	return dst, RenderInto(dst, in)
}

// RenderInto composites into dst, which must be Width x Height at (0,0). It
// draws, in order: the veiled plate, then per lane the traveller, orbit and
// wave, then the opaque labels, then the warning, and finally clears the
// pixels outside the rounded corners. Nothing is drawn outside dst. It reads
// only in, so a held pose redraws the same bytes.
func RenderInto(dst *image.NRGBA, in Inputs) error {
	return renderInto(dst, in, Layers{Warning: true})
}

func renderInto(dst *image.NRGBA, in Inputs, l Layers) error {
	a, err := Load()
	if err != nil {
		return err
	}
	if dst.Rect != image.Rect(0, 0, Width, Height) {
		panic("preview: destination is not the native window")
	}
	// Plate with the veil.
	for i := 0; i < len(dst.Pix); i += 4 {
		va := int(Veil.A)
		dst.Pix[i] = div255(int(Veil.R)*va + int(a.Plate.Pix[i])*(255-va))
		dst.Pix[i+1] = div255(int(Veil.G)*va + int(a.Plate.Pix[i+1])*(255-va))
		dst.Pix[i+2] = div255(int(Veil.B)*va + int(a.Plate.Pix[i+2])*(255-va))
		dst.Pix[i+3] = 255
	}
	pose := in.Phase()
	for lane := 0; lane < Lanes; lane++ {
		dx := lane * LaneStep
		blit(dst, a.Traveller[TravellerIndex(pose.Traveller)], image.Pt(LaneX+dx, LaneY), 100)
		pct := in.Intensity(lane)
		if pct == 0 {
			continue
		}
		blit(dst, a.Orbit[lane][pose.Orbit], image.Pt(OrbitX+dx, OrbitY), pct)
		if pose.Wave >= 0 {
			blit(dst, a.Wave[lane][pose.Wave], image.Pt(LaneX+dx-WaveDX, LaneY-WaveDY), pct)
		}
	}
	ink, _ := settings.Lookup("field")
	for lane := 0; lane < Lanes; lane++ {
		drawLabel(dst, a, lane, ink.Color())
	}
	if l.Warning {
		blit(dst, a.Warning, image.Point{}, 100)
	}
	for y := 0; y < Height; y++ {
		for x := 0; x < Width; x++ {
			if !Inside(x, y) {
				i := dst.PixOffset(x, y)
				dst.Pix[i], dst.Pix[i+1], dst.Pix[i+2], dst.Pix[i+3] = 0, 0, 0, 0
			}
		}
	}
	return nil
}

// TravellerIndex maps an atlas frame (Idle 0-23 or PalmWave 139-154) to its
// place in the mapped sheet.
func TravellerIndex(atlas int) int {
	if atlas >= waveFirst {
		return idleFrames + atlas - waveFirst
	}
	return atlas - idleFirst
}

func drawLabel(dst *image.NRGBA, a *Art, lane int, ink color.NRGBA) {
	r := LabelRect(lane)
	tone := LaneColor(lane)
	fillRect(dst, r, tone)
	fillRect(dst, r.Inset(1), ink)
	lb := a.labels[lane]
	cx := (r.Min.X + r.Max.X) / 2
	cy := (r.Min.Y + r.Max.Y) / 2
	// One baseline for every label: the centre of a capital's height.
	baseline := cy + a.capHeight/2
	left := cx - (lb.ink.Min.X+lb.ink.Max.X)/2 - lb.origin.X
	top := baseline - lb.origin.Y
	b := lb.mask.Bounds()
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			cov := lb.mask.AlphaAt(x, y).A
			px, py := left+x-b.Min.X, top+y-b.Min.Y
			if cov == 0 || !image.Pt(px, py).In(r.Inset(1)) {
				continue
			}
			over(dst.Pix, dst.PixOffset(px, py), tone.R, tone.G, tone.B, cov)
		}
	}
}
