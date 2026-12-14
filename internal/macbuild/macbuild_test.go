package macbuild

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

const goodMain = "package main\n\nfunc main() { println(\"game\") }\n"

// fixture is a bare "origin" repo with a main branch and a clone of it, the
// source checkout. pusher is a second clone that moves origin/main ahead.
type fixture struct {
	t        *testing.T
	origin   string
	checkout string
	pusher   string
}

func newFixture(t *testing.T) *fixture {
	t.Helper()
	if _, err := exec.LookPath("git"); err != nil {
		t.Skip("git not found")
	}
	root := t.TempDir()
	f := &fixture{t: t, origin: filepath.Join(root, "origin.git"),
		checkout: filepath.Join(root, "checkout"), pusher: filepath.Join(root, "pusher")}
	f.git(root, "init", "--quiet", "--bare", "--initial-branch=main", f.origin)
	f.git(root, "init", "--quiet", "--initial-branch=main", f.pusher)
	f.git(f.pusher, "remote", "add", "origin", f.origin)
	f.commit(map[string]string{
		"go.mod":           "module fake\n\ngo 1.27.0\n",
		"cmd/game/main.go": goodMain,
		"data/tuning.json": "{}\n",
		"docs/readme.md":   "fake\n",
	}, "first")
	f.git(root, "clone", "--quiet", f.origin, f.checkout)
	return f
}

func (f *fixture) git(dir string, args ...string) string {
	f.t.Helper()
	cmd := exec.Command("git", append([]string{"-C", dir,
		"-c", "user.name=test", "-c", "user.email=test@example.invalid",
		"-c", "commit.gpgsign=false"}, args...)...)
	b, err := cmd.CombinedOutput()
	if err != nil {
		f.t.Fatalf("git %v: %v\n%s", args, err, b)
	}
	return strings.TrimSpace(string(b))
}

// commit writes files in the pusher clone, commits, pushes to origin main, and
// returns the new revision.
func (f *fixture) commit(files map[string]string, msg string) string {
	f.t.Helper()
	for name, body := range files {
		p := filepath.Join(f.pusher, filepath.FromSlash(name))
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			f.t.Fatal(err)
		}
		if err := os.WriteFile(p, []byte(body), 0o644); err != nil {
			f.t.Fatal(err)
		}
		f.git(f.pusher, "add", name)
	}
	f.git(f.pusher, "commit", "--quiet", "-m", msg)
	f.git(f.pusher, "push", "--quiet", "origin", "main")
	return f.git(f.pusher, "rev-parse", "HEAD")
}

func (f *fixture) config(out string) Config {
	return Config{Repo: f.checkout, Out: out,
		Now: func() time.Time { return time.Date(2026, 12, 14, 12, 0, 0, 0, time.UTC) }}
}

func readStatus(t *testing.T, out string) Status {
	t.Helper()
	var st Status
	b, err := os.ReadFile(filepath.Join(out, "status.json"))
	if err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(b, &st); err != nil {
		t.Fatal(err)
	}
	return st
}

func noStaging(t *testing.T, out string) {
	t.Helper()
	entries, err := os.ReadDir(out)
	if err != nil {
		t.Fatal(err)
	}
	for _, e := range entries {
		if strings.HasPrefix(e.Name(), ".staging-") {
			t.Errorf("staging folder %s left behind", e.Name())
		}
	}
}

