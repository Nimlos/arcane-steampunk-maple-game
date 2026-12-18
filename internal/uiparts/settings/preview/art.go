package preview

import (
	"bytes"
	"embed"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"image/png"
	"sync"

	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/uiparts/settings"
)

// The PNGs are the approved #197-#200 studies, byte for byte, and the #195
// mapped traveller (24 Idle then 16 PalmWave poses). gen writes them; tests
// compare them with the studies, their hashes and the shared atlas.
//
//go:generate go run ./gen
//go:embed plate.png wave.png orbit.png warning.png traveller.png
var files embed.FS

// Embedded returns an embedded file's bytes.
func Embedded(name string) ([]byte, error) { return files.ReadFile(name) }

// Names lists the embedded PNGs.
var Names = []string{"plate.png", "wave.png", "orbit.png", "warning.png", "traveller.png"}

// LaneColor is the lane tint, from the Settings roles: gold, mint, lilac.
func LaneColor(lane int) color.NRGBA {
	key := [Lanes]string{"gold", "mint", "lilac"}[lane]
	r, _ := settings.Lookup(key)
	return r.Color()
}

// Art holds every decoded resource once. All three lanes share the traveller
// sheet and the plate. Only the effect masks are tinted per lane.
type Art struct {
	Plate, Warning *image.NRGBA
	Traveller      []*image.NRGBA // 24 Idle then 16 PalmWave, 64 x 64
	Wave           [Lanes][]*image.NRGBA
	Orbit          [Lanes][]*image.NRGBA
	labels         [Lanes]label
	capHeight      int
}

type label struct {
	mask   *image.Alpha
	origin image.Point
	ink    image.Rectangle
}

var (
	artOnce sync.Once
	art     *Art
	artErr  error
)

// Load decodes and tints the embedded art once.
func Load() (*Art, error) {
	artOnce.Do(func() { art, artErr = build() })
	return art, artErr
}

func decode(name string) (*image.NRGBA, error) {
	data, err := files.ReadFile(name)
	if err != nil {
		return nil, err
	}
	img, err := png.Decode(bytes.NewReader(data))
	if err != nil {
		return nil, fmt.Errorf("preview: %s: %w", name, err)
	}
	if n, ok := img.(*image.NRGBA); ok && n.Rect.Min == (image.Point{}) {
		return n, nil
	}
	out := image.NewNRGBA(image.Rect(0, 0, img.Bounds().Dx(), img.Bounds().Dy()))
	draw.Draw(out, out.Bounds(), img, img.Bounds().Min, draw.Src)
	return out, nil
}

// Strip returns frame i of a horizontal strip of w x h frames.
func Strip(img *image.NRGBA, i, w, h int) *image.NRGBA {
	out := image.NewNRGBA(image.Rect(0, 0, w, h))
	draw.Draw(out, out.Bounds(), img, image.Pt(i*w, 0), draw.Src)
	return out
}

// Tint replaces the gold mask colour with c in straight RGB and keeps alpha
// and every other colour, such as the ivory glints.
func Tint(f *image.NRGBA, c color.NRGBA) *image.NRGBA {
	gold, _ := settings.Lookup("gold")
	out := image.NewNRGBA(f.Rect)
	copy(out.Pix, f.Pix)
	for i := 0; i < len(out.Pix); i += 4 {
		if out.Pix[i+3] != 0 && [3]uint8{out.Pix[i], out.Pix[i+1], out.Pix[i+2]} == gold.RGB {
			out.Pix[i], out.Pix[i+1], out.Pix[i+2] = c.R, c.G, c.B
		}
	}
	return out
}

func build() (*Art, error) {
	a := &Art{}
	var err error
	if a.Plate, err = decode("plate.png"); err != nil {
		return nil, err
	}
	if a.Warning, err = decode("warning.png"); err != nil {
		return nil, err
	}
	wave, err := decode("wave.png")
	if err != nil {
		return nil, err
	}
	orbit, err := decode("orbit.png")
	if err != nil {
		return nil, err
	}
	tr, err := decode("traveller.png")
	if err != nil {
		return nil, err
	}
	if a.Plate.Rect.Dx() != Width || a.Plate.Rect.Dy() != Height || a.Warning.Rect != a.Plate.Rect {
		return nil, fmt.Errorf("preview: plate or warning is not %dx%d", Width, Height)
	}
	if wave.Rect.Dx() != waveFrames*WaveW || wave.Rect.Dy() != WaveH || orbit.Rect.Dx() != orbitFrames*OrbitW || orbit.Rect.Dy() != OrbitH ||
		tr.Rect.Dx() != (idleFrames+16)*64 || tr.Rect.Dy() != 64 {
		return nil, fmt.Errorf("preview: a strip has the wrong size")
	}
	for i := 0; i < idleFrames+16; i++ {
		a.Traveller = append(a.Traveller, Strip(tr, i, 64, 64))
	}
	for l := 0; l < Lanes; l++ {
		for i := 0; i < waveFrames; i++ {
			a.Wave[l] = append(a.Wave[l], Tint(Strip(wave, i, WaveW, WaveH), LaneColor(l)))
		}
		for i := 0; i < orbitFrames; i++ {
			a.Orbit[l] = append(a.Orbit[l], Tint(Strip(orbit, i, OrbitW, OrbitH), LaneColor(l)))
		}
		text := LaneNames[l]
		m, org, err := fonts.Render(text, LabelSize)
		if err != nil {
			return nil, err
		}
		ink, err := fonts.Ink(text, LabelSize)
		if err != nil {
			return nil, err
		}
		a.labels[l] = label{m, org, ink}
	}
	cap, err := fonts.Ink("H", LabelSize)
	if err != nil {
		return nil, err
	}
	a.capHeight = -cap.Min.Y
	return a, nil
}

// Frame sizes and pivots of the effect strips.
const (
	WaveW, WaveH   = 128, 96
	WaveDX, WaveDY = 24, 16 // wave origin is the actor origin minus this
	OrbitW, OrbitH = 64, 72
	OrbitX, OrbitY = 8, 45 // lane 0 orbit frame origin in the window: pivot (32,36) at (40,81)
	TravellerSize  = 64
	LabelSize      = 11
)

// LaneNames are the labels on the opaque plates.
var LaneNames = [Lanes]string{"You", "Party", "Others"}

func decodeFrom(b []byte) (image.Image, error) { return png.Decode(bytes.NewReader(b)) }
