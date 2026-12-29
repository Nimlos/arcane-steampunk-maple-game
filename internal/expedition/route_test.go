package expedition

import (
	"os"
	"reflect"
	"strings"
	"testing"
	"testing/fstest"

	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

// Only the two forks differ from the live expedition. The loop stays
// outside data.FS and goes through the same parser as the embedded route.
func loopFiles(t *testing.T) fstest.MapFS {
	t.Helper()
	files := routeFiles(t)
	for _, name := range []string{"landing.json", "orchard.json"} {
		b, err := os.ReadFile("testdata/loop/" + name)
		if err != nil {
			t.Fatal(err)
		}
		files[routeDir+name] = &fstest.MapFile{Data: b}
	}
	return files
}

func TestLoopRoute(t *testing.T) {
	tune := mapTuning(t)
	files := loopFiles(t)
	loop, err := loadRoute(files, tune)
	if err != nil {
		t.Fatal(err)
	}
	for from, to := range map[string]string{"landing": "orchard", "orchard": "landing"} {
		room := *loop.byID[from]
		if len(room.Exits) != 3 || room.Exits[1].To != to {
			t.Fatalf("missing fork in %s", from)
		}
		room.Exits = []Exit{room.Exits[0], room.Exits[2]}
		if !reflect.DeepEqual(&room, huntMap(t, from)) {
			t.Fatalf("fixture changed more than one exit in %s", from)
		}
	}

	// Neither travel nor the default spawn follows the order of the files.
	files[routeFile].Data = []byte(`{"version":1,"start":"station",
		"rooms":["cabin","orchard","station","landing","plaza","sluice","terminal","reedbank"]}`)
	mixed, err := loadRoute(files, tune)
	if err != nil {
		t.Fatal(err)
	}
	if mixed.rooms[0].ID != "cabin" || mixed.rooms[2].ID != "station" || !reflect.DeepEqual(loop.byID, mixed.byID) {
		t.Fatal("manifest order changed the graph or was ignored")
	}
	s, err := mixed.newSession(tune, "", sim.NoSkill)
	if err != nil || s.Map.ID != "station" || len(s.Visited) != 1 || !s.Visited["station"] {
		t.Fatalf("wrong initial visit after reordering: %v", err)
	}
}

func TestRouteStartAndPractice(t *testing.T) {
	tune := mapTuning(t)
	files := routeFiles(t)
	files[routeFile].Data = []byte(`{"version":1,"start":"landing",
		"rooms":["cabin","orchard","station","landing","plaza","sluice","terminal","reedbank"]}`)
	r, err := loadRoute(files, tune)
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		practice, room string
		first, second  bool
	}{
		{"", "landing", false, false},
		{"terminal", "terminal", false, false},
		{"landing", "landing", true, false},
		{"current", "landing", true, true},
	} {
		s, err := r.newSession(tune, tc.practice, sim.NoSkill)
		if err != nil {
			t.Fatal(err)
		}
		if s.Map.ID != tc.room || (s.Quests.Status(ContractID) == quest.Completed) != tc.first ||
			(s.Quests.Status(OrchardContractID) == quest.Completed) != tc.second {
			t.Errorf("practice %q changed room or filed the wrong reports", tc.practice)
		}
	}
	if _, err := r.newSession(tune, "missing", sim.NoSkill); err == nil {
		t.Fatal("accepted a missing practice room")
	}
}

func TestIncompleteRoute(t *testing.T) {
	tune := mapTuning(t)
	files := loopFiles(t)
	files[routeDir+"orchard.json"] = routeFiles(t)[routeDir+"orchard.json"]
	if _, err := loadRoute(files, tune); err == nil || !strings.Contains(err.Error(), "landing.json: exit 1") || !strings.Contains(err.Error(), "no return") {
		t.Fatalf("expected the unmatched exit at Landing, got %v", err)
	}

	// Cut the trail in both directions. Each component still has correct
	// reciprocal exits, but the orchard and sluice have become unreachable.
	r, err := loadRoute(routeFiles(t), tune)
	if err != nil {
		t.Fatal(err)
	}
	bank, orchard := r.byID["reedbank"], r.byID["orchard"]
	bank.Exits = bank.Exits[:1]
	orchard.Exits = orchard.Exits[1:]
	if err := r.checkLinks(); err == nil || !strings.Contains(err.Error(), "unreachable") {
		t.Fatalf("expected disconnected orchard, got %v", err)
	}
}

func TestInvalidManifest(t *testing.T) {
	files := routeFiles(t)
	tune := mapTuning(t)
	for _, tc := range []struct{ manifest, want string }{
		{`{"version":2,"start":"station","rooms":["station"]}`, "version"},
		{`{"version":1,"start":"station","room":["station"]}`, "room"},
		{`{"version":1,"start":"station","rooms":[]}`, "at least one room"},
		{`{"version":1,"start":"station","rooms":["station","../plaza"]}`, "invalid room ID"},
		{`{"version":1,"start":"station","rooms":["station","plaza","station"]}`, "duplicate room ID"},
		{`{"version":1,"start":"current","rooms":["landing","plaza"]}`, "invalid start"},
		{`{"version":1,"start":"cabin","rooms":["cabin","plaza"]}`, "invalid start"},
		{`{"version":1,"start":"station","rooms":["station"]}`, "missing plaza"},
	} {
		files[routeFile].Data = []byte(tc.manifest)
		if _, err := loadRoute(files, tune); err == nil || !strings.Contains(err.Error(), routeFile) || !strings.Contains(err.Error(), tc.want) {
			t.Errorf("%s: expected %q in manifest error, got %v", tc.manifest, tc.want, err)
		}
	}
}