// Criterion 1: a repeatable command builds ./cmd/game for Darwin arm64 and
// amd64 with the project's Go toolchain, and checks each binary's architecture.
func TestBuildsDarwinArm64AndAmd64AndVerifiesArchitecture(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	res, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Info.Binaries) != 2 {
		t.Fatalf("binaries = %+v, want arm64 and amd64", res.Info.Binaries)
	}
	for i, arch := range []string{"arm64", "amd64"} {
		b := res.Info.Binaries[i]
		if b.Arch != arch || b.File != "game-darwin-"+arch || len(b.SHA256) != 64 {
			t.Errorf("binary %d = %+v", i, b)
		}
		path := filepath.Join(res.Dir, b.File)
		if err := Verify(path, arch); err != nil {
			t.Errorf("Verify(%s, %s) = %v", b.File, arch, err)
		}
		other := map[string]string{"arm64": "amd64", "amd64": "arm64"}[arch]
		if err := Verify(path, other); err == nil {
			t.Errorf("Verify(%s, %s) passed, want an architecture error", b.File, other)
		}
	}
	want, _ := goEnv(context.Background(), "go", f.checkout, "GOVERSION")
	if res.Info.GoVersion != want || !strings.HasPrefix(want, "go1.") {
		t.Errorf("go version = %q, want %q", res.Info.GoVersion, want)
	}
	if res.Info.Package != "./cmd/game" {
		t.Errorf("package = %q", res.Info.Package)
	}

	// Repeatable: a second run of the same revision publishes the same folder
	// with the same binaries.
	again, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}
	if again.Dir != res.Dir {
		t.Errorf("second build published %s, first %s", again.Dir, res.Dir)
	}
	for i := range again.Info.Binaries {
		if again.Info.Binaries[i].SHA256 != res.Info.Binaries[i].SHA256 {
			t.Errorf("%s differs between two builds of one revision", again.Info.Binaries[i].File)
		}
	}
	noStaging(t, out)
}

func TestBuildsOneSelectedArchitecture(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	cfg := f.config(out)
	cfg.Arches = []string{"amd64"}
	res, err := Run(context.Background(), cfg)
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Info.Binaries) != 1 || res.Info.Binaries[0].Arch != "amd64" {
		t.Fatalf("binaries = %+v, want amd64 only", res.Info.Binaries)
	}
	if _, err := os.Stat(filepath.Join(res.Dir, "game-darwin-arm64")); !os.IsNotExist(err) {
		t.Errorf("arm64 binary exists, err = %v", err)
	}
}

func TestRejectsUnknownArchitecture(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	good, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}
	cfg := f.config(out)
	cfg.Arches = []string{"386"}
	_, err = Run(context.Background(), cfg)
	if err == nil || !strings.Contains(err.Error(), `unknown architecture "386"`) {
		t.Fatalf("err = %v", err)
	}
	// The refusal replaces the earlier "ok": true, and latest stays.
	if st := readStatus(t, out); st.OK || st.Dir != "" || !strings.Contains(st.Error, `unknown architecture "386"`) {
		t.Errorf("status = %+v, want the refusal", st)
	}
	info, err := ReadInfo(filepath.Join(out, "latest"))
	if err != nil || info.Revision != good.Info.Revision {
		t.Errorf("latest = %+v, %v; want %s", info, err, good.Info.Revision)
	}
}

// A run that can't find the checkout can't tell whether the output folder is
// inside it, so it writes nothing there, not even status.json.
func TestWritesNoStatusWhenTheCheckoutIsNotFound(t *testing.T) {
	if _, err := exec.LookPath("git"); err != nil {
		t.Skip("git not found")
	}
	notRepo := t.TempDir()
	// The temp folder can sit inside another repository, such as the one the
	// tests run from. Stop git looking above notRepo so it finds no checkout.
	t.Setenv("GIT_CEILING_DIRECTORIES", filepath.Dir(notRepo))
	out := filepath.Join(t.TempDir(), "macos")
	_, err := Run(context.Background(), Config{Repo: notRepo, Out: out})
	var se *StepError
	if !errors.As(err, &se) || se.Step != "find checkout" {
		t.Fatalf("err = %v, want a find checkout failure", err)
	}
	if _, err := os.Stat(out); !os.IsNotExist(err) {
		t.Errorf("the refused run created the output folder: %v", err)
	}
}

func TestRejectsARelativeOutputFolder(t *testing.T) {
	f := newFixture(t)
	_, err := Run(context.Background(), f.config("build"))
	var se *StepError
	if !errors.As(err, &se) || se.Step != "check arguments" {
		t.Fatalf("err = %v, want a refusal", err)
	}
}

