package scenestudy

import (
	"image"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/view"
)

func TestOrchardMotion(t *testing.T) {
	st, err := LoadLayers(art.FS, "scenes/expedition-orchard/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	// The sprigs hinge on existing stems, the moths drink at the flowers,
	// and both fallen fruit have a split at (7,11) within the stamp.
	const tree = "Bellfruit tree"
	stem, sip, sap := image.Pt(57, 39), image.Pt(56, 27), image.Pt(15, 36)
	split := image.Pt(7, 11)
	blossoms := layerIndex(t, st, "Blossom 1")
	bank := st.Sprites[layerIndex(t, st, "Bank and shelves")].Frames[0]
	for _, cue := range []struct {
		id, base       string
		local, contact image.Point
		offset, frames int
	}{
		{"Middle bough", tree, stem, image.Pt(407, 39), 0, 48},
		{"East bough", tree, stem, image.Pt(1003, 12), 1700, 48},
		{"West bough", tree, stem, image.Pt(240, 17), 3100, 48},
		{"West moth", tree, sip, image.Pt(99, 27), 0, 60},
		{"East moth", tree, sip, image.Pt(1111, 187), 2700, 60},
		{"Rind sap", "Forked rind", sap, split, 0, 40},
		{"Core sap", "Bitten core", sap, split, 1600, 40},
	} {
		i, base := layerIndex(t, st, cue.id), layerIndex(t, st, cue.base)
		if cue.base == tree {
			if i <= base || i >= blossoms || bank.NRGBAAt(cue.contact.X, cue.contact.Y).A != 0 {
				t.Fatalf("%s must be visible between tree and blossoms", cue.id)
			}
		} else if i != base+1 {
			t.Fatalf("%s must follow %s", cue.id, cue.base)
		}
		if st.Sprites[base].Frames[0].NRGBAAt(cue.contact.X, cue.contact.Y).A == 0 {
			t.Fatalf("%s has no support at %v", cue.id, cue.contact)
		}
		var ps []Placement
		for ms := 0; ms <= 24000; ms += 100 {
			ps = st.Place(ps, ms*640/24000, ms)
			p, b := ps[i], ps[base]
			want := image.Pt(b.X, b.Y).Add(cue.contact).Sub(cue.local)
			if image.Pt(p.X, p.Y) != want || p.Frame != (ms+cue.offset)/100%cue.frames {
				t.Fatalf("%s drifted at %d ms: %+v", cue.id, ms, p)
			}
			touching := st.Sprites[i].Frames[p.Frame].NRGBAAt(cue.local.X, cue.local.Y).A != 0
			wantTouch := cue.local != sip || (p.Frame >= 17 && p.Frame <= 28)
			if touching != wantTouch {
				t.Fatalf("%s contact mismatch at frame %d", cue.id, p.Frame)
			}
		}
	}
}
