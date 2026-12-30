package travellerview

import (
	"image"
	"image/png"
	"os"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/travellerframes"
)

func TestReviewedTraveller(t *testing.T) {
	f, err := os.Open("../../docs/art/studies/traveller-refinish/traveller.png")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	ref, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	a, base, err := travellerframes.FieldAtlas()
	if err != nil {
		t.Fatal(err)
	}
	motion, err := FieldSheet()
	if err != nil {
		t.Fatal(err)
	}
	combat, err := art.TravellerSheet("combat", 55, 50)
	if err != nil {
		t.Fatal(err)
	}

	// The reviewed strip concatenates the nine clips in this order. Check
	// both paths through the standing combat windups and recoveries.
	index := 0
	check := func(sheet image.Image, at image.Point) {
		t.Helper()
		for y := range 64 {
			for x := range 64 {
				if sheet.At(at.X+x, at.Y+y) != ref.At(index*64+x, y) {
					t.Fatalf("review pose %d differs at %d,%d", index+1, x, y)
				}
			}
		}
	}
	for i := range 24 {
		check(base, a.Rect(i).Min)
		index++
	}
	for _, clip := range []struct{ start, n int }{{springRun, 72}, {smoothWalk, 36}, {forward, 40}, {forwardTouch, 15}} {
		for i := range clip.n {
			check(motion, StudyRect(clip.start+i).Min)
			index++
		}
	}
	row := 0
	for _, name := range []string{"BasicAttack", "HeavyStrike", "PalmWave", "Hurt"} {
		tag, ok := a.Tag(name)
		if !ok {
			t.Fatal(name)
		}
		for i := tag.First; i < tag.Last; i++ {
			check(base, a.Rect(i).Min)
			check(combat, image.Pt(0, row*64))
			index++
			row++
		}
	}
	if index*64 != ref.Bounds().Dx() {
		t.Fatal("unmapped review poses")
	}
}

func TestFieldContacts(t *testing.T) {
	old, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	live, err := FieldSheet()
	if err != nil {
		t.Fatal(err)
	}
	check := func(name string, before, after image.Image, i, cols int) {
		t.Helper()
		x0, y0 := i%cols*64, i/cols*64
		const sole = travellerframes.AnchorY - 1
		for x := x0; x < x0+64; x++ {
			_, _, _, a := before.At(x, y0+sole).RGBA()
			_, _, _, b := after.At(x, y0+sole).RGBA()
			if a != b {
				t.Fatalf("%s cell %d changed foot contact at x=%d", name, i, x-x0)
			}
		}
		// Every complete pose has a torso or head in the middle of the cell.
		for y := y0 + 12; y < y0+36; y++ {
			if _, _, _, a := after.At(x0+32, y).RGBA(); a != 0 {
				return
			}
		}
		t.Fatalf("%s cell %d missing body", name, i)
	}
	for i := smoothWalk; i < drive; i++ {
		check("walk", old, live, i, studyCols)
	}
	for i := rise; i < springRun+springCells; i++ {
		check("study", old, live, i, studyCols)
	}
	for _, grid := range []struct {
		name       string
		cols, rows int
	}{{"air", 59, 1}, {"stride", 29, 1}, {"walk", 12, 1}, {"combat", 55, 50}} {
		before, err := art.MotionSheet(grid.name, grid.cols, grid.rows)
		if err != nil {
			t.Fatal(err)
		}
		after, err := art.TravellerSheet(grid.name, grid.cols, grid.rows)
		if err != nil {
			t.Fatal(err)
		}
		for i := range grid.cols * grid.rows {
			check(grid.name, before, after, i, grid.cols)
		}
	}
}