func TestVerifyRejectsAFileThatIsNotMachO(t *testing.T) {
	p := filepath.Join(t.TempDir(), "game-darwin-arm64")
	if err := os.WriteFile(p, []byte("#!/bin/sh\n"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := Verify(p, "arm64"); err == nil || !strings.Contains(err.Error(), "not a Mach-O") {
		t.Fatalf("Verify = %v", err)
	}
}

// Criterion 2: the build records the exact main revision it used, the one
// fetched from origin, and never the checkout's own HEAD or working files.
func TestRecordsTheFetchedMainRevision(t *testing.T) {
	f := newFixture(t)
	// origin/main moves ahead of the checkout, which is never pulled.
	rev := f.commit(map[string]string{"docs/readme.md": "newer\n"}, "second")
	if head := f.git(f.checkout, "rev-parse", "HEAD"); head == rev {
		t.Fatal("checkout is already at the new revision")
	}
	// A broken, uncommitted edit in the checkout must not reach the build.
	if err := os.WriteFile(filepath.Join(f.checkout, "cmd/game/main.go"), []byte("package main\nbroken"), 0o644); err != nil {
		t.Fatal(err)
	}
	out := filepath.Join(t.TempDir(), "macos")
	res, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}
	if res.Info.Revision != rev || res.Dir != filepath.Join(out, rev) {
		t.Errorf("revision = %s in %s, want %s", res.Info.Revision, res.Dir, rev)
	}
	if res.Info.Ref != "origin/main" {
		t.Errorf("ref = %q", res.Info.Ref)
	}
	info, err := ReadInfo(filepath.Join(out, "latest"))
	if err != nil {
		t.Fatal(err)
	}
	if info.Revision != rev {
		t.Errorf("latest/build.json revision = %s, want %s", info.Revision, rev)
	}
	if st := readStatus(t, out); !st.OK || st.Revision != rev || st.Dir != res.Dir {
		t.Errorf("status = %+v", st)
	}
	// The output holds binaries and build.json only, no source.
	entries, err := os.ReadDir(res.Dir)
	if err != nil {
		t.Fatal(err)
	}
	var names []string
	for _, e := range entries {
		names = append(names, e.Name())
	}
	if got := strings.Join(names, " "); got != "build.json game-darwin-amd64 game-darwin-arm64" {
		t.Errorf("published files = %s", got)
	}
}

// Criterion 2: build output stays outside the source checkout.
func TestRefusesAnOutputFolderInsideTheCheckout(t *testing.T) {
	f := newFixture(t)
	for _, out := range []string{
		filepath.Join(f.checkout, "build", "macos"),
		f.checkout,
	} {
		_, err := Run(context.Background(), f.config(out))
		var se *StepError
		if !errors.As(err, &se) || se.Step != "check arguments" || !strings.Contains(err.Error(), "inside the source checkout") {
			t.Errorf("Run(out=%s) = %v, want a refusal", out, err)
		}
	}
	if _, err := os.Stat(filepath.Join(f.checkout, "build")); !os.IsNotExist(err) {
		t.Errorf("the refused run wrote into the checkout: %v", err)
	}
	if st := f.git(f.checkout, "status", "--porcelain", "--ignored"); st != "" {
		t.Errorf("checkout changed:\n%s", st)
	}
}

func TestRefusesAnOutputFolderInsideTheMainCheckoutOfAWorktree(t *testing.T) {
	f := newFixture(t)
	wt := filepath.Join(t.TempDir(), "wt")
	f.git(f.checkout, "worktree", "add", "--quiet", "--detach", wt)
	cfg := f.config(filepath.Join(f.checkout, ".worktrees", "out"))
	cfg.Repo = wt
	if _, err := Run(context.Background(), cfg); err == nil || !strings.Contains(err.Error(), "inside the source checkout") {
		t.Fatalf("err = %v", err)
	}
}

// Criterion 3: a failed build says clearly what failed and for which revision,
// publishes nothing, and leaves latest at the last good build.
func TestFailedBuildReportsClearlyAndKeepsTheLastGoodBuild(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	good, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}

	bad := f.commit(map[string]string{"cmd/game/main.go": "package main\n\nfunc main() { undefinedCall() }\n"}, "broken")
	_, err = Run(context.Background(), f.config(out))
	var se *StepError
	if !errors.As(err, &se) {
		t.Fatalf("err = %v, want a *StepError", err)
	}
	if se.Step != "build darwin/arm64" || se.Revision != bad {
		t.Errorf("step = %q revision = %s, want build darwin/arm64 at %s", se.Step, se.Revision, bad)
	}
	if !strings.Contains(err.Error(), "undefined: undefinedCall") {
		t.Errorf("error lacks the compiler output: %v", err)
	}
	if _, err := os.Stat(filepath.Join(out, bad)); !os.IsNotExist(err) {
		t.Errorf("the failed revision was published: %v", err)
	}
	info, err := ReadInfo(filepath.Join(out, "latest"))
	if err != nil {
		t.Fatal(err)
	}
	if info.Revision != good.Info.Revision {
		t.Errorf("latest moved to %s, want the last good %s", info.Revision, good.Info.Revision)
	}
	st := readStatus(t, out)
	if st.OK || st.Revision != bad || st.Dir != "" || !strings.Contains(st.Error, "build darwin/arm64") {
		t.Errorf("status = %+v, want a failure for %s", st, bad)
	}
	noStaging(t, out)
}

