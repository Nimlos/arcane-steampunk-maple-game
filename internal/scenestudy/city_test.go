package scenestudy

import (
	"bytes"
	"image"
	"slices"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/view"
)

func TestCityLayers(t *testing.T) {
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	loader := NewLoader(art.FS)
	for _, m := range maps {
		floor, ok := map[string]string{"station": "Concourse", "plaza": "Square"}[m.ID]
		if !ok {
			continue
		}
		st, err := loader.LoadLayers("scenes/expedition-"+m.ID+"/scene.json", view.Width, view.Height)
		if err != nil {
			t.Fatal(err)
		}
		p := st.Place(nil, 0, 0)
		if !slices.Equal(p, st.Place(nil, 0, AmbientTicks*1000/TicksPerSecond)) {
			t.Errorf("%s jumps when the ambient clock resets", m.ID)
		}
		street := st.Sprites[layerIndex(t, st, floor)].Frames[0]
		if !st.Sprites[0].Frames[0].Opaque() || st.Sprites[0].W < m.Width {
			t.Errorf("%s backdrop has gaps", m.ID)
		}
		for x := range m.Width {
			if street.NRGBAAt(x, m.Floor).A != 255 {
				t.Fatalf("%s floor gap at %d", m.ID, x)
			}
		}

		// Track the entire crossing, including the part beyond the original
		// 336 px concept study. Only wrap once the last pixel has left.
		k := layerIndex(t, st, "Aether koi")
		w := st.Sprites[k].W
		start := p[k].X
		last, wraps := start, 0
		for tick := 1; tick <= 48*TicksPerSecond; tick++ {
			p = st.Place(p, 0, tick*1000/TicksPerSecond)
			x := p[k].X
			if x < last {
				if last != view.Width-1 || x != -w {
					t.Fatalf("%s koi wrapped from %d to %d", m.ID, last, x)
				}
				wraps++
			}
			last = x
		}
		if wraps != 1 || last != start {
			t.Errorf("%s koi made %d crossings, ended at %d, want %d", m.ID, wraps, last, start)
		}
		if m.ID == "plaza" {
			i := layerIndex(t, st, "Fountain")
			f := st.Sprites[i]
			if p[i].X+f.W/2 != 224 || p[i].Y+f.H != m.Floor || f.Clip.Duration() != 1500 {
				t.Fatal("fountain moved or changed timing")
			}
			rim := image.Rect(0, 97, 112, 112)
			for j, img := range f.Frames {
				if bytes.Equal(img.Pix, f.Frames[(j+1)%len(f.Frames)].Pix) {
					t.Errorf("held fountain frame %d", j)
				}
				for y := range f.H {
					if img.NRGBAAt(0, y).A != 0 || img.NRGBAAt(f.W-1, y).A != 0 {
						t.Fatalf("spray touches edge in frame %d", j)
					}
				}
				if !bytes.Equal(img.SubImage(rim).(*image.NRGBA).Pix, f.Frames[0].SubImage(rim).(*image.NRGBA).Pix) {
					t.Fatalf("rim moved in frame %d", j)
				}
			}
		}
	}
}
