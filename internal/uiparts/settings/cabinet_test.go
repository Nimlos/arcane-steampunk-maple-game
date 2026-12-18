package settings_test

import (
	"bufio"
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"image"
	"image/color"
	"os"
	"strings"
	"testing"

	"arcanesteampunk/internal/uiparts"
	"arcanesteampunk/internal/uiparts/settings"
)

var sliceHashes = map[string]string{
	"corner-tl": "2cd1544a63124d9c", "corner-tr": "6e8520b00f13113f",
	"corner-bl": "2d4d91e7dfe68bbc", "corner-br": "10589357f20e2770",
	"rail-top": "d87da46a00838597", "rail-bottom": "2712f12258ca79ca",
	"rail-left": "5863981d3463d3f1", "rail-right": "dae089ec21d4ff05",
	"star": "66062560322c2011", "diamond": "2da523ed341118d7", "glint": "417f4594cefe5cfe",
	"tab-separator": "857ad14f574d1ed6", "title-rule": "367633936b8c4f41",
	"tab-underline": "d72ea3462b5a2261", "keycap-left": "69646b85a6bfa2b9",
	"keycap-mid": "dde9764f30add660", "keycap-right": "f9b7ac0cbea5569d",
	"choice-left": "ec0905d1dce53dd6", "choice-right": "9e283d125786b9c2",
	"shoulder-left": "c84fdf0b31b0caf8", "shoulder-right": "2b12aa04bd0fc899",
	"footer-left": "99dc757665aa27f2", "footer-mid": "6f453f0a52de75f2",
	"footer-right": "5cd2c8f671776c61",
}

func trim(t *testing.T) *image.NRGBA {
	t.Helper()
	img, err := settings.Trim()
	if err != nil {
		t.Fatal(err)
	}
	return img
}

func hashRect(img *image.NRGBA, r image.Rectangle) string {
	h := sha256.New()
	for y := r.Min.Y; y < r.Max.Y; y++ {
		h.Write(img.Pix[img.PixOffset(r.Min.X, y):img.PixOffset(r.Max.X, y)])
	}
	return hex.EncodeToString(h.Sum(nil)[:8])
}

func TestTrimMatchesApprovedStudyAndHash(t *testing.T) {
	embedded, err := os.ReadFile("trim.png")
	if err != nil {
		t.Fatal(err)
	}
	study, err := os.ReadFile(root + "docs/art/studies/settings-01-trim/trim.png")
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(embedded, study) {
		t.Fatal("embedded trim.png differs from the #201 study")
	}
	sum := sha256.Sum256(embedded)
	got := hex.EncodeToString(sum[:])
	f, err := os.Open(root + "docs/production/settings/approved-art.sha256")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	found := false
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		fields := strings.Fields(sc.Text())
		if len(fields) == 2 && strings.HasSuffix(fields[1], "settings-01-trim/trim.png") {
			found = true
			if fields[0] != got {
				t.Fatalf("trim.png sha256 %s, approved %s", got, fields[0])
			}
		}
	}
	if !found {
		t.Fatal("approved-art.sha256 has no trim.png entry")
	}
}

