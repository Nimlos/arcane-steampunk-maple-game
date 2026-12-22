package scenestudy

import (
	"bytes"
	"image"
	"image/draw"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

func TestFerryAssembly(t *testing.T) {
	loader := NewLoader(art.FS)
	load := func(id string) *Study {
		t.Helper()
		scene, err := loader.LoadLayers("scenes/expedition-"+id+"/scene.json", view.Width, view.Height)
		if err != nil {
			t.Fatal(err)
		}
		return scene
	}
	quay, cabin, pier := load("terminal"), load("cabin"), load("landing")
	ship := quay.Sprites[layerIndex(t, quay, "Passenger koi")].Frames[0]
	if ship != pier.Sprites[layerIndex(t, pier, "Passenger koi")].Frames[0] {
		t.Fatal("the two berths should share one hull")
	}
	checkTerminalMotion(t, quay)
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, m := range maps {
		var scene *Study
		var floor string
		switch m.ID {
		case "terminal":
			scene, floor = quay, "Ticket kiosk and quay"
		case "cabin":
			scene, floor = cabin, "Saloon"
		case "landing":
			scene, floor = pier, "Pier"
		default:
			continue
		}
		terrain := scene.Sprites[layerIndex(t, scene, floor)].Frames[0]
		for x := range m.Width {
			if terrain.NRGBAAt(x, m.Floor).A != 255 {
				t.Fatalf("gap in %s at x%d", floor, x)
			}
		}
		for _, e := range m.Exits {
			if e.To != "cabin" {
				continue
			}
			for _, cam := range append(m.CameraStops, max(0, e.X-view.WorldWidth/2)) {
				layers := scene.Place(nil, cam, 0)
				p := layers[layerIndex(t, scene, "Passenger koi")]
				eye := layers[layerIndex(t, scene, "Gold aperture")]
				if eye.Layer <= p.Layer || eye.X+24 != p.X+880 || eye.Y+24 != p.Y+176 {
					t.Fatalf("misaligned aperture in %s at %d", m.ID, cam)
				}
				if p.X+576 != e.X-cam || p.Y+288 != m.Floor {
					t.Fatalf("misaligned threshold in %s at %d", m.ID, cam)
				}
				if cam == 256 && p.X+880 >= view.WorldWidth {
					t.Fatal("eye lost at boarding")
				}
			}
			for y := m.Floor - 48; y < m.Floor; y++ {
				for x := e.X - expedition.ExitHalfWidth; x <= e.X+expedition.ExitHalfWidth; x++ {
					if terrain.NRGBAAt(x, y).A != 0 {
						t.Fatalf("obstructed boarding at %d,%d", x, y)
					}
				}
			}
		}
	}
}

func checkTerminalMotion(t *testing.T, quay *Study) {
	t.Helper()
	hull := layerIndex(t, quay, "Passenger koi")
	fork := layerIndex(t, quay, "Forked tail")
	ripples := layerIndex(t, quay, "Lake ripples")
	if ripples >= fork || fork >= hull {
		t.Fatal("water and tail must sit behind the brass collar")
	}
	// The separate moving pieces must reproduce the approved ferry at rest.
	ref, err := readPNG(art.FS, "studies/expedition-ferry/ferry.png")
	if err != nil {
		t.Fatal(err)
	}
	ps := quay.Place(nil, 0, 0)
	tail := quay.Sprites[fork].Frames[ps[fork].Frame]
	origin := image.Pt(ps[fork].X, ps[fork].Y)
	for _, y := range []int{111, 253} {
		if tail.NRGBAAt(76-origin.X, y-origin.Y).A == 0 {
			t.Errorf("missing fork tip at y%d", y)
		}
	}
	ship := image.NewNRGBA(ref.Bounds())
	draw.Draw(ship, tail.Bounds().Add(origin), tail, image.Point{}, draw.Src)
	for _, i := range []int{hull, layerIndex(t, quay, "Gold aperture")} {
		cel := quay.Sprites[i].Frames[ps[i].Frame]
		draw.Draw(ship, cel.Bounds().Add(image.Pt(ps[i].X, ps[i].Y)), cel, image.Point{}, draw.Over)
	}
	if !bytes.Equal(ship.Pix, ref.Pix) {
		t.Fatal("ferry at rest differs from the original elevation")
	}
	singer, porter := layerIndex(t, quay, "NPC singer"), layerIndex(t, quay, "NPC porter")
	for frame := 0; frame <= 72; frame++ {
		ps = quay.Place(ps, 320, frame*100)
		if ps[singer].Frame != frame%72 || ps[porter].Frame != ps[singer].Frame {
			t.Fatalf("ticket exchange out of sync at frame %d", frame)
		}
	}
}

func TestSaloonWindowsAndDoor(t *testing.T) {
	scene, err := LoadLayers(art.FS, "scenes/expedition-cabin/scene.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	river, door := layerIndex(t, scene, "Passing river"), layerIndex(t, scene, "Left door")
	for _, origin := range []string{"terminal", "landing"} {
		var ps []Placement
		for n := 0; n <= expedition.ArrivalTick; n++ {
			s := expedition.Session{Origin: origin, Elapsed: n}
			ps = scene.Place(ps, s.WindowX(), n*1000/sim.TicksPerSecond)
			want := float64(max(0, n-180)) * 640.0 / 600.0
			if origin == "landing" {
				want = 640 - want
			}
			for i, p := range ps {
				if i == river {
					if p.X != -int(want+0.5) || p.X+scene.Sprites[i].W < view.Width {
						t.Fatalf("window gap or drift from %s at %d", origin, n)
					}
				} else if p.X != scene.Scene.Layers[i].X {
					t.Fatalf("cabin layer %d moved", i)
				}
			}
			if (ps[door].Frame == 1) != (n == expedition.ArrivalTick) {
				t.Fatalf("wrong door frame on tick %d", n)
			}
		}
	}
}
