//go:build releasecheck

package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"testing"
)

// The same linker and verifier as the release, with a tiny fixture instead
// of three full game builds. The binaries are never run.
func TestCandidateFormats(t *testing.T) {
	dir := t.TempDir()
	src := filepath.Join(dir, "hello.go")
	if err := os.WriteFile(src, []byte("package main\nfunc main() {}\n"), 0600); err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		system, arch, flags string
	}{
		{"darwin", "arm64", ""},
		{"darwin", "amd64", ""},
		{"windows", "amd64", "-H=windowsgui"},
		{"windows", "amd64", ""},
	} {
		target := tc.system + "-" + tc.arch
		path := filepath.Join(dir, target)
		cmd := exec.Command("go", "build", "-trimpath", "-ldflags="+tc.flags, "-o", path, src)
		cmd.Env = append(os.Environ(), "CGO_ENABLED=0", "GOOS="+tc.system, "GOARCH="+tc.arch)
		if out, err := cmd.CombinedOutput(); err != nil {
			t.Fatalf("%s: %v: %s", target, err, out)
		}
		for _, want := range []string{"darwin-arm64", "darwin-amd64", "windows-amd64"} {
			valid := want == target && (tc.system != "windows" || tc.flags != "")
			if err := verify(want, path); (err == nil) != valid {
				t.Errorf("verify %s as %s, expected valid=%v, got %v", target, want, valid, err)
			}
		}
		if target == "darwin-arm64" {
			data, err := os.ReadFile(path)
			if err != nil {
				t.Fatal(err)
			}
			data[len(data)/2] ^= 1
			if err := os.WriteFile(path, data, 0600); err != nil {
				t.Fatal(err)
			}
			if verify(target, path) == nil {
				t.Error("accepted a changed signed page")
			}
		}
	}
}
