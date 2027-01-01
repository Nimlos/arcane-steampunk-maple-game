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

func TestSpeakerAttention(t *testing.T) {
	var look speakerLook
	for _, step := range []struct {
		dx          int
		near, right bool
	}{
		{49, false, false}, {48, true, true}, {49, true, true},
		{0, true, true}, {-24, true, false}, {0, true, false},
		{24, true, true}, {64, true, true}, {65, false, false},
	} {
		look.observe(step.dx, false)
		if look.near != step.near || look.right != step.right {
			t.Fatalf("at %+v: got %+v", step, look)
		}
	}
	look.observe(96, true)
	if !look.right {
		t.Fatal("conductor greeted the wrong side")
	}
}

func TestSpeakerMirrorsAtAnchor(t *testing.T) {
	for _, tc := range []struct {
		layer            string
		wantX, wantFrame int
	}{
		{"NPC conductor", 25, 12},
		{"NPC clerk", 25, 0},
		{"NPC steward", 25, 12},
		{"NPC captain", 25, 12},
		{"NPC courier", 23, 12},
	} {
		look := speakerLook{near: true, right: true}
		frame := 12
		m := look.pose(tc.layer, 48, &frame)
		x, y := m.Apply(24, 64)
		front, _ := m.Apply(23, 64)
		if x != 24 || y != 64 || front != float64(tc.wantX) || frame != tc.wantFrame {
			t.Errorf("%s: anchor (%g,%g), front %g, frame %d", tc.layer, x, y, front, frame)
		}
	}
}

func TestSpeakerKeepsFacingAfterDialogue(t *testing.T) {
	script, err := replay.Load(os.DirFS("../../internal/expedition/testdata"), "talk-sides.json")
	if err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	station := &landscape{}
	a := expeditionArt{areas: map[string]*landscape{"station": station}, herds: make(map[*sim.World]*creatureview.Herd)}
	a.arrive(s.World, tr)
	tick := 0
	for _, side := range []string{"left", "right"} {
		for _, stage := range []string{"before", "talk", "after"} {
			shot := side + "-" + stage
			for ; tick < script.Snapshots[shot]; tick++ {
				a.step(s, script.Commands[tick], tr)
			}
			if !station.speaker.near || station.speaker.right != (side == "right") {
				t.Fatalf("%s: got %+v", shot, station.speaker)
			}
		}
	}
	held, look := station.conductor, station.speaker
	s.World.Choice.Open = true
	a.step(s, sim.Command{}, tr)
	a.step(s, sim.Command{Cancel: true}, tr)
	if station.conductor != held || station.speaker != look {
		t.Fatal("speaker moved during skill choice")
	}
	for range sim.RestartHoldTicks {
		a.step(s, sim.Command{Restart: true}, tr)
	}
	if station.conductor != (conductorPose{}) || station.speaker != (speakerLook{}) {
		t.Fatal("speaker reaction carried across restart")
	}
}
