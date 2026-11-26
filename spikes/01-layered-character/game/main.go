// Spike: a layered character in Ebitengine.
//
// The character is a base body plus gear parts. Each part is a set of layer sheets that share
// one canvas and one frame list (see ../art/skeleton.lua). When the equipment changes, the
// character composites every frame once into a cache, and Draw only blits the cached frame.
//
// Controls: left and right (or A and D, or the gamepad) walk. 1, 2, and 3 (or the gamepad face
// buttons) toggle the hat, the coat, and the sword.
//
// go run . -screenshot out.png   renders a few seconds of scripted input, saves the screen, and exits.
package main

import (
	"bytes"
	"embed"
	"encoding/json"
	"flag"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"log"
	"os"
	"slices"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
	"github.com/hajimehoshi/ebiten/v2/vector"
)

const (
	screenW, screenH = 640, 360
	groundY          = 300
	tps              = 60
	walkSpeed        = 1 // px per tick
)

//go:embed assets
var assetFS embed.FS

type manifest struct {
	W, H   int
	Frames []struct {
		Ms int `json:"ms"`
	}
	Tags  map[string][2]int   `json:"tags"`
	Order []string            `json:"order"`
	Parts map[string][]string `json:"parts"`
}

// library holds every layer of every part, cut into frames.
type library struct {
	m      manifest
	layers map[string][]*ebiten.Image // "part/layer" -> frames
}

func loadLibrary() (*library, error) {
	raw, err := assetFS.ReadFile("assets/manifest.json")
	if err != nil {
		return nil, err
	}
	lib := &library{layers: map[string][]*ebiten.Image{}}
	if err := json.Unmarshal(raw, &lib.m); err != nil {
		return nil, err
	}
	for part, layers := range lib.m.Parts {
		for _, layer := range layers {
			b, err := assetFS.ReadFile(fmt.Sprintf("assets/%s/%s.png", part, layer))
			if err != nil {
				return nil, err
			}
			img, err := png.Decode(bytes.NewReader(b))
			if err != nil {
				return nil, err
			}
			sheet := ebiten.NewImageFromImage(img)
			frames := make([]*ebiten.Image, len(lib.m.Frames))
			for i := range frames {
				r := image.Rect(i*lib.m.W, 0, (i+1)*lib.m.W, lib.m.H)
				frames[i] = sheet.SubImage(r).(*ebiten.Image)
			}
			lib.layers[part+"/"+layer] = frames
		}
	}
	return lib, nil
}

// compose draws the given parts into one image per frame, in the skeleton's layer order.
func (l *library) compose(parts []string) []*ebiten.Image {
	out := make([]*ebiten.Image, len(l.m.Frames))
	for i := range out {
		img := ebiten.NewImage(l.m.W, l.m.H)
		for _, layer := range l.m.Order {
			for _, part := range parts {
				if frames, ok := l.layers[part+"/"+layer]; ok {
					img.DrawImage(frames[i], nil)
				}
			}
		}
		out[i] = img
	}
	return out
}

// character is one figure: equipment, position, and animation state. All state moves in ticks.
type character struct {
	lib    *library
	gear   map[string]bool // "hat", "coat", "sword"
	cache  []*ebiten.Image
	x      int // feet position in screen pixels
	left   bool
	anim   string
	frame  int // index into the manifest frames
	timer  int // ticks left on the current frame
	redraw bool
}

func newCharacter(lib *library, x int, gear ...string) *character {
	c := &character{lib: lib, gear: map[string]bool{}, x: x, anim: "stand", redraw: true}
	for _, g := range gear {
		c.gear[g] = true
	}
	c.setAnim("stand")
	return c
}

func (c *character) toggle(part string) {
	c.gear[part] = !c.gear[part]
	c.redraw = true
}

func (c *character) setAnim(name string) {
	if c.anim == name && c.timer > 0 {
		return
	}
	c.anim = name
	c.frame = c.lib.m.Tags[name][0]
	c.timer = c.ticks(c.frame)
}

func (c *character) ticks(frame int) int {
	return max(1, c.lib.m.Frames[frame].Ms*tps/1000)
}

func (c *character) update(dir int) {
	if dir != 0 {
		c.x += dir * walkSpeed
		c.left = dir < 0
		c.setAnim("walk")
	} else {
		c.setAnim("stand")
	}
	c.timer--
	if c.timer <= 0 {
		tag := c.lib.m.Tags[c.anim]
		c.frame++
		if c.frame > tag[1] {
			c.frame = tag[0]
		}
		c.timer = c.ticks(c.frame)
	}
}

func (c *character) draw(dst *ebiten.Image, scale float64) {
	if c.redraw {
		parts := []string{"body"}
		for _, g := range []string{"hat", "coat", "sword"} {
			if c.gear[g] {
				parts = append(parts, g)
			}
		}
		c.cache = c.lib.compose(parts)
		c.redraw = false
	}
	op := &ebiten.DrawImageOptions{}
	w := float64(c.lib.m.W)
	if c.left {
		op.GeoM.Scale(-1, 1)
		op.GeoM.Translate(w, 0)
	}
	// The skeleton's feet anchor is (32, 60): put it on the ground at x.
	op.GeoM.Translate(-32, -60)
	op.GeoM.Scale(scale, scale)
	op.GeoM.Translate(float64(c.x), groundY)
	dst.DrawImage(c.cache[c.frame], op)
}

