// Command travellerpack packs the approved traveller strip into the compact
// atlas the game embeds. It runs offline, never at game run time.
//
//	go run ./cmd/travellerpack            # rewrite internal/travellerframes
//	go run ./cmd/travellerpack -check     # fail if the files are out of date
//
// Regenerate timing.json with tools/art/export_timing.py when the Lua changes.
package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"image/png"
	"os"
	"path/filepath"

	"arcanesteampunk/internal/travellerframes"
)

func main() {
	strip := flag.String("strip", "docs/art/studies/first-crossing-motion/traveller.png", "source strip")
	dir := flag.String("dir", "internal/travellerframes", "folder holding timing.json, atlas.png and atlas.json")
	check := flag.Bool("check", false, "compare instead of writing")
	flag.Parse()
	if err := run(*strip, *dir, *check); err != nil {
		fmt.Fprintln(os.Stderr, "travellerpack:", err)
		os.Exit(1)
	}
}

func run(stripPath, dir string, check bool) error {
	f, err := os.Open(stripPath)
	if err != nil {
		return err
	}
	defer f.Close()
	strip, err := png.Decode(f)
	if err != nil {
		return err
	}
	raw, err := os.ReadFile(filepath.Join(dir, "timing.json"))
	if err != nil {
		return err
	}
	var t travellerframes.Timing
	if err := json.Unmarshal(raw, &t); err != nil {
		return err
	}
	img, a, err := travellerframes.Pack(strip, t)
	if err != nil {
		return err
	}
	pngB, jsonB, err := travellerframes.Encode(img, a)
	if err != nil {
		return err
	}
	for name, want := range map[string][]byte{"atlas.png": pngB, "atlas.json": jsonB} {
		p := filepath.Join(dir, name)
		if check {
			got, err := os.ReadFile(p)
			if err != nil || !bytes.Equal(got, want) {
				return fmt.Errorf("%s is out of date: run go run ./cmd/travellerpack", p)
			}
			continue
		}
		if err := os.WriteFile(p, want, 0o644); err != nil {
			return err
		}
	}
	return nil
}
