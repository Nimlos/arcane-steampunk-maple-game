package layout

import (
	"testing"

	"arcanesteampunk/internal/sim"
)

// These are timing controls for the briefs. Count inputs for two different
// ways to hunt. Neither script is intended to optimise experience per hour.
func west(lap, tick int) sim.Command {
	c := sim.Command{Skill: tick == 108 || tick == 132 || tick == 156}
	if tick <= 116 && (lap == 0 || tick >= 53) {
		c.Move = -1
	}
	if tick >= 165 && tick <= 228 {
		c.Move = 1
	}
	return c
}

func east(lap, tick int) sim.Command {
	end, second := 435, 211
	if lap > 0 {
		end, second = 403, 195
	}
	c := sim.Command{Jump: tick == 27, Skill: tick == 105 || tick == second, Attack: tick == 129 || tick == second+24}
	if tick <= 113 || tick >= 141 && tick <= second+8 {
		c.Move = 1
	}
	if tick >= second+33 && tick <= end {
		c.Move = -1
	}
	return c
}

func TestSplitwaterHunts(t *testing.T) {
	r := load(t)["splitwater"]
	for _, side := range []struct {
		name         string
		skill        sim.Skill
		lap, returnX int
		commands     func(int, int) sim.Command
	}{
		{"west", sim.Sweep, 464, 670, west},
		{"east", sim.HeavyStrike, 437, 800, east},
	} {
		w := r.start(t, r.Starts[0])
		w.Progress.Level, w.Progress.Skill = 1, side.skill
		moving, presses := 0, 0
		for i := range 5 * 60 * sim.TicksPerSecond {
			lap, tick := i/side.lap, i%side.lap+1
			c := side.commands(lap, tick)
			if c.Move != 0 {
				moving++
			}
			if c.Attack || c.Skill || c.Jump {
				presses++
			}
			w.Step(c)
			if tick == side.lap && (w.Kills != 2*(lap+1) || w.Hits != 0 || w.Player.X != side.returnX*sim.Unit) {
				t.Fatalf("%s lap %d, kills %d, hits %d, finish %v", side.name, lap+1, w.Kills, w.Hits, w.Player.Feet())
			}
		}
		if w.Hits > 0 {
			t.Errorf("%s unexpected contact", side.name)
		}
		t.Logf("%s 5 min, kills %d, moving %d ticks, presses %d", side.name, w.Kills, moving, presses)
	}
}

func TestStillbendHunts(t *testing.T) {
	r := load(t)["stillbend"]
	for _, alternate := range []bool{false, true} {
		w := r.start(t, [2]int{530, 288})
		w.Step(sim.Command{Move: -1})
		positions := [2]int{527*sim.Unit + sim.Unit/2, 800 * sim.Unit}
		target := 0
		for range 5 * 60 * sim.TicksPerSecond {
			c := sim.Command{}
			m := w.Monsters[target]
			x := w.Player.X
			switch {
			case x < positions[target]:
				c.Move = 1
			case x > positions[target]:
				c.Move = -1
			case !m.Removed && !w.Player.Swing.Active && max(x-m.X, m.X-x) < 50*sim.Unit:
				c.Attack = true
			}
			w.Step(c)
			if w.Killed >= 0 && alternate {
				target = 1 - target
			}
		}
		t.Logf("alternate %v, 5 min, kills %d, hits %d", alternate, w.Kills, w.Hits)
		if w.Hits > 0 || w.Kills == 0 {
			t.Error("could not repeat hunt safely")
		}
	}
}

func TestStillbendMiss(t *testing.T) {
	r := load(t)["stillbend"]
	for _, when := range []int{263, 264, 294, 295} {
		trial := run{Legs: [][]int{{1, 514, 134, 297}, {-1, 345, 1, 45, 101, when}}}
		w := play(t, r, trial, func(*sim.World) {})
		wantRoof := when == 264 || when == 294
		if w.Hits > 0 || !w.Player.Grounded || (w.Player.Feet().Y == 144) != wantRoof {
			t.Errorf("jump %d, hits %d, feet %v", when, w.Hits, w.Player.Feet())
		}
	}
}

// A missed climb or a drop through the gap must leave room to stop.
// Check integer offsets and a complete ordinary patrol cycle.
func TestStillbendDrop(t *testing.T) {
	r := load(t)["stillbend"]
	for index, point := range [][2]int{{696, 144}, {1144, 192}} {
		for dx := -5; dx <= 5; dx++ {
			origin := [2]int{point[0] + dx, point[1]}
			for delay := range 636 {
				w := r.start(t, origin)
				for range delay {
					w.Step(sim.Command{})
				}
				for i := 0; i < 100 && w.Player.Feet().Y != 288; i++ {
					w.Step(sim.Command{Move: -1})
				}
				if !w.Player.Grounded || w.Player.Y != 288*sim.Unit {
					t.Fatalf("missed floor from %v", origin)
				}
				for range 18 {
					w.Step(sim.Command{Move: -1})
				}
				if w.Hits > 0 || w.Player.X < w.Monsters[index].MaxX+(w.Monsters[index].Body.Width+w.Body.Width)/2 {
					t.Fatalf("unsafe descent from %v, phase %d", origin, delay)
				}
			}
		}
	}
}

