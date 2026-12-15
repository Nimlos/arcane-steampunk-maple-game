package gamelint

import (
	"bytes"
	"encoding/json"
	"math"
	"os"
	"reflect"
	"strings"
	"testing"
	"testing/fstest"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

const repoRoot = "../.."

// repoFS returns the committed data files, with edits applied: an edit maps a
// file to its new contents, or to nil to delete it.
func repoFS(t *testing.T, edits map[string][]byte) fstest.MapFS {
	t.Helper()
	fsys := fstest.MapFS{}
	for _, f := range []string{DefaultTuning, DefaultMap} {
		b, err := os.ReadFile(repoRoot + "/" + f)
		if err != nil {
			t.Fatal(err)
		}
		fsys[f] = &fstest.MapFile{Data: b}
	}
	for f, b := range edits {
		if b == nil {
			delete(fsys, f)
			continue
		}
		fsys[f] = &fstest.MapFile{Data: b}
	}
	return fsys
}

// committed returns a committed data file.
func committed(t *testing.T, f string) string {
	t.Helper()
	b, err := os.ReadFile(repoRoot + "/" + f)
	if err != nil {
		t.Fatal(err)
	}
	return string(b)
}

// replace returns s with old replaced once, and fails when s lacks old.
func replace(t *testing.T, s, old, new string) []byte {
	t.Helper()
	if !strings.Contains(s, old) {
		t.Fatalf("the file has no %q", old)
	}
	return []byte(strings.Replace(s, old, new, 1))
}

func statuses(r Report) map[string]string {
	out := map[string]string{}
	for _, c := range r.Checks {
		out[c.Rule] = c.Status
	}
	return out
}

func rules(r Report) []string {
	var out []string
	for _, d := range r.Diagnostics {
		out = append(out, d.Rule)
	}
	return out
}

// TestGamelintUsesExistingLoadersOnCommittedData checks that the committed
// tuning and map pass every check.
func TestGamelintUsesExistingLoadersOnCommittedData(t *testing.T) {
	r := Run(os.DirFS(repoRoot), DefaultFiles, Checks)
	if !r.OK || len(r.Diagnostics) != 0 {
		t.Fatalf("the committed data fails: %+v", r.Diagnostics)
	}
	for _, c := range r.Checks {
		if c.Status != StatusPass {
			t.Errorf("%s is %s, want pass", c.Rule, c.Status)
		}
	}
}

// TestChecksRegisteredInOrder checks the ordered list of checks, and that each
// check needs only checks before it.
func TestChecksRegisteredInOrder(t *testing.T) {
	want := []string{RuleTuningLoad, RuleMapLoad, RuleTuningJump, RuleSpawnHasRoom, RuleReach, RuleCombat, RuleProgress}
	seen := map[string]bool{}
	var got []string
	for _, c := range Checks {
		for _, n := range c.Needs {
			if !seen[n] {
				t.Errorf("%s needs %s, which doesn't run before it", c.Rule, n)
			}
		}
		seen[c.Rule] = true
		got = append(got, c.Rule)
	}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("checks are %v, want %v", got, want)
	}
	r := Run(os.DirFS(repoRoot), DefaultFiles, Checks)
	for i, c := range r.Checks {
		if c.Rule != want[i] {
			t.Errorf("report check %d is %s, want %s", i, c.Rule, want[i])
		}
	}
}

