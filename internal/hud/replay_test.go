package hud

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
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
// does, as cmd/game reads the inputs: a held input acts on every tick from
// the one after its press, and each advance steps the world once a tick. It
// returns the world and frame at each snapshot, by name.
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
	w := newWorld(t)
	held := map[string]bool{}
	stickX := 0.0
	shots := map[string]shot{}
	tick := 0
	for _, st := range sc.Steps {
		switch {
		case st.Press != "":
			held[strings.ToLower(st.Press)] = true
		case st.Release != "":
			delete(held, strings.ToLower(st.Release))
		case st.Stick != nil:
			if st.Stick.Stick == "left" {
				stickX = st.Stick.X
			}
		case st.Snapshot != "":
			ws := *w
			ws.Monsters = append([]sim.Monster(nil), w.Monsters...)
			shots[st.Snapshot] = shot{Tick: tick, World: ws, Frame: Build(w)}
		}
		for range st.Advance {
			c := sim.Command{
				Jump:   held["key:space"] || held["gamepad:a"],
				Attack: held["key:j"] || held["gamepad:x"],
			}
			switch {
			case stickX <= -0.3:
				c.Move = -1
			case stickX >= 0.3:
				c.Move = 1
			default:
				if held["key:arrowleft"] {
					c.Move--
				}
				if held["key:arrowright"] {
					c.Move++
				}
			}
			w.Step(c)
			tick++
		}
	}
	return sc, shots
}
