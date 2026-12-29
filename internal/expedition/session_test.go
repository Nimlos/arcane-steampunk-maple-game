package expedition

import (
	"testing"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func freshTrip(t *testing.T) *Session {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := New(tu)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestExitBand(t *testing.T) {
	for _, offset := range []int{-16*sim.Unit - 1, -16 * sim.Unit, 0, 16 * sim.Unit, 16*sim.Unit + 1} {
		s := freshTrip(t)
		s.World.Player.X = 576*sim.Unit + offset
		s.Step(sim.Command{Up: true})
		if (s.Map.ID == "plaza") != (offset >= -16*sim.Unit && offset <= 16*sim.Unit) {
			t.Fatalf("offset %d arrived in %s", offset, s.Map.Name)
		}
	}
	for _, test := range []struct {
		name string
		x    int
		push bool
		cmd  sim.Command
	}{
		{"walking", 576, false, sim.Command{Move: 1}},
		{"enter band", 559, false, sim.Command{Move: 1, Up: true}},
		{"leave band", 592, false, sim.Command{Move: 1, Up: true}},
		{"jump", 576, false, sim.Command{Jump: true, Up: true}},
		{"shove", 576, true, sim.Command{Up: true}},
	} {
		s := freshTrip(t)
		s.World.Player.X = test.x * sim.Unit
		if test.push {
			s.World.Player.Knockback = 1
			s.World.Player.KnockbackDir = 1
		}
		s.Step(test.cmd)
		if s.Map.ID != "station" || s.Travelled("station", "plaza") {
			t.Errorf("%s caused travel", test.name)
		}
	}
}

func TestVoyage(t *testing.T) {
	for _, tc := range []struct {
		from, to string
		plate    int
	}{{"terminal", "landing", 576}, {"landing", "terminal", 128}} {
		s := freshTrip(t)
		if !s.StationDiscovered("station") || s.StationDiscovered(tc.from) || s.StationDiscovered(tc.to) {
			t.Fatal("only Central Station should be discovered")
		}
		s.enter(tc.from, tc.plate, sim.Command{})
		s.Step(sim.Command{Up: true})
		if !s.StationDiscovered(tc.from) || !s.Travelled(tc.from, "cabin") || s.StationDiscovered("cabin") {
			t.Fatal("boarding did not record the departure leg")
		}
		if s.Elapsed != 0 || s.Origin != tc.from || s.Map.ID != "cabin" {
			t.Fatal("wrong departure", s.Origin)
		}
		for n := 1; n <= 780; n++ {
			c := sim.Command{Up: n == 780}
			if n <= 19 {
				c.Move = -1
			}
			s.Step(c)
			if s.Elapsed != n || s.Map.ID != "cabin" || (len(s.Exits()) > 0) != (n == 780) {
				t.Fatalf("departure %s step %d", tc.from, n)
			}
		}
		for range 120 {
			s.Step(sim.Command{Up: true})
		}
		if s.StationDiscovered(tc.to) || s.Travelled("cabin", tc.to) {
			t.Fatal("docking discovered the destination before leaving the cabin")
		}
		if s.Elapsed != 780 || len(s.Exits()) != 1 || s.Exits()[0].To != tc.to {
			t.Fatal("incorrect docking")
		}
		s.Step(sim.Command{})
		s.Step(sim.Command{Up: true})
		if s.Map.ID != tc.to || s.Origin != "" || s.Elapsed != 0 || !s.StationDiscovered(tc.to) || !s.Travelled("cabin", tc.to) {
			t.Fatal("wrong destination")
		}
	}
}

func TestVoyagePause(t *testing.T) {
	s := freshTrip(t)
	s.enter("terminal", 576, sim.Command{})
	s.Step(sim.Command{Up: true})
	router := menu.NewRouter(menu.New(menu.Fixture()))
	tick := func(c sim.Command, b menu.Buttons, connected bool) {
		if cmd, ok := router.Route(c, b, connected); ok {
			s.Step(cmd)
		}
	}
	toggle := menu.Buttons{Toggle: true}
	tick(sim.Command{}, toggle, true)
	tick(sim.Command{}, menu.Buttons{}, true)
	tick(sim.Command{}, toggle, true)
	tick(sim.Command{}, menu.Buttons{}, false)
	tick(sim.Command{Up: true}, menu.Buttons{}, true)
	if s.Elapsed != 0 {
		t.Fatal("menu or reconnect advanced voyage")
	}
	tick(sim.Command{}, menu.Buttons{}, true)
	if s.Elapsed != 1 {
		t.Fatal("did not resume")
	}
	s.World.Progress = sim.Progress{Level: 1, SkillPoints: 1}
	s.Step(sim.Command{Menu: true})
	s.Step(sim.Command{})
	s.Step(sim.Command{Cancel: true})
	if s.Elapsed != 1 || s.World.Choice.Open {
		t.Fatal("skill choice advanced voyage")
	}
}

func TestSafeTransferAndReset(t *testing.T) {
	s := freshTrip(t)
	s.enter("landing", 592, sim.Command{})
	w := s.World
	w.Player.HP, w.Player.Protected = 57, 6
	w.Progress = sim.Progress{Level: 1, Skill: sim.Sweep}
	// The first active tick on Reedbank should recover exactly one MP.
	cost := w.SkillBody(sim.Sweep).MPCost
	w.Player.MP, w.Player.ManaTicks = cost, w.Body.MPRecoveryTicks-3
	held := sim.Command{Attack: true, Skill: true}
	s.Step(held)
	if w.Player.Swing.Active {
		t.Fatal("safe area attack")
	}
	held.Up = true
	s.Step(held)
	p := s.World.Player
	if s.Map.ID != "reedbank" || p.HP != 57 || p.Protected != 4 || s.World.Progress != w.Progress || p.Swing.Active {
		t.Fatalf("transfer state %+v", p)
	}
	if p.MP != cost || p.ManaTicks != w.Body.MPRecoveryTicks-1 {
		t.Fatalf("mana at transfer: %d MP, %d ticks", p.MP, p.ManaTicks)
	}
	s.Step(held)
	if p := s.World.Player; p.Swing.Active || p.MP != cost+1 || p.ManaTicks != 0 {
		t.Fatalf("first tick after arrival: %+v", p)
	}
	s.Step(sim.Command{})
	s.Step(sim.Command{Skill: true})
	if p := s.World.Player; !p.Swing.Active || p.Swing.Skill != sim.Sweep || p.MP != 1 {
		t.Fatalf("fresh skill after arrival: %+v", p)
	}
	s.Vein = true
	s.enter("terminal", 576, sim.Command{})
	c := sim.Command{Restart: true}
	for range sim.RestartHoldTicks - 2 {
		s.Step(c)
	}
	s.Step(sim.Command{Up: true, Restart: true})
	if s.Map.ID != "cabin" {
		t.Fatal("restart hold blocked boarding")
	}
	s.Step(c)
	if s.Map.ID != "station" || s.World.Progress != (sim.Progress{}) || s.Vein || s.Origin != "" || len(s.Visited) != 1 {
		t.Fatal("incomplete restart")
	}
	if p := s.World.Player; p.MP != s.World.Body.MaxMP || p.ManaTicks != 0 {
		t.Fatalf("mana after restart: %d MP, %d ticks", p.MP, p.ManaTicks)
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true, Move: 1})
	}
	if s.World.Player.X <= 144*sim.Unit {
		t.Fatal("held restart reset twice")
	}
}

