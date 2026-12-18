package settings

import (
	"bufio"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"image"
	"image/color"
	"io"
	"io/fs"
	"strings"
)

// RGB is a solid colour.
type RGB = [3]uint8

// Mode says which inputs a Policy checks.
type Mode int

const (
	// UISheet checks an internal Settings sheet: the 16 roles, documented
	// masks and declared blends are valid.
	UISheet Mode = iota
	// WorldInput checks a world sprite or plate: only the world palette and
	// documented masks are valid, and any UI role is rejected.
	WorldInput
)

// Blend declares a derived blend: colours on the straight line between roles
// A and B, within one step per channel.
type Blend struct{ A, B string }

// Policy states what a sheet may contain. Fully transparent pixels are always
// valid. Partial alpha is valid only with AllowAlpha, and the colour under it
// must still pass.
type Policy struct {
	Mode       Mode
	World      map[RGB]bool   // approved world solids (assets/palette.lua)
	AllowWorld bool           // UISheet only: world solids are valid too
	Masks      map[RGB]string // documented mask colours, by name
	Blends     []Blend        // UISheet only
	AllowAlpha bool
}

// Violation is one pixel that fails a check.
type Violation struct {
	X, Y   int
	RGB    RGB
	Alpha  uint8
	Reason string
}

func (v Violation) String() string {
	return fmt.Sprintf("(%d,%d) #%02X%02X%02X a=%d: %s", v.X, v.Y, v.RGB[0], v.RGB[1], v.RGB[2], v.Alpha, v.Reason)
}

func nrgba(c color.Color) color.NRGBA { return color.NRGBAModel.Convert(c).(color.NRGBA) }

// isBlend reports whether p lies on the segment between the two roles.
func isBlend(p RGB, a, b Role) bool {
	var num, den float64
	for i := 0; i < 3; i++ {
		d := float64(b.RGB[i]) - float64(a.RGB[i])
		num += d * (float64(p[i]) - float64(a.RGB[i]))
		den += d * d
	}
	if den == 0 {
		return false
	}
	t := num / den
	if t < 0 || t > 1 {
		return false
	}
	for i := 0; i < 3; i++ {
		want := float64(a.RGB[i]) + (float64(b.RGB[i])-float64(a.RGB[i]))*t
		if diff := want - float64(p[i]); diff > 1 || diff < -1 {
			return false
		}
	}
	return true
}

func (p Policy) classify(rgb RGB) string {
	_, ui := RoleOf(rgb)
	_, mask := p.Masks[rgb]
	switch p.Mode {
	case WorldInput:
		switch {
		case ui:
			return "UI role in world input"
		case p.World[rgb], mask:
			return ""
		}
		return "unknown solid"
	default:
		switch {
		case ui, mask, p.AllowWorld && p.World[rgb]:
			return ""
		}
		for _, b := range p.Blends {
			ra, okA := Lookup(b.A)
			rb, okB := Lookup(b.B)
			if okA && okB && isBlend(rgb, ra, rb) {
				return ""
			}
		}
		return "unknown solid"
	}
}

// CheckPalette returns every pixel of img that breaks the policy, in scan order.
func CheckPalette(img image.Image, p Policy) []Violation {
	var out []Violation
	b := img.Bounds()
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			c := nrgba(img.At(x, y))
			if c.A == 0 {
				continue
			}
			rgb := RGB{c.R, c.G, c.B}
			if c.A < 255 && !p.AllowAlpha {
				out = append(out, Violation{x, y, rgb, c.A, "alpha not allowed"})
				continue
			}
			if why := p.classify(rgb); why != "" {
				out = append(out, Violation{x, y, rgb, c.A, why})
			}
		}
	}
	return out
}

// RoleRegion says that every opaque pixel inside Rect is the solid of role Key.
type RoleRegion struct {
	Rect image.Rectangle
	Key  string
}

// CheckRegions returns the opaque pixels that are not the expected role. A
// pixel that is another role is reported as a swap.
func CheckRegions(img image.Image, regions []RoleRegion) []Violation {
	var out []Violation
	for _, r := range regions {
		want, ok := Lookup(r.Key)
		if !ok {
			out = append(out, Violation{Reason: "unknown role " + r.Key})
			continue
		}
		rect := r.Rect.Intersect(img.Bounds())
		for y := rect.Min.Y; y < rect.Max.Y; y++ {
			for x := rect.Min.X; x < rect.Max.X; x++ {
				c := nrgba(img.At(x, y))
				if c.A != 255 {
					continue
				}
				rgb := RGB{c.R, c.G, c.B}
				if rgb == want.RGB {
					continue
				}
				why := "not role " + r.Key
				if got, ok := RoleOf(rgb); ok {
					why = fmt.Sprintf("swapped role: %s where %s belongs", got.Key, r.Key)
				}
				out = append(out, Violation{x, y, rgb, 255, why})
			}
		}
	}
	return out
}

