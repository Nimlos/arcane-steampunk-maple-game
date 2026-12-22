package scenestudy

import (
	"slices"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/view"
)

func TestReedbankMotion(t *testing.T) {
	loader := NewLoader(art.FS)
	trail, err := loader.LoadLayers("scenes/expedition-reedbank/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	landing, err := loader.LoadLayers("scenes/expedition-landing/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	willow := trail.Sprites[layerIndex(t, trail, "Great willow")]
	if !slices.Equal(willow.Frames, landing.Sprites[layerIndex(t, landing, "Willow")].Frames) {
		t.Error("landing and trail should share decoded willow frames")
	}

	island := layerIndex(t, trail, "East island")
	canopy := layerIndex(t, trail, "Flowering canopy")
	grotto := layerIndex(t, trail, "Grotto")
	bank := layerIndex(t, trail, "Trail")
	// The dew's (24,20) sits on a flower centre. The vein's (47,75)
	// lights the grotto bloom beneath the turf.
	for _, cue := range []struct {
		id                   string
		back, front          int
		x, y, offset, frames int
	}{
		{"Pier damselfly", island, canopy, 322, 138, 0, 48},
		{"Shelf damselfly", island, canopy, 1580, 135, 1700, 48},
		{"Willow damselfly", island, canopy, 2064, 140, 3300, 48},
		{"Lower pier dew", canopy, grotto, 48 - 24, 99 - 20, 0, 60},
		{"Upper pier dew", canopy, grotto, 125 - 24, 53 - 20, 4000, 60},
		{"Willow dew", canopy, grotto, 2340 - 24, 84 - 20, 2000, 60},
		{"Heartwood pulse", grotto, bank, 1079 - 47, 194 - 75, 0, 40},
	} {
		i := layerIndex(t, trail, cue.id)
		if i <= cue.back || i >= cue.front {
			t.Errorf("%s out of depth order", cue.id)
		}
		cam := min(1920, max(0, cue.x-view.Width/2))
		var ps []Placement
		for ms := 0; ms <= 24000; ms += 100 {
			ps = trail.Place(ps, cam, ms)
			p := ps[i]
			if p.X != cue.x-cam || p.Y != cue.y || p.Frame != (ms+cue.offset)/100%cue.frames {
				t.Fatalf("%s drifted at %d ms: %+v", cue.id, ms, p)
			}
		}
	}
}
