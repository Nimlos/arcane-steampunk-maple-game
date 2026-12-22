package scenestudy

import (
	"image"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/view"
)

func TestSluiceMotion(t *testing.T) {
	st, err := LoadLayers(art.FS, "scenes/expedition-sluice/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	iris := layerIndex(t, st, "Broken iris")
	falls := layerIndex(t, st, "Spillways")
	bank := layerIndex(t, st, "Causeway")
	// The gear pivots on the sun axle. Each plume starts at the pool
	// beneath its curtain, with the whole strip above the traveller.
	for _, cue := range []struct {
		id                     string
		base, front            int
		anchor, contact        image.Point
		height, frames, offset int
	}{
		{"Iris escapement", iris, falls, image.Pt(56, 23), image.Pt(528, 23), 64, 48, 0},
		{"West mist", falls, bank, image.Pt(56, 47), image.Pt(378, 199), 56, 40, 0},
		{"East mist", falls, bank, image.Pt(56, 47), image.Pt(656, 199), 56, 40, 1900},
	} {
		i := layerIndex(t, st, cue.id)
		sp := st.Sprites[i]
		if i <= cue.base || i >= cue.front || sp.W != 112 || sp.H != cue.height {
			t.Fatalf("%s has wrong depth or dimensions", cue.id)
		}
		var ps []Placement
		for ms := 0; ms <= 24000; ms += 100 {
			ps = st.Place(ps, ms*640/24000, ms)
			p, base := ps[i], ps[cue.base]
			want := image.Pt(base.X, base.Y).Add(cue.contact)
			if image.Pt(p.X, p.Y).Add(cue.anchor) != want || p.Frame != (ms+cue.offset)/100%cue.frames {
				t.Fatalf("%s drifted at %d ms: %+v", cue.id, ms, p)
			}
			if p.Y+sp.H > 256-48 {
				t.Fatalf("%s entered the combat lane at %d ms", cue.id, ms)
			}
			if st.Sprites[cue.base].Frames[base.Frame].NRGBAAt(cue.contact.X, cue.contact.Y).A == 0 {
				t.Fatalf("%s lost contact at %d ms", cue.id, ms)
			}
		}
	}
}