func TestBoundSkillNeedsFreshFaceAfterSafeTransfer(t *testing.T) {
	s := freshTrip(t)
	s.enter("landing", 592, sim.Command{})
	w := s.World
	w.Progress = sim.Progress{Level: 1, Skill: sim.Sweep}
	mods := sim.Command{ZL: true, ZR: true}
	chord := mods
	chord.Face = sim.FaceLeft
	if err := w.Bind(sim.Sweep, sim.ChordSlot(chord.ZL, chord.ZR, chord.Face)); err != nil {
		t.Fatal(err)
	}
	s.Step(mods)
	s.Step(chord)
	if w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP {
		t.Fatal("bound skill fired on the safe pier")
	}
	chord.Up = true
	s.Step(chord)
	s.Step(chord)
	if s.Map.ID != "reedbank" || s.World.Player.Swing.Active || s.World.Player.MP != w.Body.MaxMP {
		t.Fatal("held chord fired on arrival")
	}
	s.Step(mods)
	chord.Up = false
	s.Step(chord)
	if p := s.World.Player; !p.Swing.Active || p.Swing.Skill != sim.Sweep || p.MP != w.Body.MaxMP-w.SkillBody(sim.Sweep).MPCost {
		t.Fatalf("fresh chord after arrival: %+v", p)
	}
}