func TestFailedFetchReportsClearly(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	cfg := f.config(out)
	cfg.Branch = "no-such-branch"
	_, err := Run(context.Background(), cfg)
	var se *StepError
	if !errors.As(err, &se) || se.Step != "fetch" {
		t.Fatalf("err = %v, want a fetch failure", err)
	}
	if st := readStatus(t, out); st.OK || !strings.Contains(st.Error, "fetch") {
		t.Errorf("status = %+v", st)
	}
	if _, err := os.Lstat(filepath.Join(out, "latest")); !os.IsNotExist(err) {
		t.Errorf("latest exists after a failed first build: %v", err)
	}
}

func TestReplacesAnEarlierBuildOfTheSameRevision(t *testing.T) {
	f := newFixture(t)
	out := filepath.Join(t.TempDir(), "macos")
	res, err := Run(context.Background(), f.config(out))
	if err != nil {
		t.Fatal(err)
	}
	stale := filepath.Join(res.Dir, "stale-file")
	if err := os.WriteFile(stale, nil, 0o644); err != nil {
		t.Fatal(err)
	}
	if _, err := Run(context.Background(), f.config(out)); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(stale); !os.IsNotExist(err) {
		t.Errorf("rebuild kept a file from the earlier folder: %v", err)
	}
	if _, err := os.Stat(res.Dir + ".old"); !os.IsNotExist(err) {
		t.Errorf("rebuild left the old folder: %v", err)
	}
}

// A rebuild whose final move fails puts the earlier build back, so latest
// still points at a complete build.
func TestFailedPublishRestoresTheEarlierBuild(t *testing.T) {
	out := t.TempDir()
	dir := filepath.Join(out, "rev")
	staged := filepath.Join(out, ".staging-x")
	for _, d := range []string{dir, staged} {
		if err := os.Mkdir(d, 0o755); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.WriteFile(filepath.Join(dir, "build.json"), []byte(`{"revision":"rev"}`), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink("rev", filepath.Join(out, "latest")); err != nil {
		t.Fatal(err)
	}
	boom := errors.New("rename failed")
	rename := func(from, to string) error {
		if from == staged {
			return boom
		}
		return os.Rename(from, to)
	}
	if err := publishWith(rename, staged, dir, out); !errors.Is(err, boom) {
		t.Fatalf("err = %v, want %v", err, boom)
	}
	info, err := ReadInfo(filepath.Join(out, "latest"))
	if err != nil || info.Revision != "rev" {
		t.Errorf("latest = %+v, %v; want the earlier build", info, err)
	}
	if _, err := os.Stat(dir + ".old"); !os.IsNotExist(err) {
		t.Errorf("the earlier build was left at .old: %v", err)
	}
}
