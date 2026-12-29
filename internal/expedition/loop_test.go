package expedition

import (
	"maps"
	"os"
	"slices"
	"testing"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

// NewLoopForTest starts the ordinary expedition with just the two fork
// records replaced. Atlas and menu tests use this same test-only route.
func NewLoopForTest(t *testing.T) *Session {
	t.Helper()
	return NewLoopAtForTest(t, "")
}

// CloneForTest keeps both visits and directed crossings independent of
// the live maps when checking that a menu pause left discovery untouched.
func (d Discovery) CloneForTest() Discovery {
	d.Visited = maps.Clone(d.Visited)
	d.crossings = maps.Clone(d.crossings)
	return d
}

// NewLoopAtForTest selects the same practice starts as the game.
func NewLoopAtForTest(t *testing.T, practice string) *Session {
	t.Helper()
	tune := mapTuning(t)
	r, err := loadRoute(loopFiles(t), tune)
	if err != nil {
		t.Fatal(err)
	}
	s, err := r.newSession(tune, practice, sim.NoSkill)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

// LoopLegForTest follows a recorded walk to a named checkpoint. The two
// circuits reuse the station, ferry and first hunt from outward.json.
func LoopLegForTest(t *testing.T, s *Session, file, stop string) {
	t.Helper()
	script, err := replay.Load(os.DirFS("testdata"), file)
	if err != nil {
		t.Fatal(err)
	}
	n, ok := script.Snapshots[stop]
	if !ok {
		t.Fatalf("%s: no snapshot %q", file, stop)
	}
	for i, cmd := range script.Commands[:n] {
		s.Step(cmd)
		if cmd.RemoveNearest || cmd.Restart || cmd.Attack || cmd.Skill || s.World.Player.HP != 100 || s.World.Progress != (sim.Progress{}) {
			t.Fatalf("%s tick %d: expected a clean level 0 walk through %s", file, i+1, s.Map.ID)
		}
	}
}

func TestLoopCircuits(t *testing.T) {
	for _, tc := range []struct {
		walk, fork, destination string
		arrival                 int
		via                     [3]string
	}{
		{"home", "orchard", "landing", 384, [3]string{"landing", "reedbank", "orchard"}},
		{"reverse", "landing", "orchard", 912, [3]string{"landing", "orchard", "reedbank"}},
	} {
		t.Run(tc.walk, func(t *testing.T) {
			s := NewLoopForTest(t)
			LoopLegForTest(t, s, "outward.json", tc.fork)
			if s.Map.ID != tc.fork || s.Travelled("landing", "orchard") {
				t.Fatalf("wrong approach to %s: %+v", tc.fork, s.Discovery)
			}
			shots := playFrom(t, s, true, "loop/"+tc.walk)
			door, arrival := shots["door"], shots["crossed"]
			if door.Room != tc.fork || !door.Player.Grounded || arrival.Room != tc.destination ||
				!arrival.Player.Grounded || arrival.Player.X != tc.arrival*sim.Unit || arrival.Player.Y != s.Room(tc.destination).Floor*sim.Unit {
				t.Fatalf("wrong crossing from %s to %s at (%d,%d)", door.Room, arrival.Room, arrival.Player.X/sim.Unit, arrival.Player.Y/sim.Unit)
			}
			if tc.walk == "reverse" && (arrival.Visits != 6 || shots["reedbank"].Room != "reedbank") {
				t.Fatal("shortcut should reach Orchard before visiting Reedbank")
			}
			// Four crossings from the station, then three around the loop.
			if s.Map.ID != "landing" || len(s.Visited) != 7 || len(s.crossings) != 7 || s.Quests.Status(ContractID) != quest.Available {
				t.Fatalf("expected the complete loop without a contract: %s %+v", s.Map.ID, s.Discovery)
			}
			for i, from := range tc.via {
				to := tc.via[(i+1)%len(tc.via)]
				if !s.UsedExit(from, to) || s.UsedExit(to, from) {
					t.Errorf("expected only %s to %s", from, to)
				}
			}
		})
	}
}

func TestLoopSecretReturn(t *testing.T) {
	s := NewLoopForTest(t)
	door := &s.Room("orchard").Exits[1]
	door.Secret = true
	LoopLegForTest(t, s, "outward.json", "landing")
	LoopLegForTest(t, s, "loop/reverse.json", "crossed")
	// Walk from each arrival to the opposite door without releasing Up.
	// Only the new press after stopping on the door can make the return.
	up := sim.Command{Up: true}
	for _, from := range []string{"orchard", "landing"} {
		patrol := slices.Clone(s.worlds["orchard"].Monsters)
		for range 19 {
			s.Step(sim.Command{Move: 1, Up: true})
		}
		if s.Map.ID != from {
			t.Fatalf("held Up left %s", from)
		}
		if from == "orchard" {
			if _, ok := s.AtExit(); ok || len(s.Exits()) != 2 || !s.Travelled("landing", "orchard") || s.UsedExit("orchard", "landing") {
				t.Fatal("incoming journey revealed the secret return")
			}
		} else if !slices.Equal(patrol, s.worlds["orchard"].Monsters) {
			t.Fatal("inactive orchard kept ticking on the pier")
		}
		s.Step(sim.Command{})
		s.Step(up)
	}
	if s.Map.ID != "orchard" || !s.UsedExit("orchard", "landing") || !slices.Contains(s.Exits(), *door) {
		t.Fatal("secret return missing on re-entry")
	}
	crossings := maps.Clone(s.crossings)
	w := s.World
	w.Player.X, w.Player.HP = w.Monsters[0].X, 1
	s.Step(sim.Command{})
	if s.Map.ID != "plaza" || !maps.Equal(crossings, s.crossings) || !s.VisibleExit("orchard", *door) || !s.Visited["orchard"] {
		t.Fatal("defeat changed the route or forgot the hidden exit")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "station" || len(s.Visited) != 1 || len(s.crossings) != 0 || s.VisibleExit("orchard", *door) {
		t.Fatal("restart retained loop discovery")
	}
}

func TestLoopForkInputs(t *testing.T) {
	for _, id := range []string{"landing", "orchard"} {
		s := NewLoopForTest(t)
		door := s.Room(id).Exits[1]
		s.enter(id, door.X-ExitHalfWidth-1, sim.Command{})
		s.World.Player.Knockback, s.World.Player.KnockbackDir = 1, 1
		s.Step(sim.Command{Up: true})
		if e, ok := s.AtExit(); !ok || e != door {
			t.Fatalf("shove should end on the %s door", id)
		}
		for range 16 {
			s.Step(sim.Command{Move: 1})
		}
		if _, ok := s.AtExit(); ok || s.Map.ID != id || len(s.crossings) != 0 {
			t.Fatalf("walking through %s triggered travel", id)
		}
	}
}

func TestLoopInteractions(t *testing.T) {
	for _, edge := range []int{-24, 24} {
		s := NewLoopAtForTest(t, "landing")
		s.World.Player.X = (208 + edge) * sim.Unit
		s.Step(sim.Command{Up: true})
		s.Step(sim.Command{Attack: true})
		if s.Map.ID != "landing" || s.Dialogue == nil || s.Dialogue.Speaker != "Pier steward" {
			t.Fatalf("lost steward at offset %d", edge)
		}
		s.Step(sim.Command{Cancel: true})
		if err := s.Quests.Accept(OrchardContractID); err != nil {
			t.Fatal(err)
		}
		s.enter("orchard", 518+edge, sim.Command{})
		if _, ok := s.AtExit(); ok {
			t.Fatalf("exit covers the bitten core at offset %d", edge)
		}
		s.Step(sim.Command{Up: true})
		if s.Map.ID != "orchard" || !s.Quests.Checked(OrchardContractID, inspectCore) || len(s.crossings) != 0 {
			t.Fatalf("lost inspection at offset %d", edge)
		}
	}
}
