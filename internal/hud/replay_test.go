package hud

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"arcanesteampunk/internal/level"
	replaypkg "arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// newWorld returns the expedition with the game's own tuning.
func newWorld(t *testing.T) *sim.World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return sim.New(tu, m)
}

// scenario is a scenario file under scenarios/.
type scenario struct {
	Card      int    `json:"card"`
	Criterion string `json:"criterion"`
	Screen    [2]int `json:"screen"`
	Steps     []struct {
		Advance  int    `json:"advance"`
		Press    string `json:"press"`
		Release  string `json:"release"`
		Snapshot string `json:"snapshot"`
		Stick    *struct {
			Stick string  `json:"stick"`
			X     float64 `json:"x"`
			Y     float64 `json:"y"`
		} `json:"stick"`
	} `json:"steps"`
}

// shot is the world as a scenario snapshots it.
type shot struct {
	Tick  int
	World sim.World
	Frame Frame
}

// replay runs scenarios/<name>.json against the expedition the way capture
// does, with the commands replay.Parse maps the inputs to, as cmd/game reads
// them: a held input acts on every tick from the one after its press, and
// each advance steps the world once a tick. It returns the world and frame at
// each snapshot, by name.
func replay(t *testing.T, name string) (scenario, map[string]shot) {
	t.Helper()
	raw, err := os.ReadFile(filepath.Join("..", "..", "scenarios", name+".json"))
	if err != nil {
		t.Fatal(err)
	}
	var sc scenario
	if err := json.Unmarshal(raw, &sc); err != nil {
		t.Fatal(err)
	}
	script, err := replaypkg.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	at := map[int][]string{}
	for snap, n := range script.Snapshots {
		at[n] = append(at[n], snap)
	}
	w := newWorld(t)
	shots := map[string]shot{}
	for tick := 0; ; tick++ {
		for _, snap := range at[tick] {
			ws := *w
			ws.Monsters = append([]sim.Monster(nil), w.Monsters...)
			shots[snap] = shot{Tick: tick, World: ws, Frame: Build(w)}
		}
		if tick == len(script.Commands) {
			break
		}
		w.Step(script.Commands[tick])
	}
	return sc, shots
}
