package main

import (
	"bytes"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"arcanesteampunk/internal/gamelint"
)

const repoRoot = "../.."

// copyData copies the committed data files into a new root and returns it.
func copyData(t *testing.T) string {
	t.Helper()
	root := t.TempDir()
	for _, f := range []string{gamelint.DefaultTuning, gamelint.DefaultMap} {
		b, err := os.ReadFile(filepath.Join(repoRoot, f))
		if err != nil {
			t.Fatal(err)
		}
		write(t, root, f, b)
	}
	return root
}

func write(t *testing.T, root, f string, b []byte) {
	t.Helper()
	path := filepath.Join(root, filepath.FromSlash(f))
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, b, 0o644); err != nil {
		t.Fatal(err)
	}
}

func runGamelint(t *testing.T, args ...string) (status int, stdout, stderr string) {
	t.Helper()
	var out, errOut bytes.Buffer
	status = run(args, &out, &errOut)
	return status, out.String(), errOut.String()
}

// TestExitStatus checks that gamelint exits 0 on clean input, 1 when a check
// fails, and 2 on bad flags, and writes the report only to stdout.
func TestExitStatus(t *testing.T) {
	status, out, errOut := runGamelint(t, "-root", repoRoot)
	if status != 0 || errOut != "" {
		t.Fatalf("clean data: status %d, stderr %q, want 0 and nothing", status, errOut)
	}
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || !r.OK {
		t.Errorf("clean data: report %q is not an ok JSON report: %v", out, err)
	}

	root := copyData(t)
	write(t, root, gamelint.DefaultTuning, []byte(`{"player": `))
	status, out, errOut = runGamelint(t, "-root", root)
	if status != 1 || errOut != "" {
		t.Errorf("broken tuning: status %d, stderr %q, want 1 and nothing", status, errOut)
	}
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK || len(r.Diagnostics) != 1 {
		t.Errorf("broken tuning: report %q, want one diagnostic: %v", out, err)
	}

	for _, args := range [][]string{
		{"-nope"},
		{"-root", repoRoot, "extra"},
		{"-root", repoRoot, "-tuning", "/abs/tuning.json"},
		{"-root", repoRoot, "-map", "../outside.tmj"},
	} {
		status, out, errOut = runGamelint(t, args...)
		if status != 2 || out != "" || errOut == "" {
			t.Errorf("%v: status %d, stdout %q, stderr %q, want 2, nothing, and a message", args, status, out, errOut)
		}
	}
}

// TestFileFlagsPickTheFiles checks that -tuning and -map read other files,
// and that the report names them.
func TestFileFlagsPickTheFiles(t *testing.T) {
	root := copyData(t)
	write(t, root, "alt/broken.tmj", []byte("{}"))
	status, out, _ := runGamelint(t, "-root", root, "-map", "alt/broken.tmj")
	if status != 1 || !strings.Contains(out, `"file": "alt/broken.tmj"`) {
		t.Errorf("status %d, report %s, want 1 and a diagnostic for alt/broken.tmj", status, out)
	}
}

// TestRepeatedReportsAreByteIdentical checks that two runs on the same files
// write the same bytes, clean or not.
func TestRepeatedReportsAreByteIdentical(t *testing.T) {
	broken := copyData(t)
	write(t, broken, gamelint.DefaultTuning, []byte(`{"player": {"width_px": 0}}`))
	write(t, broken, gamelint.DefaultMap, []byte(`{"type": "map"}`))
	for _, root := range []string{repoRoot, broken} {
		_, first, _ := runGamelint(t, "-root", root)
		_, second, _ := runGamelint(t, "-root", root)
		if first != second {
			t.Errorf("root %s: reports differ:\n%s\n%s", root, first, second)
		}
	}
	_, out, _ := runGamelint(t, "-root", broken)
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || len(r.Diagnostics) != 2 {
		t.Errorf("both files broken: report %s, want two diagnostics: %v", out, err)
	}
}

