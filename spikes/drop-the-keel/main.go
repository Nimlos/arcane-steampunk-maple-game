// Command drop-the-keel tries a single loaned Vanguard kit at Reedbank.
package main

import (
	"log"
	"os"

	"arcanesteampunk/internal/vanguard"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

func main() {
	g, err := vanguard.New(vanguard.Options{
		Standalone: true,
		Audio:      os.Getenv("ARCANE_SILENT") != "1" && os.Getenv("ARCANE_NO_AUDIO") != "1",
	})
	if err != nil {
		log.Fatal(err)
	}
	g.Start(vanguard.Preferences{Music: .63, Effects: .72, SelfEffects: 100})
	ebiten.SetWindowSize(view.Width*2, view.Height*2)
	ebiten.SetWindowTitle("Vanguard  ·  Drop the Keel")
	ebiten.SetRunnableOnUnfocused(true)
	if err := ebiten.RunGame(g); err != nil {
		log.Fatal(err)
	}
}
