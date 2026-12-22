package main

import (
	"os"
	"testing"

	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestSluiceWheelTurn(t *testing.T) {
	script, err := replay.Load(os.DirFS("../../internal/expedition/testdata"), "current.json")
	if err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewCurrent(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	area := &landscape{}
	a := expeditionArt{
		areas: map[string]*landscape{"landing": {}, "reedbank": {}, "orchard": {}, "sluice": area},
		herds: make(map[*sim.World]*creatureview.Herd),
	}
	a.wheel, err = loadStudySheet("caelbridge-wheel/lock", 576, 64)
	if err != nil {
		t.Fatal(err)
	}
	a.arrive(s.World, tr)
	step := func(c sim.Command) { a.step(s, c, tr) }
	// Restart while the mechanism is still turning, then play the choice again.
	for _, c := range script.Commands[:script.Snapshots["return"]] {
		step(c)
	}
	if a.wheelTicks <= sim.RestartHoldTicks {
		t.Fatal("expected a turn long enough to interrupt with restart")
	}
	for range sim.RestartHoldTicks {
		step(sim.Command{Restart: true})
	}
	if a.wheelTicks != 0 || s.GateClosed() {
		t.Fatal("restart retained the wheel turn")
	}

	for _, c := range script.Commands[:script.Snapshots["retry"]] {
		step(c)
		if a.wheelTicks != 0 {
			t.Fatal("wheel turned before choosing the orchard gate")
		}
	}
	if sheet, frame := a.wheelCell(s.GateClosed()); sheet != a.feeder || frame != 0 {
		t.Fatal("river choice moved the wheel")
	}

	const id = expedition.SluiceContractID
	confirm := sim.Command{Confirm: true}
	ambient, ram := area.tick, s.World.Monsters[0]
	step(confirm)
	if !s.GateClosed() || !s.Quests.Ready(id) || s.Dialogue == nil {
		t.Fatal("gate closure should take effect immediately")
	}
	for tick := range 12 * poseTicks {
		if sheet, frame := a.wheelCell(s.GateClosed()); sheet != a.wheel || frame != tick/poseTicks {
			t.Fatalf("tick %d: wheel frame %d, want %d", tick, frame, tick/poseTicks)
		}
		switch tick {
		case 4 * poseTicks:
			if s.Dialogue == nil || area.tick != ambient || s.World.Monsters[0] != ram {
				t.Fatal("confirmation did not pause the room")
			}
			step(confirm)
		case 6 * poseTicks:
			s.World.Choice.Open = true
			for range 12 {
				step(sim.Command{})
			}
			step(sim.Command{Cancel: true})
			step(sim.Command{})
		default:
			step(sim.Command{})
		}
	}
	checkLocked := func() {
		t.Helper()
		if sheet, frame := a.wheelCell(s.GateClosed()); sheet != a.feeder || frame != 1 {
			t.Fatal("expected stationary closed wheel")
		}
	}
	checkLocked()
	// A second inspection after dropping the contract only verifies the seal.
	if s.Quests.Abandon(id, false) != nil || s.Quests.Accept(id) != nil || s.Quests.Check(id, 0) != nil {
		t.Fatal("failed to restore the gate objective")
	}
	step(sim.Command{Up: true})
	step(confirm)
	if !s.Quests.Ready(id) {
		t.Fatal("did not inspect the existing seal")
	}
	checkLocked()
	step(sim.Command{Cancel: true})
	a.arrive(s.World, tr)
	step(sim.Command{})
	checkLocked()
}