// TestMalformedTuningIsReported checks malformed copies of the tuning file.
// The map's own check still runs; the checks that need the tuning are skipped.
func TestMalformedTuningIsReported(t *testing.T) {
	tu := committed(t, DefaultTuning)
	tests := []struct {
		name     string
		data     []byte
		location string
		reason   string
		fix      string
	}{
		{"syntax error", replace(t, tu, `"width_px": 24,`, `"width_px": 24,,`), "line 3, column 20", "invalid character ','", "JSON syntax"},
		{"wrong type", replace(t, tu, `24`, `"wide"`), "line 3, column 22", "cannot unmarshal string", "type"},
		{"unknown key", replace(t, tu, `"gravity"`, `"run_speed": 9, "gravity"`), "", `unknown field "run_speed"`, "data/README.md"},
		{"missing key", replace(t, tu, "\"jump_speed\": 1760,\n    \"gravity\": 88", `"jump_speed": 1760`), "player.gravity", "is 0, want", "data/README.md"},
		{"empty", []byte{}, "", "empty file", "data/README.md"},
		{"bad value", replace(t, tu, `"gravity": 88`, `"gravity": -1`), "player.gravity", "is -1, want a whole number above 0", "data/README.md"},
		{"missing file", nil, "", "file does not exist", "Restore the file"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			r := Run(repoFS(t, map[string][]byte{DefaultTuning: tt.data}), DefaultFiles, Checks)
			if r.OK || len(r.Diagnostics) != 1 {
				t.Fatalf("got %+v, want one diagnostic", r.Diagnostics)
			}
			d := r.Diagnostics[0]
			if d.Rule != RuleTuningLoad || d.File != DefaultTuning || d.Location != tt.location ||
				!strings.Contains(d.Reason, tt.reason) || !strings.Contains(d.Fix, tt.fix) {
				t.Errorf("got %+v, want %s in %s at %q, reason with %q, fix with %q",
					d, RuleTuningLoad, DefaultTuning, tt.location, tt.reason, tt.fix)
			}
			want := map[string]string{RuleTuningLoad: StatusFail, RuleMapLoad: StatusPass, RuleTuningJump: StatusSkip, RuleSpawnHasRoom: StatusSkip, RuleReach: StatusSkip, RuleCombat: StatusSkip, RuleProgress: StatusSkip}
			if got := statuses(r); !reflect.DeepEqual(got, want) {
				t.Errorf("statuses are %v, want %v", got, want)
			}
		})
	}
}

// TestMalformedMapIsReported checks malformed copies of the map. The tuning's
// own checks still run; the checks that need the map are skipped.
func TestMalformedMapIsReported(t *testing.T) {
	m := committed(t, DefaultMap)
	tests := []struct {
		name     string
		data     []byte
		location string
		reason   string
		fix      string
	}{
		{"syntax error", replace(t, m, `"infinite": false`, `"infinite": fals`), "", "not a Tiled JSON map", "JSON syntax"},
		{"truncated", []byte(m[:len(m)/2]), "", "unexpected EOF", "JSON syntax"},
		{"isometric", replace(t, m, `"orthogonal"`, `"isometric"`), "", `orientation is "isometric"`, "Tiled"},
		{"no terrain layer", replace(t, m, `"name": "terrain"`, `"name": "ground"`), "", `no tile layer named "terrain"`, "Tiled"},
		{"unknown class", replace(t, m, `"type": "spawn"`, `"type": "player"`), `layer "placements", object `, "unknown type", "Tiled"},
		{"wrong type", replace(t, m, `"width": 80,`, `"width": "x",`), "", "cannot unmarshal string", "field named in the reason"},
		{"missing file", nil, "", "file does not exist", "Restore the file"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			r := Run(repoFS(t, map[string][]byte{DefaultMap: tt.data}), DefaultFiles, Checks)
			if r.OK || len(r.Diagnostics) != 1 {
				t.Fatalf("got %+v, want one diagnostic", r.Diagnostics)
			}
			d := r.Diagnostics[0]
			if d.Rule != RuleMapLoad || d.File != DefaultMap || !strings.HasPrefix(d.Location, tt.location) ||
				(tt.location == "" && d.Location != "") ||
				!strings.Contains(d.Reason, tt.reason) || !strings.Contains(d.Fix, tt.fix) {
				t.Errorf("got %+v, want %s in %s at %q, reason with %q, fix with %q",
					d, RuleMapLoad, DefaultMap, tt.location, tt.reason, tt.fix)
			}
			want := map[string]string{RuleTuningLoad: StatusPass, RuleMapLoad: StatusFail, RuleTuningJump: StatusPass, RuleSpawnHasRoom: StatusSkip, RuleReach: StatusSkip, RuleCombat: StatusSkip, RuleProgress: StatusSkip}
			if got := statuses(r); !reflect.DeepEqual(got, want) {
				t.Errorf("statuses are %v, want %v", got, want)
			}
			for _, c := range r.Checks {
				if c.Rule == RuleSpawnHasRoom && !reflect.DeepEqual(c.SkippedBecause, []string{RuleMapLoad}) {
					t.Errorf("%s skipped because %v, want [%s]", c.Rule, c.SkippedBecause, RuleMapLoad)
				}
			}
		})
	}
}

