package travellerframes

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"fmt"
	"image"
	"image/png"
	"sync"
)

//go:embed atlas.png
var atlasPNG []byte

//go:embed atlas.json
var atlasJSON []byte

var (
	once    sync.Once
	loaded  *Atlas
	loadImg image.Image
	loadErr error
)

// Load decodes the embedded atlas once and returns it with its image. The
// renderer builds one texture from the image and draws frames by Rect.
func Load() (*Atlas, image.Image, error) {
	once.Do(func() {
		var a Atlas
		if err := json.Unmarshal(atlasJSON, &a); err != nil {
			loadErr = fmt.Errorf("travellerframes: atlas.json: %w", err)
			return
		}
		img, err := png.Decode(bytes.NewReader(atlasPNG))
		if err != nil {
			loadErr = fmt.Errorf("travellerframes: atlas.png: %w", err)
			return
		}
		if b := img.Bounds(); b.Dx() != a.Width || b.Dy() != a.Height {
			loadErr = fmt.Errorf("travellerframes: image is %dx%d, atlas says %dx%d", b.Dx(), b.Dy(), a.Width, a.Height)
			return
		}
		loaded, loadImg = &a, img
	})
	return loaded, loadImg, loadErr
}

//go:embed field.png
var fieldPNG []byte

var fieldAtlas = sync.OnceValues(func() (image.Image, error) {
	return png.Decode(bytes.NewReader(fieldPNG))
})

// FieldAtlas shares the original clock and frame rectangles with all studies.
func FieldAtlas() (*Atlas, image.Image, error) {
	a, _, err := Load()
	if err != nil {
		return nil, nil, err
	}
	img, err := fieldAtlas()
	if err != nil {
		return nil, nil, err
	}
	if img.Bounds() != image.Rect(0, 0, a.Width, a.Height) {
		return nil, nil, fmt.Errorf("travellerframes: unexpected field atlas bounds %v", img.Bounds())
	}
	return a, img, nil
}

// Rect is the rectangle of atlas frame i in the atlas image.
func (a *Atlas) Rect(i int) image.Rectangle {
	f := a.Frames[i]
	return image.Rect(f.X, f.Y, f.X+f.W, f.Y+f.H)
}

// Tag returns the tag with that name.
func (a *Atlas) Tag(name string) (Tag, bool) {
	for _, t := range a.Tags {
		if t.Name == name {
			return t, true
		}
	}
	return Tag{}, false
}

// Pose returns the atlas frame a tag shows after the given number of 60 Hz
// ticks, and whether a one-shot tag has finished (it then holds its last
// frame). Time is exact: ticks*1000/60 ms is compared in integers, never
// rounded per tick. Looping tags wrap.
func (a *Atlas) Pose(tag Tag, ticks int) (frame int, done bool) {
	return a.PoseAt(tag, ticks*1000)
}

// PoseAt is Pose for a time t in milliseconds times TicksPerMs (so one tick is
// 1000). A renderer that plays a stride by distance rather than by time
// passes the exact time the distance stands for.
func (a *Atlas) PoseAt(tag Tag, t int) (frame int, done bool) {
	total := 0
	for i := tag.First; i <= tag.Last; i++ {
		total += a.Frames[i].DurationMs
	}
	span := total * TicksPerMs
	if tag.Loop {
		t %= span
	} else if t >= span {
		return tag.Last, true
	}
	for i := tag.First; i <= tag.Last; i++ {
		d := a.Frames[i].DurationMs * TicksPerMs
		if t < d {
			return i, false
		}
		t -= d
	}
	return tag.Last, !tag.Loop
}
