// Package macbuild builds ./cmd/game for macOS from one exact git revision.
//
// A build fetches origin main, exports the commit it points at into a
// staging folder outside the source checkout, cross-compiles the game for each
// Darwin architecture, checks every binary's Mach-O header, and only then
// publishes the folder as <out>/<revision> and points <out>/latest at it. A
// build that fails anywhere publishes nothing: latest keeps pointing at the
// last good build, the staging folder is removed, and status.json records the
// failure. A run refused before its output folder has passed its checks writes
// no status.json at all, since it can't know the folder is safe to write to.
package macbuild

import (
	"archive/tar"
	"bytes"
	"context"
	"crypto/sha256"
	"debug/macho"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"
)

// Arches are the Darwin architectures a build can target.
var Arches = []string{"arm64", "amd64"}

// stepArgs is the step of a run refused for its arguments.
const stepArgs = "check arguments"

// Remote is the remote a build fetches.
const Remote = "origin"

// Package is the Go package a build compiles.
const Package = "./cmd/game"

// Config says what to build and where.
type Config struct {
	Repo   string   // a path inside the source checkout
	Branch string   // the branch to fetch from origin; empty means "main" (tests only)
	Out    string   // the output folder, outside the checkout
	Arches []string // the architectures to build, from Arches
	Go     string   // the go command; empty means "go"
	Log    io.Writer
	Now    func() time.Time
}

// Binary is one built and checked executable.
type Binary struct {
	Arch   string `json:"arch"`
	File   string `json:"file"`
	SHA256 string `json:"sha256"`
}

// Info is build.json, written next to the binaries.
type Info struct {
	Revision  string   `json:"revision"`
	Ref       string   `json:"ref"`
	Package   string   `json:"package"`
	GoVersion string   `json:"go_version"`
	BuiltAt   string   `json:"built_at"`
	Binaries  []Binary `json:"binaries"`
}

// Status is <out>/status.json: the outcome of the most recent build.
type Status struct {
	OK       bool   `json:"ok"`
	Revision string `json:"revision,omitempty"`
	Ref      string `json:"ref"`
	Dir      string `json:"dir,omitempty"`
	Error    string `json:"error,omitempty"`
	At       string `json:"at"`
}

// Result is what a successful build published.
type Result struct {
	Dir  string // <out>/<revision>
	Info Info
}

// StepError names the build step that failed.
type StepError struct {
	Step     string
	Revision string
	Err      error
}

func (e *StepError) Error() string {
	if e.Revision != "" {
		return fmt.Sprintf("%s (revision %s): %v", e.Step, e.Revision, e.Err)
	}
	return fmt.Sprintf("%s: %v", e.Step, e.Err)
}

func (e *StepError) Unwrap() error { return e.Err }

// Run builds, checks, and publishes. On failure it returns a *StepError and
// leaves every earlier published build, and latest, as they were.
func Run(ctx context.Context, cfg Config) (Result, error) {
	cfg = withDefaults(cfg)
	ref := Remote + "/" + cfg.Branch
	out, err := checkOut(ctx, cfg)
	if err != nil {
		// The output folder hasn't passed its checks, so nothing is written
		// to it: the error and the exit code are the whole report.
		return Result{}, err
	}
	res, rev, err := run(ctx, cfg, ref, out)
	st := Status{OK: err == nil, Revision: rev, Ref: ref, At: cfg.Now().UTC().Format(time.RFC3339)}
	if err != nil {
		st.Error = err.Error()
	} else {
		st.Dir = res.Dir
	}
	if werr := writeStatus(out, st); werr != nil && err == nil {
		err = &StepError{Step: "write status", Revision: rev, Err: werr}
	}
	return res, err
}