// TestSimultaneousErrorsAreAllReported checks that one run reports every
// independent failure.
func TestSimultaneousErrorsAreAllReported(t *testing.T) {
	tu, m := committed(t, DefaultTuning), committed(t, DefaultMap)

	t.Run("both files fail to load", func(t *testing.T) {
		r := Run(repoFS(t, map[string][]byte{
			DefaultTuning: replace(t, tu, `"gravity": 88`, `"gravity": 0`),
			DefaultMap:    replace(t, m, `"infinite": false`, `"infinite": true`),
		}), DefaultFiles, Checks)
		if got, want := rules(r), []string{RuleTuningLoad, RuleMapLoad}; !reflect.DeepEqual(got, want) {
			t.Errorf("diagnostics are %v, want %v", got, want)
		}
		want := map[string]string{RuleTuningLoad: StatusFail, RuleMapLoad: StatusFail, RuleTuningJump: StatusSkip, RuleSpawnHasRoom: StatusSkip, RuleReach: StatusSkip, RuleCombat: StatusSkip, RuleProgress: StatusSkip}
		if got := statuses(r); !reflect.DeepEqual(got, want) {
			t.Errorf("statuses are %v, want %v", got, want)
		}
	})

	t.Run("both files load and break two rules", func(t *testing.T) {
		// A jump speed that isn't a multiple of gravity, and a body too wide
		// for the spawn, which stands 136 pixels from the map's left wall.
		r := Run(repoFS(t, map[string][]byte{
			DefaultTuning: replace(t, replace2(t, tu, `"jump_speed": 1760`, `"jump_speed": 1761`), `"width_px": 24`, `"width_px": 400`),
		}), DefaultFiles, Checks)
		if got, want := rules(r), []string{RuleTuningJump, RuleSpawnHasRoom}; !reflect.DeepEqual(got, want) {
			t.Fatalf("diagnostics are %v, want %v: %+v", got, want, r.Diagnostics)
		}
		jump, room := r.Diagnostics[0], r.Diagnostics[1]
		if jump.File != DefaultTuning || jump.Location != JumpLocation || !strings.Contains(jump.Fix, "1760 or 1848") {
			t.Errorf("jump diagnostic is %+v", jump)
		}
		if room.File != DefaultMap || room.Location != "spawn at (136, 288), tile (-1, 15)" ||
			!strings.Contains(room.Reason, "400x48") || !strings.Contains(room.Reason, "the map's left side") {
			t.Errorf("spawn diagnostic is %+v", room)
		}
	})
}

