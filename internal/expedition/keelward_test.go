package expedition

import (
	"cmp"
	"slices"
	"testing"

	"arcanesteampunk/internal/sim"
)

// Walk in from all four neighbours. The quay itself is the shortcut.
// Players can cross the whole city without a jump or a conversation.
func TestKeelwardStreet(t *testing.T) {
	checkCityStreet(t, Keelward, []string{"road-03-n03", "road-n03-n02", "road-n03-09", "shipyard-shelves"})
}

func checkCityStreet(t *testing.T, id string, neighbours []string) {
	t.Helper()
	s, err := NewWorld(mapTuning(t), id)
	if err != nil {
		t.Fatal(err)
	}
	m := s.Map
	if m.Grey() || !m.Location.Authored || m.Width != 3200 || m.Spawn != [2]int{1600, 256} || len(m.Patrols) != 0 {
		t.Fatal("expected a safe five-screen street with a central start")
	}
	if len(m.Exits) != len(neighbours) {
		t.Fatalf("unexpected roads or trails %v", m.Exits)
	}
	// Count movement ticks only, starting after arrival.
	walk := func(x int) int {
		t.Helper()
		for n := range 1300 {
			p := s.World.Player
			if !p.Grounded || p.Y != s.Map.Floor*sim.Unit || s.World.Stuck() || s.Dialogue != nil {
				t.Fatalf("interrupted at x%d in %s", p.X/sim.Unit, s.Map.ID)
			}
			d := x*sim.Unit - p.X
			if d >= -2*sim.Unit && d <= 2*sim.Unit {
				return n
			}
			s.Step(sim.Command{Move: cmp.Compare(d, 0)})
		}
		t.Fatalf("could not walk to %d in %s", x, s.Map.ID)
		return 0
	}
	for i, want := range neighbours {
		gate := m.Exits[i]
		if gate.To != want {
			t.Fatalf("gate %d goes to %s, expected %s", i, gate.To, want)
		}
		walk(gate.X)
		s.Step(sim.Command{Up: true})
		if s.Map.ID != want {
			t.Fatalf("missed %s at x%d", want, gate.X)
		}
		s.Step(sim.Command{})
		j := slices.IndexFunc(s.Map.Exits, func(e Exit) bool { return e.To == m.ID })
		if j < 0 {
			t.Fatalf("missing return gate in %s", want)
		}
		back := s.Map.Exits[j]
		walk(back.X)
		s.Step(sim.Command{Up: true})
		if s.Map != m || s.World.Player.X != back.At*sim.Unit {
			t.Fatalf("bad arrival from %s", want)
		}
		s.Step(sim.Command{})
		n := walk(m.Spawn[0])
		t.Logf("%s via x%d to meeting place in %d ticks (%.2fs)", want, back.At, n, float64(n)/sim.TicksPerSecond)
		switch want {
		case "road-n03-n02", "road-n03-09", "road-10-n07", "road-n07-08":
			if n <= 190 {
				continue
			}
			t.Fatalf("slow return from %s", want)
		}
	}
}

// Use a moving takeoff 24 px before each edge and keep the direction
// held through landing. Even the shortest rise must leave both feet on.
func TestKeelwardWalkways(t *testing.T) {
	checkWalkways(t, Keelward, [][]int{{0, 1, 2, 3, 4}, {4, 3, 2, 1, 0}, {5, 6, 7}, {7, 6, 5}})
}

func checkWalkways(t *testing.T, id string, routes [][]int) {
	t.Helper()
	for _, order := range routes {
		s, err := NewWorld(mapTuning(t), id)
		if err != nil {
			t.Fatal(err)
		}
		dir := 1
		if order[1] < order[0] {
			dir = -1
		}
		for i, idx := range order {
			span := s.Map.Shelves[idx]
			edge := span[0]
			if dir < 0 {
				edge = span[1]
			}
			if i != 0 {
				previous := s.Map.Shelves[order[i-1]]
				edge = previous[1]
				if dir < 0 {
					edge = previous[0]
				}
			}
			start := edge - 24*dir
			for range 1300 {
				d := start*sim.Unit - s.World.Player.X
				if max(d, -d) <= 2*sim.Unit {
					break
				}
				s.Step(sim.Command{Move: cmp.Compare(d, 0)})
			}
			for n := range 60 {
				s.Step(sim.Command{Move: dir, Jump: n == 0})
				if s.World.Player.Grounded {
					break
				}
			}
			p := s.World.Player
			if !p.Grounded || p.Y != span[2]*sim.Unit || p.X < (span[0]+12)*sim.Unit || p.X > (span[1]-12)*sim.Unit {
				t.Fatalf("route %v missed shelf %v after takeoff at %d, landed at (%d,%d)", order, span, start, p.X/sim.Unit, p.Y/sim.Unit)
			}
		}
	}
}