// ParseWorldPalette reads the hex colours from assets/palette.lua text. It
// reads text only: the game never runs Lua.
func ParseWorldPalette(lua string) map[RGB]bool {
	out := map[RGB]bool{}
	for i := 0; i+7 <= len(lua); i++ {
		if lua[i] != '"' || lua[i+1] != '#' || i+9 > len(lua) || lua[i+8] != '"' {
			continue
		}
		var r, g, b uint8
		if _, err := fmt.Sscanf(lua[i+2:i+8], "%02x%02x%02x", &r, &g, &b); err == nil {
			out[RGB{r, g, b}] = true
		}
	}
	return out
}

// HashEntry is one line of a sha256sum manifest.
type HashEntry struct{ Hash, Path string }

// ParseManifest reads sha256sum output: 64 hex digits, two spaces, a path.
func ParseManifest(r io.Reader) ([]HashEntry, error) {
	var out []HashEntry
	sc := bufio.NewScanner(r)
	for n := 1; sc.Scan(); n++ {
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		h, p, ok := strings.Cut(line, "  ")
		if !ok || len(h) != 64 {
			return nil, fmt.Errorf("manifest line %d: want <sha256>  <path>", n)
		}
		if _, err := hex.DecodeString(h); err != nil {
			return nil, fmt.Errorf("manifest line %d: bad hash", n)
		}
		out = append(out, HashEntry{h, p})
	}
	return out, sc.Err()
}

// VerifyHashes hashes each entry's file in fsys and returns one error per
// mismatch or unreadable file. An empty manifest is an error.
func VerifyHashes(fsys fs.FS, entries []HashEntry) []error {
	if len(entries) == 0 {
		return []error{fmt.Errorf("empty manifest")}
	}
	var errs []error
	for _, e := range entries {
		data, err := fs.ReadFile(fsys, e.Path)
		if err != nil {
			errs = append(errs, err)
			continue
		}
		sum := sha256.Sum256(data)
		if got := hex.EncodeToString(sum[:]); got != e.Hash {
			errs = append(errs, fmt.Errorf("%s: sha256 %s, want %s", e.Path, got, e.Hash))
		}
	}
	return errs
}

// FrameSpec describes a horizontal strip of Count frames of W by H. Painted,
// in frame-local coordinates, bounds the non-transparent pixels of each
// frame. A zero Painted means the whole frame.
type FrameSpec struct {
	Count, W, H int
	Painted     image.Rectangle
	AllowEmpty  bool
}

// PaintedBounds returns the bounds of pixels with alpha above zero in r.
func PaintedBounds(img image.Image, r image.Rectangle) image.Rectangle {
	var out image.Rectangle
	r = r.Intersect(img.Bounds())
	for y := r.Min.Y; y < r.Max.Y; y++ {
		for x := r.Min.X; x < r.Max.X; x++ {
			if _, _, _, a := img.At(x, y).RGBA(); a != 0 {
				out = out.Union(image.Rect(x, y, x+1, y+1))
			}
		}
	}
	return out
}

// CheckFrames checks the strip size, that every frame paints something, and
// that each frame's painted bounds stay inside spec.Painted.
func CheckFrames(img image.Image, spec FrameSpec) []error {
	b := img.Bounds()
	if spec.Count < 1 || spec.W < 1 || spec.H < 1 {
		return []error{fmt.Errorf("bad frame spec %dx%d x%d", spec.W, spec.H, spec.Count)}
	}
	if b.Dx() != spec.Count*spec.W || b.Dy() != spec.H {
		return []error{fmt.Errorf("strip is %dx%d, want %dx%d (%d frames of %dx%d)", b.Dx(), b.Dy(), spec.Count*spec.W, spec.H, spec.Count, spec.W, spec.H)}
	}
	allowed := spec.Painted
	if allowed.Empty() {
		allowed = image.Rect(0, 0, spec.W, spec.H)
	}
	var errs []error
	for i := 0; i < spec.Count; i++ {
		origin := image.Pt(b.Min.X+i*spec.W, b.Min.Y)
		got := PaintedBounds(img, image.Rectangle{Min: origin, Max: origin.Add(image.Pt(spec.W, spec.H))})
		if got.Empty() {
			if !spec.AllowEmpty {
				errs = append(errs, fmt.Errorf("frame %d paints nothing", i))
			}
			continue
		}
		if local := got.Sub(origin); !local.In(allowed) {
			errs = append(errs, fmt.Errorf("frame %d painted bounds %v outside %v", i, local, allowed))
		}
	}
	return errs
}