// terrain returns the committed map with the terrain tiles in columns left to
// right of rows top to bottom made solid or empty.
func terrain(t *testing.T, solid bool, left, right, top, bottom int) []byte {
	t.Helper()
	var doc map[string]any
	if err := json.Unmarshal([]byte(committed(t, DefaultMap)), &doc); err != nil {
		t.Fatal(err)
	}
	w := int(doc["width"].(float64))
	gid := 0
	if solid {
		gid = 1
	}
	for _, l := range doc["layers"].([]any) {
		if l := l.(map[string]any); l["name"] == "terrain" {
			data := l["data"].([]any)
			for ty := top; ty <= bottom; ty++ {
				for tx := left; tx <= right; tx++ {
					data[ty*w+tx] = gid
				}
			}
		}
	}
	b, err := json.Marshal(doc)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

// TestExpeditionCrossingIsReported checks REACH-001: the shipped expedition
// passes, and a blocked outward path, a failed return, and a fall off the map
// each give one diagnostic that names the leg and the last position.
func TestExpeditionCrossingIsReported(t *testing.T) {
	if st := statuses(Run(os.DirFS(repoRoot), DefaultFiles, Checks)); st[RuleReach] != StatusPass {
		t.Fatalf("the shipped expedition: %s is %s, want pass", RuleReach, st[RuleReach])
	}
	tests := []struct {
		name     string
		edits    map[string][]byte
		location string
		reason   string
		// fix is a part of the fix, "Tiled" when empty.
		fix string
	}{
		// A 96-pixel wall in the yard, higher than a jump.
		{"blocked outward path", map[string][]byte{DefaultMap: terrain(t, true, 29, 29, 12, 17)},
			"leg yard to spring, tick 1200, feet at (452, ", "never stood in the pipe", ""},
		// The spring sunk three tiles under an 80-pixel support.
		{"failed return", map[string][]byte{DefaultMap: terrain(t, false, 56, 78, 16, 20)},
			"leg spring to yard, tick 1200, feet at (908, ", "walking from the spring across the pipe to the yard", ""},
		{"fall off the map", map[string][]byte{DefaultMap: terrain(t, false, 12, 15, 18, 22)},
			"leg yard to spring, tick ", "fell off the bottom of the map and respawned", ""},
		// A jump too low to clear the yard's crates.
		{"jump too low", map[string][]byte{DefaultTuning: replace(t, committed(t, DefaultTuning), `"jump_speed": 1760`, `"jump_speed": 880`)},
			"leg yard to spring, tick 1200, feet at (340, ", "never stood in the pipe", ""},
		// Ordinary monsters that take all the player's health in one touch.
		{"defeat", map[string][]byte{DefaultTuning: replace(t, committed(t, DefaultTuning), `"contact_damage": 10`, `"contact_damage": 100`)},
			"leg yard to spring, tick ", "lost all their health to monsters", "monsters.<kind>.contact_damage"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			r := Run(repoFS(t, tt.edits), DefaultFiles, Checks)
			// A monster that defeats the player in one touch also stops
			// PROG-001's training; that check has its own tests.
			var ds []Diagnostic
			for _, d := range r.Diagnostics {
				if d.Rule != RuleProgress {
					ds = append(ds, d)
				}
			}
			if len(ds) != 1 || ds[0].Rule != RuleReach {
				t.Fatalf("got %+v, want one %s diagnostic", r.Diagnostics, RuleReach)
			}
			d := ds[0]
			fix := "Tiled"
			if tt.fix != "" {
				fix = tt.fix
			}
			if r.OK || d.File != DefaultMap || !strings.HasPrefix(d.Location, tt.location) ||
				!strings.Contains(d.Reason, tt.reason) || !strings.Contains(d.Fix, fix) {
				t.Errorf("got %+v, want %s at %q..., reason with %q", d, DefaultMap, tt.location, tt.reason)
			}
		})
	}
}

func replace2(t *testing.T, s, old, new string) string {
	t.Helper()
	return string(replace(t, s, old, new))
}

// TestReportIsStableJSON checks that repeated runs write byte-identical
// reports, and the exact bytes of a failing report.
func TestReportIsStableJSON(t *testing.T) {
	tu := committed(t, DefaultTuning)
	fsys := repoFS(t, map[string][]byte{DefaultTuning: replace(t, tu, `"gravity": 88`, `"gravity": -1`)})
	var first bytes.Buffer
	if err := Write(&first, Run(fsys, DefaultFiles, Checks)); err != nil {
		t.Fatal(err)
	}
	for i := 0; i < 5; i++ {
		var again bytes.Buffer
		if err := Write(&again, Run(fsys, DefaultFiles, Checks)); err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(first.Bytes(), again.Bytes()) {
			t.Fatalf("run %d differs:\n%s\nwant:\n%s", i+2, again.Bytes(), first.Bytes())
		}
	}
	const want = `{
  "ok": false,
  "checks": [
    {
      "rule": "tuning.load",
      "status": "fail"
    },
    {
      "rule": "map.load",
      "status": "pass"
    },
    {
      "rule": "tuning.jump-lands",
      "status": "skip",
      "skipped_because": [
        "tuning.load"
      ]
    },
    {
      "rule": "map.spawn-room",
      "status": "skip",
      "skipped_because": [
        "tuning.load"
      ]
    },
    {
      "rule": "map.reach-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.spawn-room"
      ]
    },
    {
      "rule": "combat.combat-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.spawn-room"
      ]
    },
    {
      "rule": "progress.prog-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.spawn-room"
      ]
    }
  ],
  "diagnostics": [
    {
      "rule": "tuning.load",
      "file": "data/tuning.json",
      "location": "player.gravity",
      "reason": "is -1, want a whole number above 0",
      "fix": "Edit the file to match data/README.md: every key under \"player\" and \"monsters\" is a whole number above 0, and no key is missing or unknown."
    }
  ]
}
`
	if first.String() != want {
		t.Errorf("report is\n%s\nwant\n%s", first.String(), want)
	}
}

