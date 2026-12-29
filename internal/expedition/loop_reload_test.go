package expedition_test

import (
	"maps"
	"os"
	"os/exec"
	"path/filepath"
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
)

func TestLoopDiscoveryReload(t *testing.T) {
	// Conceal both ends so the route can be known while the unused
	// return entrance is still missing on the other side.
	shortcut := func(s *expedition.Session, from string) *expedition.Exit {
		for i, e := range s.Room(from).Exits {
			if e.To == "landing" || e.To == "orchard" {
				return &s.Room(from).Exits[i]
			}
		}
		t.Fatalf("no shortcut at %s", from)
		return nil
	}
	fresh := func() *expedition.Session {
		s := expedition.NewLoopForTest(t)
		shortcut(s, "orchard").Secret = true
		shortcut(s, "landing").Secret = true
		return s
	}
	walk := func() *expedition.Session {
		s := fresh()
		expedition.LoopLegForTest(t, s, "outward.json", "reedbank")
		expedition.LoopLegForTest(t, s, "reedbank.json", "orchard")
		expedition.LoopLegForTest(t, s, "loop/home.json", "crossed")
		for range 102 {
			s.Step(sim.Command{Move: -1})
		}
		s.Step(sim.Command{Up: true})
		s.Step(sim.Command{})
		if !s.Vein || !s.UsedExit("orchard", "landing") || s.Origin != "landing" || s.Elapsed == 0 {
			t.Fatalf("expected a homeward voyage after the secret path, got %s %+v", s.Map.ID, s.Discovery)
		}
		return s
	}

	// Only the saved files cross the process boundary. The reader
	// reconstructs the reference trip independently after loading.
	const storage = "ARCANE_TEST_DISCOVERY_DIR"
	dir := os.Getenv(storage)
	if dir == "" {
		dir = t.TempDir()
		if err := walk().SaveDiscoveryForTest(filepath.Join(dir, "A.json")); err != nil {
			t.Fatal(err)
		}
		if err := fresh().SaveDiscoveryForTest(filepath.Join(dir, "B.json")); err != nil {
			t.Fatal(err)
		}
		cmd := exec.CommandContext(t.Context(), os.Args[0], "-test.run=^TestLoopDiscoveryReload$")
		cmd.Env = append(os.Environ(), storage+"="+dir)
		if out, err := cmd.CombinedOutput(); err != nil {
			t.Fatalf("reloading in a fresh process: %v\n%s", err, out)
		}
		return
	}

	a := fresh()
	slices.Reverse(a.Route())
	if err := a.LoadDiscoveryForTest(filepath.Join(dir, "A.json")); err != nil {
		t.Fatal(err)
	}
	if a.Map.ID != "station" || a.Origin != "" || a.Elapsed != 0 ||
		!a.StationDiscovered("terminal") || !a.StationDiscovered("landing") || a.StationDiscovered("cabin") {
		t.Fatal("resumed an old voyage or lost station access")
	}

	before := walk()
	if !reflect.DeepEqual(a.Discovery, before.Discovery) {
		t.Fatalf("discovery changed after reload: %+v, want %+v", a.Discovery, before.Discovery)
	}
	// Rebuild each chart from its own room order. Compare the same
	// regional pin and the same lines, independent of drawing order.
	regional := func(s *expedition.Session) ([]bool, map[atlas.Link]bool) {
		chart, err := atlas.Load(s.Route())
		if err != nil {
			t.Fatal(err)
		}
		v := chart.Browse(s.Discovery, "station", "", 0)
		lines := make(map[atlas.Link]bool)
		for _, line := range v.Links {
			if line.From > line.To {
				line.From, line.To = line.To, line.From
			}
			lines[line] = true
		}
		return v.Visible, lines
	}
	stops, links := regional(a)
	wantStops, wantLinks := regional(before)
	if !slices.Equal(stops, wantStops) || !maps.Equal(links, wantLinks) {
		t.Fatal("restored chart changed")
	}
	if !a.VisibleExit("orchard", *shortcut(a, "orchard")) || a.VisibleExit("landing", *shortcut(a, "landing")) {
		t.Fatal("restored chart forgot the secret exit or exposed the unused return")
	}

	b := fresh()
	if err := b.LoadDiscoveryForTest(filepath.Join(dir, "B.json")); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(b, fresh()) || b.StationDiscovered("landing") || b.VisibleExit("orchard", *shortcut(b, "orchard")) {
		t.Fatal("traveller B inherited traveller A's discoveries")
	}
}
