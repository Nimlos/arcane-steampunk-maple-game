package glasswater

import (
	"encoding/json"
	"io/fs"
	"os"
	"reflect"
	"regexp"
	"strconv"
	"testing"
	"time"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

func load(t *testing.T) *Backdrop {
	t.Helper()
	b, err := Load(art.FS)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

// TestSceneLoadsWithoutActors checks that the approved scene loads, keeps
// every scenery layer and leaves the traveller and the Dewclaws to the game.
func TestSceneLoadsWithoutActors(t *testing.T) {
	b := load(t)
	if len(b.Layers) != 23 {
		t.Errorf("%d scenery layers, want 23", len(b.Layers))
	}
	for _, l := range b.Layers {
		if l.IsActor() {
			t.Errorf("layer %q is an actor", l.ID)
		}
	}
	if !reflect.DeepEqual(b.Stops, []int{0, 304, 640}) {
		t.Errorf("camera stops %v, want [0 304 640]", b.Stops)
	}
}

// luaSources reads each Lua source's timing: motion.loop(s,'Tag',frames,ms)
// or the tag's frame count with one duration for every frame.
var (
	loopRe = regexp.MustCompile(`motion\.loop\(s,\s*['"](\w+)['"],\s*(\d+),\s*(\d+)`)
	tagRe  = regexp.MustCompile(`s:tag\(\s*['"](\w+)['"],\s*1,\s*(\w+)\)`)
	durRe  = regexp.MustCompile(`s:duration\((?:\w+(?:\+1)?,\s*)?(\d+)\)`)
)

// TestClipsMatchLuaSources checks the clip table against each layer's Lua
// source and its strip, which the approved timing comes from.
func TestClipsMatchLuaSources(t *testing.T) {
	b := load(t)
	root := os.DirFS("../../docs")
	seen := map[string]bool{}
	for i, l := range b.Layers {
		if l.Animation == nil || seen[l.Image] {
			continue
		}
		seen[l.Image] = true
		tag, c := l.Animation.Tag, b.Sprites[i].Clip
		lua := l.Image[len("docs/"):len(l.Image)-len(".png")] + ".lua"
		src, err := fs.ReadFile(root, lua)
		if err != nil {
			t.Fatal(err)
		}
		if m := loopRe.FindSubmatch(src); m != nil {
			frames, _ := strconv.Atoi(string(m[2]))
			ms, _ := strconv.Atoi(string(m[3]))
			if string(m[1]) != tag || frames != c.Frames || ms != c.FrameMs {
				t.Errorf("%s: lua says %s %d x %d ms, table says %s %d x %d ms", lua, m[1], frames, ms, tag, c.Frames, c.FrameMs)
			}
		} else if m := tagRe.FindSubmatch(src); m != nil {
			if string(m[1]) != tag {
				t.Errorf("%s: lua tag %s, scene tag %s", lua, m[1], tag)
			}
			if d := durRe.FindSubmatch(src); d != nil {
				if ms, _ := strconv.Atoi(string(d[1])); ms != c.FrameMs {
					t.Errorf("%s: lua says %d ms, table says %d", lua, ms, c.FrameMs)
				}
			}
			if n, err := strconv.Atoi(string(m[2])); err == nil && n != c.Frames {
				t.Errorf("%s: lua says %d frames, table says %d", lua, n, c.Frames)
			}
		} else {
			t.Errorf("%s: no timing found", lua)
		}
		if got := len(b.Sprites[i].Frames); got != c.Frames {
			t.Errorf("%s: %d frames cut", lua, got)
		}
	}
}

// TestTerrainMatchesMap checks the terrain layer spans the 1280x368 map at the
// camera height the scene was composed for.
func TestTerrainMatchesMap(t *testing.T) {
	b := load(t)
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	if !Fits(m.PixelW(), m.PixelH()) {
		t.Fatalf("map is %dx%d", m.PixelW(), m.PixelH())
	}
	if want := m.PixelH() - view.WorldHeight; want != SceneCamY {
		t.Errorf("camera height %d, scene composed for %d", want, SceneCamY)
	}
	for i, l := range b.Layers {
		if l.ID == "Map terrain" && (b.Sprites[i].W != MapW || b.Sprites[i].H != MapH || l.Y != -SceneCamY) {
			t.Errorf("terrain layer %dx%d at y %d", b.Sprites[i].W, b.Sprites[i].H, l.Y)
		}
	}
}

// TestPlaceAtCameraStops checks the placements at the reviewed stops: the sky
// stays put, full-parallax layers shift by the camera, and layers off screen
// are left out.
func TestPlaceAtCameraStops(t *testing.T) {
	b := load(t)
	pos := func(stop int, id string) (Placement, bool) {
		for _, p := range b.Place(nil, stop, SceneCamY, view.WorldWidth, view.WorldHeight, 0) {
			if b.Layers[p.Layer].ID == id {
				return p, true
			}
		}
		return Placement{}, false
	}
	for _, stop := range b.Stops {
		if p, ok := pos(stop, "Morning sky"); !ok || p.X != 0 || p.Y != 0 {
			t.Errorf("stop %d: sky at %+v", stop, p)
		}
		if p, ok := pos(stop, "Map terrain"); !ok || p.X != -stop || p.Y != -SceneCamY {
			t.Errorf("stop %d: terrain at %+v", stop, p)
		}
	}
	if _, ok := pos(0, "Bank vegetation 9"); ok {
		t.Error("bank vegetation at world x 1200 is placed at camera 0")
	}
	if _, ok := pos(640, "Bank vegetation 9"); !ok {
		t.Error("bank vegetation at world x 1200 is missing at camera 640")
	}
	if p, _ := pos(304, "Water"); p.X != -152 {
		t.Errorf("water at camera 304 is at x %d, want -152", p.X)
	}
	if p, _ := pos(304, "Distant banks"); p.X != -76 {
		t.Errorf("distant banks at camera 304 are at x %d, want -76", p.X)
	}
}

// TestAnimationTiming checks frames follow scene time from ticks alone and loop.
func TestAnimationTiming(t *testing.T) {
	b := load(t)
	frame := func(ms int, id string) int {
		for _, p := range b.Place(nil, 0, SceneCamY, view.WorldWidth, view.WorldHeight, ms) {
			if b.Layers[p.Layer].ID == id {
				return p.Frame
			}
		}
		return -1
	}
	if f := frame(0, "Map terrain"); f != 0 {
		t.Errorf("terrain frame at 0 ms is %d", f)
	}
	if f := frame(Ms(15), "Map terrain"); f != 1 {
		t.Errorf("terrain frame at tick 15 is %d, want 1", f)
	}
	if f := frame(3000, "Map terrain"); f != 0 {
		t.Errorf("terrain frame after one loop is %d, want 0", f)
	}
	if a, c := frame(0, "Bank vegetation 2"), frame(0, "Bank vegetation 1"); a == c {
		t.Errorf("staggered reeds share frame %d", a)
	}
	if Ms(60) != 1000 || Ms(1) != 16 {
		t.Errorf("Ms(60)=%d Ms(1)=%d", Ms(60), Ms(1))
	}
}

// TestPlaceDoesNotAllocate checks drawing a frame's placements reuses its buffer.
func TestPlaceDoesNotAllocate(t *testing.T) {
	b := load(t)
	buf := make([]Placement, 0, len(b.Layers))
	n := testing.AllocsPerRun(50, func() { buf = b.Place(buf, 304, SceneCamY, view.WorldWidth, view.WorldHeight, 1234) })
	if n != 0 {
		t.Errorf("%v allocations per Place", n)
	}
}

func TestStatsWindow(t *testing.T) {
	var s Stats
	if _, _, _, n := s.Summary(); n != 0 {
		t.Fatal("empty stats have frames")
	}
	for i := range StatWindow + 10 {
		s.Add(304, time.Duration(i)*time.Microsecond, 2)
		if got := s.Due(); got != (i == StatWindow-1) {
			t.Errorf("frame %d: due %v", i, got)
		}
	}
	avg, worst, allocs, n := s.Summary()
	if n != StatWindow || s.CamX() != 304 || allocs != 2 || worst != time.Duration(StatWindow+9)*time.Microsecond || avg <= 0 {
		t.Errorf("avg %v worst %v allocs %v frames %d camera %d", avg, worst, allocs, n, s.CamX())
	}
	s.Add(640, time.Microsecond, 1)
	if _, worst, _, n := s.Summary(); n != 1 || s.CamX() != 640 || worst != time.Microsecond {
		t.Errorf("a new camera position kept the old window: %d frames, worst %v", n, worst)
	}
}

// run is one stretch of the recorded evasion route.
type run struct {
	Move  int  `json:"move"`
	Jump  bool `json:"jump"`
	Ticks int  `json:"ticks"`
}

// newWorld starts a fresh expedition on the shipped map and tuning.
func newWorld(t *testing.T) *sim.World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return sim.New(tu, m)
}

// route is a route's commands: the level 0 evasion recorded from the
// expedition's route test, and the training route the skill-sweep-spring
// scenario plays.
func route(t *testing.T, name string) []sim.Command {
	t.Helper()
	switch name {
	case "evasion":
		raw, err := os.ReadFile("testdata/evasion.json")
		if err != nil {
			t.Fatal(err)
		}
		var runs []run
		if err := json.Unmarshal(raw, &runs); err != nil {
			t.Fatal(err)
		}
		var cmds []sim.Command
		for _, r := range runs {
			for range r.Ticks {
				cmds = append(cmds, sim.Command{Move: r.Move, Jump: r.Jump})
			}
		}
		return cmds
	case "training":
		s, err := replay.Load(os.DirFS("../.."), "scenarios/skill-sweep-spring.json")
		if err != nil {
			t.Fatal(err)
		}
		// Stop where the scenario's spring snapshots end, before it pans back.
		return s.Commands[:s.Snapshots["after-second-sweep"]]
	}
	t.Fatalf("no route %q", name)
	return nil
}

// TestRoutesSameOutcomeWithBothRenderers replays the evasion and the training
// route to the spring twice: with the grey boxes, which build nothing, and with
// the Glasswater backdrop, which builds the HUD frame and places every layer
// each tick as the illustrated look does. The simulation state must match on
// every tick, so the scene changes drawing only.
func TestRoutesSameOutcomeWithBothRenderers(t *testing.T) {
	b := load(t)
	for _, name := range []string{"evasion", "training"} {
		t.Run(name, func(t *testing.T) {
			cmds := route(t, name)
			grey, scene := newWorld(t), newWorld(t)
			buf := make([]Placement, 0, len(b.Layers))
			panned := map[int]bool{}
			for tick, c := range cmds {
				grey.Step(c)
				scene.Step(c)
				f := hud.Build(scene)
				panned[f.CamX] = true
				buf = b.Place(buf, f.CamX, f.CamY, view.WorldWidth, view.WorldHeight, Ms(tick+1))
				if len(buf) == 0 {
					t.Fatalf("tick %d: nothing placed", tick)
				}
				if !reflect.DeepEqual(grey, scene) {
					t.Fatalf("tick %d: the worlds differ", tick)
				}
			}
			spring, ok := grey.Map.Area(level.AreaSpring)
			if !ok {
				t.Fatal("no spring")
			}
			if !grey.StandsIn(spring) || !grey.SpringReached {
				t.Errorf("%s route ends outside the spring at %+v", name, grey.Player.Feet())
			}
			if name == "evasion" && (grey.Progress != sim.Progress{} || grey.Kills != 0) {
				t.Errorf("evasion gained progress %+v or kills %d", grey.Progress, grey.Kills)
			}
			if name == "training" && grey.Progress.Level < 1 {
				t.Errorf("training reached level %d", grey.Progress.Level)
			}
			if len(panned) < 2 {
				t.Errorf("camera never panned")
			}
			t.Logf("%s: %d ticks, camera visited %d positions, spring reached", name, len(cmds), len(panned))
		})
	}
}

func BenchmarkPlace(b *testing.B) {
	bd, err := Load(art.FS)
	if err != nil {
		b.Fatal(err)
	}
	buf := make([]Placement, 0, len(bd.Layers))
	for _, x := range []int{0, 304, 640} {
		b.Run(strconv.Itoa(x), func(b *testing.B) {
			b.ReportAllocs()
			for range b.N {
				buf = bd.Place(buf, x, SceneCamY, view.WorldWidth, view.WorldHeight, 1234)
			}
		})
	}
}