// checkOut finds the source checkout and returns the cleaned output folder
// once it is known to be absolute and outside both the checkout and, for a
// worktree, the main checkout.
func checkOut(ctx context.Context, cfg Config) (string, error) {
	fail := func(step string, err error) (string, error) {
		return "", &StepError{Step: step, Err: err}
	}
	if !filepath.IsAbs(cfg.Out) {
		return fail(stepArgs, fmt.Errorf("output folder %q is not an absolute path", cfg.Out))
	}
	out := filepath.Clean(cfg.Out)
	top, err := git(ctx, cfg.Repo, "rev-parse", "--show-toplevel")
	if err != nil {
		return fail("find checkout", err)
	}
	common, err := git(ctx, cfg.Repo, "rev-parse", "--path-format=absolute", "--git-common-dir")
	if err != nil {
		return fail("find checkout", err)
	}
	for _, root := range []string{top, filepath.Dir(common)} {
		if inside(out, root) {
			return fail(stepArgs, fmt.Errorf("output folder %s is inside the source checkout %s: choose a folder outside it", out, root))
		}
	}
	return out, nil
}

func withDefaults(cfg Config) Config {
	if cfg.Branch == "" {
		cfg.Branch = "main"
	}
	if len(cfg.Arches) == 0 {
		cfg.Arches = Arches
	}
	if cfg.Go == "" {
		cfg.Go = "go"
	}
	if cfg.Log == nil {
		cfg.Log = io.Discard
	}
	if cfg.Now == nil {
		cfg.Now = time.Now
	}
	if cfg.Repo == "" {
		cfg.Repo = "."
	}
	return cfg
}

// run builds and publishes, once the output folder has passed its checks.
func run(ctx context.Context, cfg Config, ref, out string) (Result, string, error) {
	fail := func(step, rev string, err error) (Result, string, error) {
		return Result{}, rev, &StepError{Step: step, Revision: rev, Err: err}
	}
	for _, a := range cfg.Arches {
		if !validArch(a) {
			return fail(stepArgs, "", fmt.Errorf("unknown architecture %q: use %s", a, strings.Join(Arches, " or ")))
		}
	}
	top, err := git(ctx, cfg.Repo, "rev-parse", "--show-toplevel")
	if err != nil {
		return fail("find checkout", "", err)
	}

	// Always fetch, so the build is of the latest main and never of a stale
	// origin/main left from an earlier fetch.
	fmt.Fprintf(cfg.Log, "macbuild: fetching %s %s\n", Remote, cfg.Branch)
	if _, err := git(ctx, top, "fetch", "--quiet", Remote,
		"+refs/heads/"+cfg.Branch+":refs/remotes/"+Remote+"/"+cfg.Branch); err != nil {
		return fail("fetch", "", err)
	}
	rev, err := git(ctx, top, "rev-parse", "--verify", "--end-of-options", ref+"^{commit}")
	if err != nil {
		return fail("resolve revision", "", fmt.Errorf("%s: %w", ref, err))
	}
	fmt.Fprintf(cfg.Log, "macbuild: building %s at %s\n", ref, rev)

	if err := os.MkdirAll(out, 0o755); err != nil {
		return fail("create output folder", rev, err)
	}
	staging, err := os.MkdirTemp(out, ".staging-")
	if err != nil {
		return fail("create staging folder", rev, err)
	}
	defer os.RemoveAll(staging)

	src := filepath.Join(staging, "src")
	if err := export(ctx, top, rev, src); err != nil {
		return fail("export source", rev, err)
	}
	goVersion, err := goEnv(ctx, cfg.Go, src, "GOVERSION")
	if err != nil {
		return fail("find Go toolchain", rev, err)
	}
	fmt.Fprintf(cfg.Log, "macbuild: toolchain %s\n", goVersion)

	bin := filepath.Join(staging, "bin")
	if err := os.Mkdir(bin, 0o755); err != nil {
		return fail("create staging folder", rev, err)
	}
	info := Info{Revision: rev, Ref: ref, Package: Package, GoVersion: goVersion,
		BuiltAt: cfg.Now().UTC().Format(time.RFC3339)}
	for _, arch := range cfg.Arches {
		name := BinaryName(arch)
		path := filepath.Join(bin, name)
		fmt.Fprintf(cfg.Log, "macbuild: go build darwin/%s -> %s\n", arch, name)
		if err := goBuild(ctx, cfg.Go, src, arch, path); err != nil {
			return fail("build darwin/"+arch, rev, err)
		}
		if err := Verify(path, arch); err != nil {
			return fail("verify darwin/"+arch, rev, err)
		}
		sum, err := fileSHA256(path)
		if err != nil {
			return fail("verify darwin/"+arch, rev, err)
		}
		info.Binaries = append(info.Binaries, Binary{Arch: arch, File: name, SHA256: sum})
	}
	if err := writeJSON(filepath.Join(bin, "build.json"), info); err != nil {
		return fail("write build.json", rev, err)
	}

	dir := filepath.Join(out, rev)
	if err := publish(bin, dir, out); err != nil {
		return fail("publish", rev, err)
	}
	fmt.Fprintf(cfg.Log, "macbuild: published %s\n", dir)
	return Result{Dir: dir, Info: info}, rev, nil
}

