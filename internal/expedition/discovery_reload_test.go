package expedition

import (
	"encoding/json/v2"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"testing"
)

// Test storage only. A file represents one traveller. Station access and
// chart lines are derived from these facts, never restored independently.
type discoveryRecord struct {
	Version   int         `json:"version"`
	Visited   []string    `json:"visited"`
	Crossings [][2]string `json:"crossings"`
	Vein      *bool       `json:"vein"` // distinguish false from damaged or missing data
}

func (s *Session) SaveDiscoveryForTest(path string) error {
	record := discoveryRecord{Version: 1, Vein: &s.Vein}
	for id, visited := range s.Visited {
		if visited {
			record.Visited = append(record.Visited, id)
		}
	}
	for pair, crossed := range s.crossings {
		if crossed {
			record.Crossings = append(record.Crossings, pair)
		}
	}
	slices.Sort(record.Visited)
	slices.SortFunc(record.Crossings, func(a, b [2]string) int { return slices.Compare(a[:], b[:]) })
	data, err := json.Marshal(record)
	if err != nil {
		return err
	}
	return os.WriteFile(path, data, 0600)
}

func (s *Session) LoadDiscoveryForTest(path string) error {
	data, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	var record discoveryRecord
	if err := json.Unmarshal(data, &record, json.RejectUnknownMembers(true)); err != nil {
		return err
	}
	if record.Version != 1 {
		return fmt.Errorf("unsupported discovery version %d", record.Version)
	}
	if record.Visited == nil || record.Crossings == nil || record.Vein == nil {
		return fmt.Errorf("incomplete discovery record")
	}

	// Build both maps off to the side. A bad final pair must leave even
	// the first visit and the vein in the live session untouched.
	next := Discovery{Visited: make(map[string]bool), crossings: make(map[[2]string]bool), Vein: *record.Vein}
	for _, id := range record.Visited {
		if s.Room(id) == nil || next.Visited[id] {
			return fmt.Errorf("unknown or repeated visit %q", id)
		}
		next.Visited[id] = true
	}
	if !next.Visited[s.Map.ID] || next.Vein && !next.Visited["reedbank"] {
		return fmt.Errorf("missing visit for current room or vein")
	}
	for _, pair := range record.Crossings {
		from, to := pair[0], pair[1]
		if !next.Visited[from] || !next.Visited[to] || next.crossings[pair] ||
			!slices.ContainsFunc(s.Room(from).Exits, func(e Exit) bool { return e.To == to }) {
			return fmt.Errorf("invalid or repeated crossing %q", pair)
		}
		next.crossings[pair] = true
	}
	s.Discovery = next
	return nil
}

func TestInvalidDiscovery(t *testing.T) {
	s, want := NewLoopForTest(t), NewLoopForTest(t)
	for _, trip := range []*Session{s, want} {
		LoopLegForTest(t, trip, "outward.json", "windows")
	}
	path := filepath.Join(t.TempDir(), "A.json")
	// Start with an authentic record. Corrupt one fact at a time,
	// including the last crossing after several valid ones.
	saved := NewLoopForTest(t)
	LoopLegForTest(t, saved, "outward.json", "landing")
	if err := saved.SaveDiscoveryForTest(path); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct{ name, old, bad string }{
		{"truncated", "}", ""},
		{"unsupported", `"version":1`, `"version":2`},
		{"missing flag", `,"vein":false`, ""},
		{"extra state", `"vein"`, `"elapsed":90,"vein"`},
		{"unknown visit", `"terminal"`, `"retired"`},
		{"duplicate visit", `"terminal"`, `"plaza"`},
		{"missing room", `"cabin",`, ""},
		{"impossible vein", "false", "true"},
		{"unvisited end", `]]`, `],["landing","reedbank"]]`},
		{"invalid link", `]]`, `],["plaza","cabin"]]`},
		{"duplicate link", `]]`, `],["station","plaza"]]`},
	} {
		t.Run(tc.name, func(t *testing.T) {
			damaged := strings.Replace(string(data), tc.old, tc.bad, 1)
			if err := os.WriteFile(path, []byte(damaged), 0600); err != nil {
				t.Fatal(err)
			}
			if err := s.LoadDiscoveryForTest(path); err == nil || !reflect.DeepEqual(s, want) {
				t.Fatalf("expected rejection without touching the live crossing, got %v, %+v", err, s.Discovery)
			}
		})
	}
}
