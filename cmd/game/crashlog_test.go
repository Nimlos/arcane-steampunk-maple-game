package main

import (
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"

	"arcanesteampunk/internal/playtest"
)

func TestCrashLog(t *testing.T) {
	// Use a real child process: log.Fatal bypasses defers and a panic on
	// another goroutine cannot be caught at the game entry point.
	if root := os.Getenv("ARCANE_TEST_CRASH_DIR"); root != "" {
		playtestBuild = "test-build"
		c := startCrashLog(root)
		if c == nil {
			t.Fatal("no crash log")
		}
		g := game{crash: c, session: &playtest.Session{}}
		g.recordArea()
		g.recordArea()
		g.session.Current = playtest.Arena
		g.recordArea()
		switch os.Getenv("ARCANE_TEST_EXIT") {
		case "fatal":
			log.Fatal("test startup failure")
		case "abrupt":
			os.Exit(23)
		case "panic":
			go func() { panic("test worker failure") }()
			select {}
		}
		c.cleanExit()
		return
	}

	root := t.TempDir()
	seen := map[string]string{}
	for _, tc := range []struct{ exit, want string }{
		{"fatal", "test startup failure"},
		{"panic", "panic: test worker failure"},
		{"abrupt", "Graphics "},
		{"clean", ""},
	} {
		cmd := exec.Command(os.Args[0], "-test.run=^TestCrashLog$")
		cmd.Env = append(os.Environ(), "ARCANE_TEST_CRASH_DIR="+root, "ARCANE_TEST_EXIT="+tc.exit)
		output, err := cmd.CombinedOutput()
		if (err != nil) != (tc.want != "") || (tc.exit != "abrupt" && !strings.Contains(string(output), tc.want)) {
			t.Fatalf("%s exit: %v\n%s", tc.exit, err, output)
		}
		dir := filepath.Join(root, "beyond-the-aetherline", "crashes")
		files, err := os.ReadDir(dir)
		if err != nil {
			t.Fatal(err)
		}
		wantCount := len(seen)
		if tc.want != "" {
			wantCount++
		}
		if len(files) != wantCount {
			t.Fatalf("%s exit left %d reports, want %d", tc.exit, len(files), wantCount)
		}
		for _, file := range files {
			data, err := os.ReadFile(filepath.Join(dir, file.Name()))
			if err != nil {
				t.Fatal(err)
			}
			report := string(data)
			if old, ok := seen[file.Name()]; ok {
				if report != old {
					t.Fatal("previous report changed on relaunch")
				}
				continue
			}
			for _, s := range []string{"test-build", runtime.GOOS + "/" + runtime.GOARCH, "Area pump", "Area arena", tc.want} {
				if strings.Count(report, s) != 1 {
					t.Fatalf("want one %q in %s", s, report)
				}
			}
			if tc.exit == "panic" && !strings.Contains(report, "crashlog_test.go:") {
				t.Fatalf("missing stack in %s", report)
			}
			seen[file.Name()] = report
		}
	}
}

func TestCrashLogFallback(t *testing.T) {
	root := t.TempDir()
	blocked := filepath.Join(root, "file")
	if err := os.WriteFile(blocked, nil, 0600); err != nil {
		t.Fatal(err)
	}
	if c := startCrashLog("", blocked); c != nil {
		c.cleanExit()
		t.Fatal("unexpected log without a writable directory")
	}
	c := startCrashLog(blocked, root)
	if c == nil {
		t.Fatal("missing fallback report")
	}
	c.cleanExit()
	if _, err := os.Stat(c.file.Name()); !os.IsNotExist(err) {
		t.Fatalf("clean exit did not remove fallback report: %v", err)
	}
}
