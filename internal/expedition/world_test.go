package expedition

import (
	"io/fs"
	"testing"
	"testing/fstest"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/sim"
)

func TestWorld(t *testing.T) {
	tune := mapTuning(t)
	s, err := NewWorld(tune, "")
	if err != nil {
		t.Fatal(err)
	}
	if s.Map.ID != "station" {
		t.Fatal("opening changed")
	}
	regions, kinds := map[string]bool{}, map[string]int{}
	drawn := 0
	for _, m := range s.Route() {
		if m.Location == nil {
			continue
		}
		regions[m.Site.Region] = true
		kinds[m.Location.Kind]++
		if !m.Grey() {
			drawn++
		}
		for _, e := range m.Exits {
			if e.To == "landing" && m.ID != "bobbin-bank" {
				t.Errorf("%s retained a test passage", m.ID)
			}
		}
	}
	if len(regions) != 15 || kinds["City"] != 8 || kinds["Town"] != 16 || kinds["Road"] != 31 || kinds["Ferry"] != 3 || kinds["Hunting ground"] != 81 || drawn < 81 {
		t.Fatalf("%v %v %d", regions, kinds, drawn)
	}
	// Exercise the real Up edge and both directions, including ferry clocks.
	for _, m := range s.Route() {
		if m.ID == "cabin" {
			continue
		}
		for _, e := range m.Exits {
			s.enter(m.ID, e.X, sim.Command{})
			if m.Crossing() {
				for _, other := range m.Exits {
					if other.To != e.To {
						s.Origin = other.To
					}
				}
				for s.DockingTicks() > 0 {
					s.Step(sim.Command{})
				}
			}
			s.Step(sim.Command{})
			s.Step(sim.Command{Up: true})
			if s.Map.ID != e.To || s.World.Stuck() || !s.UsedExit(m.ID, e.To) {
				t.Fatalf("%s at %d to %s left player in %s", m.ID, e.X, e.To, s.Map.ID)
			}
			if _, ok := s.AtExit(); ok {
				t.Fatalf("arrival on a door in %s", e.To)
			}
			s.Step(sim.Command{Up: true})
			if s.Map.ID != e.To {
				t.Fatal("held Up repeated travel")
			}
			// Turn around after arriving at a multi-way hunting junction.
			// The visitor should be able to walk straight back through
			// the same gate without jumping or entering a different trail.
			if s.Map.Location != nil && s.Map.Location.Gates != nil {
				dir := -1
				if s.Map.Location.Gates[m.ID] > e.At {
					dir = 1
				}
				for range 24 {
					if _, ok := s.AtExit(); ok {
						break
					}
					s.Step(sim.Command{Move: dir})
				}
				s.Step(sim.Command{Up: true})
				if s.Map != m || s.World.Stuck() {
					t.Fatalf("%s could not return to %s", e.To, m.ID)
				}
			}
		}
	}
}

