package expedition

import (
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

func TestFernPoolsTestPassage(t *testing.T) {
	tune := mapTuning(t)
	s, err := NewFernPools(tune)
	if err != nil {
		t.Fatal(err)
	}
	if s.Map.ID != FernPools || len(s.Route()) != 9 || len(s.World.Monsters) != 0 {
		t.Fatal("expected an empty ninth room")
	}
	travel := func(dir int, to string) {
		t.Helper()
		for range 48 {
			if e, ok := s.AtExit(); ok && e.To == to {
				break
			}
			s.Step(sim.Command{Move: dir})
		}
		s.Step(sim.Command{Up: true})
		if s.Map.ID != to {
			t.Fatalf("expected %s, in %s", to, s.Map.ID)
		}
		if _, ok := s.AtExit(); ok {
			t.Fatal("arrival inside another door")
		}
		s.Step(sim.Command{})
	}
	travel(-1, "landing")
	travel(1, FernPools)
	if !s.UsedExit(FernPools, "landing") || !s.UsedExit("landing", FernPools) {
		t.Fatal("passage missing from discovery")
	}
	travel(-1, "landing")
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != FernPools || s.Visited["landing"] || s.World.Player.X != s.Map.Spawn[0]*sim.Unit {
		t.Fatal("restart did not reset the test route")
	}
	normal, err := New(tune)
	if err != nil {
		t.Fatal(err)
	}
	if normal.Room(FernPools) != nil || len(normal.Room("landing").Exits) != 2 || len(normal.Route()) != 8 {
		t.Fatal("test passage leaked into the normal game")
	}
}

func TestFernPoolsBothWays(t *testing.T) {
	for _, climb := range []bool{false, true} {
		s, err := NewFernPools(mapTuning(t))
		if err != nil {
			t.Fatal(err)
		}
		room := s.Map
		if room.Width != 6*view.WorldWidth || len(room.Shelves) != 8 {
			t.Fatal("expected the six-screen walk with eight branches")
		}
		for _, dir := range []int{1, -1} {
			reached := map[int]bool{}
			for range 1600 {
				p := s.World.Player
				c := sim.Command{Move: dir}
				for i, ledge := range room.Shelves {
					if !p.Grounded {
						continue
					}
					x := p.X / sim.Unit
					if p.Y == ledge[2]*sim.Unit && x >= ledge[0]+12 && x < ledge[1]-12 {
						reached[i] = true
					}
					dx := ledge[0] - x
					if dir < 0 {
						dx = x - ledge[1]
					}
					if climb && dx >= 48 && dx < 51 && ledge[2]*sim.Unit < p.Y {
						c.Jump = true
					}
				}
				s.Step(c)
				if p.Y > room.Floor*sim.Unit || (!climb && p.Y != room.Floor*sim.Unit) {
					t.Fatal("left dry bank")
				}
			}
			want := 0
			if climb {
				want = len(room.Shelves)
			}
			if len(reached) != want {
				t.Fatalf("direction %d reached %v, want %d", dir, reached, want)
			}
			if dir > 0 && s.CameraX() != room.Width-view.WorldWidth || dir < 0 && s.CameraX() != 0 {
				t.Fatalf("camera at %d", s.CameraX())
			}
		}
	}
}
