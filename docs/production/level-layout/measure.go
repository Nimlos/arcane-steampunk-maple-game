//go:build ignore

// Run with go run docs/production/level-layout/measure.go from the project root.
// Replays the fixed design probes against the checkout's simulation and tuning.
package main

import (
	"fmt"
	"slices"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

type study struct {
	tuning tuning.Tuning
	room   *level.Map
}

// Replace only the named one-way tops on a private copy of the loaded map.
func (s study) trial(remove, add [][3]int) study {
	m := *s.room
	m.Tops = slices.Clone(m.Tops)
	paint := func(spans [][3]int, value bool) {
		for _, span := range spans {
			for x := span[0]; x < span[1]; x += m.TileSize {
				i := span[2]/m.TileSize*m.W + x/m.TileSize
				m.Tops[i] = value
			}
		}
	}
	paint(remove, false)
	paint(add, true)
	s.room = &m
	return s
}

func (s study) start(x, y int) *sim.World {
	w := sim.New(s.tuning, s.room)
	w.Arrive(w, x, y, sim.Command{})
	if !w.Player.Grounded {
		panic(fmt.Sprintf("unsupported start at (%d,%d)", x, y))
	}
	return w
}

func advance(w *sim.World, dir, ticks int, jump bool) {
	for n := range ticks {
		w.Step(sim.Command{Move: dir, Jump: jump && n == 0})
	}
}

func (s study) descent(x int, jump bool) {
	// 204 px each way at 0.5 px/tick, with two 30-tick pauses.
	const phases = 876
	hits := 0
	// Keep moving past touchdown, then release and wait one more patrol
	// cycle. Include the first extra tick that loses the safe pause.
	held := []int{0, 3, 4, 18, 19}
	unsafe := make([]int, len(held))
	for wait := range phases {
		w := s.start(x, 224)
		advance(w, 0, wait, false)
		for n := 1; n <= 90; n++ {
			w.Step(sim.Command{Move: 1, Jump: jump && n == 1})
			if w.Player.Grounded && w.Player.Y == 272*sim.Unit {
				if wait == 0 {
					fmt.Printf("Reedbank x%d, jump=%v, first trial lands x%g tick %d", x, jump, float64(w.Player.X)/sim.Unit, n)
				}
				if w.Hits > 0 {
					hits++
				}
				for i, extra := range held {
					after := *w
					after.Monsters = slices.Clone(w.Monsters)
					advance(&after, 1, extra, false)
					advance(&after, 0, phases, false)
					if after.Hits > 0 {
						unsafe[i]++
					}
				}
				break
			}
			if n == 90 {
				panic("missed floor")
			}
		}
	}
	fmt.Printf(", contact by landing %d/%d\n", hits, phases)
	fmt.Printf("  Extra ticks %v, trials with contact by end of pause %v\n", held, unsafe)
}

func (s study) bypass(x, dir int, trial bool) {
	w := s.start(x, 256)
	var landings []level.Point
	for tick := range 368 {
		grounded := w.Player.Grounded
		w.Step(sim.Command{Move: dir, Jump: tick == 0 || tick == 55 || (!trial && tick == 119)})
		if !grounded && w.Player.Grounded {
			landings = append(landings, w.Player.Feet())
		}
	}
	fmt.Printf("Orchard x%d, trial=%v, landings (whole px) %v, hits %d\n", x, trial, landings, w.Hits)
}

func stationary(t tuning.Tuning) {
	session, err := expedition.NewOrchard(t)
	if err != nil {
		panic(err)
	}
	w := session.World
	empty := 0
	for n := 1; n <= 1800; n++ {
		c := sim.Command{Attack: n >= 156}
		if n <= 164 {
			c.Move = 1
		}
		w.Step(c)
		if w.Monsters[0].Removed && w.Monsters[1].Removed {
			empty++
		}
	}
	fmt.Printf("Orchard basic, kills %d, hits %d, empty ticks %d, final x%g\n", w.Kills, w.Hits, empty, float64(w.Player.X)/sim.Unit)
}

func (s study) crossing(x, dir, turn int) {
	var clear []int
	for delay := range 46 {
		w := s.start(x, 256)
		advance(w, 0, turn+delay, false)
		advance(w, dir, 128, true)
		if w.Hits == 0 {
			clear = append(clear, delay)
		}
	}
	fmt.Printf("Sluice x%d, clean delays %v\n", x, clear)
}

func main() {
	t, err := tuning.Default()
	if err != nil {
		panic(err)
	}
	maps, err := expedition.LoadWithTuning(t)
	if err != nil {
		panic(err)
	}
	for _, m := range maps {
		a := study{t, m.Level}
		switch m.ID {
		case "reedbank":
			b := a.trial(m.Shelves[3:], [][3]int{{1312, 1408, 176}, {1440, 1552, 224}})
			for _, jump := range []bool{false, true} {
				a.descent(1592, jump)
				b.descent(1528, jump)
			}
		case "orchard":
			b := a.trial(m.Shelves[1:4], [][3]int{{384, 896, 160}})
			for i, s := range []study{a, b} {
				s.bypass(192, 1, i == 1)
				s.bypass(1088, -1, i == 1)
			}
			stationary(t)
		case "sluice":
			for _, x := range []int{491, 496, 501, 506, 511} {
				a.crossing(x, 1, 414)
				a.crossing(1280-x, -1, 123)
			}
		}
	}
}
