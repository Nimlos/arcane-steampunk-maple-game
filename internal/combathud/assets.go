package combathud

import (
	"bytes"
	"embed"
	"image"
	"image/draw"
	"image/png"
	"sync"
)

// The approved art, byte copies of the strips under docs/art/studies.
//
//go:embed assets/*.png
var files embed.FS

// Overlay holds the sheets shared by the live HUD and the comparison study.
type Overlay struct {
	Console, Actions, Marks, Warning *image.RGBA
}

// OverlayArt returns read-only images without loading the study's backdrop,
// sample actors or inventory.
func OverlayArt() Overlay { return overlayArt() }

var overlayArt = sync.OnceValue(func() Overlay {
	return Overlay{
		Console: load("console"), Actions: load("actions"),
		Marks: load("marks"), Warning: load("warning"),
	}
})

// The files are embedded and their dimensions are checked by tests.
func load(name string) *image.RGBA {
	data, err := files.ReadFile("assets/" + name + ".png")
	if err != nil {
		panic(err)
	}
	src, err := png.Decode(bytes.NewReader(data))
	if err != nil {
		panic(err)
	}
	dst := image.NewRGBA(src.Bounds())
	draw.Draw(dst, dst.Bounds(), src, src.Bounds().Min, draw.Src)
	return dst
}

type sheets struct {
	reedbank, console, warning, dewclaw, traveller, palm, actions, goods, marks *image.RGBA
}

var art = sync.OnceValue(func() *sheets {
	h := OverlayArt()
	return &sheets{
		reedbank: load("reedbank"), console: h.Console, warning: h.Warning,
		dewclaw: load("dewclaw"), traveller: load("traveller"), palm: load("palm-wave"),
		actions: h.Actions, goods: load("goods"), marks: h.Marks,
	}
})
