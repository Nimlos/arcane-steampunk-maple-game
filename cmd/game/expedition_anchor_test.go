package main

import (
	"image"
	"os"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestDialogueFootAnchor(t *testing.T) {
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := traveller{atlas: atlas}
	feet := image.Pt(319, 272)
	for _, tc := range []struct{ offset, facing, want int }{
		{-24, 1, -1}, {24, -1, 1}, {0, 1, 1}, {0, -1, -1},
	} {
		m := tr.dialogueTransform(feet, feet.X+tc.offset, tc.facing)
		ax, ay := float64(atlas.AnchorX), float64(atlas.AnchorY)
		x, y := m.Apply(ax, ay)
		if x != float64(feet.X) || y != float64(feet.Y) {
			t.Errorf("%+v: anchor moved to (%v,%v)", tc, x, y)
		}
		ahead, _ := m.Apply(ax+1, ay)
		if ahead-x != float64(tc.want) {
			t.Errorf("%+v: facing %v", tc, ahead-x)
		}
	}
}

func TestTalkFromBothSides(t *testing.T) {
	script, err := replay.Load(os.DirFS("../../internal/expedition/testdata"), "talk-sides.json")
	if err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	tick := 0
	for _, side := range []string{"left", "right"} {
		var start image.Point
		for _, stage := range []string{"before", "talk", "after"} {
			name := side + "-" + stage
			stop := script.Snapshots[name]
			if stop <= tick {
				t.Fatalf("missing or misplaced snapshot %s", name)
			}
			for ; tick < stop; tick++ {
				s.Step(script.Commands[tick])
			}
			_, x, _, near := s.Speaker()
			feet := image.Pt(s.World.Player.X, s.World.Player.Y)
			if !near || (s.Dialogue != nil) != (stage == "talk") {
				t.Fatalf("%s: wrong dialogue state", name)
			}
			if stage == "before" {
				start = feet
				if pixels(feet.X) == x || (pixels(feet.X) < x) != (side == "left") {
					t.Fatalf("%s: wrong side of speaker at %d", name, x)
				}
			} else if feet != start {
				t.Fatalf("%s: moved from %v to %v", name, start, feet)
			}
		}
	}
}
