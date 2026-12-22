package scenestudy

import (
	"bytes"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/view"
)

func TestSaloonMotion(t *testing.T) {
	loader := NewLoader(art.FS)
	load := func(id string) *Study {
		t.Helper()
		st, err := loader.LoadLayers("scenes/expedition-"+id+"/scene.json", view.Width, view.Height)
		if err != nil {
			t.Fatal(err)
		}
		return st
	}
	cabin, quay, pier := load("cabin"), load("terminal"), load("landing")
	steam := layerIndex(t, cabin, "Samovar steam")
	if steam != layerIndex(t, cabin, "Cabin furnishings")+1 {
		t.Fatal("steam must rise in front of the samovar")
	}
	for _, item := range []struct {
		id, rest          string
		x, y, w, h, count int
	}{
		{"Samovar steam", "", 91, 171, 48, 64, 40},
		{"Koi chime", "chime", 256, 32, 128, 100, 48},
		{"NPC tea", "tea", 112, 208, 48, 64, 72},
		{"NPC buyer", "buyer", 141, 208, 48, 64, 72},
		{"NPC reader", "reader", 359, 208, 48, 64, 80},
		{"NPC student", "student", 399, 208, 48, 64, 80},
		{"NPC purser", "purser", 491, 208, 48, 64, 60},
		{"NPC observer", "observer", 550, 208, 48, 64, 48},
	} {
		i := layerIndex(t, cabin, item.id)
		l, sp := cabin.Scene.Layers[i], cabin.Sprites[i]
		if l.X != item.x || l.Y != item.y || l.ParallaxPct() != 0 || sp.W != item.w || sp.H != item.h {
			t.Errorf("%s lost its cabin placement", item.id)
		}
		checkSaloonLoop(t, cabin, i, item.count)
		if item.rest == "" {
			continue
		}
		ref, err := readPNG(art.FS, "studies/caelbridge-"+item.rest+"/"+item.rest+".png")
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(ref.Pix, sp.Frames[0].Pix) {
			t.Errorf("%s changed at rest", item.id)
		}
		if item.rest == "chime" {
			continue
		}
		for _, berth := range []*Study{quay, pier} {
			j := layerIndex(t, berth, "Cabin view "+item.rest)
			window := berth.Scene.Layers[j]
			checkSaloonLoop(t, berth, j, item.count)
			if window.Image != l.Image || window.Animation.Tag != l.Animation.Tag || window.ScalePct() != 40 || window.OpacityPct() != 88 {
				t.Errorf("%s has a different window view at %s", item.id, berth.Scene.Title)
			}
		}
	}
}

// Both sides of each exchange use the same zero-based clock, even at window scale.
func checkSaloonLoop(t *testing.T, st *Study, i, count int) {
	t.Helper()
	frames := st.Sprites[i].Frames
	id := st.Scene.Layers[i].ID
	if len(frames) != count {
		t.Fatalf("%s has %d frames, want %d", id, len(frames), count)
	}
	var ps []Placement
	moving := false
	for f := 0; f <= count; f++ {
		ps = st.Place(ps, 0, f*100)
		if ps[i].Frame != f%count {
			t.Fatalf("%s out of sync at frame %d", id, f)
		}
		if !bytes.Equal(frames[0].Pix, frames[ps[i].Frame].Pix) {
			moving = true
		}
	}
	if !moving {
		t.Errorf("%s has no visible motion", id)
	}
}