// hugeTiles returns the committed map with every terrain tile empty and tiles,
// in the map and its tileset, size pixels a side.
func hugeTiles(t *testing.T, size string) []byte {
	t.Helper()
	var doc map[string]any
	if err := json.Unmarshal([]byte(committed(t, DefaultMap)), &doc); err != nil {
		t.Fatal(err)
	}
	for _, l := range doc["layers"].([]any) {
		l := l.(map[string]any)
		if l["name"] == "terrain" {
			data := l["data"].([]any)
			for i := range data {
				data[i] = 0
			}
		}
	}
	b, err := json.Marshal(doc)
	if err != nil {
		t.Fatal(err)
	}
	s := strings.ReplaceAll(string(b), `"tilewidth":16`, `"tilewidth":`+size)
	return []byte(strings.ReplaceAll(s, `"tileheight":16`, `"tileheight":`+size))
}

// TestOutOfRangeSizesAreReported checks that a body or a tile too large for
// the simulation gives a diagnostic, and not a hang, a crash, or a clean
// report.
func TestOutOfRangeSizesAreReported(t *testing.T) {
	tu := committed(t, DefaultTuning)
	tests := []struct {
		name   string
		edits  map[string][]byte
		reason string
	}{
		// Walking every row of this body took longer than a minute.
		{"body taller than any map", map[string][]byte{DefaultTuning: replace(t, tu, `"height_px": 48`, `"height_px": 1000000000000000`)}, "larger than the 1280x368-pixel map"},
		// 2^56 pixels times sim.Unit overflows to 0.
		{"body height overflows", map[string][]byte{DefaultTuning: replace(t, tu, `"height_px": 48`, `"height_px": 72057594037927936`)}, "larger than the 1280x368-pixel map"},
		{"monster taller than any map", map[string][]byte{DefaultTuning: replace(t, tu, `"height_px": 32`, `"height_px": 1000000000000000`)}, "tough monster's 40x1000000000000000-pixel body is larger than the 1280x368-pixel map"},
		{"monster height overflows", map[string][]byte{DefaultTuning: replace(t, tu, `"height_px": 32`, `"height_px": 72057594037927936`)}, "tough monster's 40x72057594037927936-pixel body is larger"},
		{"body wider than the map", map[string][]byte{DefaultTuning: replace(t, tu, `"width_px": 24`, `"width_px": 1281`)}, "1281x48-pixel body is larger"},
		// 2^56-pixel tiles times sim.Unit overflow to 0, and the simulation
		// divided by zero.
		{"tiles overflow", map[string][]byte{DefaultMap: hugeTiles(t, "72057594037927936")}, "larger than the 8388607 pixels a side"},
		{"map too large", map[string][]byte{DefaultMap: hugeTiles(t, "1000000")}, "the map is 80x23 tiles of 1000000 pixels"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			r := Run(repoFS(t, tt.edits), DefaultFiles, Checks)
			if r.OK || len(r.Diagnostics) != 1 {
				t.Fatalf("got %+v, want one diagnostic", r.Diagnostics)
			}
			d := r.Diagnostics[0]
			if d.Rule != RuleSpawnHasRoom || d.File != DefaultMap || !strings.Contains(d.Reason, tt.reason) || d.Fix == "" {
				t.Errorf("got %+v, want %s in %s, reason with %q", d, RuleSpawnHasRoom, DefaultMap, tt.reason)
			}
		})
	}

	t.Run("tile count overflows", func(t *testing.T) {
		// 2^32 by 2^32 tiles multiply to 0, which once matched empty data and
		// crashed the loader before any report.
		var doc map[string]any
		if err := json.Unmarshal([]byte(committed(t, DefaultMap)), &doc); err != nil {
			t.Fatal(err)
		}
		const huge = 4294967296
		doc["width"], doc["height"], doc["tilewidth"], doc["tileheight"] = huge, huge, 1, 1
		for _, l := range doc["layers"].([]any) {
			if l := l.(map[string]any); l["name"] == "terrain" {
				l["width"], l["height"], l["data"] = huge, huge, []any{}
			}
		}
		b, err := json.Marshal(doc)
		if err != nil {
			t.Fatal(err)
		}
		r := Run(repoFS(t, map[string][]byte{DefaultMap: b}), DefaultFiles, Checks)
		if r.OK || len(r.Diagnostics) != 1 {
			t.Fatalf("got %+v, want one diagnostic", r.Diagnostics)
		}
		if d := r.Diagnostics[0]; d.Rule != RuleMapLoad || d.File != DefaultMap || !strings.Contains(d.Reason, "0 tiles") {
			t.Errorf("got %+v, want %s in %s about the tile count", d, RuleMapLoad, DefaultMap)
		}
	})

	t.Run("largest map the simulation measures", func(t *testing.T) {
		// 80 tiles of 104857 pixels is 8388560 pixels, under the limit. The
		// map has no terrain, so only the simulated checks fail: the player
		// falls, and has no ground to stand on beside either kind of monster
		// or to train on in the yard.
		r := Run(repoFS(t, map[string][]byte{DefaultMap: hugeTiles(t, "104857")}), DefaultFiles, Checks)
		if got, want := rules(r), []string{RuleReach, RuleCombat, RuleCombat, RuleCombat, RuleCombat, RuleProgress}; !reflect.DeepEqual(got, want) {
			t.Errorf("got %+v, want %v", r.Diagnostics, want)
		}
		if st := statuses(r); st[RuleSpawnHasRoom] != StatusPass {
			t.Errorf("%s is %s, want pass", RuleSpawnHasRoom, st[RuleSpawnHasRoom])
		}
	})
}

