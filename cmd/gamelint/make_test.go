package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"arcanesteampunk/internal/gamelint"
)

// makeGamelint runs `make gamelint` in the repository root against the data in
// root, and returns its exit status, stdout, and stderr.
func makeGamelint(t *testing.T, root string) (status int, stdout, stderr string) {
	t.Helper()
	cmd := exec.Command("make", "-s", "-C", repoRoot, "gamelint", "GAMELINT_ROOT="+root)
	// A make that runs this test must not pass its flags on to this one.
	cmd.Env = append(os.Environ(), "MAKEFLAGS=", "MAKELEVEL=")
	var out, errOut bytes.Buffer
	cmd.Stdout, cmd.Stderr = &out, &errOut
	err := cmd.Run()
	var exit *exec.ExitError
	switch {
	case err == nil:
	case errors.As(err, &exit):
		status = exit.ExitCode()
	default:
		t.Fatalf("make gamelint: %v", err)
	}
	return status, out.String(), errOut.String()
}

// jsonReport parses make's stdout, which must be the gamelint report alone.
func jsonReport(t *testing.T, out string) gamelint.Report {
	t.Helper()
	var r gamelint.Report
	if err := json.Unmarshal([]byte(out), &r); err != nil {
		t.Fatalf("make stdout %q: %v", out, err)
	}
	return r
}

// TestMakeGamelintFailsOnBrokenRuleAndPassesAfterRestore checks the make path:
// `make gamelint` passes on the committed data, fails visibly with the JSON
// diagnostic on a temporary copy with a broken rule, and passes again once the
// copy is restored.
func TestMakeGamelintFailsOnBrokenRuleAndPassesAfterRestore(t *testing.T) {
	if _, err := exec.LookPath("make"); err != nil {
		t.Skip("make is not installed")
	}
	if testing.Short() {
		t.Skip("runs go run through make")
	}
	// Only the make subprocess reads the Makefile, so read it here too: that ties
	// go test's cached result to the file, and a changed Makefile reruns the test.
	if _, err := os.ReadFile(filepath.Join(repoRoot, "Makefile")); err != nil {
		t.Fatal(err)
	}

	status, out, errOut := makeGamelint(t, ".")
	if status != 0 || !jsonReport(t, out).OK {
		t.Fatalf("clean data: status %d, stdout %q, stderr %q, want 0 and an ok report", status, out, errOut)
	}

	root := copyData(t)
	clean, err := os.ReadFile(filepath.Join(repoRoot, gamelint.DefaultTuning))
	if err != nil {
		t.Fatal(err)
	}
	broken := regexp.MustCompile(`"gravity":\s*[0-9]+`).ReplaceAll(clean, []byte(`"gravity": 0`))
	if bytes.Equal(broken, clean) {
		t.Fatal(`the tuning file has no "gravity" value to break`)
	}
	write(t, root, gamelint.DefaultTuning, broken)
	status, out, errOut = makeGamelint(t, root)
	r := jsonReport(t, out)
	if status == 0 || r.OK || len(r.Diagnostics) != 1 ||
		r.Diagnostics[0].Rule != gamelint.RuleTuningLoad || r.Diagnostics[0].Location != "player.gravity" {
		t.Errorf("broken copy: status %d, report %+v, want a failure on player.gravity", status, r)
	}
	if !strings.Contains(errOut, "gamelint: failed") {
		t.Errorf("broken copy: stderr %q, want the failure named", errOut)
	}

	write(t, root, gamelint.DefaultTuning, clean)
	status, out, errOut = makeGamelint(t, root)
	if status != 0 || !jsonReport(t, out).OK {
		t.Errorf("restored copy: status %d, stdout %q, stderr %q, want 0 and an ok report", status, out, errOut)
	}
}
