package disc

import (
	"image"
	"testing"
)

func TestRotor(t *testing.T) {
	img, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	seen := map[image.Rectangle]bool{}
	for _, back := range []bool{false, true} {
		for tick := range 16 {
			src := Frame(tick, 1, back)
			if src != Frame(tick/2*2, 1, back) || src != Frame((16-tick/2*2)%16, -1, back) || !src.In(img.Bounds()) {
				t.Fatal("wrong rotation", tick, back, src)
			}
			seen[src] = true
			var bounds image.Rectangle
			for j := range size {
				for i := range size {
					_, _, _, a := img.At(src.Min.X+i, j).RGBA()
					if a != 0 {
						bounds = bounds.Union(image.Rect(i, j, i+1, j+1))
					}
				}
			}
			if bounds != image.Rect(2, 2, 18, 18) {
				t.Fatal("disc shifted inside the live box", tick, back, bounds)
			}
		}
		for age := 1; age <= 2; age++ {
			if src := Wake(age, back); !src.In(img.Bounds()) || seen[src] {
				t.Fatal("wrong wake cel", src)
			} else {
				seen[src] = true
			}
		}
	}
	if len(seen) != 20 {
		t.Fatal("missing cel", len(seen))
	}
}
