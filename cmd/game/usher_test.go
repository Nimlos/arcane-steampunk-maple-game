package main

import (
	"testing"

	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestUsherInvitation(t *testing.T) {
	for _, side := range []int{-1, 1} {
		var u usherPose
		for range 60 * poseTicks {
			u.step(side*121, true)
			if f := u.frame(); f < 11 || f > 20 {
				t.Fatalf("unexpected waiting frame %d", f)
			}
		}
		u.step(side*120, false)
		if u.phase != usherWaiting {
			t.Fatal("invited a jumping traveller")
		}
		u.step(side*120, true)
		for tick := 0; tick < 80*poseTicks; tick++ {
			if f, want := u.frame(), min(21+tick/poseTicks, 59); f != want {
				t.Fatalf("tick %d: frame %d, want %d", tick, f, want)
			}
			u.step(side*156, true)
		}
		u.step(side*157, true)
		for tick := 0; tick < 11*poseTicks; tick++ {
			if f := u.frame(); f != tick/poseTicks {
				t.Fatalf("lowering at tick %d: frame %d", tick, f)
			}
			u.step(side*157, true)
		}
		u.step(side*120, true)
		if u.frame() != 21 {
			t.Fatal("did not invite a second approach")
		}
	}
}

func TestUsherOnTheQuay(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewTerminal(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	quay := &landscape{}
	a := expeditionArt{areas: map[string]*landscape{"terminal": quay, "cabin": {}, "landing": {}}, herds: make(map[*sim.World]*creatureview.Herd)}
	a.arrive(s.World, tr)
	step := func(c sim.Command, n int) {
		for range n {
			a.step(s, c, tr)
		}
	}
	step(sim.Command{Move: 1}, 192)
	exit, ok := s.AtExit()
	if !ok || exit.To != "cabin" || quay.usher.frame() != 29 {
		t.Fatalf("boarding plate: exit %+v, frame %d", exit, quay.usher.frame())
	}
	held := quay.usher
	s.World.Choice.Open = true
	step(sim.Command{}, 20)
	step(sim.Command{Cancel: true}, 1)
	if quay.usher != held {
		t.Fatal("gesture advanced while choosing")
	}
	step(sim.Command{Up: true}, 1)
	// Walk to the saloon door and cross in both directions. The shore
	// uses its own clock even while the cabin panorama is moving.
	for voyage, destination := range []string{"landing", "terminal"} {
		if voyage == 1 {
			step(sim.Command{Move: -1}, 19)
			step(sim.Command{Up: true}, 1)
		}
		if s.Map.ID != "cabin" {
			t.Fatal("missed boarding")
		}
		step(sim.Command{Move: -1}, 19)
		step(sim.Command{}, expedition.ArrivalTick-19)
		step(sim.Command{Up: true}, 1)
		if s.Map.ID != destination || quay.usher != held {
			t.Fatalf("arrived at %s with gesture %+v, want %s and %+v", s.Map.ID, quay.usher, destination, held)
		}
	}
	step(sim.Command{}, poseTicks)
	if quay.usher.frame() != 30 {
		t.Fatal("gesture failed to resume after disembarking")
	}
	step(sim.Command{Restart: true}, sim.RestartHoldTicks)
	if s.Map.ID != "terminal" || quay.usher != (usherPose{}) {
		t.Fatal("gesture carried over to a fresh run")
	}
}
