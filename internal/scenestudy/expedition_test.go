package scenestudy

import (
	"image"
	"reflect"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/view"
)

func checkTerrain(t *testing.T, scene *Study, id, floor, distance string) *expedition.Map {
	t.Helper()
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	var ground *expedition.Map
	for _, m := range maps {
		if m.ID == id {
			ground = m
		}
	}
	if ground == nil {
		t.Fatalf("missing %s", id)
	}
	bank := layerIndex(t, scene, floor)
	terrain := scene.Sprites[bank].Frames[0]
	if terrain.Bounds() != image.Rect(0, 0, ground.Width, view.Height) {
		t.Fatal(terrain.Bounds())
	}
	for x := range ground.Width {
		if terrain.NRGBAAt(x, ground.Floor).A != 255 {
			t.Fatalf("floor gap at x%d", x)
		}
	}
	for _, s := range ground.Shelves {
		for x := s[0] - 1; x <= s[1]; x++ {
			opaque := terrain.NRGBAAt(x, s[2]).A != 0
			if opaque != (x >= s[0] && x < s[1]) {
				t.Fatalf("painted shelf %v differs from collision at x%d", s, x)
			}
		}
	}
	for _, cam := range ground.CameraStops {
		ps := scene.Place(nil, cam, 0)
		if ps[bank].X != -cam || ps[bank].Y != 0 {
			t.Fatal("terrain slipped")
		}
		for _, id := range []string{"Morning sky", "Far hills", "Lake", "Violet current", distance} {
			i := layerIndex(t, scene, id)
			if ps[i].X > 0 || ps[i].X+scene.Sprites[i].W < view.Width {
				t.Fatalf("uncovered edge of %s at camera %d", id, cam)
			}
		}
		if !reflect.DeepEqual(ps, scene.Place(nil, cam, 24000)) {
			t.Fatal("ambient loop changed")
		}
	}
	return ground
}

func TestOrchardMatchesPlayableRoute(t *testing.T) {
	scene, err := LoadLayers(art.FS, "scenes/expedition-orchard/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	checkTerrain(t, scene, "orchard", "Bank and shelves", "Flooded groves")
	for _, item := range []struct {
		id           string
		w, h, frames int
	}{
		{"Lake", 960, 260, 16}, {"Violet current", 960, 260, 16}, {"Reedbank grasses", 48, 48, 32},
		{"Blossom 1", 104, 184, 48}, {"Fresh fruit", 16, 16, 1}, {"Forked rind", 16, 16, 1}, {"Bitten core", 16, 16, 1},
	} {
		sp := scene.Sprites[layerIndex(t, scene, item.id)]
		if sp.W != item.w || sp.H != item.h || len(sp.Frames) != item.frames {
			t.Errorf("%s unexpected frame layout", item.id)
		}
	}
}

func TestSluiceMatchesPlayableRoute(t *testing.T) {
	loader := NewLoader(art.FS)
	scene, err := loader.LoadLayers("scenes/expedition-sluice/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	orchard, err := loader.LoadLayers("scenes/expedition-orchard/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	for _, id := range []string{"Lake", "Violet current"} {
		a, b := scene.Sprites[layerIndex(t, scene, id)], orchard.Sprites[layerIndex(t, orchard, id)]
		for i, frame := range a.Frames {
			if frame != b.Frames[i] {
				t.Fatalf("duplicated %s frame %d", id, i)
			}
		}
	}
	sluice := checkTerrain(t, scene, "sluice", "Causeway", "Feeder channel")
	iris, falls := layerIndex(t, scene, "Broken iris"), layerIndex(t, scene, "Spillways")
	for _, cam := range sluice.CameraStops {
		p := scene.Place(nil, cam, 0)
		if p[iris].X != -cam/2 || p[iris].X != p[falls].X || p[iris].Y != p[falls].Y {
			t.Fatalf("misaligned masonry or spillways at %d", cam)
		}
	}
	sp := scene.Sprites[falls]
	if len(sp.Frames) != 12 || sp.Clip.Duration() != 1200 || sp.W != 960 || sp.H != 360 {
		t.Fatal("unexpected spillway layout")
	}
	for i, f := range sp.Frames {
		for y := sluice.Floor - 48; y < sluice.Floor; y++ {
			for x := range sp.W {
				if f.NRGBAAt(x, y).A != 0 {
					t.Fatalf("spray entered the combat lane in frame %d at %d,%d", i, x, y)
				}
			}
		}
	}
}

func TestReedbankMatchesPlayableRoute(t *testing.T) {
	scene, err := LoadLayers(art.FS, "scenes/expedition-reedbank/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	trail := checkTerrain(t, scene, "reedbank", "Trail", "Sunlit shallows")
	lake, current := layerIndex(t, scene, "Lake"), layerIndex(t, scene, "Violet current")
	willow := layerIndex(t, scene, "Great willow")
	for _, cam := range trail.CameraStops {
		p := scene.Place(nil, cam, 1375)
		if p[lake].X != p[current].X || p[lake].Y != p[current].Y || p[lake].Frame != p[current].Frame {
			t.Fatalf("current slipped at camera %d", cam)
		}
		if p[willow].X+2*96 != 2480-cam || p[willow].Y+2*114 != trail.Floor {
			t.Fatalf("willow uprooted at camera %d", cam)
		}
	}
	// Leave room for pincers at both ends of each patrol and keep the
	// narrow rest between the first two patrols clear.
	bank := scene.Sprites[layerIndex(t, scene, "Trail")].Frames[0]
	checkLane := func(left, right int) {
		t.Helper()
		for x := left; x <= right; x++ {
			for y := trail.Floor - 24; y < trail.Floor-5; y++ {
				if bank.NRGBAAt(x, y).A != 0 {
					t.Fatalf("foliage at %d,%d in the combat lane", x, y)
				}
			}
		}
	}
	for _, patrol := range trail.Patrols {
		checkLane(patrol.Min-10, patrol.Max+10)
	}
	checkLane(416, 448)
}
