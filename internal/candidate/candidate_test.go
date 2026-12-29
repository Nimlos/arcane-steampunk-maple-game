package candidate

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"arcanesteampunk/internal/macbuild"
)

const tuning = `{"fake":"tuning-embedded-marker-2f9a"}` + "\n"

type fix struct {
	repo, rev, dir string
}

func run(t *testing.T, dir string, env []string, name string, args ...string) string {
	t.Helper()
	cmd := exec.Command(name, args...)
	cmd.Dir = dir
	cmd.Env = append(os.Environ(), env...)
	b, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("%s %v: %v\n%s", name, args, err, b)
	}
	return strings.TrimSpace(string(b))
}

// newFix commits a tiny game that embeds data/tuning.json, builds it for both
// Darwin architectures and lays the result out like macbuild does.
func newFix(t *testing.T) fix {
	t.Helper()
	if _, err := exec.LookPath("git"); err != nil {
		t.Skip("no git")
	}
	repo := t.TempDir()
	write := func(name, body string) {
		p := filepath.Join(repo, filepath.FromSlash(name))
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(p, []byte(body), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	write("go.mod", "module fake\n\ngo 1.27.0\n\nrequire github.com/hajimehoshi/ebiten/v2 v2.10.6\n")
	write("data/tuning.json", tuning)
	write("data/maps/box-expedition.tmj", "map-embedded-marker-71c3\n")
	write("data/routes/caelbridge/a.json", "route-embedded-marker-0b5d\n")
	write("internal/uiparts/brass-ui.png", "png-embedded-marker-9e11\n")
	write("cmd/game/main.go", `package main

import "embed"

//go:embed tuning.json map.tmj route.json brass.png
var fs embed.FS

func main() { _, _ = fs.ReadFile("tuning.json"); println("game") }
`)
	// Copy the embedded files next to main so go:embed can see them.
	for from, to := range map[string]string{"data/tuning.json": "tuning.json", "data/maps/box-expedition.tmj": "map.tmj",
		"data/routes/caelbridge/a.json": "route.json", "internal/uiparts/brass-ui.png": "brass.png"} {
		b, _ := os.ReadFile(filepath.Join(repo, from))
		write("cmd/game/"+to, string(b))
	}
	run(t, repo, nil, "git", "init", "-q", "-b", "main")
	run(t, repo, nil, "git", "add", ".")
	run(t, repo, nil, "git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false", "commit", "-q", "-m", "x")
	rev := run(t, repo, nil, "git", "rev-parse", "HEAD")
	dir := filepath.Join(t.TempDir(), rev)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		t.Fatal(err)
	}
	info := macbuild.Info{Revision: rev, Ref: "origin/main", Package: "./cmd/game"}
	for _, a := range macbuild.Arches {
		out := filepath.Join(dir, macbuild.BinaryName(a))
		run(t, repo, []string{"GOOS=darwin", "GOARCH=" + a, "CGO_ENABLED=0"}, "go", "build", "-trimpath", "-o", out, "./cmd/game")
		b, _ := os.ReadFile(out)
		s := sha256.Sum256(b)
		info.Binaries = append(info.Binaries, macbuild.Binary{Arch: a, File: macbuild.BinaryName(a), SHA256: hex.EncodeToString(s[:])})
	}
	writeInfo(t, dir, info)
	return fix{repo: repo, rev: rev, dir: dir}
}

func writeInfo(t *testing.T, dir string, info macbuild.Info) {
	t.Helper()
	b, _ := json.Marshal(info)
	if err := os.WriteFile(filepath.Join(dir, "build.json"), b, 0o644); err != nil {
		t.Fatal(err)
	}
}

func failing(r Report) []string {
	var f []string
	for _, c := range r.Checks {
		if !c.OK {
			f = append(f, c.Name+": "+c.Detail)
		}
	}
	return f
}

func TestVerifyAcceptsOneRevisionBuild(t *testing.T) {
	f := newFix(t)
	r := Verify(f.dir, f.repo)
	if !r.OK() {
		t.Fatalf("failed: %v", failing(r))
	}
	if r.Revision != f.rev || !strings.Contains(r.Markdown(), f.rev) {
		t.Errorf("report does not name the revision %s", f.rev)
	}
}

func TestVerifyRejectsMixedRevisionsAndTampering(t *testing.T) {
	f := newFix(t)
	// A folder that is not named for build.json's revision is mixed.
	moved := filepath.Join(filepath.Dir(f.dir), strings.Repeat("a", 40))
	if err := os.Rename(f.dir, moved); err != nil {
		t.Fatal(err)
	}
	if r := Verify(moved, f.repo); r.OK() {
		t.Error("a folder named for another revision passed")
	}
	if err := os.Rename(moved, f.dir); err != nil {
		t.Fatal(err)
	}
	// A stray binary that build.json does not list.
	stray := filepath.Join(f.dir, "game-darwin-arm64.old")
	os.WriteFile(stray, []byte("x"), 0o755)
	if r := Verify(f.dir, f.repo); r.OK() {
		t.Error("an unlisted binary passed")
	}
	os.Remove(stray)
	// A changed binary breaks the checksum.
	p := filepath.Join(f.dir, macbuild.BinaryName("amd64"))
	b, _ := os.ReadFile(p)
	os.WriteFile(p, append(b, 0), 0o755)
	r := Verify(f.dir, f.repo)
	if r.OK() || !strings.Contains(strings.Join(failing(r), "\n"), "SHA-256") {
		t.Errorf("tampered binary not caught: %v", failing(r))
	}
}

func TestVerifyRejectsWrongArchitectureAndMissingAsset(t *testing.T) {
	f := newFix(t)
	a, b := filepath.Join(f.dir, macbuild.BinaryName("arm64")), filepath.Join(f.dir, macbuild.BinaryName("amd64"))
	ab, _ := os.ReadFile(a)
	os.WriteFile(b, ab, 0o755) // amd64 slot now holds the arm64 build
	info, _ := macbuild.ReadInfo(f.dir)
	s := sha256.Sum256(ab)
	info.Binaries[1].SHA256 = hex.EncodeToString(s[:])
	writeInfo(t, f.dir, info)
	if r := Verify(f.dir, f.repo); r.OK() {
		t.Error("an arm64 binary named amd64 passed")
	}
	// A binary that lacks an embedded asset is rejected.
	f2 := newFix(t)
	p := filepath.Join(f2.dir, macbuild.BinaryName("amd64"))
	bin, _ := os.ReadFile(p)
	bin = []byte(strings.ReplaceAll(string(bin), "route-embedded-marker-0b5d", "route-embedded-marker-XXXX"))
	os.WriteFile(p, bin, 0o755)
	info2, _ := macbuild.ReadInfo(f2.dir)
	s2 := sha256.Sum256(bin)
	info2.Binaries[1].SHA256 = hex.EncodeToString(s2[:])
	writeInfo(t, f2.dir, info2)
	r := Verify(f2.dir, f2.repo)
	if r.OK() || !strings.Contains(strings.Join(failing(r), "\n"), "embedded assets: not embedded: data/routes/caelbridge/a.json") {
		t.Errorf("missing embedded asset not caught: %v", failing(r))
	}
}

func TestGroupsAreNamedAndNonEmpty(t *testing.T) {
	for _, g := range Groups {
		if g.Name == "" || g.Run == "" || len(g.Packages) == 0 {
			t.Errorf("incomplete group %+v", g)
		}
	}
}

func TestGroupRequiresEveryNamedTest(t *testing.T) {
	group := Group{Run: "TestFirst|TestSecond"}
	for _, second := range []string{"", "--- SKIP: TestSecond (0.00s)", "--- PASS: TestSecondExtra (0.00s)", "--- PASS: TestSecond (0.00s)"} {
		result := Result{OK: true, Output: "--- PASS: TestFirst (0.00s)\n" + second}
		checkGroup(group, &result)
		if result.OK != (second == "--- PASS: TestSecond (0.00s)") {
			t.Errorf("unexpected result for %q: %+v", second, result)
		}
	}
}

func TestRejectsInvalidBuildMetadata(t *testing.T) {
	f := newFix(t)
	info, err := macbuild.ReadInfo(f.dir)
	if err != nil {
		t.Fatal(err)
	}
	for _, change := range []func(*macbuild.Info){
		func(i *macbuild.Info) { i.Revision = "short" },
		func(i *macbuild.Info) { i.Ref = "feature" },
		func(i *macbuild.Info) { i.Binaries = append(i.Binaries, i.Binaries[0]) },
	} {
		bad := info
		change(&bad)
		writeInfo(t, f.dir, bad)
		if Verify(f.dir, f.repo).OK() {
			t.Fatalf("invalid build passed: %+v", bad)
		}
	}
}

func TestPreMergeProbesLeaveExistingFilesAlone(t *testing.T) {
	repo, dst := t.TempDir(), t.TempDir()
	run(t, repo, nil, "git", "init", "-q")
	for _, pkg := range []string{"menu", "combathud"} {
		for _, root := range []string{repo, dst} {
			dir := filepath.Join(root, "internal", pkg)
			if err := os.MkdirAll(dir, 0o755); err != nil {
				t.Fatal(err)
			}
			if root == dst && pkg == "combathud" {
				continue
			}
			if err := os.WriteFile(filepath.Join(dir, "candidate_test.go"), []byte(root), 0o644); err != nil {
				t.Fatal(err)
			}
		}
	}
	if err := addProbes(repo, dst); err != nil {
		t.Fatal(err)
	}
	for pkg, want := range map[string]string{"menu": dst, "combathud": repo} {
		got, err := os.ReadFile(filepath.Join(dst, "internal", pkg, "candidate_test.go"))
		if err != nil || string(got) != want {
			t.Errorf("%s probe = %q, want %q (%v)", pkg, got, want, err)
		}
	}
}
