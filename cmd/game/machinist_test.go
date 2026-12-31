package main

import (
	"bytes"
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
)

func TestMachinistFromProfile(t *testing.T) {
	g := shortcutGame(t)
	m, trip := g.gate.Menu, g.route
	tick := func(b menu.Buttons, connected bool) bool {
		g.gate.Route(sim.Command{}, b, connected)
		return m.TakeMachinistRequest()
	}
	request := menu.Buttons{ZL: true, Device: settings.Controller}
	if tick(request, true) || tick(menu.Buttons{Toggle: true}, true) || !m.CharacterActive() {
		t.Fatal("only the live character overview can lend a kit")
	}
	if tick(request, false) || tick(request, true) || tick(menu.Buttons{}, true) {
		t.Fatal("disconnect or held input launched the trial")
	}
	if !tick(request, true) || tick(request, true) || m.TakeMachinistRequest() {
		t.Fatal("expected one request per fresh press")
	}
	w, book := trip.World, trip.Quests
	gear, xp, hp, mp := w.Build, w.Progress, w.Player.HP, w.Player.MP
	tracker := book.Tracker()
	if err := g.openMachinist(); err != nil {
		t.Fatal(err)
	}
	r := g.machinist
	if !r.Active() || r.World == w || r.Session == trip || r.Quests == book || r.Mode != trial.Trio || !r.Kit.Full || !r.Kit.EnhancedGlass || r.World.Player.MP != 60 {
		t.Fatal("expected a fresh full kit in a separate Reedbank session")
	}
	r.Reset(trial.Escape, sim.Command{})
	for i := 1; i <= 125; i++ {
		r.Step(trial.Demo(i, true))
	}
	if r.World.Kills != 2 || r.World.Progress.XP == 0 {
		t.Fatal("missing kill credit in trial")
	}
	if g.route != trip || trip.World != w || trip.Quests != book || w.Build != gear || w.Progress != xp || w.Player.HP != hp || w.Player.MP != mp || book.Tracker() != tracker || !m.CharacterActive() {
		t.Fatal("trial changed the expedition")
	}
	old := r.World
	r.Kit.Full = false
	if err := g.openMachinist(); err != nil {
		t.Fatal(err)
	}
	if g.machinist != r || r.World == old || r.Mode != trial.Trio || r.Kit.Tick != 0 || !r.Kit.Full || r.World.Progress.XP != 0 || r.World.Player.MP != 60 {
		t.Fatal("reopening must reuse the renderer and reset the loan")
	}
}

func TestMachinistDirectStart(t *testing.T) {
	g := shortcutGame(t)
	if err := g.startMachinist(); err != nil {
		t.Fatal(err)
	}
	if !g.machinist.Active() || !g.gate.Menu.CharacterActive() {
		t.Fatal("missing return page")
	}
	// Exit shares a button with Close. Only a fresh press after neutral
	// can close the profile or reach the world.
	g.helpHeld = true
	b := menu.Buttons{Cancel: true}
	if g.prepareJournal(sim.Command{Cancel: true}, &b, sealKeys{}) {
		t.Fatal("held exit escaped into the profile")
	}
	b = menu.Buttons{}
	if !g.prepareJournal(sim.Command{}, &b, sealKeys{}) || g.helpHeld {
		t.Fatal("did not release on neutral")
	}
}

func TestMachinistFieldAudio(t *testing.T) {
	t.Setenv("ARCANE_MACHINIST_AUDIO", t.TempDir())
	read := machinistAudio()
	for name, path := range map[string]string{
		"reedbank.ogg":        "score/reedbank.ogg",
		"ordinary-hurt.wav":   "shell/ordinary-hurt-1.wav",
		"ordinary-defeat.wav": "shell/ordinary-defeat-1.wav",
		"contact.wav":         "shell/contact-1.wav",
		"swing.wav":           "shell/swing-1.wav",
	} {
		got, err := read(name)
		want, readErr := soundFiles.ReadFile("sounds/" + path)
		if err != nil || readErr != nil || len(got) == 0 || !bytes.Equal(got, want) {
			t.Fatalf("%s changed from field mix", name)
		}
	}
}
