package replay

import (
	"os"
	"path/filepath"
	"slices"
	"testing"

	"arcanesteampunk/internal/sim"
)

// root is the repository root, which holds scenarios/.
var root = os.DirFS("../..")

func TestParseMapsInputsLikeTheGame(t *testing.T) {
	s, err := Parse([]byte(`{"card": 1, "criterion": "c", "screen": [640, 360], "steps": [
		{"advance": 1},
		{"press": "key:arrowright"},
		{"press": "key:J"},
		{"advance": 2},
		{"release": "key:ArrowRight"},
		{"release": "key:j"},
		{"press": "key:K"},
		{"snapshot": "mid"},
		{"advance": 2},
		{"release": "key:K"},
		{"stick": {"stick": "left", "x": -1, "y": 0}},
		{"press": "key:ArrowRight"},
		{"press": "gamepad:A"},
		{"press": "gamepad:X"},
		{"advance": 1},
		{"stick": {"stick": "left", "x": 0.2, "y": 0}},
		{"release": "gamepad:A"},
		{"release": "gamepad:X"},
		{"press": "key:Space"},
		{"advance": 1},
		{"release": "key:Space"},
		{"stick": {"stick": "left", "x": 0, "y": 0}},
		{"release": "key:ArrowRight"},
		{"press": "key:L"},
		{"press": "key:Enter"},
		{"press": "key:Escape"},
		{"advance": 1},
		{"release": "key:L"},
		{"release": "key:Enter"},
		{"release": "key:Escape"},
		{"press": "gamepad:Y"},
		{"press": "gamepad:Start"},
		{"press": "gamepad:B"},
		{"press": "gamepad:Left"},
		{"advance": 1},
		{"release": "gamepad:Y"},
		{"release": "gamepad:Start"},
		{"release": "gamepad:B"},
		{"release": "gamepad:Left"},
		{"press": "key:R"},
		{"advance": 1}
	]}`))
	if err != nil {
		t.Fatal(err)
	}
	want := []sim.Command{
		{},
		{Move: 1, Attack: true},
		{Move: 1, Attack: true},
		{RemoveNearest: true},
		{},
		{Move: -1, Jump: true, Attack: true, Confirm: true},
		{Move: 1, Jump: true},
		{Skill: true, Menu: true, Confirm: true, Cancel: true},
		{Move: -1, Skill: true, Menu: true, Cancel: true, Restart: true},
		{Restart: true},
	}
	if !slices.Equal(s.Commands, want) {
		t.Errorf("commands %+v, want %+v", s.Commands, want)
	}
	if s.Snapshots["mid"] != 3 || s.Card != 1 || s.Criterion != "c" {
		t.Errorf("script %+v, want card 1, criterion c, snapshot mid after 3 ticks", s)
	}
}

func TestParseRejectsBadSteps(t *testing.T) {
	for _, b := range []string{
		`{"steps": [{"advance": 0}]}`,
		`{"steps": [{"wait": 3}]}`,
		`{"steps": [{}]}`,
		`{"steps": [{"snapshot": "a"}, {"snapshot": "a"}]}`,
		`{"steps": [], "extra": 1}`,
	} {
		if _, err := Parse([]byte(b)); err == nil {
			t.Errorf("Parse(%s) accepted it", b)
		}
	}
}

// TestEveryScenarioParses checks that every committed scenario replays.
func TestEveryScenarioParses(t *testing.T) {
	names, err := filepath.Glob("../../scenarios/*.json")
	if err != nil || len(names) == 0 {
		t.Fatalf("no scenarios: %v", err)
	}
	// Keep in sync with MAX_SCENARIOS in factory/lib/factorykit/scenario_check.py.
	const maxScenarios = 21
	if len(names) > maxScenarios {
		t.Errorf("%d scenarios; capture runs at most %d", len(names), maxScenarios)
	}
	for _, n := range names {
		if _, err := Load(root, "scenarios/"+filepath.Base(n)); err != nil {
			t.Error(err)
		}
	}
}

func TestTravelInputs(t *testing.T) {
	s, err := Parse([]byte(`{"steps":[
 {"press":"key:ArrowUp"},{"advance":2},{"release":"key:ArrowUp"},{"advance":1},
 {"press":"gamepad:Up"},{"advance":1},{"release":"gamepad:Up"},
 {"stick":{"stick":"left","x":0.4,"y":-0.29}},{"advance":1},
 {"stick":{"stick":"left","x":0.4,"y":-0.3}},{"advance":1},
 {"stick":{"stick":"left","x":0,"y":1}},{"advance":1}]}`))
	if err != nil {
		t.Fatal(err)
	}
	want := []sim.Command{{Up: true}, {Up: true}, {}, {Up: true}, {Move: 1}, {Move: 1, Up: true}, {}}
	if !slices.Equal(s.Commands, want) {
		t.Fatalf("mapped travel commands %+v", s.Commands)
	}
}

func TestTravelWithGuardedFaceButton(t *testing.T) {
	s, err := Parse([]byte(`{"steps":[
		{"stick":{"stick":"left","x":0.4,"y":-0.8}},
		{"press":"gamepad:LT"},{"advance":1},
		{"press":"gamepad:X"},{"advance":1},
		{"release":"gamepad:LT"},{"advance":1},
		{"release":"gamepad:X"},{"advance":1},
		{"press":"gamepad:X"},{"advance":1}
	]}`))
	if err != nil {
		t.Fatal(err)
	}
	// The chord face cannot act as Talk or Attack until released, even
	// when the stick requests travel on the same tick.
	want := []sim.Command{
		{Move: 1, Up: true, ZL: true},
		{Move: 1, Up: true, ZL: true, Face: sim.FaceLeft},
		{Move: 1, Up: true},
		{Move: 1, Up: true},
		{Move: 1, Up: true, Attack: true},
	}
	if !slices.Equal(s.Commands, want) {
		t.Fatalf("travel/chord commands %+v, want %+v", s.Commands, want)
	}
}
