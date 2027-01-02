package expedition

import (
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func atTeaHatch(t *testing.T) *Session {
	t.Helper()
	s, err := NewWorld(mapTuning(t), Veyra)
	if err != nil {
		t.Fatal(err)
	}
	s.World.Player.X = 960 * sim.Unit
	return s
}

func TestVeyraTeaRide(t *testing.T) {
	s := atTeaHatch(t)
	progress := s.World.Progress
	up := sim.Command{Up: true}
	if !s.AtTeaLift() || s.TeaTick() != -1 || s.TeaY() != 256 {
		t.Fatal("missing lift at street level")
	}
	heights := map[int]int{0: 256, 24: 236, 48: 192, 72: 148, 96: 128, 156: 128, 204: 192, 251: 256}
	last := s.TeaY()
	for tick := range 252 {
		s.Step(up)
		p, y := s.World.Player, s.TeaY()
		if s.TeaTick() != tick || s.AtTeaLift() {
			t.Fatalf("tick %d, got %d or offered another ride", tick, s.TeaTick())
		}
		if want, ok := heights[tick]; ok && y != want {
			t.Fatalf("deck at tick %d was %d, want %d", tick, y, want)
		}
		if d := y - last; d < -2 || d > 2 || tick <= 96 && d > 0 || tick > 96 && tick <= 156 && d != 0 || tick > 156 && d < 0 {
			t.Fatalf("uneven travel at tick %d from %d to %d", tick, last, y)
		}
		last = y
		if tick >= 96 {
			y = 128 // The fixed shelf supports the traveller through the empty return.
		}
		if p.X != 960*sim.Unit || p.Y != y*sim.Unit || p.VY != 0 || !p.Grounded || s.World.Stuck() {
			t.Fatalf("lost footing on tick %d at (%d,%d)", tick, p.X, p.Y)
		}
	}
	s.Step(up)
	if s.TeaTick() != -1 || s.TeaY() != 256 || s.AtTeaLift() || s.World.Player.Y != 128*sim.Unit {
		t.Fatal("lift did not return empty")
	}
	if s.World.Progress != progress || len(s.Quests.Flat(quest.Active)) != 0 {
		t.Fatal("ride altered progress")
	}
}

func TestVeyraTeaBoarding(t *testing.T) {
	for _, side := range []int{-1, 1} {
		s := atTeaHatch(t)
		p := &s.World.Player
		p.X = (960+side*20)*sim.Unit + side
		up := sim.Command{Up: true}
		if s.AtTeaLift() {
			t.Fatal("rounded into boarding range")
		}
		s.Step(sim.Command{Move: -side, Up: true})
		s.Step(up)
		if !s.AtTeaLift() || s.TeaTick() != -1 {
			t.Fatal("holding Up on approach started the lift")
		}
		s.Step(sim.Command{})
		s.Step(sim.Command{Jump: true, Up: true})
		if p.Grounded || s.AtTeaLift() || s.TeaTick() != -1 {
			t.Fatal("lift took priority over jumping")
		}
		s.Step(sim.Command{})
		for range 50 {
			s.Step(up)
		}
		if !s.AtTeaLift() || s.TeaTick() != -1 {
			t.Fatal("Up in the air boarded on landing")
		}
		p.X = (960 + side*20) * sim.Unit
		s.Step(sim.Command{})
		s.Step(up)
		for range 96 {
			s.Step(sim.Command{})
		}
		if s.TeaTick() != 96 || p.X != (960+side*20)*sim.Unit || p.Y != 128*sim.Unit {
			t.Fatal("ride from deck edge moved traveller sideways or missed the shelf")
		}
	}
}

func TestVeyraTeaJumpOff(t *testing.T) {
	s := atTeaHatch(t)
	w := s.World
	up := sim.Command{Up: true}
	s.Step(up)
	for range 24 {
		s.Step(sim.Command{})
	}
	y := w.Player.Y
	s.Step(sim.Command{Jump: true})
	if w.Player.Grounded || w.Player.Y != y-w.Body.JumpSpeed || w.Player.VY != w.Body.Gravity-w.Body.JumpSpeed {
		t.Fatal("expected a full jump on the input tick")
	}
	for range 50 {
		s.Step(sim.Command{})
	}
	if !w.Player.Grounded || w.Player.Y != 256*sim.Unit || s.AtTeaLift() || s.TeaTick() != 75 {
		t.Fatal("lift caught the falling traveller")
	}
	for range 180 {
		s.Step(up)
	}
	if !s.AtTeaLift() || s.TeaTick() != -1 {
		t.Fatal("held request restarted the returning lift")
	}
	s.Step(sim.Command{})
	s.Step(up)
	if s.TeaTick() != 0 {
		t.Fatal("fresh press missed the second ride")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.TeaTick() != -1 || s.TeaY() != 256 || s.World.Player.X != 1600*sim.Unit {
		t.Fatal("restart carried lift state into a new trip")
	}
}

func TestVeyraTeaWalkOff(t *testing.T) {
	s := atTeaHatch(t)
	s.Step(sim.Command{Up: true})
	for range 39 {
		s.Step(sim.Command{})
	}
	for range 9 {
		s.Step(sim.Command{Move: 1})
	}
	if p := s.World.Player; p.Grounded || p.VY <= 0 || p.X != 960*sim.Unit+9*s.World.Body.WalkSpeed {
		t.Fatal("walking off failed to release the rider")
	}
	for range 61 {
		s.Step(sim.Command{Move: 1})
	}
	if _, ok := s.AtExit(); !ok || s.TeaTick() != 109 {
		t.Fatal("missed the next road while lift was away")
	}
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "road-10-n07" || s.TeaTick() != -1 || s.AtTeaLift() {
		t.Fatal("lift followed traveller through the gate")
	}
}

func TestVeyraTeaPause(t *testing.T) {
	s := atTeaHatch(t)
	s.World.Player.X = 1540 * sim.Unit
	s.Step(sim.Command{Attack: true})
	s.Step(sim.Command{Confirm: true, Up: true})
	for range 232 {
		s.Step(sim.Command{Move: -1})
	}
	s.Step(sim.Command{Up: true})
	for range 48 {
		s.Step(sim.Command{})
	}
	w := s.World
	w.Progress = sim.Progress{Level: 1, SkillPoints: 1}
	s.Step(sim.Command{Menu: true, Jump: true})
	if !w.Choice.Open {
		t.Fatal("skill choice unavailable on lift")
	}
	s.Step(sim.Command{})
	s.Step(sim.Command{Cancel: true, Jump: true})
	if w.Choice.Open || s.HoistTick() != 281 || s.TeaTick() != 48 || w.Player.Y != 192*sim.Unit || w.Player.VY != 0 {
		t.Fatal("skill choice advanced the cart or lift")
	}
	s.Step(sim.Command{Jump: true})
	if s.HoistTick() != 282 || s.TeaTick() != 49 || !w.Player.Grounded || w.Player.Y != s.TeaY()*sim.Unit {
		t.Fatal("held jump escaped the skill choice or interrupted the ride")
	}
}
