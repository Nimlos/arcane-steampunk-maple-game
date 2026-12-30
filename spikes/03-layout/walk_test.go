// The studio blockouts are fixtures for the real simulation. They never enter
// the expedition's map list. See README.md for the browser parity check.
package layout

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"slices"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

var traceFile = flag.String("layout-trace", "", "optional output file for browser comparison")

type run struct {
	Name        string
	Start, Wait int
	Hits, ExitX int
	Visit       bool
	Legs        [][]int // direction, duration, then one-based jump ticks on this leg
}

type room struct {
	ID            string
	Marker        struct{ X, Y, Half int }
	Width         int
	Solids        [][4]int
	Tops          [][3]int
	Patrols       [][4]int
	Exits, Starts [][2]int
	Runs          []run
	terrain       *level.Map
	tune          tuning.Tuning
}

func load(t *testing.T) map[string]*room {
	t.Helper()
	raw, err := os.ReadFile("walk.html")
	if err != nil {
		t.Fatal(err)
	}
	_, body, ok := bytes.Cut(raw, []byte(`<script id="rooms" type="application/json">`))
	if !ok {
		t.Fatal("missing layouts")
	}
	payload, _, _ := bytes.Cut(body, []byte("</script>"))
	var inputs []*room
	if err := json.Unmarshal(payload, &inputs); err != nil {
		t.Fatal(err)
	}
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	rooms := make(map[string]*room)
	for _, r := range inputs {
		if rooms[r.ID] != nil || r.ID == "" {
			t.Fatal("unexpected layout", r.ID)
		}
		rooms[r.ID] = r
		r.tune = tune
		r.compile(t)
	}
	for _, id := range []string{"reedbank", "early", "splitwater", "stillbend"} {
		if rooms[id] == nil {
			t.Fatalf("missing layout %s", id)
		}
	}
	return rooms
}

func (r *room) compile(t *testing.T) {
	t.Helper()
	const tile = 16
	m := &level.Map{TileSize: tile, W: r.Width / tile, H: 23}
	m.Solid = make([]bool, m.W*m.H)
	m.Tops = make([]bool, m.W*m.H)
	fill := func(x, y, end, bottom int, layer []bool) {
		if x < 0 || y < 0 || end > r.Width || bottom > m.PixelH() || x >= end || y >= bottom ||
			(x|y|end|bottom)%tile != 0 {
			t.Fatalf("%s rectangle %d,%d to %d,%d", r.ID, x, y, end, bottom)
		}
		for row := y / tile; row < bottom/tile; row++ {
			for col := x / tile; col < end/tile; col++ {
				i := row*m.W + col
				if m.Solid[i] || m.Tops[i] {
					t.Fatalf("%s duplicate tile %d,%d", r.ID, col, row)
				}
				layer[i] = true
			}
		}
	}
	for _, s := range r.Solids {
		fill(s[0], s[1], s[2], s[3], m.Solid)
	}
	for _, s := range r.Tops {
		fill(s[0], s[2], s[1], s[2]+tile, m.Tops)
	}
	half := r.tune.Monsters.Ordinary.WidthPx / 2
	for i, p := range r.Patrols {
		area := fmt.Sprintf("%05d-%05d", p[0], p[1])
		if _, ok := m.Area(area); !ok {
			m.Areas = append(m.Areas, level.Area{Name: area, Rect: level.Rect{X: p[0] - half, W: p[1] - p[0] + 2*half, H: m.PixelH()}})
		}
		m.Monsters = append(m.Monsters, level.Monster{ID: i + 1, Kind: level.KindOrdinary, Area: area, At: level.Point{X: p[2], Y: p[3]}})
	}
	r.terrain = m
}

func (r *room) start(t *testing.T, pos [2]int) *sim.World {
	t.Helper()
	m := *r.terrain
	m.Spawn = level.Point{X: pos[0], Y: pos[1]}
	w := sim.New(r.tune, &m)
	if !w.Player.Grounded || w.Stuck() {
		t.Fatalf("%s bad start %v", r.ID, pos)
	}
	return w
}

