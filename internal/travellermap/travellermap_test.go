package travellermap

import (
	"os"
	"regexp"
	"testing"

	"arcanesteampunk/internal/travellerframes"
)

func TestAuditedHashAndPoseInventory(t *testing.T) {
	raw, err := os.ReadFile("../travellerframes/atlas.png")
	if err != nil {
		t.Fatal(err)
	}
	if HashPNG(raw) != AuditedSHA256 {
		t.Fatalf("hash %s", HashPNG(raw))
	}
	a, img, _ := travellerframes.Load()
	ps, _ := Poses(a)
	if len(ps.Idle) != 24 || len(ps.Wave) != 16 {
		t.Fatalf("%d idle %d wave", len(ps.Idle), len(ps.Wave))
	}
	inv := Inventory(a, img, ps.All())
	if len(inv) != 32 || len(OutOfPalette(inv)) != 16 {
		t.Fatalf("%d colours, %d outside", len(inv), len(OutOfPalette(inv)))
	}
	for _, c := range OutOfPalette(inv) {
		if _, ok := MapColour(c); !ok {
			t.Errorf("no mapping for %v", c)
		}
	}
	if len(Table) != 16 {
		t.Errorf("table has %d entries", len(Table))
	}
}

func TestWorldMatchesPaletteLua(t *testing.T) {
	raw, err := os.ReadFile("../../assets/palette.lua")
	if err != nil {
		t.Fatal(err)
	}
	m := regexp.MustCompile(`\{"(\w+)",\s*"#([0-9a-f]{6})"\}`).FindAllStringSubmatch(string(raw), -1)
	if len(m) != len(World) {
		t.Fatalf("%d lua colours, %d here", len(m), len(World))
	}
	for i, s := range m {
		if World[i].Name != s[1] || World[i].C.String() != "#"+s[2] {
			t.Errorf("entry %d: %s %v vs %v", i, s[1], s[2], World[i])
		}
	}
}

func TestMappedPosesKeepAlphaBoundsPivotAndWorldOnly(t *testing.T) {
	a, img, _ := travellerframes.Load()
	ps, _ := Poses(a)
	if a.AnchorX != PivotX || a.AnchorY != PivotY {
		t.Fatalf("anchor %d,%d", a.AnchorX, a.AnchorY)
	}
	for _, i := range ps.All() {
		o := Frame(a, img, i)
		m, err := Map(o)
		if err != nil {
			t.Fatal(err)
		}
		if err := Check(o, m); err != nil {
			t.Errorf("pose %d: %v", i, err)
		}
		if Bounds(o) != Bounds(m) {
			t.Errorf("pose %d bounds changed", i)
		}
	}
	o := Frame(a, img, 146)
	if b := Bounds(o); b.Min.X != 8 || b.Min.Y != 12 || b.Max.Y != 56 {
		t.Errorf("pose 146 bounds %v", b)
	}
}

func TestSharedAtlasUntouchedAndOutputReproducible(t *testing.T) {
	raw, _ := os.ReadFile("../travellerframes/atlas.png")
	f, err := Build(raw)
	if err != nil {
		t.Fatal(err)
	}
	for name, b := range f {
		got, err := os.ReadFile("../../docs/production/settings/traveller-mapping/" + name)
		if err != nil || string(got) != string(b) {
			t.Errorf("%s is missing or stale; run go run ./cmd/travellermap", name)
		}
	}
	if _, err := Build(append(raw, 0)); err == nil {
		t.Error("changed atlas accepted")
	}
}