func TestSliceHashesAndDisjointCoverage(t *testing.T) {
	img := trim(t)
	if img.Bounds().Size() != settings.TrimSize {
		t.Fatalf("size %v", img.Bounds().Size())
	}
	if len(settings.Slices) != 24 || len(sliceHashes) != 24 {
		t.Fatalf("%d slices, %d hashes", len(settings.Slices), len(sliceHashes))
	}
	covered := map[image.Point]string{}
	opaque := 0
	for _, s := range settings.Slices {
		if got := hashRect(img, s.Rect); got != sliceHashes[s.Name] {
			t.Errorf("%s hash %s, want %s", s.Name, got, sliceHashes[s.Name])
		}
		for y := s.Rect.Min.Y; y < s.Rect.Max.Y; y++ {
			for x := s.Rect.Min.X; x < s.Rect.Max.X; x++ {
				p := image.Pt(x, y)
				if other, dup := covered[p]; dup {
					t.Fatalf("%s overlaps %s at %v", s.Name, other, p)
				}
				covered[p] = s.Name
				if img.NRGBAAt(x, y).A != 0 {
					opaque++
				}
			}
		}
	}
	all := 0
	for y := 0; y < 128; y++ {
		for x := 0; x < 256; x++ {
			if img.NRGBAAt(x, y).A != 0 {
				all++
				if _, ok := covered[image.Pt(x, y)]; !ok {
					t.Fatalf("opaque pixel (%d,%d) outside every slice", x, y)
				}
			}
		}
	}
	if opaque != 836 || all != 836 {
		t.Fatalf("opaque in slices %d, in sheet %d, want 836", opaque, all)
	}
}

func TestTrimUsesOnlyFiveBrassRoles(t *testing.T) {
	img := trim(t)
	allowed := map[color.NRGBA]bool{}
	for _, k := range []string{"shade", "light", "gold", "text", "muted"} {
		r, _ := settings.Lookup(k)
		allowed[r.Color()] = true
	}
	for y := 0; y < 128; y++ {
		for x := 0; x < 256; x++ {
			c := img.NRGBAAt(x, y)
			if c.A != 0 && !allowed[c] {
				t.Fatalf("(%d,%d) %v is not a brass role", x, y, c)
			}
		}
	}
}

func render(t *testing.T, w, h int, ps ...[]settings.Piece) *image.NRGBA {
	t.Helper()
	img := image.NewNRGBA(image.Rect(0, 0, w, h))
	if err := settings.Paint(img, ps...); err != nil {
		t.Fatal(err)
	}
	return img
}

func TestFrameCornersAreExactSlices(t *testing.T) {
	src := trim(t)
	r := image.Rect(10, 20, 10+129, 20+280)
	img := render(t, 160, 320, settings.Frame(r))
	corners := []struct {
		s    settings.Slice
		x, y int
	}{
		{settings.CornerTL, r.Min.X, r.Min.Y}, {settings.CornerTR, r.Max.X - 12, r.Min.Y},
		{settings.CornerBL, r.Min.X, r.Max.Y - 12}, {settings.CornerBR, r.Max.X - 12, r.Max.Y - 12},
	}
	for _, c := range corners {
		for dy := 0; dy < 12; dy++ {
			for dx := 0; dx < 12; dx++ {
				if img.NRGBAAt(c.x+dx, c.y+dy) != src.NRGBAAt(c.s.Rect.Min.X+dx, c.s.Rect.Min.Y+dy) {
					t.Fatalf("%s differs at +(%d,%d)", c.s.Name, dx, dy)
				}
			}
		}
	}
}

