// Package scenestudy composes layered scene definitions into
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

// Scene size and camera limits, in scene pixels. The Meridian Gateway scene's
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
	// A named subset such as one pose in the bellfruit sheet.
	// Zero StripFrames means the clip occupies the whole strip.
	First, StripFrames int
}

// Duration is the loop's length in milliseconds.
func (c Clip) Duration() int { return c.Frames * c.FrameMs }

// Clips mirrors the selected tags on the embedded Pixelaite strips.
var Clips = map[string]Clip{
	"Edda":          {Frames: 64, FrameMs: 100},
	"Cart":          {Frames: 16, FrameMs: 50},
	"Porter":        {Frames: 32, FrameMs: 50},
	"Winder":        {Frames: 24, FrameMs: 100},
	"Claw":          {Frames: 16, FrameMs: 100},
	"Platform":      {Frames: 24, FrameMs: 100},
	"TeaTray":       {Frames: 42, FrameMs: 100},
	"Server":        {Frames: 42, FrameMs: 100},
	"Bridge":        {Frames: 16, FrameMs: 100},
	"Runner":        {Frames: 8, FrameMs: 50},
	"Mill":          {Frames: 24, FrameMs: 100},
	"Leaves":        {Frames: 16, FrameMs: 100},
	"Kite":          {Frames: 24, FrameMs: 100},
	"Rill":          {Frames: 16, FrameMs: 100},
	"Cage":          {Frames: 48, FrameMs: 100},
	"SkyGate":       {Frames: 1, FrameMs: 1000, StripFrames: 3},
	"RoseGate":      {Frames: 1, FrameMs: 1000, First: 1, StripFrames: 3},
	"JadeGate":      {Frames: 1, FrameMs: 1000, First: 2, StripFrames: 3},
	"Captain":       {Frames: 60, FrameMs: 100},
	"Mitten":        {Frames: 80, FrameMs: 100},
	"Pies":          {Frames: 80, FrameMs: 100},
	"Quay":          {Frames: 8, FrameMs: 125},
	"Regulator":     {Frames: 40, FrameMs: 100},
	"Standard":      {Frames: 32, FrameMs: 100},
	"Steam":         {Frames: 48, FrameMs: 100},
	"Loop":          {Frames: 12, FrameMs: 200}, // Shipyard derrick
	"FreightLift":   {Frames: 120, FrameMs: 20},
	"FernCycle":     {Frames: 12, FrameMs: 200},
	"FernCascade":   {Frames: 12, FrameMs: 100},
	"Ripples":       {Frames: 32, FrameMs: 100},
	"Fork":          {Frames: 48, FrameMs: 100},
	"Aperture":      {Frames: 60, FrameMs: 100},
	"Ticket":        {Frames: 60, FrameMs: 100},
	"Pass":          {Frames: 72, FrameMs: 100},
	"Pack":          {Frames: 72, FrameMs: 100},
	"Welcome":       {Frames: 60, FrameMs: 100},
	"Breeze":        {Frames: 32, FrameMs: 100},
	"Bouquet":       {Frames: 48, FrameMs: 100},
	"Inspect":       {Frames: 72, FrameMs: 100},
	"Signature":     {Frames: 60, FrameMs: 100},
	"Survey":        {Frames: 80, FrameMs: 100},
	"Delivery":      {Frames: 8, FrameMs: 100},
	"Swifts":        {Frames: 24, FrameMs: 100},
	"Vapour":        {Frames: 48, FrameMs: 100},
	"Valve":         {Frames: 60, FrameMs: 100},
	"Crank":         {Frames: 60, FrameMs: 100},
	"Ledger":        {Frames: 80, FrameMs: 100},
	"WaterSurface":  {Frames: 16, FrameMs: 125},
	"VioletCurrent": {Frames: 16, FrameMs: 125},
	"Serving":       {Frames: 72, FrameMs: 100},
	"Thanks":        {Frames: 72, FrameMs: 100},
	"Leaf":          {Frames: 80, FrameMs: 100},
	"Lesson":        {Frames: 80, FrameMs: 100},
	"Watch":         {Frames: 60, FrameMs: 100},
	"Focus":         {Frames: 48, FrameMs: 100},
	"Swing":         {Frames: 48, FrameMs: 100},
	"Kettle":        {Frames: 40, FrameMs: 100},
	"VoyageDoor":    {Frames: 2, FrameMs: 13000},
	"Mooring":       {Frames: 60, FrameMs: 100},
	"Canopy":        {Frames: 40, FrameMs: 100},
	"Leap":          {Frames: 60, FrameMs: 100},
	"Hover":         {Frames: 48, FrameMs: 100},
	"Falling":       {Frames: 60, FrameMs: 100},
	"Vein":          {Frames: 40, FrameMs: 100},
	"Runoff":        {Frames: 8, FrameMs: 125},
	"Crown":         {Frames: 48, FrameMs: 100},
	"Plume":         {Frames: 40, FrameMs: 100},
	"Falls":         {Frames: 12, FrameMs: 100},
	"Pendants":      {Frames: 48, FrameMs: 100},
	"Moth":          {Frames: 60, FrameMs: 100},
	"Sap":           {Frames: 40, FrameMs: 100},
	"Blossom":       {Frames: 48, FrameMs: 100},
	"BankReeds":     {Frames: 32, FrameMs: 125},
	"ripe":          {Frames: 1, FrameMs: 1000, StripFrames: 3},
	"tainted":       {Frames: 1, FrameMs: 1000, First: 1, StripFrames: 3},
	"bitten":        {Frames: 1, FrameMs: 1000, First: 2, StripFrames: 3},
	"Fountain":      {Frames: 12, FrameMs: 125},
	"Koi":           {Frames: 36, FrameMs: 100},
	"Trunk":         {Frames: 32, FrameMs: 80},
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

// Motion moves and fades a layer independently of its animation strip.
type Motion struct {
	PeriodMs int         `json:"periodMs"`
	OffsetMs int         `json:"offsetMs"`
	Keys     []MotionKey `json:"keys"`
}

// MotionKey gives the pixel offsets and opacity percentage at one point in a loop.
type MotionKey struct {
	Ms, DX, DY, Alpha int
}

func (k MotionKey) MarshalJSON() ([]byte, error) {
	return json.Marshal([4]int{k.Ms, k.DX, k.DY, k.Alpha})
}

// UnmarshalJSON reads exactly [ms, dx, dy, alpha]. Decoding into a fixed
// array would silently truncate long keys and pad short ones with zeros.
func (k *MotionKey) UnmarshalJSON(data []byte) error {
	var values []*int
	if err := json.Unmarshal(data, &values); err != nil {
		return err
	}
	if len(values) != 4 || values[0] == nil || values[1] == nil || values[2] == nil || values[3] == nil {
		return fmt.Errorf("expected motion key [ms, dx, dy, alpha]")
	}
	*k = MotionKey{*values[0], *values[1], *values[2], *values[3]}
	return nil
}

func (m *Motion) validate() error {
	if m.PeriodMs < 1 || m.PeriodMs > 3600000 || m.OffsetMs < 0 || m.OffsetMs > 3600000 {
		return fmt.Errorf("invalid motion period %d or offset %d", m.PeriodMs, m.OffsetMs)
	}
	if len(m.Keys) < 2 || len(m.Keys) > 64 || m.Keys[0].Ms != 0 {
		return fmt.Errorf("motion requires 2 to 64 keys starting at 0 ms")
	}
	prev := -1
	for i, k := range m.Keys {
		if k.Ms <= prev || k.Ms >= m.PeriodMs {
			return fmt.Errorf("motion key %d must follow the previous key and precede the period", i)
		}
		if k.DX < -4096 || k.DX > 4096 || k.DY < -4096 || k.DY > 4096 || k.Alpha < 0 || k.Alpha > 100 {
			return fmt.Errorf("motion key %d has invalid offsets or opacity", i)
		}
		prev = k.Ms
	}
	return nil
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
	Motion    *Motion    `json:"motion"`
	Shadows   []Shadow   `json:"shadows"`
	FlipX     bool       `json:"flipX"`
	Gap       [2]int     `json:"gap"` // transparent interval [left,right) after scaling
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
	st, err := LoadLayers(art, ScenePath, SceneW, SceneH)
	if err != nil {
		return nil, err
	}
	ref, err := readPNG(art, ReferencePath)
	if err != nil {
		return nil, err
	}
	st.Reference = resample(ref, ref.Bounds(), SceneW, SceneH)
	return st, nil
}

type source struct {
	path, tag string
	scale     int
	flipX     bool
	gap       [2]int
}

// Loader shares decoded frames between scenes from the same art filesystem.
// Discard it after loading to release the cache. Treat frame pixels as read-only.
type Loader struct {
	art     fs.FS
	decoded map[source]Sprite
}

func NewLoader(art fs.FS) *Loader {
	return &Loader{art: art, decoded: make(map[source]Sprite)}
}

// LoadLayers loads a single playable scene without the comparison painting.
func LoadLayers(art fs.FS, path string, width, height int) (*Study, error) {
	return NewLoader(art).LoadLayers(path, width, height)
}

func (d *Loader) LoadLayers(path string, width, height int) (*Study, error) {
	data, err := fs.ReadFile(d.art, path)
	if err != nil {
		return nil, err
	}
	st := &Study{}
	if err := json.Unmarshal(data, &st.Scene); err != nil {
		return nil, fmt.Errorf("scene: %w", err)
	}
	if st.Scene.Width != width || st.Scene.Height != height {
		return nil, fmt.Errorf("scene is %dx%d, want %dx%d", st.Scene.Width, st.Scene.Height, width, height)
	}
	// Repeated foliage and prop layers share decoded frames, but each
	// placement has its own phase and position.
	for i := range st.Scene.Layers {
		l := &st.Scene.Layers[i]
		if l.Motion != nil {
			if err := l.Motion.validate(); err != nil {
				return nil, fmt.Errorf("layer %q: %w", l.ID, err)
			}
		}
		key := source{path: l.Image, scale: l.ScalePct(), flipX: l.FlipX, gap: l.Gap}
		if l.Animation != nil {
			key.tag = l.Animation.Tag
		}
		if sp, ok := d.decoded[key]; ok {
			st.Sprites = append(st.Sprites, sp)
			continue
		}
		img, err := readPNG(d.art, strings.TrimPrefix(l.Image, "docs/art/"))
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		sp, err := newSprite(l, img)
		if err != nil {
			return nil, fmt.Errorf("layer %q: %w", l.ID, err)
		}
		d.decoded[key] = sp
		st.Sprites = append(st.Sprites, sp)
	}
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
	if out, ok := img.(*image.NRGBA); ok {
		return out, nil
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
		count := clip.StripFrames
		if count == 0 {
			count = clip.Frames
		}
		if b.Dx()%count != 0 || clip.First+clip.Frames > count {
			return sp, fmt.Errorf("strip width %d is not %d equal frames", b.Dx(), count)
		}
		sp.Clip, frames, frameW = clip, clip.Frames, b.Dx()/count
	}
	k := l.ScalePct()
	sp.W = max(1, (frameW*k+50)/100)
	sp.H = max(1, (b.Dy()*k+50)/100)
	for f := sp.Clip.First; f < sp.Clip.First+frames; f++ {
		src := image.Rect(f*frameW, 0, (f+1)*frameW, b.Dy())
		frame := resample(img, src, sp.W, sp.H)
		if l.FlipX {
			for y := range sp.H {
				for x := range sp.W / 2 {
					right := sp.W - 1 - x
					leftPixel := frame.NRGBAAt(x, y)
					frame.SetNRGBA(x, y, frame.NRGBAAt(right, y))
					frame.SetNRGBA(right, y, leftPixel)
				}
			}
		}
		if l.Gap != [2]int{} {
			left, right := l.Gap[0], l.Gap[1]
			if left < 0 || left >= right || right > sp.W {
				return Sprite{}, fmt.Errorf("invalid layer gap %v for width %d", l.Gap, sp.W)
			}
			draw.Draw(frame, image.Rect(left, 0, right, sp.H), image.Transparent, image.Point{}, draw.Src)
		}
		sp.Frames = append(sp.Frames, frame)
	}
	return sp, nil
}

// resample copies src out of img at w by h. The same size is a plain copy;
// a smaller size averages each source box (the reference); a layer scale
// samples the nearest source pixel, as the offline renderer does.
func resample(img *image.NRGBA, src image.Rectangle, w, h int) *image.NRGBA {
	out := image.NewNRGBA(image.Rect(0, 0, w, h))
	sw, sh := src.Dx(), src.Dy()
	if sw == w && sh == h {
		draw.Draw(out, out.Bounds(), img, src.Min, draw.Src)
		return out
	}
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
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