// TestJumpSpeedAndGravityAreChecked checks the whole-tick jump rule from
// data/README.md on loaded tuning: a jump speed that is a multiple of gravity
// passes, and any other fails with a diagnostic that names both fields and
// hints at a value for either.
func TestJumpSpeedAndGravityAreChecked(t *testing.T) {
	tu := committed(t, DefaultTuning)
	set := func(jump, gravity string) []byte {
		return replace(t, string(replace(t, tu, `"jump_speed": 1760`, `"jump_speed": `+jump)), `"gravity": 88`, `"gravity": `+gravity)
	}
	tests := []struct {
		name    string
		tuning  []byte
		reason  string
		fix     []string // each must appear in the fix
		passing bool
	}{
		{name: "committed", tuning: []byte(tu), passing: true},
		{name: "equal", tuning: set("88", "88"), passing: true},
		{name: "other multiple", tuning: set("1800", "90"), passing: true},
		{name: "one over", tuning: set("1761", "88"),
			reason: "player.jump_speed 1761 is not a multiple of player.gravity 88 (it leaves 1 over)",
			fix:    []string{"player.jump_speed to a multiple of player.gravity 88, such as 1760 or 1848", "player.gravity to a whole number that divides player.jump_speed 1761, such as 3 or 587"}},
		{name: "gravity off by one", tuning: set("1760", "87"),
			reason: "player.jump_speed 1760 is not a multiple of player.gravity 87 (it leaves 20 over)",
			fix:    []string{"such as 1740 or 1827", "such as 80 or 88"}},
		{name: "jump below gravity", tuning: set("50", "88"),
			reason: "player.jump_speed 50 is not a multiple of player.gravity 88 (it leaves 50 over)",
			fix:    []string{"such as 88,", "such as 50."}},
		{name: "gravity far above jump", tuning: set("1760", "88000"),
			reason: "player.jump_speed 1760 is not a multiple of player.gravity 88000 (it leaves 1760 over)",
			fix:    []string{"player.jump_speed to a multiple of player.gravity 88000, such as 88000,", "player.gravity to a whole number that divides player.jump_speed 1760, such as 1760."}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			r := Run(repoFS(t, map[string][]byte{DefaultTuning: tt.tuning}), DefaultFiles, Checks)
			var jump []Diagnostic
			for _, d := range r.Diagnostics {
				if d.Rule == RuleTuningJump {
					jump = append(jump, d)
				}
			}
			if tt.passing {
				if statuses(r)[RuleTuningJump] != StatusPass || len(jump) != 0 {
					t.Fatalf("%s is %s with %+v, want pass", RuleTuningJump, statuses(r)[RuleTuningJump], jump)
				}
				return
			}
			if statuses(r)[RuleTuningJump] != StatusFail || len(jump) != 1 {
				t.Fatalf("%s is %s with %+v, want one failure", RuleTuningJump, statuses(r)[RuleTuningJump], jump)
			}
			d := jump[0]
			if d.File != DefaultTuning || d.Location != "player.jump_speed, player.gravity" || !strings.HasPrefix(d.Reason, tt.reason) {
				t.Errorf("diagnostic is %+v", d)
			}
			for _, f := range tt.fix {
				if !strings.Contains(d.Fix, f) {
					t.Errorf("fix %q lacks %q", d.Fix, f)
				}
			}
		})
	}
}

