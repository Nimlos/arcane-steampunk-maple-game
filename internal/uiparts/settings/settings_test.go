package settings_test

import (
	"bytes"
	"image"
	"image/color"
	"os"
	"strings"
	"testing"
	"testing/fstest"

	"arcanesteampunk/internal/uiparts/settings"
	"arcanesteampunk/internal/uiparts/settings/rolegen"
)

const root = "../../../"

func approved(t *testing.T) []rolegen.Role {
	t.Helper()
	md, err := os.ReadFile(root + "docs/art/style-guide.md")
	if err != nil {
		t.Fatal(err)
	}
	roles, err := rolegen.Parse(md)
	if err != nil {
		t.Fatal(err)
	}
	return roles
}

// Criterion: compare every one of B's 16 named sRGB roles byte for byte.
func TestRolesMatchApprovedTableByteForByte(t *testing.T) {
	want := approved(t)
	if len(want) != 16 || len(settings.Roles) != 16 {
		t.Fatalf("roles: %d approved, %d generated", len(want), len(settings.Roles))
	}
	for i, w := range want {
		g := settings.Roles[i]
		if g.Key != w.Key || g.Name != w.Name || g.RGB != w.RGB {
			t.Errorf("role %d: got %+v, want %+v", i, g, w)
		}
	}
	// Spot-check literal bytes, independent of the parser.
	if r, _ := settings.Lookup("gold"); r.RGB != [3]uint8{0xFF, 0xDA, 0x87} {
		t.Errorf("gold = %v", r.RGB)
	}
	if r, _ := settings.Lookup("mark"); r.RGB != [3]uint8{0xFF, 0xF3, 0xB7} {
		t.Errorf("mark = %v", r.RGB)
	}
}

// Criterion: regeneration produces no diff.
func TestRegenerationProducesNoDiff(t *testing.T) {
	src, err := rolegen.Render(approved(t))
	if err != nil {
		t.Fatal(err)
	}
	have, err := os.ReadFile("roles_gen.go")
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(src, have) {
		t.Fatal("roles_gen.go differs from the style guide: run go generate ./internal/uiparts/settings")
	}
}

func TestParseRejectsBadTables(t *testing.T) {
	md, _ := os.ReadFile(root + "docs/art/style-guide.md")
	s := string(md)
	for name, bad := range map[string]string{
		"missing":   strings.Replace(s, rolegen.Heading, "### Other", 1),
		"duplicate": strings.Replace(s, "`#FFF1D2`", "`#FFDA87`", 1),
		"short":     strings.Replace(s, "| `mark` | Warning symbol | `#FFF3B7` |", "", 1),
	} {
		if _, err := rolegen.Parse([]byte(bad)); err == nil {
			t.Errorf("%s: want error", name)
		}
	}
}

func solid(w, h int, c color.NRGBA) *image.NRGBA {
	img := image.NewNRGBA(image.Rect(0, 0, w, h))
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			img.SetNRGBA(x, y, c)
		}
	}
	return img
}

var (
	gold   = settings.Roles[7].Color()
	world  = map[settings.RGB]bool{{0x1b, 0x14, 0x20}: true, {0xb8, 0x8a, 0x3a}: true}
	white  = map[settings.RGB]string{{255, 255, 255}: "coverage mask"}
	policy = settings.Policy{Mode: settings.UISheet, World: world, Masks: white, Blends: []settings.Blend{{"top", "base"}}}
)

func TestRejectUnknownSolids(t *testing.T) {
	img := solid(2, 2, gold)
	img.SetNRGBA(1, 1, color.NRGBA{0xFF, 0xDA, 0x88, 255}) // one byte off gold
	v := settings.CheckPalette(img, policy)
	if len(v) != 1 || v[0].X != 1 || v[0].Reason != "unknown solid" {
		t.Fatalf("violations: %v", v)
	}
}

func TestRejectSwappedRoles(t *testing.T) {
	img := solid(4, 1, settings.Roles[0].Color())
	img.SetNRGBA(2, 0, settings.Roles[1].Color()) // mid where top belongs
	v := settings.CheckRegions(img, []settings.RoleRegion{{image.Rect(0, 0, 4, 1), "top"}})
	if len(v) != 1 || !strings.Contains(v[0].Reason, "swapped role: mid") {
		t.Fatalf("violations: %v", v)
	}
	if len(settings.CheckRegions(img, []settings.RoleRegion{{image.Rect(0, 0, 4, 1), "nope"}})) != 1 {
		t.Fatal("unknown region role not rejected")
	}
}

func TestRejectUIColoursInWorldInputs(t *testing.T) {
	wp := settings.Policy{Mode: settings.WorldInput, World: world, Masks: white}
	if v := settings.CheckPalette(solid(2, 2, color.NRGBA{0xb8, 0x8a, 0x3a, 255}), wp); len(v) != 0 {
		t.Fatalf("world solid rejected: %v", v)
	}
	v := settings.CheckPalette(solid(2, 2, gold), wp)
	if len(v) != 4 || v[0].Reason != "UI role in world input" {
		t.Fatalf("violations: %v", v)
	}
	// A UI role under partial alpha is still a UI role.
	wp.AllowAlpha = true
	g := gold
	g.A = 128
	if v := settings.CheckPalette(solid(1, 1, g), wp); len(v) != 1 {
		t.Fatalf("alpha UI role: %v", v)
	}
}

