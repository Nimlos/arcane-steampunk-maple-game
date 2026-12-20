package travellerframes

import (
	"bytes"
	"encoding/json"
	"go/parser"
	"go/token"
	"image"
	"image/color"
	"image/png"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func readStrip(t *testing.T) image.Image {
	t.Helper()
	f, err := os.Open("../../docs/art/studies/first-crossing-motion/traveller.png")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	return img
}

func readTiming(t *testing.T) Timing {
	t.Helper()
	raw, err := os.ReadFile("timing.json")
	if err != nil {
		t.Fatal(err)
	}
	var tm Timing
	if err := json.Unmarshal(raw, &tm); err != nil {
		t.Fatal(err)
	}
	return tm
}

func build(t *testing.T) (p, j []byte) {
	t.Helper()
	img, a, err := Pack(readStrip(t), readTiming(t))
	if err != nil {
		t.Fatal(err)
	}
	p, j, err = Encode(img, a)
	if err != nil {
		t.Fatal(err)
	}
	return p, j
}

// Rebuild twice and compare bytes, then compare with the committed atlas.
func TestRebuildIsByteIdentical(t *testing.T) {
	p1, j1 := build(t)
	p2, j2 := build(t)
	if !bytes.Equal(p1, p2) || !bytes.Equal(j1, j2) {
		t.Fatal("two rebuilds differ")
	}
	if !bytes.Equal(p1, atlasPNG) || !bytes.Equal(j1, atlasJSON) {
		t.Fatal("embedded atlas is stale: run go run ./cmd/travellerpack")
	}
}

// The expected values below are the README playback table, written out
// independently of timing.json.
func TestTagsAndDurationsMatchOriginal(t *testing.T) {
	a, _, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	want := []struct {
		name        string
		from, to    int // one-based strip frames
		loop        bool
		durationsMs []int
	}{
		{"Idle", 1, 24, true, rep(100, 24)},
		{"Walk", 25, 36, true, rep(70, 12)},
		{"Run", 37, 48, true, rep(50, 12)},
		{"StartJump", 49, 51, false, []int{33, 50, 34}},
		{"Jump", 52, 57, false, []int{50, 50, 50, 67, 66, 67}},
		{"Fall", 58, 62, false, []int{67, 66, 67, 67, 66}},
		{"Land", 63, 67, false, []int{50, 50, 67, 83, 300}},
		{"BasicAttack", 68, 79, false, []int{33, 33, 50, 34, 50, 33, 34, 33, 50, 50, 50, 50}},
		{"Impact", 80, 84, false, []int{50, 33, 34, 33, 50}},
		{"Hurt", 85, 94, false, []int{33, 34, 50, 50, 33, 50, 50, 67, 66, 67}},
		{"Guard", 95, 99, false, rep(100, 5)},
		{"Splatter", 100, 107, false, rep(50, 8)},
		{"HeavyStrike", 108, 123, false, nil},
		{"Sweep", 124, 139, false, nil},
		{"PalmWave", 140, 155, false, nil},
	}
	if len(a.Tags) != len(want) {
		t.Fatalf("%d tags, want %d", len(a.Tags), len(want))
	}
	if len(a.Frames) != 155 {
		t.Fatalf("%d frames, want 155", len(a.Frames))
	}
	for _, w := range want {
		tg, ok := a.Tag(w.name)
		if !ok {
			t.Fatalf("missing tag %s", w.name)
		}
		if tg.First != w.from-1 || tg.Last != w.to-1 || tg.Loop != w.loop {
			t.Errorf("%s = %+v, want %d-%d loop %v", w.name, tg, w.from-1, w.to-1, w.loop)
		}
		for i := tg.First; i <= tg.Last; i++ {
			if a.Frames[i].Strip != i+1 || (w.durationsMs != nil && a.Frames[i].DurationMs != w.durationsMs[i-tg.First]) {
				t.Errorf("%s frame %d: %+v", w.name, i, a.Frames[i])
			}
		}
	}
	// Whole-tag totals from the README.
	totals := map[string]int{"Idle": 2400, "Walk": 840, "Run": 600, "StartJump": 117, "Jump": 350, "Fall": 333, "Land": 550, "BasicAttack": 500, "Impact": 200, "Hurt": 500, "Guard": 500, "Splatter": 400, "HeavyStrike": 800, "Sweep": 750, "PalmWave": 750}
	for name, ms := range totals {
		tg, _ := a.Tag(name)
		sum := 0
		for i := tg.First; i <= tg.Last; i++ {
			sum += a.Frames[i].DurationMs
		}
		if sum != ms {
			t.Errorf("%s lasts %d ms, want %d", name, sum, ms)
		}
	}
	if a.AnchorX != 32 || a.AnchorY != 56 || a.Width != 512 || a.Height != 1280 {
		t.Errorf("atlas %dx%d anchor (%d,%d)", a.Width, a.Height, a.AnchorX, a.AnchorY)
	}
}

func rep(v, n int) []int {
	s := make([]int, n)
	for i := range s {
		s[i] = v
	}
	return s
}

func TestFramePixelsMatchStrip(t *testing.T) {
	a, atlas, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	strip := readStrip(t)
	for i, f := range a.Frames {
		r := a.Rect(i)
		if r.Dx() != 64 || r.Dy() != 64 || r.Max.X > a.Width || r.Max.Y > a.Height {
			t.Fatalf("frame %d rect %v", i, r)
		}
		for y := 0; y < 64; y++ {
			for x := 0; x < 64; x++ {
				want := nrgba(strip.At((f.Strip-1)*64+x, y))
				got := nrgba(atlas.At(r.Min.X+x, r.Min.Y+y))
				if want != got {
					t.Fatalf("frame %d pixel (%d,%d) differs", i, x, y)
				}
			}
		}
	}
}

func TestPose(t *testing.T) {
	a, _, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	idle, _ := a.Tag("Idle")
	walk, _ := a.Tag("Walk")
	land, _ := a.Tag("Land")
	// 100 ms = 6 ticks exactly, so Idle frame 1 starts at tick 6.
	for _, c := range []struct{ ticks, frame int }{{0, 0}, {5, 0}, {6, 1}, {143, 23}, {144, 0}} {
		if f, _ := a.Pose(idle, c.ticks); f != c.frame {
			t.Errorf("Idle tick %d = frame %d, want %d", c.ticks, f, c.frame)
		}
	}
	// 70 ms = 4.2 ticks: frame boundaries are not rounded per tick.
	// Frame 1 starts at 4.2 ticks (tick 5), frame 2 at 8.4 (tick 9), frame 3 at 12.6 (tick 13).
	for _, c := range []struct{ ticks, frame int }{{4, 24}, {5, 25}, {8, 25}, {9, 26}, {12, 26}, {13, 27}} {
		if f, _ := a.Pose(walk, c.ticks); f != c.frame {
			t.Errorf("Walk tick %d = frame %d, want %d", c.ticks, f, c.frame)
		}
	}
	// 840 ms is exactly 50.4 ticks per stride, so ticks 0 and 252 (5 strides) agree.
	if f, _ := a.Pose(walk, 252); f != walk.First {
		t.Errorf("Walk tick 252 = %d", f)
	}
	// A one-shot holds its last frame. Land lasts 550 ms = 33 ticks.
	if f, done := a.Pose(land, 32); f != land.Last || done {
		t.Errorf("Land tick 32 = %d done %v", f, done)
	}
	if f, done := a.Pose(land, 33); f != land.Last || !done {
		t.Errorf("Land tick 33 = %d done %v", f, done)
	}
	// Same call twice gives the same pose.
	f1, _ := a.Pose(walk, 77)
	f2, _ := a.Pose(walk, 77)
	if f1 != f2 {
		t.Error("pose is not repeatable")
	}
}

// A packaged build has no checkout: the atlas is embedded, loaded once, and
// no source file reads files or runs a tool.
func TestLoadsWithoutCheckout(t *testing.T) {
	old, _ := os.Getwd()
	if err := os.Chdir(t.TempDir()); err != nil {
		t.Fatal(err)
	}
	defer os.Chdir(old)
	a, img, err := Load()
	if err != nil || a == nil || img == nil {
		t.Fatalf("Load: %v", err)
	}
	a2, img2, _ := Load()
	if a != a2 || img != img2 {
		t.Error("Load decoded the atlas twice")
	}
}

func TestRuntimeHasNoToolsOrFileAccess(t *testing.T) {
	banned := []string{"os", "os/exec", "io/ioutil", "path/filepath", "net/http", "github.com/hajimehoshi/ebiten"}
	files, _ := filepath.Glob("*.go")
	for _, name := range files {
		if strings.HasSuffix(name, "_test.go") || name == "pack.go" {
			continue // pack.go is the offline half and only draws images
		}
		f, err := parser.ParseFile(token.NewFileSet(), name, nil, parser.ImportsOnly)
		if err != nil {
			t.Fatal(err)
		}
		for _, im := range f.Imports {
			p := strings.Trim(im.Path.Value, `"`)
			for _, b := range banned {
				if p == b || strings.HasPrefix(p, b+"/") {
					t.Errorf("%s imports %s", name, p)
				}
			}
		}
	}
	for _, b := range banned {
		f, _ := parser.ParseFile(token.NewFileSet(), "pack.go", nil, parser.ImportsOnly)
		for _, im := range f.Imports {
			if strings.Trim(im.Path.Value, `"`) == b {
				t.Errorf("pack.go imports %s", b)
			}
		}
	}
}

func nrgba(c color.Color) color.NRGBA { return color.NRGBAModel.Convert(c).(color.NRGBA) }

func TestApprovedOverlays(t *testing.T) {
	for source, embedded := range map[string][]byte{
		"motion/play/heavy.png":                       heavyPNG,
		"studies/first-crossing-motion/palm-wave.png": palmPNG,
	} {
		want, err := os.ReadFile("../../docs/art/" + source)
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(embedded, want) {
			t.Errorf("effect differs from %s", source)
		}
	}
}
