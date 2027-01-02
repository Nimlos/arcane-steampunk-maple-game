package scenestudy

import (
	"fmt"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/view"
)

func TestVeyraArt(t *testing.T) {
	m, st := checkCityStreetArt(t, expedition.Veyra, "veyra-v3")
	// A traveller can recognise a trail by its jade roof before
	// learning the trail's name.
	for _, door := range m.Exits {
		j := layerIndex(t, st, "Gate "+door.To)
		a := st.Scene.Layers[j].Animation
		trail := door.To == "floating-stones" || door.To == "fall-curtain"
		if a == nil || (a.Tag == "JadeGate") != trail {
			t.Errorf("wrong dome for %s", door.To)
		}
	}
	for i := range m.Shelves {
		j := layerIndex(t, st, fmt.Sprintf("Walkway %d", i+1))
		for x := range st.Sprites[j].W {
			if st.Sprites[j].Frames[0].NRGBAAt(x, 0).A != 255 {
				t.Fatalf("gap in %s at x%d", st.Scene.Layers[j].ID, x)
			}
		}
	}
	// No moving part is necessary to support the street. The bright
	// walking line stays solid even over the transparent arches.
	west := 0
	for i := 1; west < m.Width; {
		name := fmt.Sprintf("Street %d", i)
		if west == expedition.DeckStartX {
			name = "Brass deck"
		} else {
			i++
		}
		j := layerIndex(t, st, name)
		l, sp := st.Scene.Layers[j], st.Sprites[j]
		if l.X != west || l.Y != m.Floor || l.ParallaxPct() != 100 || l.Motion != nil || l.OpacityPct() != 100 {
			t.Fatalf("fixed street interrupted by %s at x%d", name, west)
		}
		for _, im := range sp.Frames {
			for x := range sp.W {
				if im.NRGBAAt(x, 0).A != 255 {
					t.Fatalf("gap in %s at x%d", name, west+x)
				}
			}
		}
		west += sp.W
		if name == "Brass deck" && west != expedition.DeckEndX {
			t.Fatal("brass footsteps outlast the deck")
		}
	}
	if !st.Sprites[0].Frames[0].Opaque() || st.Sprites[0].H < view.Height {
		t.Fatal("the sky must fill every arch")
	}
	for _, cam := range m.CameraStops {
		for _, p := range st.Place(nil, cam, 0)[:2] {
			if p.X > 0 || p.X+st.Sprites[p.Layer].W < view.Width {
				t.Errorf("skyline gap at camera %d", cam)
			}
		}
	}
}