func TestValidTransparencyMasksAlphaAndBlends(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 4, 1))
	img.SetNRGBA(0, 0, color.NRGBA{9, 9, 9, 0}) // transparent: colour ignored
	img.SetNRGBA(1, 0, color.NRGBA{255, 255, 255, 255})
	a, b := settings.Roles[0].RGB, settings.Roles[2].RGB
	mid := color.NRGBA{(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 255}
	img.SetNRGBA(2, 0, mid)
	g := gold
	g.A = 100
	img.SetNRGBA(3, 0, g)

	if v := settings.CheckPalette(img, policy); len(v) != 1 || v[0].X != 3 || v[0].Reason != "alpha not allowed" {
		t.Fatalf("without alpha: %v", v)
	}
	p := policy
	p.AllowAlpha = true
	if v := settings.CheckPalette(img, p); len(v) != 0 {
		t.Fatalf("valid sheet rejected: %v", v)
	}
	// Each valid kind is rejected when its declaration is missing.
	p.Masks, p.Blends = nil, nil
	if v := settings.CheckPalette(img, p); len(v) != 2 {
		t.Fatalf("undeclared mask and blend: %v", v)
	}
	// A blend off the declared pair is rejected.
	p.Blends = []settings.Blend{{"gold", "text"}}
	if v := settings.CheckPalette(img, p); len(v) != 2 {
		t.Fatalf("wrong pair: %v", v)
	}
}

func TestWorldPaletteParse(t *testing.T) {
	lua, err := os.ReadFile(root + "assets/palette.lua")
	if err != nil {
		t.Fatal(err)
	}
	w := settings.ParseWorldPalette(string(lua))
	if len(w) < 20 || !w[settings.RGB{0x1b, 0x14, 0x20}] {
		t.Fatalf("parsed %d colours", len(w))
	}
	for _, r := range settings.Roles {
		if w[r.RGB] {
			t.Errorf("role %s is in the world palette", r.Key)
		}
	}
}

func TestSourceHashes(t *testing.T) {
	fsys := fstest.MapFS{"a.lua": {Data: []byte("hello")}, "b.png": {Data: []byte("x")}}
	good := "2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824  a.lua\n"
	e, err := settings.ParseManifest(strings.NewReader(good))
	if err != nil || len(settings.VerifyHashes(fsys, e)) != 0 {
		t.Fatalf("good manifest: %v %v", err, e)
	}
	fsys["a.lua"] = &fstest.MapFile{Data: []byte("hellO")}
	if errs := settings.VerifyHashes(fsys, e); len(errs) != 1 {
		t.Fatalf("changed file: %v", errs)
	}
	e = append(e, settings.HashEntry{Hash: strings.Repeat("0", 64), Path: "gone"})
	if errs := settings.VerifyHashes(fsys, e); len(errs) != 2 {
		t.Fatalf("missing file: %v", errs)
	}
	if _, err := settings.ParseManifest(strings.NewReader("zz  a")); err == nil {
		t.Fatal("bad manifest accepted")
	}
	if len(settings.VerifyHashes(fsys, nil)) != 1 {
		t.Fatal("empty manifest accepted")
	}
}

// The approved art hashes in the repository verify through the shared check.
func TestApprovedArtManifest(t *testing.T) {
	f, err := os.Open(root + "docs/production/settings/approved-art.sha256")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	e, err := settings.ParseManifest(f)
	if err != nil {
		t.Fatal(err)
	}
	if errs := settings.VerifyHashes(os.DirFS(root), e); len(errs) != 0 {
		t.Fatal(errs)
	}
}

func TestFrameBounds(t *testing.T) {
	strip := image.NewNRGBA(image.Rect(0, 0, 8, 4))
	strip.SetNRGBA(1, 1, gold)
	strip.SetNRGBA(5, 2, gold)
	spec := settings.FrameSpec{Count: 2, W: 4, H: 4, Painted: image.Rect(1, 1, 3, 3)}
	if errs := settings.CheckFrames(strip, spec); len(errs) != 0 {
		t.Fatal(errs)
	}
	strip.SetNRGBA(7, 3, gold) // frame 1 paints at local (3,3), outside
	if errs := settings.CheckFrames(strip, spec); len(errs) != 1 {
		t.Fatalf("out of bounds: %v", errs)
	}
	spec.Count = 3
	if errs := settings.CheckFrames(strip, spec); len(errs) != 1 {
		t.Fatalf("wrong size: %v", errs)
	}
	empty := image.NewNRGBA(image.Rect(0, 0, 4, 4))
	one := settings.FrameSpec{Count: 1, W: 4, H: 4}
	if len(settings.CheckFrames(empty, one)) != 1 {
		t.Fatal("empty frame accepted")
	}
	one.AllowEmpty = true
	if len(settings.CheckFrames(empty, one)) != 0 {
		t.Fatal("allowed empty frame rejected")
	}
}
