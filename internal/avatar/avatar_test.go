package avatar

import (
	"bytes"
	"image"
	"image/color"
	"testing"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/travellerframes"
)

func TestPlacementCoverage(t *testing.T) {
	// Moving attacks use the full grid or a back, separately moving legs
	// and one of three front poses per row. Only the front carries a head.
	for name, want := range map[string]int{Field: 121, "study": 500, "walk": 12, "stride": 29, "air": 59,
		"combat": 2750, "combat-layers": 150, Machinist: 99, Vanguard: 57} {
		t.Run(name, func(t *testing.T) {
			sheet, err := Load(name)
			if err != nil {
				t.Fatal(err)
			}
			count := 0
			for _, p := range sheet.pieces {
				head, body := false, false
				for _, px := range p.texels {
					head = head || px.head != 0
					body = body || px.ink[0] != px.ink[1]
					for _, index := range px.ink {
						if int(index) >= len(sheet.palette.Inks) && (index < skinBase || int(index) >= clothBase+len(sheet.palette.Cloth)) {
							t.Fatalf("unassigned ink %d in %v", index, p.rect)
						}
					}
				}
				if head {
					count++
					if !body {
						t.Fatalf("missing second body in %v", p.rect)
					}
				}
			}
			if count != want {
				t.Fatalf("heads %d, want %d", count, want)
			}
		})
	}
}

func TestAllOutfitsShareChoices(t *testing.T) {
	// Reuse a single idle cell just as the editor does. Cycle every option
	// independently and check that switching back clears the old silhouette.
	for _, name := range []string{Field, Machinist, Vanguard} {
		sheet, err := Load(name)
		if err != nil {
			t.Fatal(err)
		}
		dst := image.NewNRGBA(image.Rectangle{Max: sheet.cell})
		render := func(l appearance.Look) []byte {
			t.Helper()
			if err := sheet.Fit(dst, l); err != nil {
				t.Fatal(err)
			}
			return bytes.Clone(dst.Pix)
		}
		first := render(appearance.Look{})
		for f := range appearance.Count {
			variants := map[string]bool{}
			for i := range f.Options() {
				var l appearance.Look
				l[f] = uint8(i)
				key := string(render(l))
				if variants[key] {
					t.Errorf("%s: %s %s invisible", name, f.Label(), l.Label(f))
				}
				variants[key] = true
			}
		}
		render(appearance.Look{1, 1, 1, 1, 1, 1})
		if !bytes.Equal(first, render(appearance.Look{})) {
			t.Errorf("%s retained a previous look", name)
		}
		if err := sheet.Fit(dst, appearance.Look{appearance.Body: 2}); err == nil {
			t.Fatal("invalid body accepted")
		}
	}
}

func TestSharedAtlasAndImpactStayIntact(t *testing.T) {
	a, src, err := travellerframes.FieldAtlas()
	if err != nil {
		t.Fatal(err)
	}
	original := pixels(src)
	before := bytes.Clone(original.Pix)
	changed, err := Dress(Field, src, appearance.Look{1, 2, 4, 0, 3, 5})
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(before, original.Pix) || bytes.Equal(changed.Pix, before) {
		t.Fatal("expected an independent player sheet")
	}
	for _, name := range []string{"Impact", "Splatter", "Guard", "Sweep"} {
		tag, ok := a.Tag(name)
		if !ok {
			t.Fatal(name)
		}
		for i := tag.First; i <= tag.Last; i++ {
			r := a.Rect(i)
			for y := r.Min.Y; y < r.Max.Y; y++ {
				j := original.PixOffset(r.Min.X, y)
				if !bytes.Equal(before[j:j+4*r.Dx()], changed.Pix[j:j+4*r.Dx()]) {
					t.Fatalf("changed shared %s overlay on frame %d", name, i)
				}
			}
		}
	}
}

func TestNoDyeOnBallastOrBlade(t *testing.T) {
	original, err := Uniform(Vanguard, nil)
	if err != nil {
		t.Fatal(err)
	}
	l := appearance.Look{1, 1, 5, 1, 4, 2}
	fitted, err := Uniform(Vanguard, &l)
	if err != nil {
		t.Fatal(err)
	}
	keys := map[color.NRGBA]bool{}
	for _, rgb := range []uint32{0x4b107e, 0x7953b0, 0x942bff, 0xffd2ff} {
		keys[rgba(rgb)] = true
	}
	a, b := pixels(original), pixels(fitted)
	for y := 0; y < a.Bounds().Dy(); y++ {
		for x := 0; x < a.Bounds().Dx(); x++ {
			before, after := a.NRGBAAt(x, y), b.NRGBAAt(x, y)
			if (keys[before] || keys[after] || x < 144 && x >= 80) && before != after {
				t.Fatalf("changed weapon or glass at %d,%d", x, y)
			}
		}
	}
}
