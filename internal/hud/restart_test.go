package hud

import (
	"image"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// TestRestartMeterFollowsTheHold checks the restart meter: hidden with the
// button up, filling with each tick held, hidden again by a release before
// the restart, and hidden after the restart while the button stays down,
// until it goes up and a new hold starts.
func TestRestartMeterFollowsTheHold(t *testing.T) {
	w := newWorld(t)
	if Build(w).Restart != nil {
		t.Fatal("the meter shows with the button up")
	}
	hold := sim.Command{Restart: true}
	last := 0
	for k := 1; k < sim.RestartHoldTicks; k++ {
		w.Step(hold)
		m := Build(w).Restart
		if m == nil || m.Bar.HP != k || m.Bar.MaxHP != sim.RestartHoldTicks || m.Bar.Fill < last || m.Bar.Fill >= m.Bar.Inside().Dx() {
			t.Fatalf("hold tick %d: meter %+v, want %d of %d, filling, short of full", k, m, k, sim.RestartHoldTicks)
		}
		last = m.Bar.Fill
	}
	w.Step(sim.Command{})
	if Build(w).Restart != nil {
		t.Fatal("the meter shows after a release")
	}
	for range sim.RestartHoldTicks {
		w.Step(hold)
	}
	if !w.Restarted || Build(w).Restart != nil {
		t.Fatalf("restarted %v; the meter shows %+v on the restart tick", w.Restarted, Build(w).Restart)
	}
	w.Step(hold)
	if Build(w).Restart != nil {
		t.Fatal("the meter shows while the button stays down after the restart")
	}
	w.Step(sim.Command{})
	w.Step(hold)
	if m := Build(w).Restart; m == nil || m.Bar.HP != 1 {
		t.Fatalf("a new hold shows %+v, want 1 tick", m)
	}
}

// TestRestartLayoutFits checks that the restart meter and the spring's cue lie
// inside the world viewport, apart from each other, from the progress strip
// at the top left, and from the skill choice's panel.
func TestRestartLayoutFits(t *testing.T) {
	w := newWorld(t)
	w.Step(sim.Command{Restart: true})
	m := Build(w).Restart
	w.SpringCue = 1
	b := springBanner(w)
	choice := image.Rect((view.WorldWidth-choiceW)/2, (view.WorldHeight-choiceH)/2, (view.WorldWidth+choiceW)/2, (view.WorldHeight+choiceH)/2)
	progress := image.Rect(0, 0, 100, 20)
	for name, r := range map[string]image.Rectangle{"meter": m.Rect(), "banner": b.Rect} {
		if !r.In(World) {
			t.Errorf("%s %v is outside the world viewport %v", name, r, World)
		}
		if r.Overlaps(choice) || r.Overlaps(progress) {
			t.Errorf("%s %v overlaps the choice %v or the progress strip %v", name, r, choice, progress)
		}
	}
	if m.Rect().Overlaps(b.Rect) {
		t.Errorf("the meter %v overlaps the banner %v", m.Rect(), b.Rect)
	}
	if tr := TextRect(b.At, b.Text); !tr.In(b.Rect) {
		t.Errorf("the banner's text %v isn't inside its box %v", tr, b.Rect)
	}
}

// TestRestartScenarioFrames replays scenarios/restart-combat-choice.json. R
// held during combat shows the meter, with a swing winding up and the player
// protected after a hit; on the 60th tick the world is fresh, with no swing,
// cue, protection, or wounded monster's bar, and the camera back on the
// spawn. After training to level 1, Start held opens the choice and then
// restarts with the choice closed and the point gone. Last, a level-0
// crossing to the spring shows the arrival's cue while the player stands in
// it, with no skill and no level.
func TestRestartScenarioFrames(t *testing.T) {
	sc, shots := replay(t, "restart-combat-choice")
	if sc.Card != 79 {
		t.Errorf("card %d, want 79", sc.Card)
	}
	fresh := Build(newWorld(t))
	isFresh := func(name string) {
		t.Helper()
		s := shots[name]
		f := s.Frame
		if !s.World.Restarted || f.Restart != nil || f.Choice != nil || f.Skill != nil || f.Spring != nil ||
			len(f.Monsters) != 0 || f.Cue.Phase != sim.AttackReady || f.Cue.Result != NoCue ||
			f.CamX != fresh.CamX || f.CamY != fresh.CamY || f.Player != fresh.Player {
			t.Errorf("%s: %+v, want a fresh expedition's frame", name, f)
		}
	}

	s := shots["combat-hold"]
	if m := s.Frame.Restart; m == nil || m.Bar.HP != 30 {
		t.Errorf("combat-hold: meter %+v, want 30 ticks held", m)
	}
	s = shots["combat-before-restart"]
	if p := s.World.Player; s.World.AttackPhase() != sim.AttackWindUp || p.Protected == 0 || s.Frame.Restart == nil || s.Frame.Restart.Bar.HP != 59 {
		t.Errorf("combat-before-restart: phase %v, protected %d, meter %+v; want a swing winding up, protection, 59 ticks", s.World.AttackPhase(), p.Protected, s.Frame.Restart)
	}
	isFresh("combat-restarted")
	if s := shots["after-restart"]; s.World.Player.Swing.Active || s.World.Hits != 0 {
		t.Errorf("after-restart: swing %+v, %d hits; the old fight leaked", s.World.Player.Swing, s.World.Hits)
	}

	if s := shots["level-1"]; s.World.Progress.Level != 1 || s.Frame.Skill == nil {
		t.Errorf("level-1: progress %+v, skill slot %+v", s.World.Progress, s.Frame.Skill)
	}
	if s := shots["choice-open"]; s.Frame.Choice == nil || s.Frame.Restart == nil || s.Frame.Restart.Bar.HP != 1 {
		t.Errorf("choice-open: choice %v, meter %+v; want the choice and 1 tick held", s.Frame.Choice != nil, s.Frame.Restart)
	}
	if s := shots["choice-hold"]; s.Frame.Choice == nil || s.Frame.Restart == nil || s.Frame.Restart.Bar.HP != 40 {
		t.Errorf("choice-hold: choice %v, meter %+v; want the choice and 40 ticks held", s.Frame.Choice != nil, s.Frame.Restart)
	}
	isFresh("choice-restarted")
	if g := shots["choice-restarted"].World.Progress; g != (sim.Progress{}) {
		t.Errorf("choice-restarted: progress %+v, want none", g)
	}

	s = shots["spring-cue"]
	spring, _ := s.World.Map.Area(level.AreaSpring)
	if !s.World.StandsIn(spring) || s.Frame.Spring == nil || s.Frame.Spring.Text != SpringText || s.World.Progress != (sim.Progress{}) {
		t.Errorf("spring-cue: in the spring %v, banner %+v, progress %+v", s.World.StandsIn(spring), s.Frame.Spring, s.World.Progress)
	}
	if s := shots["spring-arrival"]; !s.World.SpringReached || s.World.SpringCue != sim.SpringCueTicks {
		t.Errorf("spring-arrival: reached %v, cue %d; want the cue's first tick", s.World.SpringReached, s.World.SpringCue)
	}
}
