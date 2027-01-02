package scenestudy

import (
	"encoding/json"
	"fmt"
	"slices"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

// The atlas assigns doors after reading the map. Moving a road must move
// the gatehouse, and every upper landing must match the player's collision.
// Named arches use atlas order. Other cities name each gate after its exit.
func checkCityStreetArt(t *testing.T, id, target string, arches ...string) (*expedition.Map, *Study) {
	t.Helper()
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tune, id)
	if err != nil {
		t.Fatal(err)
	}
	m := s.Map
	scene := "scenes/" + id + "/scene.json"
	st, err := LoadLayers(art.FS, scene, view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	if st.Scene.Title != m.Name || st.Scene.Target != target {
		t.Fatal("the game and city study disagree")
	}
	// The compositor's camera stops live outside the runtime Scene type.
	source, err := art.FS.ReadFile(scene)
	if err != nil {
		t.Fatal(err)
	}
	var layout struct{ CameraStops []int }
	if err := json.Unmarshal(source, &layout); err != nil {
		t.Fatal(err)
	}
	if !slices.Equal(layout.CameraStops, m.CameraStops) {
		t.Fatalf("camera stops %v differ from game %v", layout.CameraStops, m.CameraStops)
	}
	for i, top := range m.Shelves {
		j := layerIndex(t, st, fmt.Sprintf("Walkway %d", i+1))
		l, sp := st.Scene.Layers[j], st.Sprites[j]
		if l.X != top[0] || l.X+sp.W != top[1] || l.Y != top[2] || l.ParallaxPct() != 100 {
			t.Errorf("%s differs from %v", l.ID, top)
		}
	}
	if len(arches) != 0 && len(m.Exits) != len(arches) {
		t.Fatalf("%d exits for %d arches", len(m.Exits), len(arches))
	}
	for i, door := range m.Exits {
		name := "Gate " + door.To
		if len(arches) != 0 {
			name = arches[i]
		}
		j := layerIndex(t, st, name)
		l, sp := st.Scene.Layers[j], st.Sprites[j]
		if l.X+sp.W/2 != door.X || l.Y+sp.H != m.Floor || l.ParallaxPct() != 100 {
			t.Errorf("%s misses the door at x%d", name, door.X)
		}
	}
	return m, st
}

func TestKeelwardStreetArt(t *testing.T) {
	m, st := checkCityStreetArt(t, expedition.Keelward, "keelward-v1",
		"Fish road", "Caelbridge road", "Water clocks road", "Shipyard road")
	// The child signals only while the basket has stopped at street level.
	basket, child := layerIndex(t, st, "Pie lift"), layerIndex(t, st, "NPC child")
	var ps []Placement
	for frame := range 80 {
		ps = st.Place(ps, 256, frame*100)
		if ps[basket].Frame != frame || ps[child].Frame != frame {
			t.Fatalf("pie lift out of sync on frame %d", frame)
		}
	}
	west := 0
	for i := 1; west < m.Width; i++ {
		j := layerIndex(t, st, fmt.Sprintf("Quay %d", i))
		l, sp := st.Scene.Layers[j], st.Sprites[j]
		if l.X != west || l.Y != m.Floor || l.Y+sp.H < view.Height || l.ParallaxPct() != 100 {
			t.Fatalf("gap in quay at x%d", west)
		}
		for f, img := range sp.Frames {
			if !img.Opaque() {
				t.Errorf("hole in %s, frame %d", l.ID, f)
			}
		}
		west += sp.W
	}
	sky := st.Sprites[0]
	if !sky.Frames[0].Opaque() || sky.H < m.Floor {
		t.Fatal("the fjord must meet the walk")
	}
	for _, cam := range m.CameraStops {
		p := st.Place(nil, cam, 0)
		if p[0].X > 0 || p[0].X+sky.W < view.Width {
			t.Errorf("background gap at camera %d", cam)
		}
		if !slices.Equal(p, st.Place(nil, cam, AmbientTicks*1000/TicksPerSecond)) {
			t.Errorf("city jumps on the ambient clock boundary at camera %d", cam)
		}
	}
}
