package portrait

import (
	"bytes"
	"image"
	"image/draw"
	"image/png"
	"os"
	"testing"

	"arcanesteampunk/internal/appearance"
)

func figure(t *testing.T, pair int, look appearance.Look) *image.NRGBA {
	t.Helper()
	img, err := Figure(pair, look)
	if err != nil {
		t.Fatal(err)
	}
	if img.Bounds() != image.Rect(0, 0, 192, 208) {
		t.Fatalf("figure bounds %v", img.Bounds())
	}
	return img
}

func TestApprovedPoses(t *testing.T) {
	for pair, name := range []string{"guard", "dual", "staff"} {
		raw, err := os.ReadFile("../../docs/art/studies/character-" + name + "/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		ref, err := png.Decode(bytes.NewReader(raw))
		if err != nil {
			t.Fatal(err)
		}
		want := image.NewNRGBA(ref.Bounds())
		draw.Draw(want, want.Bounds(), ref, image.Point{}, draw.Src)
		got := figure(t, pair, appearance.Look{})
		if !bytes.Equal(got.Pix, want.Pix) {
			t.Errorf("default %s differs from the approved drawing", name)
		}
	}
}

func TestFittings(t *testing.T) {
	points, err := layers()
	if err != nil {
		t.Fatal(err)
	}
	for pair := range pairs {
		original := figure(t, pair, appearance.Look{})
		eye := image.Pt(125, 24)
		if pair == 2 {
			eye = image.Pt(118, 19)
		}
		seen := map[string]bool{}
		for body := range appearance.Body.Options() {
			for style := range appearance.Hair.Options() {
				for face := range appearance.Face.Options() {
					look := appearance.Look{appearance.Body: uint8(body), appearance.Hair: uint8(style), appearance.Face: uint8(face)}
					img := figure(t, pair, look)
					if seen[string(img.Pix)] {
						t.Errorf("shape repeated for pose %d, look %v", pair, look)
					}
					seen[string(img.Pix)] = true
					// The eyes share a pivot and the skin and hair shapes must
					// leave every foot, arm and weapon in its approved pose.
					if img.NRGBAAt(eye.X, eye.Y) != original.NRGBAAt(eye.X, eye.Y) {
						t.Errorf("eye moved for pose %d, look %v", pair, look)
					}
					for _, p := range points[grip+pair] {
						x, y := int(p.x), int(p.y)
						if img.NRGBAAt(x, y) != original.NRGBAAt(x, y) {
							t.Fatalf("equipment changed at %d,%d for pose %d, look %v", x, y, pair, look)
						}
					}
					start := img.PixOffset(0, 121)
					if !bytes.Equal(img.Pix[start:], original.Pix[start:]) {
						t.Errorf("feet moved for pose %d, look %v", pair, look)
					}
				}
			}
		}
	}
}

func TestDyeChoices(t *testing.T) {
	// Each region deliberately excludes other materials of a similar
	// colour, such as the violet shield and the leather boot fastenings.
	region := map[appearance.Feature]image.Rectangle{
		appearance.HairColor: image.Rect(60, 0, 138, 40),
		appearance.Skin:      image.Rect(76, 8, 168, 108),
		appearance.Outfit:    image.Rect(0, 30, 142, 146),
	}
	for pair := range pairs {
		base := appearance.Look{appearance.Body: 1, appearance.Hair: 2, appearance.Face: 1}
		original := figure(t, pair, base)
		for feature, r := range region {
			for i := 1; i < feature.Options(); i++ {
				look := base
				look[feature] = uint8(i)
				img := figure(t, pair, look)
				if bytes.Equal(img.Pix, original.Pix) {
					t.Errorf("invisible change for pose %d, look %v", pair, look)
				}
				for y := range height {
					for x := range width {
						a, b := img.NRGBAAt(x, y), original.NRGBAAt(x, y)
						if a.A != b.A || (a != b && !image.Pt(x, y).In(r)) {
							t.Fatalf("dye spilled at %d,%d for pose %d, look %v", x, y, pair, look)
						}
					}
				}
			}
		}
	}
}

func TestInvalidChoices(t *testing.T) {
	for _, pair := range []int{-1, pairs} {
		if _, err := Figure(pair, appearance.Look{}); err == nil {
			t.Errorf("accepted pose %d", pair)
		}
	}
	if _, err := Figure(0, appearance.Look{appearance.Body: 255}); err == nil {
		t.Error("accepted invalid body")
	}
}
