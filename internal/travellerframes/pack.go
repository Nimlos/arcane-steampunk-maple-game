// Package travellerframes holds the traveller's movement frames packed for
// the renderer: a compact atlas, frame rectangles, durations, tags and the
// foot anchor. Pack builds it offline from the approved 9,920x64 strip and the
// timing exported from its Lua; Load reads the embedded result. Nothing here
// imports Ebitengine, touches the file system or runs art tools at run time.
package travellerframes

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"image"
	"image/draw"
	"image/png"
)

// Layout of the packed atlas.
const (
	CellW      = 64
	CellH      = 64
	Columns    = 8
	LastStrip  = 67 // the movement frames: strip frames 1..LastStrip
	AnchorX    = 32 // foot anchor in a frame
	AnchorY    = 56
	TicksPerMs = 60 // ticks per 1000 ms
)

// loopTags are the tags that repeat; the rest play once.
var loopTags = map[string]bool{"Idle": true, "Walk": true, "Run": true}

// Timing is the strip's frame durations and tags, exported from the Lua.
type Timing struct {
	FrameW      int         `json:"frameW"`
	FrameH      int         `json:"frameH"`
	DurationsMs []int       `json:"durationsMs"`
	Tags        []TimingTag `json:"tags"`
}

// TimingTag is a one-based inclusive strip range.
type TimingTag struct {
	Name string `json:"name"`
	From int    `json:"from"`
	To   int    `json:"to"`
}

// Frame is one packed frame. Strip is its one-based number in the source strip.
type Frame struct {
	Strip      int `json:"strip"`
	X          int `json:"x"`
	Y          int `json:"y"`
	W          int `json:"w"`
	H          int `json:"h"`
	DurationMs int `json:"durationMs"`
}

// Tag is a zero-based inclusive range of atlas frames.
type Tag struct {
	Name  string `json:"name"`
	First int    `json:"first"`
	Last  int    `json:"last"`
	Loop  bool   `json:"loop"`
}

// Atlas describes the packed image.
type Atlas struct {
	Width   int     `json:"width"`
	Height  int     `json:"height"`
	AnchorX int     `json:"anchorX"`
	AnchorY int     `json:"anchorY"`
	Frames  []Frame `json:"frames"`
	Tags    []Tag   `json:"tags"`
}

// Pack copies strip frames 1..LastStrip into a grid, row by row, and returns
// the atlas image with its description. The same inputs give the same output.
func Pack(strip image.Image, t Timing) (*image.NRGBA, *Atlas, error) {
	if t.FrameW != CellW || t.FrameH != CellH {
		return nil, nil, fmt.Errorf("timing frame size %dx%d, want %dx%d", t.FrameW, t.FrameH, CellW, CellH)
	}
	if len(t.DurationsMs) < LastStrip {
		return nil, nil, fmt.Errorf("timing has %d durations, want at least %d", len(t.DurationsMs), LastStrip)
	}
	b := strip.Bounds()
	if b.Dy() != CellH || b.Dx() != CellW*len(t.DurationsMs) {
		return nil, nil, fmt.Errorf("strip is %dx%d, want %dx%d", b.Dx(), b.Dy(), CellW*len(t.DurationsMs), CellH)
	}
	rows := (LastStrip + Columns - 1) / Columns
	a := &Atlas{Width: Columns * CellW, Height: rows * CellH, AnchorX: AnchorX, AnchorY: AnchorY}
	img := image.NewNRGBA(image.Rect(0, 0, a.Width, a.Height))
	for i := 0; i < LastStrip; i++ {
		ms := t.DurationsMs[i]
		if ms <= 0 {
			return nil, nil, fmt.Errorf("strip frame %d has duration %d ms", i+1, ms)
		}
		f := Frame{Strip: i + 1, X: i % Columns * CellW, Y: i / Columns * CellH, W: CellW, H: CellH, DurationMs: ms}
		src := image.Pt(b.Min.X+i*CellW, b.Min.Y)
		draw.Draw(img, image.Rect(f.X, f.Y, f.X+CellW, f.Y+CellH), strip, src, draw.Src)
		a.Frames = append(a.Frames, f)
	}
	for _, tg := range t.Tags {
		if tg.To > LastStrip {
			continue // later tags are combat art, packed by a later card
		}
		if tg.From < 1 || tg.From > tg.To {
			return nil, nil, fmt.Errorf("tag %s has range %d-%d", tg.Name, tg.From, tg.To)
		}
		a.Tags = append(a.Tags, Tag{Name: tg.Name, First: tg.From - 1, Last: tg.To - 1, Loop: loopTags[tg.Name]})
	}
	if len(a.Tags) == 0 {
		return nil, nil, errors.New("no movement tags")
	}
	return img, a, nil
}

// Encode returns the atlas PNG and its JSON. Both are byte-for-byte stable.
func Encode(img image.Image, a *Atlas) (pngBytes, jsonBytes []byte, err error) {
	var pb bytes.Buffer
	enc := png.Encoder{CompressionLevel: png.BestCompression}
	if err = enc.Encode(&pb, img); err != nil {
		return nil, nil, err
	}
	jsonBytes, err = json.MarshalIndent(a, "", " ")
	if err != nil {
		return nil, nil, err
	}
	return pb.Bytes(), append(jsonBytes, '\n'), nil
}
