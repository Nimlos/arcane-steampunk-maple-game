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

type sheets struct {
	reedbank, console, warning, dewclaw, traveller, palm, actions, goods, marks *image.RGBA
}

// art decodes the embedded sheets once. A sheet that does not decode panics:
// the files are built in and covered by tests.
var art = sync.OnceValue(func() *sheets {
	load := func(name string) *image.RGBA {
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
	return &sheets{
		reedbank: load("reedbank"), console: load("console"), warning: load("warning"),
		dewclaw: load("dewclaw"), traveller: load("traveller"), palm: load("palm-wave"),
		actions: load("actions"), goods: load("goods"), marks: load("marks"),
	}
})