func TestArrivalsAndPatrols(t *testing.T) {
	for id, r := range load(t) {
		for _, pos := range r.Starts {
			w := r.start(t, pos)
			for i, p := range r.Patrols {
				m := w.Monsters[i]
				if m.MinX != p[0]*sim.Unit || m.MaxX != p[1]*sim.Unit || m.X != p[2]*sim.Unit || m.Y != p[3]*sim.Unit {
					t.Fatalf("%s unsupported patrol %v", id, p)
				}
			}
			for range 900 {
				w.Step(sim.Command{})
			}
			if w.Hits != 0 {
				t.Errorf("%s unsafe start %v", id, pos)
			}
		}
		for _, e := range r.Exits {
			for _, dx := range []int{-16, 0, 16} {
				w := r.start(t, [2]int{e[0] + dx, e[1]})
				for range 900 {
					w.Step(sim.Command{})
				}
				if w.Hits > 0 {
					t.Errorf("%s unsafe exit %v", id, e)
				}
			}
		}
	}
}

// Compare velocity, ground support, shove and moving bodies on each tick.
// Unit fractions are exact binary fractions in the browser as well as Go.
func state(w *sim.World) []int {
	p := w.Player
	row := []int{p.X, p.Y, p.VY, 0, w.Hits, p.Protected, p.Knockback}
	if p.Grounded {
		row[3] = 1
	}
	for _, m := range w.Monsters {
		row = append(row, m.X, m.Dir, m.Pause)
	}
	return row
}

func play(t *testing.T, r *room, route run, save func(*sim.World)) *sim.World {
	w := r.start(t, r.Starts[route.Start])
	for range route.Wait {
		w.Step(sim.Command{})
	}
	save(w)
	for _, leg := range route.Legs {
		for i := 1; i <= leg[1]; i++ {
			cmd := sim.Command{Move: leg[0], Jump: slices.Contains(leg[2:], i)}
			w.Step(cmd)
			if w.Stuck() || w.Respawns != 0 || w.Defeats != 0 {
				t.Fatalf("%s %s invalid traversal", r.ID, route.Name)
			}
			save(w)
		}
	}
	return w
}

func (r *room) atMarker(p sim.Player) bool {
	m := r.Marker
	return p.Grounded && p.Y == m.Y*sim.Unit && p.X >= (m.X-m.Half)*sim.Unit && p.X < (m.X+m.Half)*sim.Unit
}

func (r *room) atExit(p sim.Player, x int) bool {
	return p.Grounded && slices.Contains(r.Exits, [2]int{x, p.Feet().Y}) &&
		p.X >= (x-16)*sim.Unit && p.X <= (x+16)*sim.Unit
}

