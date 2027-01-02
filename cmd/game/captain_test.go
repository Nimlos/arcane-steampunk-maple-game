package main

import (
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

func atDryDock(t *testing.T) (*expedition.Session, *expeditionArt, *traveller) {
	t.Helper()
	return inCity(t, expedition.Keelward)
}

func inCity(t *testing.T, id string) (*expedition.Session, *expeditionArt, *traveller) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tu, id)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	a, err := newExpeditionArt(s, tr)
	if err != nil {
		t.Fatal(err)
	}
	return s, a, tr
}

func TestCaptainAndRegulator(t *testing.T) {
	s, a, tr := atDryDock(t)
	area := a.areas[expedition.Keelward]
	_, x, floor, _ := s.Speaker()
	for i, l := range area.study.Scene.Layers {
		sp := area.study.Sprites[i]
		switch l.ID {
		case "NPC captain":
			if l.X+24 != x || l.Y+64 != floor || sp.W != 48 || sp.H != 64 || sp.Clip.Frames != 60 || sp.Clip.FrameMs != 100 {
				t.Fatal("captain's strip and speaking position disagree")
			}
		case "Regulator":
			if sp.Clip.Frames != 40 || sp.Clip.FrameMs != 100 {
				t.Fatal("regulator strip does not match the signal")
			}
		}
	}
	step := func(c sim.Command) { a.step(s, c, tr) }
	check := func(wantCaptain, wantLever int) {
		t.Helper()
		captain, lever := -1, -1
		area.placed = area.place(area.placed, expedition.Keelward, s.CameraX(), s)
		for _, p := range area.placed {
			switch area.study.Scene.Layers[p.Layer].ID {
			case "NPC captain":
				captain = p.Frame
			case "Regulator":
				lever = p.Frame
			}
		}
		if captain != wantCaptain || lever != wantLever {
			t.Fatalf("room tick %d, signal %d: got poses %d, %d, want %d, %d", area.tick, s.HoistTick(), captain, lever, wantCaptain, wantLever)
		}
	}
	// Wait past both full strips. Neither one-shot may play by itself.
	for tick := range 391 {
		check(tick/6%40, tick/6%20)
		step(sim.Command{})
	}
	s.World.Player.X = 1776 * sim.Unit
	step(sim.Command{})
	if !area.speaker.right || !checkedActions(t, &a.hud, s, false).talk {
		t.Fatal("captain did not face the traveller or offer to talk")
	}
	step(sim.Command{Attack: true})
	d := s.Dialogue
	if d == nil || checkedActions(t, &a.hud, s, false).title != d.Speaker {
		t.Fatal("missing captain's name on the console")
	}
	// The alternate field view must also accept dialogue without a quest.
	strip := blockout{dst: ebiten.NewImage(view.Width, view.Height-view.StripTop)}
	strip.status(s, hud.BuildAt(s.World, s.CameraX(), 0), false, navigation(s, a.chart, -1))
	lines, size := speechLines(d.Text)
	if len(lines) > 2 {
		t.Fatalf("captain needs %d lines", len(lines))
	}
	for _, line := range lines {
		if !fonts.Fits(engineMetrics{}, line, float64(size), speechWidth) {
			t.Fatalf("captain's line too wide: %q", line)
		}
	}
	for _, choice := range d.Choices {
		if !fonts.Fits(engineMetrics{}, choice, 16, 120) {
			t.Fatalf("choice overlaps pointer: %q", choice)
		}
	}
	step(sim.Command{Confirm: true})
	for tick := range 120 {
		if tick == 48 {
			// A paused atlas and the skill menu preserve the same pose.
			check(48, 28)
			s.World.Choice.Open = true
			for range 12 {
				step(sim.Command{})
			}
			step(sim.Command{Cancel: true})
		}
		check(40+tick/6, 20+tick/6)
		step(sim.Command{})
	}
	check(0, 0)
	for range 6 {
		step(sim.Command{})
	}
	check(1, 1)

	// Walk away during a second signal, then preview the town remotely.
	s.World.Player.X = x * sim.Unit
	step(sim.Command{Attack: true})
	step(sim.Command{Confirm: true})
	check(40, 20)
	shift := area.guide.shift
	step(sim.Command{Move: 1})
	if shift == 0 || area.guide.shift != shift || area.guide.watchAt != 0 || s.World.Player.X <= x*sim.Unit {
		t.Fatal("leaving mid-signal should free the traveller and hold the captain's position")
	}
	s.World.Player.X = s.Map.Exits[0].X * sim.Unit
	step(sim.Command{Up: true})
	check(0, 0)
	if area.guide != (guidePose{}) {
		t.Fatal("returning to town would retain the previous conversation position")
	}
}

func TestCaptainMakesRoomOnlyForTalk(t *testing.T) {
	s, a, tr := atDryDock(t)
	area := a.areas[expedition.Keelward]
	_, post, _, _ := s.Speaker()
	step := func(c sim.Command) { a.step(s, c, tr) }
	for range 80 {
		step(sim.Command{Move: 1})
		if area.guide != (guidePose{}) {
			t.Fatal("the captain moved aside for a passer-by")
		}
	}
	for _, approach := range []struct{ dx, dir int }{
		{-28, 1}, {-12, 1}, {-9, 1}, {-8, 1}, {0, 1}, {0, -1}, {12, -1}, {28, -1},
	} {
		dx, dir := approach.dx, approach.dir
		feet := (post + dx) * sim.Unit
		s.World.Player.X = feet - dir*s.World.Body.WalkSpeed
		step(sim.Command{Move: dir})
		cam := s.CameraX()
		step(sim.Command{Attack: true})
		target, ok := a.talkTarget(s)
		gap := target - (post + dx)
		if !ok || s.Dialogue == nil || max(gap, -gap) != max(26, dx, -dx) || target > post+17 {
			t.Fatalf("at dx=%d, captain at %d is too close to the traveller or lever", dx, target)
		}
		check := func() {
			t.Helper()
			got, ok := a.talkTarget(s)
			if !ok || got != target || area.speaker.right != (gap < 0) || s.CameraX() != cam || s.World.Player.X != feet {
				t.Fatalf("at dx=%d the conversation moved a participant or the camera", dx)
			}
			for _, p := range area.place(nil, s.Map.ID, cam, s) {
				if area.study.Scene.Layers[p.Layer].ID == "NPC captain" && p.X+24+cam != target {
					t.Fatal("displayed captain and traveller's gaze disagree")
				}
			}
		}
		check()
		step(sim.Command{Confirm: true})
		for tick := range 120 {
			if tick == 48 {
				check()
			}
			step(sim.Command{})
		}
		check()
		// Moving should release the traveller on the very next tick.
		for i := range 20 {
			before := area.guide.shift
			step(sim.Command{Move: -dir})
			if _, ok := a.talkTarget(s); ok || s.World.Player.X != feet-dir*(i+1)*s.World.Body.WalkSpeed {
				t.Fatal("movement remained locked after the signal")
			}
			if change := area.guide.shift - before; change > 2 || change < -2 {
				t.Fatal("captain snapped back to his post")
			}
		}
		if area.guide != (guidePose{}) {
			t.Fatal("captain never returned to his post")
		}
	}
}
