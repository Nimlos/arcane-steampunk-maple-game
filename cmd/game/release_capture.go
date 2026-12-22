package main

import (
	"image"
	"image/png"
	"os"
	"path/filepath"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

// captureGame replays tools/release/menu.json in the shipped executable.
// Advance only after Draw saved the previous frame, independent of host FPS.
type captureGame struct {
	*game
	dir     string
	stage   int
	pending string
	err     error
}

func (c *captureGame) Update() error {
	if c.err != nil {
		return c.err
	}
	if c.pending != "" {
		return nil
	}
	switch c.stage {
	case 0:
		for range 30 {
			c.session.Step(sim.Command{})
		}
		c.pending = "gameplay"
	case 1, 2:
		c.gate.Menu.Step(menu.Buttons{Device: settings.Keyboard, Toggle: c.stage == 1, NextTab: c.stage == 2})
		c.gate.Menu.Step(menu.Buttons{})
		if c.stage == 1 {
			c.pending = "menu"
		} else {
			c.pending = "next-tab"
		}
	default:
		return ebiten.Termination
	}
	c.stage++
	return nil
}

func (c *captureGame) Draw(screen *ebiten.Image) {
	c.game.Draw(screen)
	if c.pending == "" || c.err != nil {
		return
	}
	frame := image.NewRGBA(screen.Bounds())
	screen.ReadPixels(frame.Pix)
	f, err := os.OpenFile(filepath.Join(c.dir, c.pending+".png"), os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0644)
	if err != nil {
		c.err = err
		return
	}
	c.err = png.Encode(f, frame)
	if err := f.Close(); c.err == nil {
		c.err = err
	}
	c.pending = ""
}
