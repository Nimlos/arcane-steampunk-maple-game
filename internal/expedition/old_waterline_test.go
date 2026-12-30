package expedition

import (
	"encoding/json"
	"io/fs"
	"os"
	"path/filepath"
	"reflect"
	"testing"

	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
)

// Resolve only the exported scene outside docs/art. The native loader
// reads the original PNGs directly, without copying or embedding assets.
type huntArt struct{ export fs.FS }

func (a huntArt) Open(name string) (fs.File, error) {
	if name == "game.json" {
		return a.export.Open(name)
	}
	return os.DirFS("../../docs/art").Open(name)
}

// Run via docs/production/old-waterline/export.py. The regular suite needs
// neither generated fixtures nor the Python and Lua art toolchain.
func TestOldWaterline(t *testing.T) {
	dir := os.Getenv("OLD_WATERLINE_DIR")
	if dir == "" {
		t.Skip("requires an offline Old Waterline export")
	}
	testHunt(t, dir, "old-waterline")
}

// Run via tools/art/export_hunts.py for one or more commissioned studies.
func TestHuntExports(t *testing.T) {
	dir := os.Getenv("HUNTS_DIR")
	if dir == "" {
		t.Skip("requires offline hunting ground exports")
	}
	entries, err := os.ReadDir(dir)
	if err != nil || len(entries) == 0 {
		t.Fatalf("expected exported rooms under %s: %v", dir, err)
	}
	for _, entry := range entries {
		t.Run(entry.Name(), func(t *testing.T) {
			testHunt(t, filepath.Join(dir, entry.Name()), entry.Name())
		})
	}
}

func testHunt(t *testing.T, dir, slug string) {
	files := os.DirFS(dir)
	tune := mapTuning(t)
	room, err := loadRoom(files, slug+".json", slug, tune)
	if err != nil {
		t.Fatal(err)
	}
	if slug == "old-waterline" && (room.Width != 3200 || room.Floor != 256 || len(room.Shelves) != 3) {
		t.Fatal("expected the five-screen Old Waterline with three stages")
	}
	if room.Width != 640*len(room.CameraStops) || len(room.Exits)+len(room.Patrols) != 0 ||
		len(room.Landmarks) != len(room.CameraStops) || len(room.Safe) != 1 || room.Safe[0] != [2]int{16, room.Width - 16} {
		t.Fatalf("unexpected isolated room: %+v", room)
	}
	for i, mark := range room.Landmarks {
		if mark.X != room.CameraStops[i]+320 || mark.Y != room.Floor {
			t.Fatalf("misplaced landmark %q", mark.Name)
		}
	}
	checkHuntLayers(t, files, room)

	for _, climb := range []bool{false, true} {
		w := sim.New(tune, room.Level)
		for _, dir := range []int{1, -1} {
			reached := map[int]bool{}
			for range room.Width {
				p := w.Player
				cmd := sim.Command{Move: dir}
				for i, s := range room.Shelves {
					if !climb || !p.Grounded {
						continue
					}
					x := p.X / sim.Unit
					if p.Y == s[2]*sim.Unit && x >= s[0]+12 && x < s[1]-12 {
						reached[i] = true
					}
					distance := s[0] - x
					if dir < 0 {
						distance = x - s[1]
					}
					if distance >= 48 && distance < 51 && p.Y >= s[2]*sim.Unit {
						cmd.Jump = true
					}
				}
				w.Step(cmd)
				if w.Stuck() || w.Player.Y > room.Floor*sim.Unit || (!climb && w.Player.Y != room.Floor*sim.Unit) {
					t.Fatalf("lost route at x=%d", w.Player.X/sim.Unit)
				}
			}
			x := w.Player.X / sim.Unit
			if (dir > 0 && x < room.Width-16) || (dir < 0 && x > 16) {
				t.Fatalf("direction %d, climb %t: ended at x=%d", dir, climb, x)
			}
			if climb {
				for i := range room.Shelves {
					// The lookout needs the low branch on the left as a step up.
					if slug == "drying-canopy" && dir < 0 && i == 1 {
						continue
					}
					if !reached[i] {
						t.Fatalf("direction %d: missed shelf %d, reached %v", dir, i+1, reached)
					}
				}
			}
		}
	}
}

