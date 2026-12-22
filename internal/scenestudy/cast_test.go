package scenestudy

import (
	"bytes"
	"image"
	"strings"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/view"
)

// Keep independently commissioned people addressable by the compositor.
// The cabin moves its scenery past the passengers, never the passengers.
func TestTravelCast(t *testing.T) {
	loader := NewLoader(art.FS)
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	names := map[string][]string{
		"station":  {"conductor", "mechanic"},
		"plaza":    {"florist", "fruiterer", "courier", "clerk", "surveyor"},
		"terminal": {"cashier", "singer", "porter", "usher"},
		"cabin":    {"tea", "buyer", "reader", "student", "purser", "observer"},
		"landing":  {"steward"},
	}
	counter := map[string]int{"florist": 249, "fruiterer": 249, "clerk": 245, "cashier": 261}
	speakers := map[string]string{"conductor": "Conductor", "clerk": "Commission", "steward": "Pier steward"}
	motion := map[string]string{
		"conductor": "duty", "mechanic": "crank", "clerk": "signature", "surveyor": "study",
		"florist": "bouquet", "fruiterer": "inspect", "courier": "run",
		"tea": "serving", "buyer": "thanks", "reader": "leaf", "student": "lesson",
		"purser": "watch", "observer": "focus",
		"cashier": "ticket", "singer": "pass", "porter": "pack", "usher": "welcome",
		"steward": "line",
	}
	seen := map[string]*image.NRGBA{}
	for _, m := range maps {
		if len(names[m.ID]) == 0 {
			continue
		}
		scene, err := loader.LoadLayers("scenes/expedition-"+m.ID+"/scene.json", view.Width, view.Height)
		if err != nil {
			t.Fatal(err)
		}
		for _, name := range names[m.ID] {
			i := layerIndex(t, scene, "NPC "+name)
			l, sp := scene.Scene.Layers[i], scene.Sprites[i]
			file := motion[name]
			if file == "" {
				file = name
			}
			if !strings.HasSuffix(l.Image, "/caelbridge-"+name+"/"+file+".png") || sp.W != 48 || sp.H != 64 {
				t.Fatalf("%s needs its own 48x64 source", name)
			}
			img := sp.Frames[0]
			for other, p := range seen {
				if bytes.Equal(img.Pix, p.Pix) {
					t.Errorf("%s reuses %s", name, other)
				}
			}
			seen[name] = img
			base := m.Floor
			if y, ok := counter[name]; ok {
				base = y
			}
			if l.Y+sp.H != base {
				t.Errorf("%s misses the support at y%d", name, base)
			}
			for frame, cel := range sp.Frames {
				grounded := false
				for x := range sp.W {
					if cel.NRGBAAt(x, sp.H-1).A != 0 {
						grounded = true
						break
					}
				}
				// Both boots leave the pavement between the courier's steps.
				airborne := name == "courier" && (frame == 3 || frame == 7)
				if grounded == airborne {
					t.Errorf("%s frame %d grounded = %v, want %v", name, frame, grounded, !airborne)
				}
			}
			if m.ID == "cabin" && l.ParallaxPct() != 0 {
				t.Errorf("%s drifts with the scenery", name)
			}
			if role, ok := speakers[name]; ok {
				found := false
				for _, point := range m.Landmarks {
					if point.Name == role && point.X == l.X+sp.W/2 {
						found = true
					}
				}
				if !found {
					t.Errorf("%s and the talk prompt are misaligned", name)
				}
			}
		}
	}
}

func TestStationMotion(t *testing.T) {
	st, err := NewLoader(art.FS).LoadLayers("scenes/expedition-station/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"conductor", "mechanic"} {
		ref, err := readPNG(art.FS, "studies/caelbridge-"+name+"/"+name+".png")
		if err != nil {
			t.Fatal(err)
		}
		frames := st.Sprites[layerIndex(t, st, "NPC "+name)].Frames
		for _, i := range []int{0, len(frames) - 1} {
			if !bytes.Equal(ref.Pix, frames[i].Pix) {
				t.Errorf("%s frame %d differs from approved rest", name, i)
			}
		}
	}
	valve, hand := layerIndex(t, st, "Lift valve"), layerIndex(t, st, "NPC mechanic")
	if valve >= hand || layerIndex(t, st, "Carriage steam") >= layerIndex(t, st, "Carriage") || layerIndex(t, st, "Swifts") >= layerIndex(t, st, "Concourse") {
		t.Fatal("station layer occlusion changed")
	}
	for ms := 0; ms <= 6000; ms += 50 {
		p := st.Place(nil, 0, ms)
		if p[valve].Frame != ms/100%60 || p[hand].Frame != p[valve].Frame || p[valve].X+28 != 452 || p[valve].Y+75 != 235 {
			t.Fatalf("wheel and hands out of sync at %d ms", ms)
		}
	}
}

func TestPlazaMotion(t *testing.T) {
	st, err := NewLoader(art.FS).LoadLayers("scenes/expedition-plaza/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"pennant", "florist", "fruiterer", "clerk", "surveyor", "courier"} {
		id := "NPC " + name
		if name == "pennant" {
			id = "Koi pennant"
		}
		ref, err := readPNG(art.FS, "studies/caelbridge-"+name+"/"+name+".png")
		if err != nil {
			t.Fatal(err)
		}
		frames := st.Sprites[layerIndex(t, st, id)].Frames
		if len(frames) < 2 || !bytes.Equal(ref.Pix, frames[0].Pix) {
			t.Errorf("%s needs an animation starting on the approved pose", name)
		}
	}
	i := layerIndex(t, st, "NPC courier")
	if i <= layerIndex(t, st, "NPC surveyor") {
		t.Fatal("courier should run in front of the surveyor")
	}
	p := st.Place(nil, 0, 0)
	start := p[i].X
	last, wraps := start, 0
	for tick := 1; tick <= 9*TicksPerSecond; tick++ {
		p = st.Place(p, 0, tick*1000/TicksPerSecond)
		x := p[i].X
		if x < last {
			// At 76.4 px/s each tick advances one or two pixels.
			if last < view.Width-2 || x > -st.Sprites[i].W+1 {
				t.Fatalf("courier wrapped on screen from %d to %d", last, x)
			}
			wraps++
		}
		last = x
	}
	if wraps != 1 || last != start {
		t.Errorf("courier made %d crossings, ended at %d, want %d", wraps, last, start)
	}
}