func TestFrameTiledSeamsAtThePaneWidths(t *testing.T) {
	brass, _ := settings.Lookup("light")
	cases := []struct {
		w, h, hGap, hLast int
	}{{129, 280, 13, 1}, {214, 280, 23, 6}, {279, 280, 31, 7}}
	for _, c := range cases {
		r := image.Rect(0, 0, c.w, c.h)
		ps := settings.Frame(r)
		// Tile counts: the horizontal gap is whole tiles plus a cropped last one.
		top := 0
		lastW := 0
		for _, p := range ps {
			if p.Dst.Min.Y == 0 && p.Dst.Dy() == 4 && p.Dst.Min.X >= 12 && p.Dst.Max.X <= c.w-12 {
				top++
				lastW = p.Dst.Dx()
			}
		}
		if top != c.hGap+1 || lastW != c.hLast {
			t.Errorf("%d wide: %d top tiles, last %d wide; want %d and %d", c.w, top, lastW, c.hGap+1, c.hLast)
		}
		img := render(t, c.w, c.h, ps)
		// The outer brass rule and inner shade rule run unbroken between corners.
		for x := 8; x < c.w-8; x++ {
			if img.NRGBAAt(x, 0) != brass.Color() {
				t.Fatalf("%d wide: outer rule broken at x=%d: %v", c.w, x, img.NRGBAAt(x, 0))
			}
		}
		for x := 12; x < c.w-12; x++ {
			if img.NRGBAAt(x, 3).A == 0 {
				t.Fatalf("%d wide: inner rule gap at x=%d", c.w, x)
			}
			if got := img.NRGBAAt(x, 1); got.A != 0 {
				t.Fatalf("%d wide: rail gap row not transparent at x=%d", c.w, x)
			}
		}
		for y := 12; y < c.h-12; y++ {
			if img.NRGBAAt(0, y).A == 0 || img.NRGBAAt(3, y).A == 0 || img.NRGBAAt(c.w-1, y).A == 0 || img.NRGBAAt(c.w-4, y).A == 0 {
				t.Fatalf("%d wide: side rail gap at y=%d", c.w, y)
			}
		}
		// The interior stays transparent.
		for _, p := range []image.Point{{14, 14}, {c.w / 2, c.h / 2}, {c.w - 15, c.h - 15}} {
			if img.NRGBAAt(p.X, p.Y).A != 0 {
				t.Fatalf("%d wide: interior %v is painted", c.w, p)
			}
		}
	}
}

func TestFrameRailsContinueIntoCornersWithoutAStep(t *testing.T) {
	// Every column of the top edge, from the first corner pixel on the rule to
	// the last, has the same opaque pixel count in rows 0..3: no step at a join.
	for _, w := range []int{24, 36, 129, 214, 279} {
		img := render(t, w, 24, settings.Frame(image.Rect(0, 0, w, 24)))
		colTop := func(x int) int {
			n := 0
			for y := 0; y < 4; y++ {
				if img.NRGBAAt(x, y).A != 0 {
					n++
				}
			}
			return n
		}
		// Rail columns hold two rules; the corner columns next to them hold at least one.
		for x := 12; x < w-12; x++ {
			if colTop(x) != 2 {
				t.Fatalf("width %d: rail column %d has %d pixels, want 2", w, x, colTop(x))
			}
		}
		for _, x := range []int{11, w - 12} {
			if colTop(x) < 1 {
				t.Fatalf("width %d: corner column %d is empty", w, x)
			}
		}
	}
}

func TestMinimumSizes(t *testing.T) {
	if got := settings.Frame(image.Rect(0, 0, 23, 40)); got != nil {
		t.Errorf("23 wide frame got %d pieces", len(got))
	}
	if got := settings.Frame(image.Rect(0, 0, 40, 23)); got != nil {
		t.Errorf("23 high frame got %d pieces", len(got))
	}
	ps := settings.Frame(image.Rect(0, 0, 24, 24))
	if len(ps) != 4 {
		t.Fatalf("24 x 24 frame: %d pieces, want the four corners", len(ps))
	}
	img := render(t, 24, 24, ps)
	if img.NRGBAAt(12, 12).A != 0 || img.NRGBAAt(0, 11).A == 0 {
		t.Error("24 x 24 frame is not four joined corners")
	}
	if settings.Keycap(0, 0, 7) != nil || len(settings.Keycap(0, 0, 8)) != 2 {
		t.Error("keycap minimum is 8 wide, with no middle")
	}
	if settings.Footer(0, 0, 39) != nil || len(settings.Footer(0, 0, 40)) != 2 {
		t.Error("footer minimum is two 20 px caps")
	}
	if !settings.FrameContent(image.Rect(0, 0, 28, 28)).Empty() {
		t.Error("a 28 square frame has no content")
	}
	if c := settings.FrameContent(image.Rect(0, 0, 129, 280)); c != image.Rect(14, 14, 115, 266) {
		t.Errorf("content %v", c)
	}
}

