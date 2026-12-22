package main

import (
	"image"
	"image/color"
	"slices"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestPursuitAfterHit(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, tt := range []struct {
		name  string
		start func(tuning.Tuning) (*expedition.Session, error)
		walk  int
		skill bool
	}{
		{"dewclaw", expedition.NewReedbank, 99, false},
		{"dormouse", expedition.NewOrchard, 154, true},
		{"ram", expedition.NewSluice, 219, true},
	} {
		t.Run(tt.name, func(t *testing.T) {
			s, err := tt.start(tu)
			if err != nil {
				t.Fatal(err)
			}
			s.Step(sim.Command{})
			for range tt.walk {
				s.Step(sim.Command{Move: 1})
			}
			w := s.World
			m := &w.Monsters[0]
			stagger, chase := false, false
			for tick := 0; tick <= 65; tick++ {
				f := hud.BuildAt(w, s.CameraX(), 0)
				got := pursuitWarnings(nil, w, f)
				if m.Stagger > 0 || !m.Chasing {
					stagger = stagger || m.Stagger > 0
					if len(got) != 0 {
						t.Fatalf("tick %d: warning before pursuit: %v", tick, got)
					}
				} else {
					chase = true
					if len(got) != 1 || !stagger {
						t.Fatalf("tick %d: expected one pursuer after stagger, got %v", tick, got)
					}
					verifyPursuitPlacement(t, w, f, got)
					if got[0].Max.Y != f.Monsters[0].Rect.Min.Y-1 {
						t.Fatalf("tick %d: warning %v detached from bar %v", tick, got, f.Monsters[0].Rect)
					}
				}
				s.Step(sim.Command{Attack: tick == 0 && !tt.skill, Skill: tick == 0 && tt.skill})
			}
			if !chase {
				t.Fatal("strike never caused pursuit")
			}
		})
	}
}

func TestPursuitCrowdAndEdges(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewOrchard(tu)
	if err != nil {
		t.Fatal(err)
	}
	w := s.World
	for i := range 2 {
		m := &w.Monsters[i]
		m.X, m.Chasing, m.HP = 512*sim.Unit, true, m.Body.MaxHP-1
	}
	check := func(camX, want int) {
		t.Helper()
		f := hud.BuildAt(w, camX, 0)
		got := pursuitWarnings(nil, w, f)
		if len(got) != want {
			t.Fatalf("camera %d: got warnings %v, want %d", camX, got, want)
		}
		verifyPursuitPlacement(t, w, f, got)
	}
	check(192, 2) // Both damaged at the same spot, bars stacked.
	w.Monsters[1].Removed = true
	check(192, 1)
	check(512, 1)
	check(512-hud.World.Dx(), 1)
	check(550, 0)
	m := &w.Monsters[0]
	m.Chasing = false
	check(192, 0)
	m.Chasing, m.HP = true, 0
	check(192, 0)
}

// Two dormice can chase 24px apart. At player X 512 and camera X 192,
// the pair at 487 and 511 used to lose the second seal. Sweep both sides
// of the Traveller and the viewport, with a third pursuer as a stress case.
func TestPursuitPassingTraveller(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewOrchard(tu)
	if err != nil {
		t.Fatal(err)
	}
	w := s.World
	w.Player.X = 512 * sim.Unit
	for n := 2; n <= 3; n++ {
		if n == 3 {
			w.Monsters = append(w.Monsters, w.Monsters[0])
		}
		for x := 416; x <= 608; x++ {
			for i := range w.Monsters {
				m := &w.Monsters[i]
				m.X, m.Chasing, m.HP = (x+24*i)*sim.Unit, true, m.Body.MaxHP-1
			}
			for _, cam := range [...]int{192, x, x + 24*(n-1) - hud.World.Dx()} {
				f := hud.BuildAt(w, cam, 0)
				placeFieldBars(w, f)
				got := pursuitWarnings(nil, w, f)
				if len(got) != n {
					t.Fatalf("%d pursuing from X %d, camera %d: got %v", n, x, cam, got)
				}
				verifyPursuitPlacement(t, w, f, got)
				// Read the identical marks from left to right. In open space
				// each needs at most half a Traveller plus half a seal.
				limit := (travellerframes.CellW+sealW)/2 + 1
				if cam != 192 {
					// The edge can force a seal across the whole Traveller.
					limit += travellerframes.CellW/2 + sealW
				}
				slices.SortFunc(got, func(a, b image.Rectangle) int { return a.Min.X - b.Min.X })
				for i, r := range got {
					dx := r.Min.X + sealW/2 - (x + 24*i - cam)
					if dx < -limit || dx > limit || r.Min.Y < s.Map.Floor-45 {
						t.Fatalf("warning %v detached or covering the core marker at X %d, camera %d", r, x+24*i, cam)
					}
				}
			}
		}
	}
}

func verifyPursuitPlacement(t *testing.T, w *sim.World, f hud.Frame, got []image.Rectangle) {
	t.Helper()
	p := image.Pt(pixels(w.Player.X)-f.CamX-travellerframes.AnchorX, pixels(w.Player.Y)-f.CamY-travellerframes.AnchorY)
	hero := image.Rect(0, 0, travellerframes.CellW, travellerframes.CellH).Add(p)
	for i, r := range got {
		if !r.In(hud.World) || r.Overlaps(hero) || r.Size() != image.Pt(16, 19) {
			t.Fatalf("warning %v off-screen, touching Traveller %v or scaled", r, hero)
		}
		for _, mb := range f.Monsters {
			if r.Overlaps(mb.Rect) {
				t.Fatalf("warning %v covers health bar %v", r, mb.Rect)
			}
		}
		for _, earlier := range got[:i] {
			if r.Overlaps(earlier) {
				t.Fatalf("warnings overlap: %v", got)
			}
		}
	}
}

// The landing oval belongs to the Settings illustration. Contact damage
// gets only the full-strength red seal with its pale rim and mark.
func TestPursuitSeal(t *testing.T) {
	src := combathud.OverlayArt().Warning
	solid := 0
	for _, r := range pursuitSeal {
		for y := r.Min.Y; y < r.Max.Y; y++ {
			for x := r.Min.X; x < r.Max.X; x++ {
				switch c := src.RGBAAt(x, y); c {
				case color.RGBA{}:
				case color.RGBA{155, 25, 42, 255}, color.RGBA{255, 243, 183, 255}:
					solid++
				default:
					t.Fatalf("unwanted warning pixel %v at %d,%d", c, x, y)
				}
			}
		}
	}
	if solid != 284 {
		t.Fatalf("expected 284 seal pixels, got %d", solid)
	}
}
