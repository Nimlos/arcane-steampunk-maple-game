// Command gen writes the preview's embedded art from the approved studies and
// the shared traveller atlas, and optionally the review renders. Run it with
// go generate from the preview package. It never runs Lua: the studies'
// PNGs are copied after their SHA-256 sums match the approved manifest.
package main

import (
	"bytes"
	"flag"
	"fmt"
	"image"
	"image/draw"
	"image/png"
	"os"
	"path/filepath"

	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellermap"
	"arcanesteampunk/internal/uiparts/settings"
	"arcanesteampunk/internal/uiparts/settings/preview"
)

func main() {
	studies := flag.String("studies", "../../../../docs/art/studies", "studies directory")
	manifest := flag.String("manifest", "../../../../docs/production/settings/approved-art.sha256", "approved hashes")
	root := flag.String("root", "../../../..", "repository root the manifest paths are relative to")
	out := flag.String("out", ".", "preview package directory")
	renders := flag.String("renders", "", "also write review renders here")
	flag.Parse()
	if err := run(*studies, *manifest, *root, *out, *renders); err != nil {
		fmt.Fprintln(os.Stderr, "gen:", err)
		os.Exit(1)
	}
}

func run(studies, manifest, root, out, renders string) error {
	f, err := os.Open(manifest)
	if err != nil {
		return err
	}
	entries, err := settings.ParseManifest(f)
	f.Close()
	if err != nil {
		return err
	}
	if errs := settings.VerifyHashes(os.DirFS(root), entries); len(errs) > 0 {
		return fmt.Errorf("approved art does not match its hashes: %v", errs)
	}
	for _, n := range []string{"plate", "wave", "orbit", "warning"} {
		data, err := os.ReadFile(filepath.Join(studies, "settings-01-"+n, n+".png"))
		if err != nil {
			return err
		}
		if err := os.WriteFile(filepath.Join(out, n+".png"), data, 0o644); err != nil {
			return err
		}
	}
	data, err := Traveller()
	if err != nil {
		return err
	}
	if err := os.WriteFile(filepath.Join(out, "traveller.png"), data, 0o644); err != nil {
		return err
	}
	if renders != "" {
		return writeRenders(renders)
	}
	return nil
}

// Traveller returns the mapped strip: 24 Idle then 16 PalmWave poses, each
// mapped to the world palette from the shared atlas. The atlas is not changed.
func Traveller() ([]byte, error) {
	a, img, err := travellerframes.Load()
	if err != nil {
		return nil, err
	}
	ps, err := travellermap.Poses(a)
	if err != nil {
		return nil, err
	}
	all := ps.All()
	strip := image.NewNRGBA(image.Rect(0, 0, 64*len(all), 64))
	for i, idx := range all {
		m, err := travellermap.Map(travellermap.Frame(a, img, idx))
		if err != nil {
			return nil, err
		}
		draw.Draw(strip, image.Rect(i*64, 0, i*64+64, 64), m, image.Point{}, draw.Src)
	}
	var b bytes.Buffer
	enc := png.Encoder{CompressionLevel: png.BestCompression}
	if err := enc.Encode(&b, strip); err != nil {
		return nil, err
	}
	return b.Bytes(), nil
}

func save(path string, img image.Image) error {
	var b bytes.Buffer
	if err := png.Encode(&b, img); err != nil {
		return err
	}
	return os.WriteFile(path, b.Bytes(), 0o644)
}

func scaled(src *image.NRGBA, k int) *image.NRGBA {
	dst := image.NewNRGBA(image.Rect(0, 0, src.Rect.Dx()*k, src.Rect.Dy()*k))
	for y := 0; y < dst.Rect.Dy(); y++ {
		for x := 0; x < dst.Rect.Dx(); x++ {
			dst.SetNRGBA(x, y, src.NRGBAAt(x/k, y/k))
		}
	}
	return dst
}

func writeRenders(dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tick, _, err := preview.BrightestCrossing()
	if err != nil {
		return err
	}
	cases := []struct {
		name string
		in   preview.Inputs
	}{
		{"effects-off-tick-21", preview.Inputs{Tick: 21}},
		{"default-tick-21", preview.Inputs{Tick: 21, Self: 100, Party: 70, Others: 30}},
		{"full-tick-21", preview.Inputs{Tick: 21, Self: 100, Party: 100, Others: 100}},
		{"held-pause", preview.Inputs{Tick: 77, Paused: true, Self: 100, Party: 70, Others: 30}},
		{"brightest-crossing", preview.Inputs{Tick: tick, Self: 100, Party: 100, Others: 100}},
	}
	for _, c := range cases {
		img, err := preview.Render(c.in)
		if err != nil {
			return err
		}
		if err := save(filepath.Join(dir, c.name+"-1x.png"), img); err != nil {
			return err
		}
		if err := save(filepath.Join(dir, c.name+"-3x.png"), scaled(img, 3)); err != nil {
			return err
		}
	}
	fmt.Printf("brightest crossing at tick %d\n", tick)
	return nil
}