func checkHuntLayers(t *testing.T, files fs.FS, room *Map) {
	study, err := scenestudy.LoadLayers(huntArt{files}, "game.json", 640, 360)
	if err != nil {
		t.Fatal(err)
	}
	raw, err := os.ReadFile("../../docs/art/scenes/" + room.ID + "/scene.json")
	if err != nil {
		t.Fatal(err)
	}
	var source scenestudy.Scene
	if err := json.Unmarshal(raw, &source); err != nil {
		t.Fatal(err)
	}
	if study.Scene.Target != "" || study.Scene.Title != room.Name || len(study.Sprites) != len(source.Layers) {
		t.Fatal("expected all study layers without a painting")
	}
	var durations map[string]int
	if raw := os.Getenv("HUNT_FRAME_MS"); raw != "" {
		if err := json.Unmarshal([]byte(raw), &durations); err != nil {
			t.Fatal(err)
		}
	} else if room.ID == "old-waterline" {
		// Older exports ran with OLD_WATERLINE_DIR alone.
		durations = map[string]int{
			"docs/art/studies/fern-pools/glitter.png":            200,
			"docs/art/studies/fern-pools/ring.png":               200,
			"docs/art/studies/old-waterline-flowers/flowers.png": 200,
			"docs/art/studies/old-waterline-current/current.png": 250,
			"docs/art/studies/old-waterline-water/water.png":     250,
		}
	}
	var cycle int
	var placements []scenestudy.Placement
	for i, l := range source.Layers {
		got := study.Scene.Layers[i]
		a := got.Animation
		got.Animation = l.Animation
		if !reflect.DeepEqual(got, l) || (a == nil) != (l.Animation == nil) {
			t.Fatalf("mismatched export for %s", l.ID)
		}
		// Check authored poses even on static sprites and long loops.
		if m := l.Motion; m != nil {
			for _, k := range m.Keys {
				ms := (k.Ms + m.PeriodMs - m.OffsetMs%m.PeriodMs) % m.PeriodMs
				placements = study.Place(placements, 0, ms)
				p := placements[i]
				wantOpacity := (l.OpacityPct()*k.Alpha + 50) / 100
				if p.X != l.X+k.DX || p.Y != l.Y+k.DY || p.Opacity != wantOpacity {
					t.Fatalf("%s at %d ms: placement %+v does not match key %+v", l.ID, ms, p, k)
				}
			}
		}
		if a == nil {
			continue
		}
		frames := 12
		if a.Tag == "FreightLift" {
			frames = 120
		} else if a.Tag != "FernCycle" {
			t.Fatalf("unexpected animation tag for %s", l.ID)
		}
		if len(study.Sprites[i].Frames) != frames {
			t.Fatalf("expected a full animation strip for %s", l.ID)
		}
		pace := durations[l.Image]
		if pace == 0 {
			t.Fatalf("missing source timing for %s", l.ID)
		}
		speed := 100
		if l.Animation.Speed != nil {
			speed = *l.Animation.Speed
		}
		cycle = max(cycle, (frames*pace*100+speed-1)/speed)
	}
	// Compare each millisecond across a full cycle, including staggered offsets.
	for ms := 0; ms <= cycle; ms++ {
		placements = study.Place(placements, 0, ms)
		for i, l := range source.Layers {
			a := l.Animation
			if a == nil {
				continue
			}
			pace := durations[l.Image]
			speed := 100
			if a.Speed != nil {
				speed = *a.Speed
			}
			want := (ms*speed/100 + a.OffsetMs) / pace % len(study.Sprites[i].Frames)
			if placements[i].Frame != want {
				t.Fatalf("%s at %d ms: frame %d, want %d", l.ID, ms, placements[i].Frame, want)
			}
		}
	}
}