func TestDefeatCarriesSpentManaAndBindingToPlaza(t *testing.T) {
	s := practiceSluice(t)
	w := s.World
	if err := w.Bind(sim.HeavyStrike, 5); err != nil {
		t.Fatal(err)
	}
	w.Player.X, w.Player.HP = w.Monsters[0].X, 1
	w.Player.MP, w.Player.ManaTicks = w.SkillBody(sim.HeavyStrike).MPCost, 3
	s.Step(sim.Command{Skill: true})
	p := s.World.Player
	if s.Map.ID != "plaza" || p.HP != w.Body.MaxHP || p.Protected != w.Body.Protection || p.Swing.Active {
		t.Fatalf("defeat recovered in %s with %+v", s.Map.ID, p)
	}
	if p.MP != 0 || p.ManaTicks != 4 || s.World.Progress != w.Progress {
		t.Fatalf("lost defeat tick: %+v, progress %+v", p, s.World.Progress)
	}
}

func TestVeinAndFall(t *testing.T) {
	for _, x := range []int{1184*sim.Unit - 1, 1184 * sim.Unit, 1248*sim.Unit - 1, 1248 * sim.Unit} {
		s := freshTrip(t)
		s.enter("reedbank", 1216, sim.Command{})
		p := &s.World.Player
		p.X, p.Y = x, 128*sim.Unit
		s.Step(sim.Command{Jump: true})
		if s.Vein {
			t.Fatal("discovered while airborne")
		}
		for range 50 {
			s.Step(sim.Command{})
		}
		if s.Vein != (x >= 1184*sim.Unit && x < 1248*sim.Unit) || s.World.Progress.XP != 0 {
			t.Fatalf("x=%d vein=%t", x, s.Vein)
		}
		p.Grounded = false
		p.Y = (s.Map.Level.PixelH() + 100) * sim.Unit
		s.Step(sim.Command{Up: true})
		if s.Map.ID != "reedbank" || p.X != 96*sim.Unit || s.World.Respawns != 1 {
			t.Fatal("fall failed local recovery")
		}
	}
}

func TestCamera(t *testing.T) {
	s := freshTrip(t)
	for id, m := range s.maps {
		s.enter(id, m.Spawn[0], sim.Command{})
		for _, x := range m.CameraStops {
			s.World.Player.X = (x+320)*sim.Unit + sim.Unit/2 - 1
			if s.CameraX() != x {
				t.Fatalf("%s stop %d", id, x)
			}
		}
		s.World.Player.X = 12 * sim.Unit
		if s.CameraX() != 0 {
			t.Fatal("left clamp")
		}
		s.World.Player.X = (m.Width - 12) * sim.Unit
		if s.CameraX() != m.Width-640 {
			t.Fatal("right clamp")
		}
	}
	s.enter("terminal", 576, sim.Command{})
	if s.CameraX() != 256 || 880-s.CameraX() >= 640 {
		t.Fatal("lost the eye at boarding")
	}
}