// TestJumpHintsStayFastAndInRange checks the hints at the edges of an int: no
// multiple overflows or is 0, and a huge gravity doesn't make the search slow.
func TestJumpHintsStayFastAndInRange(t *testing.T) {
	if got := jumpMultiples(math.MaxInt, math.MaxInt-1); !reflect.DeepEqual(got, []int{math.MaxInt - 1}) {
		t.Errorf("multiples near the largest int are %v", got)
	}
	if got := jumpMultiples(5, 7); !reflect.DeepEqual(got, []int{7}) {
		t.Errorf("multiples of 7 near 5 are %v, want [7]", got)
	}
	// 2^61-1 is prime, so no divisor lies near the gravity: the search gives
	// up after divisorSpan steps each way instead of scanning to 1.
	const prime = 1<<61 - 1
	if got := gravityDivisors(prime, 1<<60); len(got) != 0 {
		t.Errorf("divisors near 2^60 of a prime are %v, want none", got)
	}
	if got := gravityDivisors(math.MaxInt, math.MaxInt-1); !reflect.DeepEqual(got, []int{math.MaxInt}) {
		t.Errorf("divisors of the largest int near it are %v", got)
	}
	// Gravity far above the jump speed: the nearest divisor is the jump speed
	// itself, however far below gravity it lies.
	if got := gravityDivisors(1760, 88000); !reflect.DeepEqual(got, []int{1760}) {
		t.Errorf("divisors of 1760 near 88000 are %v, want [1760]", got)
	}
	if got := gravityDivisors(5, 1<<60); !reflect.DeepEqual(got, []int{5}) {
		t.Errorf("divisors of 5 near 2^60 are %v, want [5]", got)
	}
}

// TestCombat001NamesKindAndDirection checks that a map with no tough monster
// fails COMBAT-001 with one diagnostic per direction, each naming the tough
// kind and the direction, and a fix that asks for one.
func TestCombat001NamesKindAndDirection(t *testing.T) {
	m := committed(t, DefaultMap)
	r := Run(repoFS(t, map[string][]byte{DefaultMap: replace(t, m, `"value": "tough"`, `"value": "ordinary"`)}), DefaultFiles, Checks)
	var got []Diagnostic
	for _, d := range r.Diagnostics {
		if d.Rule == RuleCombat {
			got = append(got, d)
		}
	}
	fix := `In Tiled, place a monster with kind "tough" on ground where the player can stand beside it.`
	want := []Diagnostic{
		{Rule: RuleCombat, File: DefaultMap, Location: "tough monster, player to monster",
			Reason: "the level-0 basic attack doesn't damage the tough monster: the map has no tough monster", Fix: fix},
		{Rule: RuleCombat, File: DefaultMap, Location: "tough monster, monster to player",
			Reason: "the tough monster's touch doesn't damage the player: the map has no tough monster", Fix: fix},
	}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("combat diagnostics are\n%+v\nwant\n%+v", got, want)
	}
}

