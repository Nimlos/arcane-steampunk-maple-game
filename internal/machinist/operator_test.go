package machinist

import (
	"bytes"
	"image"
	"image/png"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

func TestOperatorRegistration(t *testing.T) {
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	var a operatorArt
	if err := a.load(); err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"Idle", "Walk", "Run", "StartJump", "Jump", "Fall", "Land", "BasicAttack", "Hurt"} {
		tag, ok := atlas.Tag(name)
		if !ok || tag.Last >= operatorFrames {
			t.Fatalf("missing operator poses for %s", name)
		}
		for i := tag.First; i <= tag.Last; i++ {
			if atlas.Frames[i].Strip != i+1 {
				t.Fatalf("misaligned %s frame %d", name, i)
			}
		}
	}
	for i, want := range []int{1, 3, 2, 0, -2, -1} {
		if a.hip[36+i] != want {
			t.Errorf("run pose %d hip shift %d, want %d", i, a.hip[36+i], want)
		}
	}
	for dir, want := range map[int]image.Point{1: image.Pt(44, 24), -1: image.Pt(19, 24)} {
		if got := a.hand(0, dir, 32, 56); got != want {
			t.Errorf("ready palm facing %d at %v, want %v", dir, got, want)
		}
	}
}

func TestReadyClearance(t *testing.T) {
	decode := func(name string) image.Image {
		data, err := art.Machinist.ReadFile("studies/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		img, err := png.Decode(bytes.NewReader(data))
		if err != nil {
			t.Fatal(err)
		}
		return img
	}
	body, jaw := decode("machinist/operator"), decode("machinist-jaw")
	var a operatorArt
	if err := a.load(); err != nil {
		t.Fatal(err)
	}
	// Check the lowest point of the hover cycle over every idle drawing.
	for i := 0; i < 24; i++ {
		origin := clawHome(a.palm[i], 1, 63).Sub(image.Pt(32, 20))
		for y := 0; y < 40; y++ {
			for x := 0; x < 64; x++ {
				if _, _, _, alpha := jaw.At(x, y).RGBA(); alpha == 0 {
					continue
				}
				for dy := 0; dy <= 2; dy++ {
					if _, _, _, alpha := body.At(64*i+origin.X+x, origin.Y+y+dy).RGBA(); alpha != 0 {
						t.Fatalf("idle pose %d has less than two clear pixels beneath the claw", i+1)
					}
				}
			}
		}
	}
}

func TestFittedOperatorKeepsAllGloveAndHipAnchors(t *testing.T) {
	var g Game
	if err := g.operator.load(); err != nil {
		t.Fatal(err)
	}
	base := g.operator
	for _, look := range []appearance.Look{{1, 1, 1, 1, 2, 2}, {0, 2, 4, 0, 4, 1}, {}} {
		if err := g.Dress(look); err != nil {
			t.Fatal(err)
		}
		if g.operator.palm != base.palm || g.operator.hip != base.hip {
			t.Fatal("the claw or airborne gesture moved with a cosmetic choice")
		}
		if g.operator.poses[0] == base.poses[0] {
			t.Fatal("did not update operator")
		}
		fitted := g.operator.poses[0]
		if err := g.Dress(look); err != nil || g.operator.poses[0] != fitted {
			t.Fatal("an unchanged visit reloaded the actor")
		}
	}
}

func TestClawMotion(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	for mode, closeTick := range map[trial.Mode]int{trial.PickOne: 3, trial.CatchBoth: 12} {
		r.Reset(mode, sim.Command{})
		for tick := 1; tick <= closeTick+sim.SnapRecovery; tick++ {
			r.Step(sim.Command{Skill: tick == 1})
			home, target := image.Pt(10+tick, 20), image.Pt(120+tick, 62)
			got := clawAt(&r.Snap, home, target)
			switch {
			case closeTick == 12 && tick >= 2 && tick < 7:
				if got.cel != flyingClaw || got.center.X <= home.X || got.center.X >= target.X {
					t.Fatalf("flight update %d: %+v", tick, got)
				}
			case closeTick == 12 && tick == 1, tick >= closeTick+16:
				if got != (clawPose{home, hoverClaw, 0}) {
					t.Fatalf("expected claw at moving hand on update %d, got %+v", tick, got)
				}
			case tick < closeTick:
				if got != (clawPose{target, upperJaw, 8}) {
					t.Fatalf("expected open jaws on update %d, got %+v", tick, got)
				}
			case tick < closeTick+5:
				if got != (clawPose{target, upperJaw, 0}) {
					t.Fatalf("expected clamped jaws on update %d, got %+v", tick, got)
				}
			default:
				if got.center.X <= home.X || got.center.X >= target.X {
					t.Fatalf("return update %d: %+v", tick, got)
				}
			}
		}
	}
}

func TestSnapPoses(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	g := Game{Trial: r}
	for _, tc := range []struct {
		mode  trial.Mode
		poses []int
		hits  int
	}{
		{trial.PickOne, []int{1, 3, 6}, 1},
		{trial.CatchBoth, []int{1, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5, 6}, 2},
		{trial.Hunt, []int{1, 3, 6}, 0},
	} {
		r.Reset(tc.mode, sim.Command{})
		g.fx = effects{}
		for i, want := range tc.poses {
			r.Step(sim.Command{Skill: i == 0})
			g.fx.observe(&g)
			if got := castPose(&r.Snap); got != want {
				t.Fatalf("drill %d update %d pose %d want %d", tc.mode, i+1, got, want)
			}
			if i < len(tc.poses)-1 && g.fx.flash > 0 {
				t.Fatal("early impact")
			}
		}
		if len(g.fx.flashes) != tc.hits || (g.fx.flash == impactTicks) != (tc.hits > 0) {
			t.Fatalf("drill %d impact mismatch", tc.mode)
		}
		r.Interrupt(sim.Command{})
		if castPose(&r.Snap) != 0 {
			t.Fatal("interrupted throw left hooks on screen")
		}
	}
	r.Reset(trial.CatchBoth, sim.Command{})
	r.Step(sim.Command{Skill: true})
	r.Step(sim.Command{Guard: true})
	if castPose(&r.Snap) != 10 {
		t.Fatal("recalled throw should show the guard")
	}
}