// TestCrossingFailureIsReported checks that gamelint exits 1 and reports
// REACH-001 when the spring's floor sinks below a jump, so the player can't
// climb back to the pipe and the return leg fails.
func TestCrossingFailureIsReported(t *testing.T) {
	var doc map[string]any
	b, err := os.ReadFile(filepath.Join(repoRoot, gamelint.DefaultMap))
	if err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(b, &doc); err != nil {
		t.Fatal(err)
	}
	w := int(doc["width"].(float64))
	for _, l := range doc["layers"].([]any) {
		if l := l.(map[string]any); l["name"] == "terrain" {
			data := l["data"].([]any)
			// Clear columns 56 to 78 of rows 16 to 20: the support's right
			// column and three tiles of the spring's floor.
			for ty := 16; ty <= 20; ty++ {
				for tx := 56; tx <= 78; tx++ {
					data[ty*w+tx] = 0
				}
			}
		}
	}
	if b, err = json.Marshal(doc); err != nil {
		t.Fatal(err)
	}
	root := copyData(t)
	write(t, root, gamelint.DefaultMap, b)
	status, out, errOut := runGamelint(t, "-root", root)
	if status != 1 || errOut != "" {
		t.Errorf("status %d, stderr %q, want 1 and nothing", status, errOut)
	}
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK || len(r.Diagnostics) != 1 {
		t.Fatalf("report %s, want one diagnostic: %v", out, err)
	}
	d := r.Diagnostics[0]
	if d.Rule != gamelint.RuleReach || d.File != gamelint.DefaultMap ||
		!strings.HasPrefix(d.Location, "leg spring to yard, tick 1200, feet at (908, ") {
		t.Errorf("diagnostic %+v, want %s on the return leg with the last position", d, gamelint.RuleReach)
	}
}

// TestJumpTuningFixturesThroughCLI runs gamelint on the tuning fixtures in
// testdata. The consistent one, a jump speed that is a multiple of gravity,
// exits 0 with no diagnostic. The inconsistent one exits 1 with one
// tuning.jump-lands diagnostic that names both fields and a fix for either.
func TestJumpTuningFixturesThroughCLI(t *testing.T) {
	const (
		consistent   = "cmd/gamelint/testdata/jump-consistent.json"
		inconsistent = "cmd/gamelint/testdata/jump-inconsistent.json"
	)
	status, out, errOut := runGamelint(t, "-root", repoRoot, "-tuning", consistent)
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || status != 0 || errOut != "" || !r.OK || len(r.Diagnostics) != 0 {
		t.Errorf("%s: status %d, stderr %q, report %s, want 0, nothing, and an ok report: %v", consistent, status, errOut, out, err)
	}

	status, out, errOut = runGamelint(t, "-root", repoRoot, "-tuning", inconsistent)
	if status != 1 || errOut != "" {
		t.Errorf("%s: status %d, stderr %q, want 1 and nothing", inconsistent, status, errOut)
	}
	r = gamelint.Report{}
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK || len(r.Diagnostics) != 1 {
		t.Fatalf("%s: report %s, want one diagnostic: %v", inconsistent, out, err)
	}
	want := gamelint.Diagnostic{
		Rule:     gamelint.RuleTuningJump,
		File:     inconsistent,
		Location: "player.jump_speed, player.gravity",
		Reason:   "player.jump_speed 1761 is not a multiple of player.gravity 88 (it leaves 1 over), so a jump doesn't land on the tick it reaches the ground",
		Fix: "Set player.jump_speed to a multiple of player.gravity 88, such as 1760 or 1848, " +
			"or set player.gravity to a whole number that divides player.jump_speed 1761, such as 3 or 587.",
	}
	if got := r.Diagnostics[0]; got != want {
		t.Errorf("%s: diagnostic is\n%+v\nwant\n%+v", inconsistent, got, want)
	}
}

