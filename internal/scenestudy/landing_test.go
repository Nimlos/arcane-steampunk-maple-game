package scenestudy

import (
	"bytes"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/view"
)

func TestLandingMotion(t *testing.T) {
	st, err := LoadLayers(art.FS, "scenes/expedition-landing/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	willow, hull := layerIndex(t, st, "Willow"), layerIndex(t, st, "Passenger koi")
	fish, pier := layerIndex(t, st, "Quay fish"), layerIndex(t, st, "Pier")
	steward := layerIndex(t, st, "NPC steward")
	if !(willow < hull && hull < fish && fish < pier && pier < steward) {
		t.Fatal("willow must sit behind the prow, fish behind the pier and steward on top")
	}
	for _, item := range []struct {
		i, x, y, w, h, count int
		rest                 string
	}{
		{willow, 352, 28, 288, 256, 40, "glasswater-spring-willow/spring-willow.png"},
		{fish, 376, 184, 88, 52, 60, ""},
		{steward, 184, 192, 48, 64, 60, "caelbridge-steward/steward.png"},
	} {
		id, sp := st.Scene.Layers[item.i].ID, st.Sprites[item.i]
		if sp.W != item.w || sp.H != item.h || len(sp.Frames) != item.count {
			t.Fatalf("%s has unexpected frame dimensions or count", id)
		}
		// At one second the fish crests, the steward waves and the fronds bend.
		if bytes.Equal(sp.Frames[0].Pix, sp.Frames[10].Pix) {
			t.Errorf("%s is still at rest at one second", id)
		}
		var ps []Placement
		for ms := 0; ms <= item.count*100; ms += 50 {
			ps = st.Place(ps, 0, ms)
			p := ps[item.i]
			if p.X != item.x || p.Y != item.y || p.Frame != ms/100%item.count {
				t.Fatalf("%s drifted at %d ms: %+v", id, ms, p)
			}
		}
		if item.rest == "" {
			continue
		}
		ref, err := readPNG(art.FS, "studies/"+item.rest)
		if err != nil {
			t.Fatal(err)
		}
		rest := resample(ref, ref.Bounds(), sp.W, sp.H)
		for _, f := range []int{0, item.count - 1} {
			if !bytes.Equal(sp.Frames[f].Pix, rest.Pix) {
				t.Errorf("%s differs from the original pose at frame %d", id, f)
			}
		}
	}
	// The root socket and both boots stay fixed at the y256 pier.
	for f, cel := range st.Sprites[willow].Frames {
		if cel.NRGBAAt(96*2, 114*2) != st.Sprites[willow].Frames[0].NRGBAAt(96*2, 114*2) {
			t.Errorf("willow root moved at frame %d", f)
		}
	}
	for f, cel := range st.Sprites[steward].Frames {
		if cel.NRGBAAt(20, 63).A == 0 || cel.NRGBAAt(28, 63).A == 0 {
			t.Errorf("steward lost footing at frame %d", f)
		}
	}
	// The launch, crest and splash must all show through the pier layer.
	for _, cue := range []struct{ frame, x, y int }{{6, 425, 230}, {10, 436, 218}, {14, 449, 230}} {
		cel := st.Sprites[fish].Frames[cue.frame]
		if cel.NRGBAAt(cue.x-376, cue.y-184).A == 0 || st.Sprites[pier].Frames[0].NRGBAAt(cue.x, cue.y).A != 0 {
			t.Errorf("hidden fish or wake at frame %d", cue.frame)
		}
	}
}
