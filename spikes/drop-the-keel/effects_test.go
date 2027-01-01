package main

import (
	"bytes"
	"image"
	"image/png"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/spikes/drop-the-keel/trial"
)

func TestDeadweightFitsTheLedge(t *testing.T) {
	read := func(name string) image.Image {
		t.Helper()
		data, err := art.Vanguard.ReadFile("studies/vanguard/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		im, err := png.Decode(bytes.NewReader(data))
		if err != nil {
			t.Fatal(err)
		}
		return im
	}
	full, small := read("quake"), read("quake-bank")
	for n := 1; n <= quakeWidth; n++ {
		offset, bank := quakeWindow(n)
		im, width := full, quakeWidth
		if bank {
			im, width = small, bankWidth
		}
		if im.Bounds() != image.Rect(0, 0, width*8, 64) || offset < 0 || offset+n > width {
			t.Fatalf("reach %d, invalid window at %d in %v", n, offset, im.Bounds())
		}
		// Every column of the active line must be visible on impact.
		for x := offset; x < offset+n; x++ {
			var covered uint32
			for y := 50; y <= 56; y++ {
				_, _, _, a := im.At(x, y).RGBA()
				covered |= a
			}
			if covered == 0 {
				t.Fatalf("reach %d, gap at column %d", n, x-offset)
			}
		}
		// Neither end of the window may cut through flying debris.
		for pose := range 8 {
			for _, edge := range []int{offset, offset + n - 1} {
				for y := range 49 {
					if _, _, _, a := im.At(pose*width+edge, y).RGBA(); a != 0 {
						t.Fatalf("reach %d, clipped pose %d at (%d,%d)", n, pose, edge, y)
					}
				}
			}
		}
	}
}

func TestWakeFollowsTheBlade(t *testing.T) {
	// Compare every tick, including the gap while the slab comes
	// back up. A light cut must never show the returning edge.
	for _, heavy := range []bool{false, true} {
		for age := range 32 {
			want := -1
			switch {
			case age >= 6 && age < 14:
				want = age - 6
				if heavy {
					want += 8
				}
			case heavy && age >= 16 && age < 24:
				want = age
			}
			frame, visible := wakeFrame(age, heavy)
			if visible != (want >= 0) || visible && frame != want {
				t.Fatalf("heavy %t, age %d: frame %d visible %t, want %d", heavy, age, frame, visible, want)
			}
		}
	}
}

func TestContactArtRequiresAHit(t *testing.T) {
	g := testGame(t)
	g.update(buttons{VanguardInput: sim.VanguardInput{Move: -1, Skill: sim.KeelCut}})
	for range sim.KeelCut.Timing().Impact {
		g.update(buttons{})
	}
	if _, visible := wakeFrame(g.Kit.Age, g.Kit.Heavy); !visible || len(g.fx.hits) != 0 {
		t.Fatal("empty cut needs a wake alone")
	}
}

func TestBothSidesThrowDebrisOutward(t *testing.T) {
	g := testGame(t)
	g.update(buttons{watch: true, selectMode: true, mode: trial.Flank})
	for range 116 {
		g.update(buttons{})
	}
	if len(g.fx.hits) != 2 || g.fx.life != 24 {
		t.Fatalf("impact: %+v", g.fx)
	}
	for i := range 12 {
		if len(g.fx.hits) != 2 || g.fx.hits[0].dir == g.fx.hits[1].dir {
			t.Fatalf("tick %d, lost a side: %+v", i, g.fx.hits)
		}
		for _, h := range g.fx.hits {
			if h.life != 12-i || !h.heavy || (h.x-g.fx.quakeX)*h.dir <= 0 {
				t.Fatalf("tick %d, invalid impact: %+v", i, h)
			}
		}
		g.update(buttons{})
	}
	if len(g.fx.hits) != 0 {
		t.Fatal("lingering sparks after 12 ticks")
	}
}