// BinaryName is the file name of the game built for arch.
func BinaryName(arch string) string { return "game-darwin-" + arch }

func validArch(a string) bool {
	for _, b := range Arches {
		if a == b {
			return true
		}
	}
	return false
}

// Verify checks that path is a macOS executable for arch. A darwin/arm64
// executable must also carry a code signature, or macOS refuses to start it.
func Verify(path, arch string) error {
	f, err := macho.Open(path)
	if err != nil {
		return fmt.Errorf("%s is not a Mach-O file: %w", filepath.Base(path), err)
	}
	defer f.Close()
	want := map[string]macho.Cpu{"arm64": macho.CpuArm64, "amd64": macho.CpuAmd64}[arch]
	if want == 0 {
		return fmt.Errorf("unknown architecture %q", arch)
	}
	if f.Cpu != want {
		return fmt.Errorf("%s is built for %v, want %v", filepath.Base(path), f.Cpu, want)
	}
	if f.Type != macho.TypeExec {
		return fmt.Errorf("%s is a Mach-O %v, not an executable", filepath.Base(path), f.Type)
	}
	if arch == "arm64" && !hasCodeSignature(f) {
		return fmt.Errorf("%s has no code signature", filepath.Base(path))
	}
	return nil
}

const lcCodeSignature = 0x1d

func hasCodeSignature(f *macho.File) bool {
	for _, l := range f.Loads {
		raw := l.Raw()
		if len(raw) >= 4 && f.ByteOrder.Uint32(raw) == lcCodeSignature {
			return true
		}
	}
	return false
}

// inside reports whether path is root or below it, after resolving the
// symlinks of the longest part of path that exists.
func inside(path, root string) bool {
	path, root = resolve(path), resolve(root)
	rel, err := filepath.Rel(root, path)
	return err == nil && rel != ".." && !strings.HasPrefix(rel, ".."+string(filepath.Separator))
}

func resolve(p string) string {
	p = filepath.Clean(p)
	var rest []string
	for {
		if r, err := filepath.EvalSymlinks(p); err == nil {
			return filepath.Join(append([]string{r}, rest...)...)
		}
		parent := filepath.Dir(p)
		if parent == p {
			return filepath.Join(append([]string{p}, rest...)...)
		}
		rest = append([]string{filepath.Base(p)}, rest...)
		p = parent
	}
}

func git(ctx context.Context, dir string, args ...string) (string, error) {
	cmd := exec.CommandContext(ctx, "git", append([]string{"-C", dir}, args...)...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	b, err := cmd.Output()
	if err != nil {
		return "", fmt.Errorf("git %s: %w: %s", strings.Join(args, " "), err, strings.TrimSpace(stderr.String()))
	}
	return strings.TrimSpace(string(b)), nil
}

// export writes the tree of commit rev into dir, so the build never reads the
// checkout's working files.
func export(ctx context.Context, repo, rev, dir string) error {
	cmd := exec.CommandContext(ctx, "git", "-C", repo, "archive", "--format=tar", rev)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	pipe, err := cmd.StdoutPipe()
	if err != nil {
		return err
	}
	if err := cmd.Start(); err != nil {
		return err
	}
	xerr := untar(pipe, dir)
	io.Copy(io.Discard, pipe)
	if err := cmd.Wait(); err != nil {
		return fmt.Errorf("git archive: %w: %s", err, strings.TrimSpace(stderr.String()))
	}
	return xerr
}

func untar(r io.Reader, dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tr := tar.NewReader(r)
	for {
		h, err := tr.Next()
		if err == io.EOF {
			return nil
		}
		if err != nil {
			return err
		}
		name := filepath.FromSlash(h.Name)
		if !filepath.IsLocal(name) {
			continue // never write outside dir
		}
		path := filepath.Join(dir, name)
		// Other entry types, such as the pax global header git archive
		// writes first, match no case and are skipped.
		switch h.Typeflag {
		case tar.TypeDir:
			if err := os.MkdirAll(path, 0o755); err != nil {
				return err
			}
		case tar.TypeReg:
			if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
				return err
			}
			f, err := os.OpenFile(path, os.O_CREATE|os.O_EXCL|os.O_WRONLY, os.FileMode(h.Mode)&0o755|0o600)
			if err != nil {
				return err
			}
			_, err = io.Copy(f, tr)
			if cerr := f.Close(); err == nil {
				err = cerr
			}
			if err != nil {
				return err
			}
		case tar.TypeSymlink:
			if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
				return err
			}
			if err := os.Symlink(h.Linkname, path); err != nil {
				return err
			}
		}
	}
}