// Walk the same distances alone. Only a change of supporting surface
// height counts. A jump across the break can still change the destination.
func TestElevation(t *testing.T) {
	rooms := load(t)
	for _, trial := range []struct {
		id          string
		start, exit int
		legs        [][]int
		heights     []int
		visit       bool
	}{
		{"reedbank", 1, 2512, [][]int{{1, 966}}, []int{0}, false},
		{"reedbank", 1, 2512, [][]int{{1, 966, 244, 299, 363}}, []int{0, 48, 96, 144, 96, 48, 0}, true},
		{"early", 1, 2512, [][]int{{1, 966}}, []int{0}, false},
		{"early", 1, 2512, [][]int{{1, 966, 244, 299, 363}}, []int{0, 48, 96, 144, 96, 48, 0}, true},
		{"splitwater", 0, 48, [][]int{{-1, 301, 234}}, []int{0, -48, 0}, false},
		{"splitwater", 0, 48, [][]int{{-1, 301, 27}}, []int{0, 48, 0}, false},
		{"splitwater", 0, 1616, [][]int{{1, 326, 268}}, []int{0, -48, 0}, true},
		{"splitwater", 0, 1616, [][]int{{1, 326, 27}}, []int{0, 48, 0}, false},
		{"stillbend", 0, 64, [][]int{{1, 514}, {-1, 533}}, []int{0}, false},
		{"stillbend", 0, 64, [][]int{{1, 514}, {-1, 533, 1, 45, 101}}, []int{0, 48, 96, 144, 0}, false},
		{"stillbend", 0, 64, [][]int{{1, 514}, {-1, 533, 1, 45, 101, 281}}, []int{0, 48, 96, 144, 0}, true},
	} {
		r := *rooms[trial.id]
		r.Patrols = nil
		r.compile(t)
		var heights, changes []int
		visited := false
		tick := 0
		route := run{Start: trial.start, Legs: trial.legs}
		w := play(t, &r, route, func(w *sim.World) {
			visited = visited || r.atMarker(w.Player)
			h := r.Starts[trial.start][1] - w.Player.Feet().Y
			if w.Player.Grounded && (len(heights) == 0 || heights[len(heights)-1] != h) {
				heights = append(heights, h)
				changes = append(changes, tick)
			}
			tick++
		})
		t.Logf("%s %v, elevation %v at ticks %v, marker %t", r.ID, route.Legs, heights, changes, visited)
		if !slices.Equal(heights, trial.heights) || visited != trial.visit || !r.atExit(w.Player, trial.exit) {
			t.Errorf("%s %v, expected heights %v, marker %t and exit at x%d, ended at %v", r.ID, route.Legs, trial.heights, trial.visit, trial.exit, w.Player.Feet())
		}
	}
}

func TestWalks(t *testing.T) {
	traces := map[string][][][]int{}
	for id, r := range load(t) {
		for _, demo := range r.Runs {
			var frames [][]int
			visited := false
			w := play(t, r, demo, func(w *sim.World) {
				visited = visited || r.atMarker(w.Player)
				if *traceFile != "" {
					found := 0
					if visited {
						found = 1
					}
					frames = append(frames, append(state(w), found))
				}
			})
			p := w.Player.Feet()
			t.Logf("%s / %s ends at %v with %d contacts", id, demo.Name, p, w.Hits)
			if !w.Player.Grounded || w.Hits != demo.Hits {
				t.Errorf("%s %s unexpected result", id, demo.Name)
			}
			if visited != demo.Visit {
				t.Errorf("unexpected discovery state on %s", demo.Name)
			}
			if demo.ExitX != 0 {
				if !r.atExit(w.Player, demo.ExitX) {
					t.Errorf("missed exit x%d on %s", demo.ExitX, demo.Name)
				}
			} else if id == "splitwater" && (p.X != 665 || p.Y != 288) {
				t.Errorf("missed staging point on %s", demo.Name)
			}
			traces[id] = append(traces[id], frames)
		}
	}
	if *traceFile != "" {
		out, err := json.Marshal(traces)
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(*traceFile, out, 0600); err != nil {
			t.Fatal(err)
		}
	}
}

func TestWestPair(t *testing.T) {
	r := load(t)["splitwater"]
	for _, c := range []struct{ start, dir, press int }{{0, -1, 108}, {1, 1, 113}} {
		w := r.start(t, r.Starts[c.start])
		w.Progress.Level, w.Progress.Skill = 1, sim.Sweep
		for i := 1; i <= c.press+56; i++ {
			cmd := sim.Command{Skill: i >= c.press && (i-c.press)%24 == 0}
			if i <= c.press+8 {
				cmd.Move = c.dir
			}
			w.Step(cmd)
		}
		if w.Kills != 2 || w.Hits != 0 {
			t.Errorf("start %d, kills %d, hits %d", c.start, w.Kills, w.Hits)
		}
	}
}
