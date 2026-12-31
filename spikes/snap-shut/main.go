// Command snap-shut runs the stand-alone comparison with optional local sound edits.
package main

import (
	"embed"
	"errors"
	"io/fs"
	"log"
	"os"

	"arcanesteampunk/internal/machinist"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

// Only the listening notes are tracked. prepare_audio.py adds both edits
// to this command without including the comparison recordings in cmd/game.
//
//go:embed sounds/*
var recordings embed.FS

func main() {
	options := machinist.Options{Standalone: true}
	if _, err := fs.Stat(recordings, "sounds/reedbank.ogg"); err == nil && os.Getenv("ARCANE_SILENT") != "1" {
		options.Audio = func(name string) ([]byte, error) { return recordings.ReadFile("sounds/" + name) }
	} else if err != nil && !errors.Is(err, fs.ErrNotExist) {
		log.Fatal(err)
	}
	g, err := machinist.New(options)
	if err != nil {
		log.Fatal(err)
	}
	g.Start(machinist.Preferences{Music: .63, Effects: .72, SelfEffects: 100})
	ebiten.SetWindowSize(view.Width*2, view.Height*2)
	ebiten.SetWindowTitle("Machinist  ·  Reedbank Trail")
	ebiten.SetRunnableOnUnfocused(true)
	if err := ebiten.RunGame(g); err != nil {
		log.Fatal(err)
	}
}
