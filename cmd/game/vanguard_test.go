package main

import (
	"testing"

	"arcanesteampunk/internal/vanguard/trial"
)

func TestVanguardLoan(t *testing.T) {
	g := shortcutGame(t)
	m, trip := g.gate.Menu, g.route
	w, book := trip.World, trip.Quests
	gear, xp, hp, mp := w.Build, w.Progress, w.Player.HP, w.Player.MP
	tracker := book.Tracker()
	if err := g.startVanguard(); err != nil {
		t.Fatal(err)
	}
	r := g.vanguard
	if !m.CharacterActive() || !r.Active() || g.machinist.Active() || r.Session == trip ||
		r.World == w || r.Quests == book || r.Mode != trial.Catch || r.Kit.Opening || r.World.Player.MP != 45 {
		t.Fatal("expected a full Vanguard loan over the profile in a separate Reedbank session")
	}
	for range 150 {
		r.Step(r.Demo())
	}
	if r.Stats.Kills != 1 || r.Stats.Catches != 1 {
		t.Fatal("missing catch and kill in trial")
	}
	if g.route != trip || trip.World != w || trip.Quests != book || w.Build != gear || w.Progress != xp ||
		w.Player.HP != hp || w.Player.MP != mp || book.Tracker() != tracker || !m.CharacterActive() {
		t.Fatal("the loan changed the expedition")
	}
	previous := expeditionHelpOpen
	t.Cleanup(func() { expeditionHelpOpen = previous })
	expeditionHelpOpen = func() bool { return true }
	if err := g.Update(); err != nil {
		t.Fatal(err)
	}
	if r.Tick != 150 || !g.helpHeld || !r.Active() {
		t.Fatal("the guide must hold the trial and the expedition")
	}
	old := r.World
	r.Kit.Opening = true
	r.Late = true
	if err := g.openVanguard(); err != nil {
		t.Fatal(err)
	}
	if g.vanguard != r || r.World == old || r.Kit.Opening || r.Late || r.Tick != 0 || r.World.Player.MP != 45 ||
		r.Stats != (trial.Tally{}) {
		t.Fatal("reopening must reuse the renderer and reset the kit and hunt")
	}
}