// TestProg001DiagnosticsNameTheFailure checks PROG-001's diagnostics: it
// passes on the shipped data; training that can't defeat the yard's ordinary
// monsters or reach level 1 names the monster or the tuning; and each
// unavailable starting skill, found from equivalent level-1 states, gets its
// own diagnostic naming it.
func TestProg001DiagnosticsNameTheFailure(t *testing.T) {
	if st := statuses(Run(os.DirFS(repoRoot), DefaultFiles, Checks)); st[RuleProgress] != StatusPass {
		t.Fatalf("the shipped data: %s is %s, want pass", RuleProgress, st[RuleProgress])
	}
	tu := committed(t, DefaultTuning)
	progress := func(r Report) []Diagnostic {
		var out []Diagnostic
		for _, d := range r.Diagnostics {
			if d.Rule == RuleProgress {
				out = append(out, d)
			}
		}
		return out
	}

	far := progress(Run(repoFS(t, map[string][]byte{DefaultTuning: replace(t, tu, `"level_1_xp": 30`, `"level_1_xp": 1048576`)}), DefaultFiles, Checks))
	want := Diagnostic{Rule: RuleProgress, File: DefaultTuning, Location: "progression.level_1_xp, monsters.ordinary.xp",
		Reason: "training can't reach level 1: after 100 defeats of ordinary monsters in the yard the player has 1000 of the 1048576 XP level 1 needs, and is still level 0",
		Fix:    "Lower progression.level_1_xp or raise monsters.ordinary.xp in data/tuning.json, so level 1 takes at most 100 defeats of ordinary monsters."}
	if len(far) != 1 || far[0] != want {
		t.Errorf("threshold out of reach: %+v, want %+v", far, want)
	}

	// Ordinary monsters too tough to defeat chase and defeat the player.
	tough := progress(Run(repoFS(t, map[string][]byte{DefaultTuning: replace(t, tu, `"hp": 30`, `"hp": 1048576`)}), DefaultFiles, Checks))
	if len(tough) != 1 || !strings.HasPrefix(tough[0].Location, "ordinary monster 5 at (280, 288), defeat 1, tick ") ||
		!strings.Contains(tough[0].Reason, "and the yard's other 2 ordinary monsters failed too") || tough[0].File != DefaultMap {
		t.Errorf("untrainable monsters: %+v, want one diagnostic at monster 5", tough)
	}

	// From a level-1 state with no skill point left, neither skill is
	// available.
	tt, m := loadShipped(t)
	w, err := sim.Train(tt, m)
	if err != nil {
		t.Fatal(err)
	}
	w.Progress.SkillPoints = 0
	var got []Diagnostic
	for _, e := range sim.CheckChoices(w) {
		got = append(got, progressDiagnostic(e, DefaultFiles))
	}
	fix := "Report this as a bug in the game's skill choice: both starting skills must be choosable at level 1."
	why := "the menu press didn't open the skill choice at level 1 with 0 skill points: the player has no unspent skill point"
	wantChoices := []Diagnostic{
		{Rule: RuleProgress, File: DefaultMap, Location: "skill choice, Heavy Strike, tick 1", Reason: "a level-1 player can't choose Heavy Strike: " + why, Fix: fix},
		{Rule: RuleProgress, File: DefaultMap, Location: "skill choice, Sweep, tick 1", Reason: "a level-1 player can't choose Sweep: " + why, Fix: fix},
	}
	if !reflect.DeepEqual(got, wantChoices) {
		t.Errorf("choice diagnostics are\n%+v\nwant\n%+v", got, wantChoices)
	}
}

// loadShipped loads the committed tuning and map with the game's loaders.
func loadShipped(t *testing.T) (tuning.Tuning, *level.Map) {
	t.Helper()
	tu, err := tuning.Load(os.DirFS(repoRoot), DefaultTuning)
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Load(os.DirFS(repoRoot), DefaultMap)
	if err != nil {
		t.Fatal(err)
	}
	return tu, m
}