type game struct {
	lib        *library
	player     *character
	lineup     []*character
	tick       int
	screenshot string
}

// scripted returns the input for tick t in screenshot mode: walk right, toggle gear, walk left.
func scripted(t int) (dir int, toggle string) {
	switch {
	case t < 40:
		return 1, ""
	case t == 40:
		return 0, "hat"
	case t == 41:
		return 0, "sword"
	case t < 70:
		return -1, ""
	}
	return 0, ""
}

func (g *game) Update() error {
	g.tick++
	dir, toggle := 0, ""
	if g.screenshot != "" {
		dir, toggle = scripted(g.tick)
	} else {
		dir, toggle = readInput()
	}
	if toggle != "" {
		g.player.toggle(toggle)
	}
	g.player.update(dir)
	g.player.x = min(max(g.player.x, 20), screenW-20)
	for _, c := range g.lineup {
		c.update(0)
	}
	return nil
}

func readInput() (dir int, toggle string) {
	if ebiten.IsKeyPressed(ebiten.KeyArrowLeft) || ebiten.IsKeyPressed(ebiten.KeyA) {
		dir--
	}
	if ebiten.IsKeyPressed(ebiten.KeyArrowRight) || ebiten.IsKeyPressed(ebiten.KeyD) {
		dir++
	}
	for _, id := range ebiten.AppendGamepadIDs(nil) {
		if ebiten.IsStandardGamepadButtonPressed(id, ebiten.StandardGamepadButtonLeftLeft) {
			dir--
		}
		if ebiten.IsStandardGamepadButtonPressed(id, ebiten.StandardGamepadButtonLeftRight) {
			dir++
		}
		switch {
		case inpututil.IsStandardGamepadButtonJustPressed(id, ebiten.StandardGamepadButtonRightLeft):
			toggle = "hat"
		case inpututil.IsStandardGamepadButtonJustPressed(id, ebiten.StandardGamepadButtonRightTop):
			toggle = "coat"
		case inpututil.IsStandardGamepadButtonJustPressed(id, ebiten.StandardGamepadButtonRightRight):
			toggle = "sword"
		}
	}
	switch {
	case inpututil.IsKeyJustPressed(ebiten.Key1):
		toggle = "hat"
	case inpututil.IsKeyJustPressed(ebiten.Key2):
		toggle = "coat"
	case inpututil.IsKeyJustPressed(ebiten.Key3):
		toggle = "sword"
	}
	return max(-1, min(1, dir)), toggle
}

func (g *game) Draw(screen *ebiten.Image) {
	screen.Fill(color.RGBA{0x2b, 0x3a, 0x3f, 0xff})
	vector.DrawFilledRect(screen, 0, groundY, screenW, screenH-groundY, color.RGBA{0x4a, 0x3b, 0x33, 0xff}, false)
	vector.DrawFilledRect(screen, 0, groundY, screenW, 2, color.RGBA{0xb8, 0x8a, 0x3a, 0xff}, false)
	for _, c := range g.lineup {
		c.draw(screen, 1)
	}
	g.player.draw(screen, 1)

	var on []string
	for _, p := range []string{"hat", "coat", "sword"} {
		if g.player.gear[p] {
			on = append(on, p)
		}
	}
	slices.Sort(on)
	ebitenutil.DebugPrint(screen, fmt.Sprintf("Arrows/A-D walk  1 hat  2 coat  3 sword\nworn: %v  anim: %s  frame: %d",
		on, g.player.anim, g.player.frame))

	if g.screenshot != "" && g.tick >= 90 {
		save(screen, g.screenshot)
		os.Exit(0)
	}
}

func save(screen *ebiten.Image, path string) {
	b := screen.Bounds()
	img := image.NewRGBA(b)
	screen.ReadPixels(img.Pix)
	f, err := os.Create(path)
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()
	if err := png.Encode(f, img); err != nil {
		log.Fatal(err)
	}
}

func (g *game) Layout(int, int) (int, int) { return screenW, screenH }

func main() {
	shot := flag.String("screenshot", "", "save a screenshot after scripted input and exit")
	flag.Parse()

	lib, err := loadLibrary()
	if err != nil {
		log.Fatal(err)
	}
	g := &game{
		lib:        lib,
		player:     newCharacter(lib, 320, "coat"),
		screenshot: *shot,
	}
	// A line-up of every combination, so the layering is visible at a glance.
	for i, gear := range [][]string{{}, {"hat"}, {"coat"}, {"sword"}, {"hat", "coat", "sword"}} {
		g.lineup = append(g.lineup, newCharacter(lib, 60+i*50, gear...))
	}

	ebiten.SetWindowSize(screenW*2, screenH*2)
	ebiten.SetWindowTitle("Spike: layered character")
	ebiten.SetTPS(tps)
	if err := ebiten.RunGame(g); err != nil {
		log.Fatal(err)
	}
}
