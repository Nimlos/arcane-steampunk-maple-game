// Package glasswater composes the owner-approved Glasswater station scene
// (docs/art/scenes/glasswater-station/scene.json) into placed, animated layers
// for the expedition's backdrop. It never imports Ebitengine: cmd/game draws
// what Place returns. The scene's traveller and Dewclaw layers are left out,
// because the game draws those live from the simulation.
package glasswater

import (
	"bytes"
	"encoding/json"
	"fmt"
	"image"
	"image/draw"
	_ "image/png" // registers the PNG decoder
	"io/fs"
	"strings"
)

// ScenePath is the scene definition inside the art filesystem.
const ScenePath = "scenes/glasswater-station/scene.json"

// The scene is placed for the expedition map at its fixed camera height: the
// map is 1280x368 pixels, the world viewport 306 pixels tall, so the camera
// sits at Y 62 and the scene's terrain layer is at -62.
const (
	MapW      = 1280
	MapH      = 368
	SceneCamY = 62
)

// Clip is the timing of one animation tag. The Lua sources own these numbers,
// so a test checks them against the sources and the strips.
type Clip struct {
	Frames  int
	FrameMs int
}

// Duration is the loop's length in milliseconds.
func (c Clip) Duration() int { return c.Frames * c.FrameMs }

// Clips are the tags the scene uses.
var Clips = map[string]Clip{
	"MorningSky":     {1, 1000},
	"DistantWetland": {1, 1600},
	"WaterSurface":   {16, 125},
	"VioletCurrent":  {16, 125},
	"Static":         {1, 1000},
	"static":         {1, 1000},
	"BankIvy":        {12, 250},
	"Waterline":      {16, 125},
	"BankReeds":      {32, 125},
	"Pump":           {40, 50},
	"Rise":           {40, 50},
	"Tank":           {16, 125},
}

// Animation selects a clip.
type Animation struct {
	Tag      string `json:"tag"`
	Speed    *int   `json:"speed"`
	OffsetMs int    `json:"offsetMs"`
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
}

func orDefault(p *int, d int) int {
	if p == nil {
		return d
	}
	return *p
}

// ParallaxPct is the layer's parallax percent, default 100.
func (l *Layer) ParallaxPct() int { return orDefault(l.Parallax, 100) }

// IsActor reports whether the layer draws the traveller or a Dewclaw, which
// the game draws live instead.
func (l *Layer) IsActor() bool {
	return strings.Contains(l.Image, "/first-crossing-motion/") || strings.Contains(l.Image, "Dewclaw")
}

type scene struct {
	Width, Height int
	CameraStops   []int `json:"cameraStops"`
	Layers        []Layer
}

// Sprite is a layer's frames, cut from its strip without copying.
type Sprite struct {
	Frames []*image.NRGBA
	W, H   int
	Clip   Clip
}

// Backdrop is the scene's non-actor layers with their decoded sprites.
type Backdrop struct {
	Layers  []Layer
	Sprites []Sprite
	Stops   []int // the reviewed camera X offsets
}

// Load reads the scene definition and every non-actor layer's image from art,
// the filesystem rooted at docs/art.
func Load(art fs.FS) (*Backdrop, error) {
	data, err := fs.ReadFile(art, ScenePath)
	if err != nil {
		return nil, err
	}
	var sc scene
	if err := json.Unmarshal(data, &sc); err != nil {
		return nil, fmt.Errorf("scene: %w", err)
	}
	if sc.Width != 640 || sc.Height != 360 {
		return nil, fmt.Errorf("scene is %dx%d, want 640x360", sc.Width, sc.Height)
	}
	b := &Backdrop{Stops: sc.CameraStops}
	for i := range sc.Layers {
		l := sc.Layers[i]
		if l.IsActor() {
			continue
		}
		if s := orDefault(l.Scale, 100); s != 100 {
			return nil, fmt.Errorf("layer %q: scale %d%% is not supported", l.ID, s)
		}
		img, err := readPNG(art, strings.TrimPrefix(l.Image, "docs/art/"))
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		sp, err := newSprite(&l, img)
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		b.Layers = append(b.Layers, l)
		b.Sprites = append(b.Sprites, sp)
	}
	return b, nil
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
	bd := img.Bounds()
	sp := Sprite{Clip: Clip{Frames: 1, FrameMs: 1000}}
	if l.Animation != nil {
		clip, ok := Clips[l.Animation.Tag]
		if !ok {
			return sp, fmt.Errorf("unknown animation tag %q", l.Animation.Tag)
		}
		sp.Clip = clip
	}
	if bd.Dx()%sp.Clip.Frames != 0 {
		return sp, fmt.Errorf("strip width %d is not %d equal frames", bd.Dx(), sp.Clip.Frames)
	}
	sp.W, sp.H = bd.Dx()/sp.Clip.Frames, bd.Dy()
	for f := range sp.Clip.Frames {
		r := image.Rect(f*sp.W, 0, (f+1)*sp.W, sp.H)
		sp.Frames = append(sp.Frames, img.SubImage(r).(*image.NRGBA))
	}
	return sp, nil
}

// Placement is one layer ready to draw.
type Placement struct {
	Layer int // index into Layers and Sprites
	X, Y  int // top-left in the world viewport
	Frame int // index into the sprite's Frames
}

// Place appends the placement of every layer that touches a viewW x viewH
// viewport, back to front, to dst[:0] and returns it. The camera is at
// (camX, camY) in map pixels and ms is scene time. With enough capacity it
// does not allocate.
func (b *Backdrop) Place(dst []Placement, camX, camY, viewW, viewH, ms int) []Placement {
	dst = dst[:0]
	for i := range b.Layers {
		l, sp := &b.Layers[i], &b.Sprites[i]
		pct := l.ParallaxPct()
		p := Placement{Layer: i, X: l.X - ParallaxShift(camX, pct), Y: l.Y}
		if pct > 0 {
			p.Y += SceneCamY - camY
		}
		if p.X >= viewW || p.X+sp.W <= 0 || p.Y >= viewH || p.Y+sp.H <= 0 {
			continue
		}
		if a := l.Animation; a != nil {
			p.Frame = FrameAt(sp.Clip, a, ms)
		}
		dst = append(dst, p)
	}
	return dst
}

// ParallaxShift is the rounded product of camera X and a percent, rounding
// halves up as the offline renderer's Math.round does.
func ParallaxShift(camX, pct int) int { return floorDiv(2*camX*pct+100, 200) }

func floorDiv(a, b int) int {
	q := a / b
	if a%b != 0 && (a < 0) != (b < 0) {
		q--
	}
	return q
}

// FrameAt is the clip frame for scene time ms.
func FrameAt(c Clip, a *Animation, ms int) int {
	speed := orDefault(a.Speed, 100)
	d := c.Duration()
	return ((ms*speed/100+a.OffsetMs)%d + d) % d / c.FrameMs
}

// Ms is scene time in whole milliseconds after tick ticks at 60 per second.
func Ms(tick int) int { return tick * 1000 / 60 }

// Fits reports whether the Glasswater art matches a map of w x h pixels.
func Fits(w, h int) bool { return w == MapW && h == MapH }
