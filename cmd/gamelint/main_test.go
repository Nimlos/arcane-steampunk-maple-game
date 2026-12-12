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