// From each bank, turn around on landing to check the escape route.
// The extra ticks use the closest end of the range and the full body.
func TestSplitwaterLandings(t *testing.T) {
	r := load(t)["splitwater"]
	for _, c := range []struct {
		start, dir, jump, ticks int
		x                       float64
		y, near, extra          int
	}{
		{0, -1, 0, 54, 665, 288, 1, 33},
		{1, 1, 0, 48, 216, 288, 0, 45},
		{0, 1, 27, 59, 947.5, 192, 2, 28},
		{2, -1, 20, 52, 1438, 192, 3, 24},
	} {
		from := r.Starts[c.start]
		w := r.start(t, from)
		for i := 1; i <= c.ticks; i++ {
			w.Step(sim.Command{Move: c.dir, Jump: i == c.jump})
			if w.Player.Grounded && w.Player.Y != from[1]*sim.Unit && i < c.ticks {
				t.Fatalf("early landing from %v on tick %d", from, i)
			}
		}
		m := w.Monsters[c.near]
		distance := m.MinX - w.Player.X
		if c.dir < 0 {
			distance = w.Player.X - m.MaxX
		}
		margin := (distance - (w.Body.Width+m.Body.Width)/2) / w.Body.WalkSpeed
		if w.Player.X != int(c.x*sim.Unit) || w.Player.Y != c.y*sim.Unit || !w.Player.Grounded || margin != c.extra {
			t.Fatalf("from %v towards %d, ended %v with %d extra ticks", from, c.dir, w.Player.Feet(), margin)
		}
		for i := 1; i <= c.ticks; i++ {
			w.Step(sim.Command{Move: -c.dir, Jump: i == 1 && c.jump == 0})
		}
		if w.Hits != 0 || !w.Player.Grounded || w.Player.X != from[0]*sim.Unit || w.Player.Y != from[1]*sim.Unit {
			t.Errorf("from %v towards %d, retreat ends at %v with %d hits", from, c.dir, w.Player.Feet(), w.Hits)
		}
	}
}

// Use identical level and basic swings on both arms. Walk to 30 px outside
// the nearest patrol endpoint. Stay there and attack whatever comes in range.
func TestSplitwaterStay(t *testing.T) {
	r := load(t)["splitwater"]
	for _, dir := range []int{-1, 1} {
		w := r.start(t, r.Starts[0])
		w.Progress.Level = 1
		spot := 590
		if dir > 0 {
			spot = 1010
		}
		landedAt, presses := 0, 0
		for tick := 1; tick <= 5*60*sim.TicksPerSecond; tick++ {
			c := sim.Command{}
			if w.Player.X != spot*sim.Unit {
				c.Move = dir
				c.Jump = dir > 0 && tick == 27
			} else {
				if landedAt == 0 {
					landedAt = tick - 1
				}
				for _, m := range w.Monsters {
					dx := (m.X - w.Player.X) * dir
					if m.Y == w.Player.Y && !m.Removed && !w.Player.Swing.Active && dx > 0 && dx < 50*sim.Unit {
						c.Attack = true
						presses++
						break
					}
				}
			}
			w.Step(c)
		}
		t.Logf("x%d, arrived tick %d, 5 min, kills %d, basic presses %d, hits %d", spot, landedAt, w.Kills, presses, w.Hits)
		if w.Hits > 0 || w.Kills == 0 || w.Player.X != spot*sim.Unit || landedAt != 84 {
			t.Errorf("failed to hunt from x%d", spot)
		}
	}
}

// Shift takeoff independently of travel direction. Report the least
// stopping room over the whole successful window on the occupied bridge.
func TestSplitwaterTakeoffs(t *testing.T) {
	r := load(t)["splitwater"]
	for _, c := range []struct {
		start, dir, lo, hi, bridgeMargin int
	}{
		{0, -1, 15, 36, 0}, {1, 1, 9, 30, 0},
		{0, 1, 15, 36, 19}, {2, -1, 9, 30, 14},
	} {
		least := 100
		for jump := 1; jump <= 40; jump++ {
			w := r.start(t, r.Starts[c.start])
			airborne := false
			for tick := 1; tick <= 90; tick++ {
				w.Step(sim.Command{Move: c.dir, Jump: tick == jump})
				if !w.Player.Grounded {
					airborne = true
				} else if airborne {
					break
				}
			}
			height := 288
			if c.lo <= jump && jump <= c.hi {
				height = 192
			}
			if !airborne || !w.Player.Grounded || w.Hits != 0 || w.Player.Y != height*sim.Unit {
				t.Fatalf("start %d dir %d jump %d, expected y%d, got %v, hits %d", c.start, c.dir, jump, height, w.Player.Feet(), w.Hits)
			}
			if c.bridgeMargin == 0 || height != 192 {
				continue
			}
			gap := w.Monsters[2].MinX - w.Player.X
			if c.dir < 0 {
				gap = w.Player.X - w.Monsters[3].MaxX
			}
			least = min(least, (gap-(w.Body.Width+w.Monsters[2].Body.Width)/2)/w.Body.WalkSpeed)
		}
		if c.bridgeMargin > 0 && least != c.bridgeMargin {
			t.Errorf("from %d, smallest bridge margin %d ticks", c.start, least)
		}
	}
}
