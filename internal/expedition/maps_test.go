package expedition

import (
	"encoding/json/v2"
	"os"
	"reflect"
	"slices"
	"strings"
	"testing"
	"testing/fstest"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

func mapTuning(t *testing.T) tuning.Tuning {
	t.Helper()
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return tune
}

func TestRouteMatchesLayout(t *testing.T) {
	b, err := os.ReadFile("../../docs/production/caelbridge-expedition/layout.json")
	if err != nil {
		t.Fatal(err)
	}
	var layout struct {
		Grid          int    `json:"grid"`
		Viewport      [2]int `json:"viewport"`
		ExitHalfWidth int    `json:"exitHalfWidth"`
		Maps          []*Map `json:"maps"`
	}
	if err := json.Unmarshal(b, &layout); err != nil {
		t.Fatal(err)
	}
	maps, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if layout.Grid != routeTile || layout.Viewport != [2]int{view.WorldWidth, view.WorldHeight} || layout.ExitHalfWidth != ExitHalfWidth || len(maps) != len(layout.Maps) {
		t.Fatal("route dimensions or map count changed")
	}
	reviewed := make(map[string]*Map, len(layout.Maps))
	for _, record := range layout.Maps {
		if reviewed[record.ID] != nil {
			t.Fatalf("duplicate layout record for %q", record.ID)
		}
		reviewed[record.ID] = record
	}
	for _, m := range maps {
		t.Run(m.ID, func(t *testing.T) {
			copy := *m
			copy.Level = nil
			if !reflect.DeepEqual(&copy, reviewed[m.ID]) {
				t.Fatalf("runtime record differs from layout.json: %+v", copy)
			}
			l := m.Level
			if l.Spawn.X != m.Spawn[0] || l.Spawn.Y != m.Floor || l.PixelW() != m.Width {
				t.Fatal("wrong level dimensions or spawn")
			}
			for row := range l.H {
				for col := range l.W {
					x, y := col*routeTile, row*routeTile
					want := slices.ContainsFunc(m.Shelves, func(s [3]int) bool { return s[0] <= x && x < s[1] && s[2] == y })
					if l.SolidAt(col, row) != (y >= m.Floor) || l.TopAt(col, row) != want {
						t.Fatalf("wrong terrain at (%d,%d)", x, y)
					}
				}
			}
			w := sim.New(mapTuning(t), l)
			if len(w.Monsters) != len(m.Patrols) {
				t.Fatal("wrong patrol count")
			}
			for j, p := range m.Patrols {
				a := w.Monsters[j]
				if a.Marker.ID != j+1 || a.Kind() != p.Kind || a.X != p.X*sim.Unit || a.Y != m.Floor*sim.Unit || a.MinX != p.Min*sim.Unit || a.MaxX != p.Max*sim.Unit {
					t.Fatalf("marker %d does not match %+v", j, p)
				}
			}
			if m.ID == "orchard" && (len(l.Areas) != 1 || l.Areas[0].Rect.X != 352 || l.Areas[0].Rect.W != 416) {
				t.Fatal("dormice must share one patrol area")
			}
			if len(m.Patrols) == 0 {
				for _, d := range []int{1, -1} {
					for range m.Width {
						w.Step(sim.Command{Move: d})
						if !w.Player.Grounded || w.Player.Y != m.Floor*sim.Unit || w.Hits != 0 {
							t.Fatal("interrupted safe floor")
						}
					}
					want := w.Body.Width / 2
					if d > 0 {
						want = m.Width*sim.Unit - want
					}
					if w.Player.X != want {
						t.Fatalf("walking %d stopped at %d, want %d", d, w.Player.X, want)
					}
				}
			}
		})
	}
}

func routeFiles(t *testing.T) fstest.MapFS {
	t.Helper()
	base := fstest.MapFS{}
	files, err := data.FS.ReadDir("routes/caelbridge")
	if err != nil {
		t.Fatal(err)
	}
	for _, entry := range files {
		path := "routes/caelbridge/" + entry.Name()
		b, err := data.FS.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		base[path] = &fstest.MapFile{Data: b}
	}
	return base
}

func TestRouteRejectsBadData(t *testing.T) {
	base := routeFiles(t)
	tune := mapTuning(t)
	if _, err := loadRoute(base, tune); err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct{ id, old, repl string }{
		{"station", `"version": 1`, `"version": 2`},
		{"station", `"id": "station"`, `"id": "plaza"`},
		{"station", `"to": "plaza"`, `"to": "missing"`},
		{"station", `"to": "plaza"`, `"to": "station"`},
		{"station", `"x": 576`, `"x": 144`},
		{"station", `"width"`, `"depth"`},
		{"station", `"width": 640`, `"width": 640, "width": 640`},
		{"station", "[144, 272]", "[144, 272, 42]"},
		{"station", "[144, 272]", "[2, 272]"},
		{"terminal", `"station": true`, `"station": false`},
		{"terminal", `"floor": 288`, `"floor": 286`},
		{"plaza", `"to": "terminal"`, `"to": "station"`},
		{"plaza", `"x": 592`, `"x": 320`},
		{"plaza", `"x": 48`, `"x": 560`},
		{"plaza", `"x": 592`, `"x": 64`},
		{"plaza", `"to": "station"`, `"to": "orchard"`},
		{"cabin", `"to": "landing"`, `"to": "plaza"`},
		{"cabin", `"x": 48`, `"x": 64`},
		{"cabin", `"from": "terminal"`, `"from": "landing"`},
		{"cabin", `"from": "terminal"`, `"from": ""`},
		{"orchard", "[224,352,208]", "[223,352,208]"},
		{"orchard", `"kind": "ordinary"`, `"kind": "flying"`},
		{"orchard", `"min": 362`, `"min": 320`},
		{"landing", `"to": "reedbank", "at": 96`, `"to": "reedbank", "at": 320`},
		{"landing", `"at": 96`, `"at": 48`},
	} {
		t.Run(tc.id+" "+tc.repl, func(t *testing.T) {
			path := "routes/caelbridge/" + tc.id + ".json"
			old := base[path]
			defer func() { base[path] = old }()
			b := strings.Replace(string(old.Data), tc.old, tc.repl, 1)
			base[path] = &fstest.MapFile{Data: []byte(b)}
			if _, err := loadRoute(base, tune); err == nil || !strings.Contains(err.Error(), path) {
				t.Fatalf("expected error naming %s, got %v", path, err)
			}
		})
	}
}

func huntMap(t *testing.T, id string) *Map {
	t.Helper()
	maps, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, m := range maps {
		if m.ID == id {
			return m
		}
	}
	t.Fatalf("no map %q", id)
	return nil
}

// Start just outside the first shelf. From each top, run to within 24 px
// of its outer lip and keep moving across the gap until supported again.
func TestHuntShelfCrossings(t *testing.T) {
	for _, id := range []string{"reedbank", "orchard", "sluice"} {
		m := huntMap(t, id)
		for _, dir := range []int{1, -1} {
			steps := slices.Clone(m.Shelves)
			if dir < 0 {
				slices.Reverse(steps)
			}
			entry, edge := 0, 1
			if dir < 0 {
				entry, edge = 1, 0
			}
			l := *m.Level
			l.Spawn.X = steps[0][entry] - dir*32
			// The upper watch ledge is reached only from the west. Its far
			// side is a two-shelf drop into the ram's patrol.
			if id == "sluice" && dir < 0 {
				l.Spawn.X = steps[0][edge] + 24
				l.Spawn.Y = steps[0][2]
				steps = steps[1:]
			}
			w := sim.New(mapTuning(t), &l)
			for i, s := range steps {
				for tick := 0; tick < 60; tick++ {
					w.Step(sim.Command{Move: dir, Jump: tick == 0})
					if w.Player.Grounded {
						break
					}
				}
				p := w.Player
				if !p.Grounded || p.Y != s[2]*sim.Unit || p.X < s[0]*sim.Unit || p.X >= s[1]*sim.Unit || w.Hits != 0 {
					t.Fatalf("%s dir %d: missed shelf %v, got %+v", id, dir, s, p)
				}
				if i+1 < len(steps) {
					target := (s[edge] - dir*24) * sim.Unit
					for tick := 0; tick < 100 && dir*(w.Player.X-target) < 0; tick++ {
						w.Step(sim.Command{Move: dir})
					}
				}
			}
		}
	}
}

func TestOrchardSweepTiming(t *testing.T) {
	m := huntMap(t, "orchard")
	for _, dir := range []int{1, -1} {
		w := sim.New(mapTuning(t), m.Level)
		w.Progress.Level, w.Progress.SkillPoints = 1, 1
		if err := w.Learn(sim.Sweep); err != nil {
			t.Fatal(err)
		}
		for i := 1; i <= 164; i++ {
			w.Step(sim.Command{Move: 1, Skill: i == 156})
			if i == 163 && (w.Monsters[0].HP != 30 || w.Monsters[1].HP != 30) {
				t.Fatal("early hit")
			}
		}
		if w.Player.X != 506*sim.Unit || w.Hits != 0 {
			t.Fatal("changed approach")
		}
		for _, a := range w.Monsters {
			if a.HP != 20 || !a.Chasing {
				t.Fatalf("missed Sweep on marker %d", a.Marker.ID)
			}
		}
		for range 12 {
			w.Step(sim.Command{Move: dir})
		}
		if (dir == 1 && w.Player.HP != 90) || (dir == -1 && w.Player.HP != 100) {
			t.Fatalf("follow-up dir %d: HP %d", dir, w.Player.HP)
		}
	}
}

func TestSluiceTurnTiming(t *testing.T) {
	m := huntMap(t, "sluice")
	for _, d := range []int{1, -1} {
		for _, gap := range []int{52, 78} {
			l := *m.Level
			l.Spawn.X = 640 - (92+gap)*d
			w := sim.New(mapTuning(t), &l)
			w.Monsters[0].Dir = -d
			for range 123 {
				w.Step(sim.Command{})
			}
			if w.Monsters[0].Pause != 45 {
				t.Fatal("missed turn")
			}
			for step := 1; step <= 128; step++ {
				w.Step(sim.Command{Move: d, Jump: step == 1})
				if step == 37 && gap == 78 && (w.Player.HP != 75 || w.Player.Protected != 60 || w.Player.Knockback == 0) {
					t.Fatal("expected a recoverable hit")
				}
				if step == 41 && !w.Player.Grounded {
					t.Fatal("missed landing")
				}
			}
			if gap == 52 && (w.Hits != 0 || w.Player.X != (640+176*d)*sim.Unit) {
				t.Fatalf("failed clean jump dir %d", d)
			}
			if gap == 78 && (w.Hits != 1 || w.Player.HP != 75 || w.Player.Protected != 0) {
				t.Fatalf("failed recovery dir %d", d)
			}
		}
	}
}

func TestSluiceAttackAndRespawn(t *testing.T) {
	l := *huntMap(t, "sluice").Level
	l.Spawn.X = 592
	for _, heavy := range []bool{false, true} {
		w := sim.New(mapTuning(t), &l)
		want := 70
		if heavy {
			want = 60
			w.Progress.Level, w.Progress.SkillPoints = 1, 1
			if err := w.Learn(sim.HeavyStrike); err != nil {
				t.Fatal(err)
			}
		}
		for tick := range 9 {
			w.Step(sim.Command{Attack: !heavy, Skill: heavy && tick == 0})
		}
		ram := &w.Monsters[0]
		if ram.HP != want {
			t.Fatalf("after impact got %d HP, want %d", ram.HP, want)
		}
		w.RemoveMonster(0)
		for range 599 {
			w.Step(sim.Command{})
		}
		if !ram.Removed || ram.RespawnIn != 1 {
			t.Fatal("ram returned early")
		}
		w.Step(sim.Command{})
		if ram.Removed || ram.HP != 80 || ram.X != 640*sim.Unit {
			t.Fatalf("wrong respawn: %+v", ram)
		}
	}
}
