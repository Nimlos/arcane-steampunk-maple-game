// Package scenestudy composes the Meridian Gateway scene definition into
// placed, animated layers at a given camera and tick. It never imports
// Ebitengine: cmd/game draws what Place returns.
package scenestudy

import (
	"bytes"
	"encoding/json"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	_ "image/png" // registers the PNG decoder
	"io/fs"
	"strings"
)

// Scene size and camera limits, in scene pixels. The scene definition's
// preview slider spans CamLimit either way.
const (
	SceneW   = 336
	SceneH   = 189
	CamLimit = 64
)

// ScenePath is the scene definition inside the art filesystem.
const ScenePath = "scenes/meridian-gateway/scene.json"

// ReferencePath is the approved target the scene is compared against.
const ReferencePath = "targets/meridian-sunset-v2.png"

// Clip is the timing of one animation tag. The Lua sources own these
// numbers, so a test checks each against its strip: the strip holds Frames
// equal-width frames.
type Clip struct {
	Frames  int
	FrameMs int
}

// Duration is the loop's length in milliseconds.
func (c Clip) Duration() int { return c.Frames * c.FrameMs }

// Clips are the tags the scene uses: koi.lua loops 36 frames of 100 ms and
// trunk.lua loops 32 frames of 80 ms.
var Clips = map[string]Clip{
	"Koi":   {Frames: 36, FrameMs: 100},
	"Trunk": {Frames: 32, FrameMs: 80},
}

// Shadow is a contact rectangle in the layer's local pixels.
type Shadow struct {
	X, Y, W, H int
	Color      color.NRGBA
}

// UnmarshalJSON reads [x, y, w, h, "#rrggbbaa"].
func (s *Shadow) UnmarshalJSON(b []byte) error {
	var raw [5]json.RawMessage
	if err := json.Unmarshal(b, &raw); err != nil {
		return err
	}
	for i, dst := range []*int{&s.X, &s.Y, &s.W, &s.H} {
		if err := json.Unmarshal(raw[i], dst); err != nil {
			return err
		}
	}
	var hex string
	if err := json.Unmarshal(raw[4], &hex); err != nil {
		return err
	}
	var c [4]uint8
	if _, err := fmt.Sscanf(hex, "#%02x%02x%02x%02x", &c[0], &c[1], &c[2], &c[3]); err != nil {
		return fmt.Errorf("shadow color %q: %w", hex, err)
	}
	s.Color = color.NRGBA{R: c[0], G: c[1], B: c[2], A: c[3]}
	return nil
}

// Animation selects a clip and how the layer crosses the scene.
type Animation struct {
	Tag      string `json:"tag"`
	Speed    *int   `json:"speed"`
	OffsetMs int    `json:"offsetMs"`
	TravelMs int    `json:"travelMs"`
}

// Layer is one entry of the scene definition, back to front.
type Layer struct {
	ID        string     `json:"id"`
	Image     string     `json:"image"`
	X         int        `json:"x"`
	Y         int        `json:"y"`
	Scale     *int       `json:"scale"`
	Opacity   *int       `json:"opacity"`
	Parallax  *int       `json:"parallax"`
	Animation *Animation `json:"animation"`
	Shadows   []Shadow   `json:"shadows"`
}

// ScalePct, OpacityPct and ParallaxPct apply the documented defaults.
func (l *Layer) ScalePct() int    { return orDefault(l.Scale, 100) }
func (l *Layer) OpacityPct() int  { return orDefault(l.Opacity, 100) }
func (l *Layer) ParallaxPct() int { return orDefault(l.Parallax, 100) }

func orDefault(p *int, d int) int {
	if p == nil {
		return d
	}
	return *p
}

// Scene is the parsed scene definition.
type Scene struct {
	Title  string  `json:"title"`
	Target string  `json:"target"`
	Width  int     `json:"width"`
	Height int     `json:"height"`
	Layers []Layer `json:"layers"`
}

// Sprite is a layer's pixels: one image, or one image per animation frame,
// already scaled to the layer's size by nearest-neighbour sampling.
type Sprite struct {
	Frames []*image.NRGBA
	W, H   int
	Clip   Clip
}

// Study is the scene with its decoded sprites and the reference frame.
type Study struct {
	Scene     Scene
	Sprites   []Sprite
	Reference *image.NRGBA // the approved target at SceneW x SceneH
}

