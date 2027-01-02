package main

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"strings"

	"arcanesteampunk/internal/machinist"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

// Enter from the expedition profile. Its menu stays open beneath the trial,
// so input, time, kills and equipment never reach the traveller's world.
func (g *game) openMachinist() error {
	m := g.gate.Menu
	if g.machinist == nil {
		options := machinist.Options{Look: &m.Wardrobe.Look}
		if g.sound != nil {
			options.Audio = machinistAudio()
		}
		trial, err := machinist.New(options)
		if err != nil {
			return err
		}
		g.machinist = trial
	}
	if err := g.machinist.Dress(m.Wardrobe.Look); err != nil {
		return err
	}
	_, profile := m.Atlas()
	g.machinist.Start(machinist.Preferences{
		Pad: profile == settings.Controller, SelfEffects: m.SelfEffects(),
		Music: m.MusicVolume(), Effects: m.SoundVolume(),
	})
	return nil
}

// The direct practice start uses the same profile and return path.
func (g *game) startMachinist() error {
	g.gate.Route(sim.Command{}, menu.Buttons{Toggle: true, Device: settings.Keyboard}, true)
	return g.openMachinist()
}

func (g *game) updateMachinist() error {
	err := g.machinist.UpdateWithPad(g.pad.sample(g.gamepadIDs))
	if !g.machinist.Active() {
		// An exit uses the same button as closing the character menu.
		// Require neutral input before handing that button back.
		g.helpHeld = true
	}
	return err
}

var studioMachinist fs.ReadFileFS

// The expedition already embeds the public score and shell responses.
// Public builds can read optional local effects without packing the studio bank.
func machinistAudio() func(string) ([]byte, error) {
	dir := os.Getenv("ARCANE_MACHINIST_AUDIO")
	if dir == "" {
		if cache, err := os.UserCacheDir(); err == nil {
			dir = filepath.Join(cache, "beyond-the-aetherline", "machinist")
		}
	}
	return func(name string) ([]byte, error) {
		switch name {
		case "reedbank.ogg":
			return soundFiles.ReadFile("sounds/score/reedbank.ogg")
		case "contact.wav", "ordinary-hurt.wav", "ordinary-defeat.wav", "swing.wav":
			return soundFiles.ReadFile("sounds/shell/" + strings.TrimSuffix(name, ".wav") + "-1.wav")
		}
		if studioMachinist != nil {
			return studioMachinist.ReadFile(name)
		}
		if dir == "" {
			return nil, nil
		}
		raw, err := os.ReadFile(filepath.Join(dir, name))
		if errors.Is(err, fs.ErrNotExist) {
			return nil, nil
		}
		return raw, err
	}
}