// Walk from the train without using practice starts or moving the player
// directly. Each branch has to bring us back to the same junction.
func TestWalkWorld(t *testing.T) {
	s, err := NewWorld(mapTuning(t), "")
	if err != nil {
		t.Fatal(err)
	}
	cross := func(to string) {
		t.Helper()
		from := s.Map
		var gate Exit
		for _, e := range from.Exits {
			if e.To == to {
				gate = e
			}
		}
		if gate.To == "" {
			t.Fatalf("missing gate from %s to %s", from.ID, to)
		}
		for range from.Width + SailingInterval + SailingDuration {
			dx := gate.X*sim.Unit - s.World.Player.X
			var cmd sim.Command
			switch {
			case dx > 2*sim.Unit:
				cmd.Move = 1
			case dx < -2*sim.Unit:
				cmd.Move = -1
			case s.World.Player.Grounded && (!from.Crossing() || s.DockingTicks() == 0):
				cmd.Up = true
			}
			if cmd.Move != 0 && s.World.Player.Grounded {
				// Vault the original expedition patrols on the way to Quiet Sluice.
				for _, enemy := range s.World.Monsters {
					ahead := cmd.Move * (enemy.X - s.World.Player.X)
					if ahead > 0 && ahead <= 64*sim.Unit {
						cmd.Jump = true
					}
				}
				// Several through trails cross solid banks in both directions.
				for _, bank := range from.Banks {
					face := bank[0]
					if cmd.Move < 0 {
						face = bank[1]
					}
					ahead := cmd.Move * (face*sim.Unit - s.World.Player.X)
					if ahead > 0 && ahead <= 48*sim.Unit && s.World.Player.Y > bank[2]*sim.Unit {
						cmd.Jump = true
					}
				}
			}
			s.Step(cmd)
			if s.Map != from {
				if s.Map.ID != to || s.World.Stuck() {
					t.Fatalf("%s to %s reached %s", from.ID, to, s.Map.ID)
				}
				s.Step(sim.Command{})
				return
			}
		}
		t.Fatalf("walking %s to %s stopped at x%d", from.ID, to, s.World.Player.X/sim.Unit)
	}
	cross("plaza")
	cross("caelbridge")
	var explore func()
	explore = func() {
		here := s.Map.ID
		if here == "bobbin-bank" {
			// The backwater is beyond the original expedition. Cross those
			// rooms explicitly, as the atlas traversal skips the old doors.
			for _, to := range []string{"landing", "reedbank", "orchard", "sluice", "quiet-sluice",
				"sluice", "orchard", "reedbank", "landing", "bobbin-bank"} {
				cross(to)
			}
		}
		for _, e := range s.Map.Exits {
			if s.Visited[e.To] || s.Room(e.To).Location == nil {
				continue
			}
			cross(e.To)
			if s.Map.Crossing() {
				boat := s.Map.ID
				for _, shore := range s.Map.Exits {
					if shore.To == here {
						continue
					}
					fresh := !s.Visited[shore.To]
					cross(shore.To)
					if fresh {
						explore()
					}
					cross(boat)
					break
				}
			} else {
				explore()
			}
			cross(here)
		}
	}
	explore()
	for _, m := range s.Route() {
		if m.Location != nil && !s.Visited[m.ID] {
			t.Errorf("walk missed %s", m.ID)
		}
	}
	cross("plaza")
	cross("station")
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if len(s.Visited) != 1 || s.Map.ID != "station" || !s.Hidden("n08-s1") {
		t.Fatalf("restart leaked discovery: %v", s.Visited)
	}
}

type worldFixture fstest.MapFS

func (f worldFixture) Open(name string) (fs.File, error) {
	if _, ok := f[name]; ok {
		return fstest.MapFS(f).Open(name)
	}
	return data.FS.Open(name)
}

// A town can acquire a layout without editing roads or neighbours.
func TestWorldTownReplacement(t *testing.T) {
	tune := mapTuning(t)
	r, err := loadRoute(data.FS, tune)
	if err != nil {
		t.Fatal(err)
	}
	files := worldFixture{}
	files["world/town-05.room.json"] = &fstest.MapFile{Data: []byte(`{
 "version":1,"id":"town-05","name":"Thaw pastures","width":1280,
 "floor":240,"cameraStops":[0,640],"spawn":[144,240],"safe":[[16,1264]],
 "shelves":[[240,368,192]],"landmarks":[],"patrols":[],"exits":[]}`)}
	if err := r.addWorld(files, tune); err != nil {
		t.Fatal(err)
	}
	town := r.byID["town-05"]
	if town.Grey() || !town.Location.Authored || town.Floor != 240 || len(town.Exits) != 4 {
		t.Fatal("upgrading a town lost terrain or connections")
	}
	for i, id := range []string{"snow-line", "ember-fold"} {
		if town.Exits[i+2].To != id || r.byID[id].Exits[0].To != town.ID {
			t.Fatalf("upgrading Thaw Pastures changed the route to %s", id)
		}
	}
}

// Both delta trails leave at Bobbin Bank's fork and meet on Loom Reach's
// first screen. The hidden forest turn belongs under the ridge, before the mist.
func TestHuntJunctions(t *testing.T) {
	s, err := NewWorld(mapTuning(t), "")
	if err != nil {
		t.Fatal(err)
	}
	for id, screens := range map[string]map[string]int{
		"n08-h1":      {"town-09": 1, "n08-s1": 3, "n08-d1": 4},
		"bobbin-bank": {"landing": 1, "kite-weir": 4, "lantern-fen": 4},
		"loom-reach":  {"kite-weir": 1, "lantern-fen": 1, "town-02": 6},
		"outer-reef":  {"ferry-n14-n15": 1, "lagoon-eye": 3, "split-lagoon": 5},
	} {
		m := s.Room(id)
		if m == nil || m.Grey() || len(m.Exits) != len(screens) {
			t.Fatalf("missing junction %s", id)
		}
		for _, gate := range m.Exits {
			if gate.X/640+1 != screens[gate.To] {
				t.Fatalf("%s to %s on wrong screen at x%d", id, gate.To, gate.X)
			}
		}
	}
}