// TestSpawnPlacementThroughCLI covers the spawn placement check through the
// CLI. On the shipped map the player's body at the spawn is clear, so
// map.spawn-room passes. The fixture in testdata is the shipped map with one
// solid tile at head height beside the spawn: gamelint exits 1 with one
// map.spawn-room diagnostic that names the spawn and the offending tile.
func TestSpawnPlacementThroughCLI(t *testing.T) {
	status, out, errOut := runGamelint(t, "-root", repoRoot, "-map", gamelint.DefaultMap)
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || status != 0 || errOut != "" || !r.OK {
		t.Fatalf("shipped map: status %d, stderr %q, report %s, want 0, nothing, and an ok report: %v", status, errOut, out, err)
	}
	for _, c := range r.Checks {
		if c.Rule == gamelint.RuleSpawnHasRoom && c.Status != gamelint.StatusPass {
			t.Errorf("shipped map: %s is %s, want pass", c.Rule, c.Status)
		}
	}

	const obstructed = "cmd/gamelint/testdata/spawn-obstructed.tmj"
	status, out, errOut = runGamelint(t, "-root", repoRoot, "-map", obstructed)
	if status != 1 || errOut != "" {
		t.Errorf("%s: status %d, stderr %q, want 1 and nothing", obstructed, status, errOut)
	}
	r = gamelint.Report{}
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK || len(r.Diagnostics) != 1 {
		t.Fatalf("%s: report %s, want one diagnostic: %v", obstructed, out, err)
	}
	want := gamelint.Diagnostic{
		Rule:     gamelint.RuleSpawnHasRoom,
		File:     obstructed,
		Location: "spawn at (136, 288), tile (9, 15)",
		Reason: "the player's 24x48-pixel body, standing at the spawn at (136, 288), covers (124, 240) to (148, 288) " +
			"and overlaps the solid tile (9, 15), which covers (144, 240) to (160, 256)",
		Fix: "In Tiled, clear the terrain at tile (9, 15) or move the spawn to where the 24x48-pixel body above it " +
			"is clear of tiles and the map's sides, or make the body smaller in data/tuning.json.",
	}
	if got := r.Diagnostics[0]; got != want {
		t.Errorf("%s: diagnostic is\n%+v\nwant\n%+v", obstructed, got, want)
	}
	for _, c := range r.Checks {
		if c.Rule == gamelint.RuleReach && (c.Status != gamelint.StatusSkip || len(c.SkippedBecause) != 1 || c.SkippedBecause[0] != gamelint.RuleSpawnHasRoom) {
			t.Errorf("%s: %s is %+v, want skipped because of %s", obstructed, c.Rule, c, gamelint.RuleSpawnHasRoom)
		}
	}
}

// TestCombatFixturesThroughCLI covers COMBAT-001's passing and failing
// fixtures through the CLI. combat-pass.tmj is the shipped map with the tough
// monster moved along the pipe: every check passes. combat-fail.tmj is the
// shipped map with a two-tile wall on each side of the tough monster: gamelint
// exits 1 with one combat.combat-001 diagnostic for each direction of the
// tough monster's damage, and the same bytes on every run.
func TestCombatFixturesThroughCLI(t *testing.T) {
	const (
		pass = "cmd/gamelint/testdata/combat-pass.tmj"
		fail = "cmd/gamelint/testdata/combat-fail.tmj"
	)
	status, out, errOut := runGamelint(t, "-root", repoRoot, "-map", pass)
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || status != 0 || errOut != "" || !r.OK || len(r.Diagnostics) != 0 {
		t.Errorf("%s: status %d, stderr %q, report %s, want 0, nothing, and an ok report: %v", pass, status, errOut, out, err)
	}

	status, out, errOut = runGamelint(t, "-root", repoRoot, "-map", fail)
	if status != 1 || errOut != "" {
		t.Errorf("%s: status %d, stderr %q, want 1 and nothing", fail, status, errOut)
	}
	if _, again, _ := runGamelint(t, "-root", repoRoot, "-map", fail); again != out {
		t.Errorf("%s: reports differ between runs:\n%s\n%s", fail, out, again)
	}
	r = gamelint.Report{}
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK {
		t.Fatalf("%s: report %s, want a failed report: %v", fail, out, err)
	}
	for _, c := range r.Checks {
		if want := map[bool]string{true: gamelint.StatusFail, false: gamelint.StatusPass}[c.Rule == gamelint.RuleCombat]; c.Status != want {
			t.Errorf("%s: %s is %s, want %s", fail, c.Rule, c.Status, want)
		}
	}
	const (
		fix = "In Tiled, move the tough monster at (720, 256) or clear the terrain beside it, " +
			"so the player can stand on its ground next to it with no wall between them."
		why = "the player has nowhere to stand on the tough monster's ground beside it, " +
			"within the attack's reach, with no terrain between them"
	)
	want := []gamelint.Diagnostic{{
		Rule:     gamelint.RuleCombat,
		File:     fail,
		Location: "tough monster 8 at (720, 256), player to monster",
		Reason:   "the level-0 basic attack doesn't damage the tough monster: " + why,
		Fix:      fix,
	}, {
		Rule:     gamelint.RuleCombat,
		File:     fail,
		Location: "tough monster 8 at (720, 256), monster to player",
		Reason:   "the tough monster's touch doesn't damage the player: " + why,
		Fix:      fix,
	}}
	if len(r.Diagnostics) != len(want) {
		t.Fatalf("%s: diagnostics %+v, want %d", fail, r.Diagnostics, len(want))
	}
	for i := range want {
		if r.Diagnostics[i] != want[i] {
			t.Errorf("%s: diagnostic %d is\n%+v\nwant\n%+v", fail, i, r.Diagnostics[i], want[i])
		}
	}
}

