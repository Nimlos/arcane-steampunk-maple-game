package heavy

import (
	"image"
	"image/color"
	"testing"

	"arcanesteampunk/internal/travellerframes"
)

// visibleBounds finds the painted part of a cel relative to its top left.
func visibleBounds(img image.Image, r image.Rectangle) image.Rectangle {
	var visible image.Rectangle
	for y := range r.Dy() {
		for x := range r.Dx() {
			if _, _, _, a := img.At(r.Min.X+x, r.Min.Y+y).RGBA(); a != 0 {
				visible = visible.Union(image.Rect(x, y, x+1, y+1))
			}
		}
	}
	return visible
}

func TestWindupTracksKnuckles(t *testing.T) {
	img, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	atlas, body, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	heavy, ok := atlas.Tag("HeavyStrike")
	if !ok {
		t.Fatal("missing Heavy Strike poses")
	}
	// The Traveller draws the middle of the fist in the study's sand colour.
	sand := color.RGBA{0xe8, 0xaf, 0x83, 0xff}
	for tick, pose := range []int{0, 0, 1, 2, 3, 3, 4, 5} {
		r, offset := Windup(tick)
		if !r.In(img.Bounds()) || r != image.Rect(48*pose, 0, 48*(pose+1), 32) {
			t.Fatalf("tick %d got %v, want charge pose %d", tick, r, pose)
		}
		centre := r.Size().Div(2)
		hand := atlas.Rect(heavy.First + pose).Min.Add(image.Pt(atlas.AnchorX, atlas.AnchorY)).Add(offset).Add(centre)
		if color.RGBAModel.Convert(body.At(hand.X, hand.Y)) != sand {
			t.Errorf("tick %d misses the knuckles at %v", tick, hand)
		}
		p := r.Min.Add(centre)
		if _, _, _, a := img.At(p.X, p.Y).RGBA(); a != 0 || !centre.In(visibleBounds(img, r)) {
			t.Errorf("tick %d should frame the fist and leave its centre clear", tick)
		}
	}
}

func TestImpactClearsFloorAndBar(t *testing.T) {
	img, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	// On the 16 px ordinary Dewclaw, the floor starts at +8 and the
	// health bar ends at -13. Allow a clear pixel on either side.
	for age, pose := range []int{6, 6, 6, 7, 7, 8, 8, 8, 9, 9} {
		r, offset := Impact(age)
		if r != image.Rect(48*pose, 0, 48*(pose+1), 32) || offset != image.Pt(-24, -16) {
			t.Fatalf("age %d got %v at %v, want centred pose %d", age, r, offset, pose)
		}
		visible := visibleBounds(img, r).Add(offset)
		if visible.Empty() || visible.Min.Y < -11 || visible.Max.Y > 7 {
			t.Errorf("age %d should paint between bar and floor, got %v", age, visible)
		}
	}
}

func TestOutsideEffectWindows(t *testing.T) {
	for _, tick := range []int{-1, 8, 21, 24} {
		if r, _ := Windup(tick); !r.Empty() {
			t.Errorf("charge still visible at tick %d", tick)
		}
	}
	for _, age := range []int{-1, 10, 16} {
		if r, _ := Impact(age); !r.Empty() {
			t.Errorf("burst visible at age %d", age)
		}
	}
}
