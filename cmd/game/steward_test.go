package main

import (
	"testing"

	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestStewardWave(t *testing.T) {
	for _, side := range []int{-1, 1} {
		var p stewardPose
		for range 60 * poseTicks {
			p.step(side*97, true)
			if f := p.frame(); f >= 5 && f <= 28 {
				t.Fatalf("waved before approach on frame %d", f)
			}
		}
		p.step(side*96, false)
		if p.greeted {
			t.Fatal("waved to an airborne traveller")
		}
		p.step(side*96, true)
		// Hold at the release boundary through the wave, nod and haul.
		for tick := range 55 * poseTicks {
			if f, want := p.frame(), 5+tick/poseTicks; f != want {
				t.Fatalf("tick %d: frame %d, want %d", tick, f, want)
			}
			p.step(side*116, true)
		}
		for range 120 * poseTicks {
			p.step(side*32, true)
			if f := p.frame(); f >= 5 && f <= 28 {
				t.Fatalf("repeated wave while lingering on frame %d", f)
			}
		}
		p.step(side*117, true)
		p.step(side*96, true)
		if p.frame() != 5 {
			t.Fatal("missed a second approach")
		}
		for range 6 * poseTicks {
			p.step(side*96, true)
		}
		p.step(-side*117, true)
		if p.greeted || p.frame() != 29 {
			t.Fatal("kept waving after the traveller walked away")
		}
		p.step(-side*96, true)
		if p.frame() != 5 {
			t.Fatal("missed the return from the opposite side")
		}
	}
}

func TestStewardAtLanding(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewLanding(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	pier := &landscape{}
	a := expeditionArt{areas: map[string]*landscape{"landing": pier, "cabin": {}}, herds: make(map[*sim.World]*creatureview.Herd)}
	a.arrive(s.World, tr)
	step := func(c sim.Command, n int) {
		for range n {
			a.step(s, c, tr)
		}
	}
	// The practice spawn is the ferry arrival point, left of the steward.
	step(sim.Command{}, 1)
	if s.World.Player.X != 176*sim.Unit || pier.steward.frame() != 5 || !pier.speaker.near || pier.speaker.right {
		t.Fatal("missed welcome on the pier")
	}
	held := pier.steward
	s.World.Choice.Open = true
	step(sim.Command{}, 12)
	step(sim.Command{Cancel: true}, 1)
	if pier.steward != held {
		t.Fatal("wave advanced during skill choice")
	}
	step(sim.Command{Move: 1}, 20)
	feet := s.World.Player.X
	step(sim.Command{Attack: true}, 1)
	step(sim.Command{}, 12)
	if s.Dialogue == nil || pier.steward.frame() != 29 || !pier.speaker.right || s.World.Player.X != feet {
		t.Fatal("steward did not settle to listen on the right")
	}
	step(sim.Command{Cancel: true}, 1)
	step(sim.Command{}, 5*poseTicks)
	if pier.steward.frame() != 34 || !pier.speaker.right {
		t.Fatal("steward did not resume gathering the line")
	}
	step(sim.Command{Restart: true}, sim.RestartHoldTicks)
	if pier.steward != (stewardPose{}) || pier.speaker != (speakerLook{}) {
		t.Fatal("welcome carried across restart")
	}
	step(sim.Command{Move: -1}, 19)
	if !pier.steward.greeted {
		t.Fatal("missed welcome after restart")
	}
	step(sim.Command{Up: true}, 1)
	if s.Map.ID != "cabin" || pier.steward != (stewardPose{}) || pier.speaker != (speakerLook{}) {
		t.Fatal("boarding did not reset the steward")
	}
}
