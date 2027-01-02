package vanguard

import (
	"bytes"
	"image"
	"image/png"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"
)

func readStudy(t *testing.T, path string) image.Image {
	t.Helper()
	data, err := art.Vanguard.ReadFile("studies/" + path + ".png")
	if err != nil {
		t.Fatal(err)
	}
	im, err := png.Decode(bytes.NewReader(data))
	if err != nil {
		t.Fatal(err)
	}
	return im
}

func TestCutMeetsTheShellOnImpact(t *testing.T) {
	// In Catch the small claw commits at 33 px. Check the actual steel
	// against its first stagger pose, without the trail or hit flash.
	body := readStudy(t, "vanguard/guard")
	claw := readStudy(t, "dewclaw-ordinary/dewclaw-ordinary")
	touches := func(pose, recoil int) bool {
		for x := 33; x < 48; x++ {
			for y := -14; y < 0; y++ {
				_, _, _, a := body.At(pose*144+56+x, 84+y).RGBA()
				_, _, _, b := claw.At(recoil*96+48+x-33, 66+y).RGBA()
				if a > 0 && b > 0 {
					return true
				}
			}
		}
		return false
	}
	first := sim.KeelCut.Timing().Impact
	for _, hit := range []struct {
		tick  int
		heavy bool
	}{{first, false}, {first, true}, {sim.KeelReturn, true}} {
		for _, recoil := range []int{60, 65} {
			if touches(cutPose(hit.tick-1, hit.heavy), recoil) || !touches(cutPose(hit.tick, hit.heavy), recoil) {
				t.Errorf("blade contact out of sync at tick %d, heavy %t, stagger pose %d", hit.tick, hit.heavy, recoil)
			}
		}
	}
}

func TestCarryFollowsThePlate(t *testing.T) {
	g := testGame(t)
	p := &g.World.Player
	g.Kit.Slab, g.Kit.SlabDir = 1, 1
	for _, dir := range []int{-1, 1} {
		p.Facing = dir
		for phase := range carryFrames {
			g.clock = phase * 10
			g.fx.running = phase >= 4 && phase < 12
			g.fx.walk = (phase - 4) * 8 * sim.Unit
			p.Grounded = phase < 12
			p.VY = (phase - 13) * 2 * sim.Unit
			want := phase
			if dir == g.Kit.SlabDir {
				want += wardCarry
			}
			if pose, face := g.actorPose(); pose != want || face != dir {
				t.Fatalf("phase %d, facing %d: pose %d facing %d, want pose %d", phase, dir, pose, face, want)
			}
		}
	}
}

func TestDeadweightFitsTheLedge(t *testing.T) {
	full, small := readStudy(t, "vanguard/quake"), readStudy(t, "vanguard/quake-bank")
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
