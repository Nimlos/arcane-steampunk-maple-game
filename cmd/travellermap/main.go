// Command travellermap regenerates the world-palette mapping proof.
//
//	go run ./cmd/travellermap            # write docs/production/settings/traveller-mapping
//	go run ./cmd/travellermap -check     # fail if the files are out of date
package main

import (
	"bytes"
	"flag"
	"fmt"
	"os"
	"path/filepath"

	"arcanesteampunk/internal/travellermap"
)

func main() {
	dir := flag.String("dir", "docs/production/settings/traveller-mapping", "output folder")
	atlas := flag.String("atlas", "internal/travellerframes/atlas.png", "atlas to hash")
	check := flag.Bool("check", false, "compare instead of writing")
	flag.Parse()
	raw, err := os.ReadFile(*atlas)
	if err == nil {
		var files travellermap.Files
		if files, err = travellermap.Build(raw); err == nil {
			err = emit(files, *dir, *check)
		}
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "travellermap:", err)
		os.Exit(1)
	}
}

func emit(files travellermap.Files, dir string, check bool) error {
	for name, b := range files {
		p := filepath.Join(dir, name)
		if check {
			old, err := os.ReadFile(p)
			if err != nil || !bytes.Equal(old, b) {
				return fmt.Errorf("%s is out of date", p)
			}
			continue
		}
		if err := os.MkdirAll(dir, 0o755); err != nil {
			return err
		}
		if err := os.WriteFile(p, b, 0o644); err != nil {
			return err
		}
	}
	return nil
}
