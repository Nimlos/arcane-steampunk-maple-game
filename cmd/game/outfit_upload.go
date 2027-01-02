package main

import (
	"image"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/avatar"

	"github.com/hajimehoshi/ebiten/v2"
)

// Group the edited rectangles on a small staging texture. The moving-combat
// sheet alone has 2,750 poses. Writing each rectangle to WebGL separately
// can stall the entire application when the player confirms a change.
const uploadSide = 1024

type outfitUpload struct {
	pixels   []byte
	src      *ebiten.Image
	vertices []ebiten.Vertex
	indices  []uint16
}

func newOutfitUpload() *outfitUpload {
	return &outfitUpload{pixels: make([]byte, 4*uploadSide*uploadSide), src: ebiten.NewImage(uploadSide, uploadSide)}
}

func (b *outfitUpload) apply(dst *ebiten.Image, profile *avatar.Template, look appearance.Look) error {
	x, y, height := 0, 0, 0
	flush := func() {
		if len(b.indices) == 0 {
			return
		}
		src := b.src.RecyclableSubImage(image.Rect(0, 0, uploadSide, y+height))
		src.WritePixels(b.pixels[:4*uploadSide*(y+height)])
		// Copy transparent pixels too, for example when cutting long hair short.
		dst.DrawTriangles(b.vertices, b.indices, src, &ebiten.DrawTrianglesOptions{Blend: ebiten.BlendCopy})
		src.Recycle()
		b.vertices, b.indices = b.vertices[:0], b.indices[:0]
		x, y, height = 0, 0, 0
	}
	err := profile.Paint(dst.Bounds(), look, func(r image.Rectangle, pixels []byte) {
		w, h := r.Dx(), r.Dy()
		if x+w > uploadSide {
			x, y, height = 0, y+height, 0
		}
		if y+h > uploadSide || len(b.vertices) >= 65532 {
			flush()
		}
		for j := range h {
			copy(b.pixels[4*((y+j)*uploadSide+x):], pixels[j*w*4:(j+1)*w*4])
		}
		i := uint16(len(b.vertices))
		for _, p := range [...]image.Point{{0, 0}, {w, 0}, {0, h}, {w, h}} {
			b.vertices = append(b.vertices, ebiten.Vertex{
				DstX: float32(r.Min.X + p.X), DstY: float32(r.Min.Y + p.Y),
				SrcX: float32(x + p.X), SrcY: float32(y + p.Y),
				ColorR: 1, ColorG: 1, ColorB: 1, ColorA: 1})
		}
		b.indices = append(b.indices, i, i+1, i+2, i+1, i+2, i+3)
		x += w
		height = max(height, h)
	})
	if err != nil {
		return err
	}
	flush()
	return nil
}