func goEnv(ctx context.Context, goCmd, dir, name string) (string, error) {
	cmd := exec.CommandContext(ctx, goCmd, "env", name)
	cmd.Dir = dir
	b, err := cmd.CombinedOutput()
	if err != nil {
		return "", fmt.Errorf("%s env %s: %w: %s", goCmd, name, err, strings.TrimSpace(string(b)))
	}
	return strings.TrimSpace(string(b)), nil
}

func goBuild(ctx context.Context, goCmd, dir, arch, out string) error {
	cmd := exec.CommandContext(ctx, goCmd, "build", "-trimpath", "-buildvcs=false", "-o", out, Package)
	cmd.Dir = dir
	cmd.Env = append(os.Environ(), "GOOS=darwin", "GOARCH="+arch, "CGO_ENABLED=0")
	b, err := cmd.CombinedOutput()
	if err != nil {
		return fmt.Errorf("go build: %w\n%s", err, strings.TrimSpace(string(b)))
	}
	return nil
}

func fileSHA256(path string) (string, error) {
	f, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		return "", err
	}
	return hex.EncodeToString(h.Sum(nil)), nil
}

// publish moves the checked staging folder to dir, replacing an earlier build
// of the same revision, then points <out>/latest at it. If the move fails, the
// earlier build is put back, so latest never dangles.
func publish(staged, dir, out string) error {
	return publishWith(os.Rename, staged, dir, out)
}

func publishWith(rename func(from, to string) error, staged, dir, out string) error {
	old := ""
	if _, err := os.Lstat(dir); err == nil {
		old = dir + ".old"
		if err := os.RemoveAll(old); err != nil {
			return err
		}
		if err := rename(dir, old); err != nil {
			return err
		}
	}
	if err := rename(staged, dir); err != nil {
		if old != "" {
			if rerr := rename(old, dir); rerr != nil {
				return fmt.Errorf("%w; and restoring the earlier build from %s failed: %v", err, old, rerr)
			}
		}
		return err
	}
	if old != "" {
		os.RemoveAll(old)
	}
	tmp := filepath.Join(out, ".latest.tmp")
	os.Remove(tmp)
	if err := os.Symlink(filepath.Base(dir), tmp); err != nil {
		return err
	}
	return os.Rename(tmp, filepath.Join(out, "latest"))
}

func writeStatus(out string, st Status) error {
	if err := os.MkdirAll(out, 0o755); err != nil {
		return err
	}
	return writeJSON(filepath.Join(out, "status.json"), st)
}

// writeJSON writes v to path through a temporary file, so a reader never sees
// half a file.
func writeJSON(path string, v any) error {
	b, err := json.MarshalIndent(v, "", "  ")
	if err != nil {
		return err
	}
	tmp := path + ".tmp"
	if err := os.WriteFile(tmp, append(b, '\n'), 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, path)
}

// ReadInfo reads build.json from a published build folder.
func ReadInfo(dir string) (Info, error) {
	var info Info
	b, err := os.ReadFile(filepath.Join(dir, "build.json"))
	if err != nil {
		return info, err
	}
	if err := json.Unmarshal(b, &info); err != nil {
		return info, err
	}
	if info.Revision == "" {
		return info, errors.New("build.json has no revision")
	}
	return info, nil
}
