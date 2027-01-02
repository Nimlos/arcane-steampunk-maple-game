package main

import (
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard"
)

// Keep the profile open under the loan. The drill owns its own Reedbank
// session and only borrows the expedition's controls and presentation settings.
func (g *game) openVanguard() error {
	m := g.gate.Menu
	if g.vanguard == nil {
		trial, err := vanguard.New(vanguard.Options{Audio: g.sound != nil, Look: &m.Wardrobe.Look})
		if err != nil {
			return err
		}
		g.vanguard = trial
	}
	if err := g.vanguard.Dress(m.Wardrobe.Look); err != nil {
		return err
	}
	_, profile := m.Atlas()
	g.vanguard.Start(vanguard.Preferences{
		Pad: profile == settings.Controller, SelfEffects: m.SelfEffects(),
		Music: m.MusicVolume(), Effects: m.SoundVolume(),
	})
	return nil
}

func (g *game) startVanguard() error {
	g.gate.Route(sim.Command{}, menu.Buttons{Toggle: true, Device: settings.Keyboard}, true)
	return g.openVanguard()
}

func (g *game) updateVanguard() error {
	err := g.vanguard.UpdateWithPad(g.pad.sample(g.gamepadIDs))
	if !g.vanguard.Active() {
		// The same button closes the profile. Wait for release first.
		g.helpHeld = true
	}
	return err
}