// TestProg001FixturesThroughCLI covers PROG-001's passing and failing
// fixtures through the CLI. prog-pass.json is the shipped tuning with level 1
// at 50 XP, five defeats of the yard's ordinary monsters: every check passes.
// prog-fail.tmj is the shipped map with the yard's three ordinary monsters
// moved to the spring: gamelint exits 1 with one progress.prog-001 diagnostic
// that names the yard, and the same bytes on every run.
func TestProg001FixturesThroughCLI(t *testing.T) {
	const (
		pass = "cmd/gamelint/testdata/prog-pass.json"
		fail = "cmd/gamelint/testdata/prog-fail.tmj"
	)
	status, out, errOut := runGamelint(t, "-root", repoRoot, "-tuning", pass)
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil || status != 0 || errOut != "" || !r.OK || len(r.Diagnostics) != 0 {
		t.Errorf("%s: status %d, stderr %q, report %s, want 0, nothing, and an ok report: %v", pass, status, errOut, out, err)
	}

	status, out, errOut = runGamelint(t, "-root", repoRoot, "-map", fail)
	if status != 1 || errOut != "" {
		t.Errorf("%s: status %d, stderr %q, want 1 and nothing", fail, status, errOut)
	}
	if _, again, _ := runGamelint(t, "-root", repoRoot, "-map", fail); again != out {
		t.Errorf("%s: reports differ between runs:\n%s\n%s", fail, out, again)
	}
	r = gamelint.Report{}
	if err := json.Unmarshal([]byte(out), &r); err != nil || r.OK {
		t.Fatalf("%s: report %s, want a failed report: %v", fail, out, err)
	}
	for _, c := range r.Checks {
		if want := map[bool]string{true: gamelint.StatusFail, false: gamelint.StatusPass}[c.Rule == gamelint.RuleProgress]; c.Status != want {
			t.Errorf("%s: %s is %s, want %s", fail, c.Rule, c.Status, want)
		}
	}
	want := []gamelint.Diagnostic{{
		Rule:     gamelint.RuleProgress,
		File:     fail,
		Location: "yard, ordinary monsters",
		Reason:   "training can't reach level 1: the yard, where the expedition starts, has no ordinary monster to train on",
		Fix:      `In Tiled, place a monster with kind "ordinary" and area "yard" on ground in the yard where the player can stand beside it.`,
	}}
	if len(r.Diagnostics) != 1 || r.Diagnostics[0] != want[0] {
		t.Errorf("%s: diagnostics are\n%+v\nwant\n%+v", fail, r.Diagnostics, want)
	}
}