func TestKeycapFooterAndShoulderPlacement(t *testing.T) {
	// A 22 px keycap is 4 + 14 of middle + 4, with 16 px of lettering.
	ps := settings.Keycap(5, 7, settings.StdKeycap)
	if len(ps) != 4 {
		t.Fatalf("22 px keycap has %d pieces", len(ps))
	}
	mid := 0
	for _, p := range ps[2:] {
		mid += p.Dst.Dx()
	}
	if mid != 14 {
		t.Errorf("middle covers %d px", mid)
	}
	if l := settings.KeycapLegend(5, 7, 22); l.Dx() != 16 || l.Min.Y != 9 || l.Max.Y != 21 {
		t.Errorf("legend %v", l)
	}
	// The 632 px footer at (4,323): the middle repeats 74 times from x 24.
	f := settings.Footer(4, 323, 632)
	if len(f) != 2+74 || f[0].Dst.Min != image.Pt(4, 323) || f[1].Dst.Min != image.Pt(616, 323) || f[2].Dst.Min != image.Pt(24, 323) {
		t.Errorf("footer: %d pieces, caps at %v and %v", len(f), f[0].Dst.Min, f[1].Dst.Min)
	}
	if c := settings.FooterContent(4, 323, 632); c != image.Rect(18, 327, 622, 351) {
		t.Errorf("footer content %v", c)
	}
	if c := settings.ShoulderContent(10, 4); c != image.Rect(16, 6, 30, 18) {
		t.Errorf("shoulder content %v", c)
	}
	d := settings.DiamondAt(68, 76)
	if d.Dst != image.Rect(65, 73, 72, 80) {
		t.Errorf("diamond %v", d.Dst)
	}
	rule := settings.TitleRuleAt(153, 76, 182, 244)
	if len(rule) != 23+1 { // 22 whole tiles + 6 px crop, then the diamond
		t.Errorf("title rule %d pieces", len(rule))
	}
}

func TestOriginalTrackAndThumbGripsAreUnchanged(t *testing.T) {
	sheet, err := uiparts.Sheet()
	if err != nil {
		t.Fatal(err)
	}
	nr := image.NewNRGBA(sheet.Bounds())
	for y := 0; y < sheet.Bounds().Dy(); y++ {
		for x := 0; x < sheet.Bounds().Dx(); x++ {
			nr.Set(x, y, sheet.At(x, y))
		}
	}
	// A gold thumb of any usable height keeps one 5 x 7 grip, centred.
	for _, h := range []int{12, 36, 100} {
		r := image.Rect(0, 0, 5, h)
		var grips []uiparts.Piece
		for _, p := range uiparts.Thumb(r, true) {
			if p.Dst.Dy() == 7 {
				grips = append(grips, p)
			}
		}
		if len(grips) != 1 {
			t.Fatalf("thumb %d: %d grips", h, len(grips))
		}
		g := grips[0]
		if g.Dst.Dx() != 5 || g.Dst.Min.Y != (h-7)/2 {
			t.Errorf("thumb %d: grip at %v", h, g.Dst)
		}
		if got := hashRect(nr, g.Src); got != gripSrcHash {
			t.Errorf("thumb %d: grip pixels %s, want %s", h, got, gripSrcHash)
		}
	}
	// The grip needs the seven rows plus both caps; below that only caps remain.
	for _, p := range uiparts.Thumb(image.Rect(0, 0, 5, 8), true) {
		if p.Dst.Dy() == 7 {
			t.Error("an 8 px thumb must not show a grip")
		}
	}
	if got := uiparts.Track(image.Rect(0, 0, 7, 1)); got != nil {
		t.Error("a 1 px track has no pieces")
	}
	if got := len(uiparts.Track(image.Rect(0, 0, 7, 118))); got != 2+116 {
		t.Errorf("track pieces %d", got)
	}
}

const gripSrcHash = "3b0840b8da53dd24"
