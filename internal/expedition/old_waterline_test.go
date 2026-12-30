package expedition

import (
	"encoding/json"
	"io/fs"
	"os"
	"testing"

	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
)

// Resolve only the exported scene outside docs/art. The native loader
// reads the original PNGs directly, without copying or embedding assets.
type waterlineArt struct{ export fs.FS }

func (a waterlineArt) Open(name string) (fs.File, error) {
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
	files := os.DirFS(dir)
	tune := mapTuning(t)
	room, err := loadRoom(files, "old-waterline.json", "old-waterline", tune)
	if err != nil {
		t.Fatal(err)
	}
	if room.Width != 3200 || room.Floor != 256 || len(room.Shelves) != 3 || len(room.Exits)+len(room.Patrols) != 0 ||
		len(room.CameraStops) != 5 || len(room.Landmarks) != 5 || len(room.Safe) != 1 || room.Safe[0] != [2]int{16, 3184} {
		t.Fatalf("unexpected isolated room: %+v", room)
	}
	for i, mark := range room.Landmarks {
		if mark.X != room.CameraStops[i]+320 || mark.Y != room.Floor {
			t.Fatalf("misplaced landmark %q", mark.Name)
		}
	}
	study, err := scenestudy.LoadLayers(waterlineArt{files}, "game.json", 640, 360)
	if err != nil {
		t.Fatal(err)
	}
	raw, err := os.ReadFile("../../docs/art/scenes/old-waterline/scene.json")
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
	for i, l := range source.Layers {
		got := study.Scene.Layers[i]
		if got.ID != l.ID || got.Image != l.Image || (got.Animation == nil) != (l.Animation == nil) {
			t.Fatalf("mismatched export for %s", l.ID)
		}
		if got.Animation != nil && (got.Animation.Tag != "FernCycle" || len(study.Sprites[i].Frames) != 12) {
			t.Fatalf("expected a full FernCycle strip for %s", l.ID)
		}
	}
	// Compare each millisecond across a full cycle, including staggered offsets.
	var placements []scenestudy.Placement
	for ms := 0; ms <= 3000; ms++ {
		placements = study.Place(placements, 0, ms)
		for i, l := range source.Layers {
			a := l.Animation
			if a == nil {
				continue
			}
			pace := 200
			switch l.Image {
			case "docs/art/studies/old-waterline-current/current.png", "docs/art/studies/old-waterline-water/water.png":
				pace = 250
			}
			speed := 100
			if a.Speed != nil {
				speed = *a.Speed
			}
			want := (ms*speed/100 + a.OffsetMs) / pace % 12
			if placements[i].Frame != want {
				t.Fatalf("%s at %d ms: frame %d, want %d", l.ID, ms, placements[i].Frame, want)
			}
		}
	}

	for _, climb := range []bool{false, true} {
		w := sim.New(tune, room.Level)
		for _, dir := range []int{1, -1} {
			reached := map[int]bool{}
			for range 1400 {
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
					if distance >= 48 && distance < 51 && p.Y > s[2]*sim.Unit {
						cmd.Jump = true
					}
				}
				w.Step(cmd)
				if w.Stuck() || w.Player.Y > room.Floor*sim.Unit || (!climb && w.Player.Y != room.Floor*sim.Unit) {
					t.Fatalf("lost route at x=%d", w.Player.X/sim.Unit)
				}
			}
			x := w.Player.X / sim.Unit
			if (dir > 0 && x < 3184) || (dir < 0 && x > 16) || (climb && len(reached) != 3) {
				t.Fatalf("direction %d, climb %t: ended at x=%d, reached shelves %v", dir, climb, x, reached)
			}
		}
	}
}