// Load reads the scene definition and every image from art, the filesystem
// rooted at docs/art.
func Load(art fs.FS) (*Study, error) {
	data, err := fs.ReadFile(art, ScenePath)
	if err != nil {
		return nil, err
	}
	st := &Study{}
	if err := json.Unmarshal(data, &st.Scene); err != nil {
		return nil, fmt.Errorf("scene: %w", err)
	}
	if st.Scene.Width != SceneW || st.Scene.Height != SceneH {
		return nil, fmt.Errorf("scene is %dx%d, want %dx%d", st.Scene.Width, st.Scene.Height, SceneW, SceneH)
	}
	for i := range st.Scene.Layers {
		l := &st.Scene.Layers[i]
		img, err := readPNG(art, strings.TrimPrefix(l.Image, "docs/art/"))
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		sp, err := newSprite(l, img)
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		st.Sprites = append(st.Sprites, sp)
	}
	ref, err := readPNG(art, ReferencePath)
	if err != nil {
		return nil, err
	}
	st.Reference = resample(ref, ref.Bounds(), SceneW, SceneH)
	return st, nil
}

func readPNG(art fs.FS, name string) (*image.NRGBA, error) {
	data, err := fs.ReadFile(art, name)
	if err != nil {
		return nil, err
	}
	img, _, err := image.Decode(bytes.NewReader(data))
	if err != nil {
		return nil, fmt.Errorf("%s: %w", name, err)
	}
	out := image.NewNRGBA(img.Bounds())
	draw.Draw(out, out.Bounds(), img, img.Bounds().Min, draw.Src)
	return out, nil
}

func newSprite(l *Layer, img *image.NRGBA) (Sprite, error) {
	b := img.Bounds()
	frames, frameW := 1, b.Dx()
	sp := Sprite{}
	if l.Animation != nil {
		clip, ok := Clips[l.Animation.Tag]
		if !ok {
			return sp, fmt.Errorf("unknown animation tag %q", l.Animation.Tag)
		}
		if b.Dx()%clip.Frames != 0 {
			return sp, fmt.Errorf("strip width %d is not %d equal frames", b.Dx(), clip.Frames)
		}
		sp.Clip, frames, frameW = clip, clip.Frames, b.Dx()/clip.Frames
	}
	k := l.ScalePct()
	sp.W = max(1, (frameW*k+50)/100)
	sp.H = max(1, (b.Dy()*k+50)/100)
	for f := 0; f < frames; f++ {
		src := image.Rect(f*frameW, 0, (f+1)*frameW, b.Dy())
		sp.Frames = append(sp.Frames, resample(img, src, sp.W, sp.H))
	}
	return sp, nil
}

// resample copies src out of img at w by h. The same size is a plain copy;
// a smaller size averages each source box (the reference); a layer scale
// samples the nearest source pixel, as the offline renderer does.
func resample(img *image.NRGBA, src image.Rectangle, w, h int) *image.NRGBA {
	out := image.NewNRGBA(image.Rect(0, 0, w, h))
	sw, sh := src.Dx(), src.Dy()
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			if sw == w && sh == h {
				out.SetNRGBA(x, y, img.NRGBAAt(src.Min.X+x, src.Min.Y+y))
				continue
			}
			if sw >= 2*w && sh >= 2*h {
				out.SetNRGBA(x, y, average(img, src.Min.X+x*sw/w, src.Min.Y+y*sh/h,
					src.Min.X+(x+1)*sw/w, src.Min.Y+(y+1)*sh/h))
				continue
			}
			out.SetNRGBA(x, y, img.NRGBAAt(src.Min.X+(2*x+1)*sw/(2*w), src.Min.Y+(2*y+1)*sh/(2*h)))
		}
	}
	return out
}

func average(img *image.NRGBA, x0, y0, x1, y1 int) color.NRGBA {
	var r, g, b, a, n int
	for y := y0; y < y1; y++ {
		for x := x0; x < x1; x++ {
			c := img.NRGBAAt(x, y)
			r, g, b, a, n = r+int(c.R)*int(c.A), g+int(c.G)*int(c.A), b+int(c.B)*int(c.A), a+int(c.A), n+1
		}
	}
	if a == 0 || n == 0 {
		return color.NRGBA{}
	}
	return color.NRGBA{R: uint8(r / a), G: uint8(g / a), B: uint8(b / a), A: uint8(a / n)}
}
