// Package candidate verifies one combined Mac playtest candidate: a build folder
// published by internal/macbuild. It checks the binaries and their provenance
// against one full revision, and lists the regression groups that must be run
// against that same revision. It never starts the game.
package candidate

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"

	"arcanesteampunk/internal/macbuild"
)

var fullSHA = regexp.MustCompile(`^[0-9a-f]{40}$`)

// Check is one verification line.
type Check struct {
	Name   string
	OK     bool
	Detail string
}

// Report is the outcome of Verify.
type Report struct {
	Dir      string
	Revision string
	Checks   []Check
}

// OK reports whether every check passed.
func (r Report) OK() bool {
	for _, c := range r.Checks {
		if !c.OK {
			return false
		}
	}
	return len(r.Checks) > 0
}

func (r *Report) add(name string, err error, detail string) {
	c := Check{Name: name, OK: err == nil, Detail: detail}
	if err != nil {
		c.Detail = err.Error()
	}
	r.Checks = append(r.Checks, c)
}

// Git reads a file at a revision.
func Git(repo string, args ...string) ([]byte, error) {
	cmd := exec.Command("git", append([]string{"-C", repo}, args...)...)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	out, err := cmd.Output()
	if err != nil {
		return nil, fmt.Errorf("git %s: %v: %s", strings.Join(args, " "), err, strings.TrimSpace(stderr.String()))
	}
	return out, nil
}

// EmbeddedPaths are the repository paths, or folders, whose files the game
// embeds with go:embed. Each file must appear byte for byte in every binary.
var EmbeddedPaths = []string{
	"data/tuning.json",
	"data/maps/box-expedition.tmj",
	"data/routes/caelbridge",
	"internal/uiparts/brass-ui.png",
}

// Verify checks a published build folder against the repository at repo.
// It rejects a folder whose name, build.json and binaries do not name one
// revision, an unlisted or missing binary, a checksum mismatch, a binary of
// the wrong architecture or without the arm64 signature, and a binary that
// lacks a required embedded asset.
func Verify(dir, repo string) Report {
	r := Report{Dir: dir}
	info, err := macbuild.ReadInfo(dir)
	if err != nil {
		r.add("build.json", err, "")
		return r
	}
	r.Revision = info.Revision
	r.add("revision is a full SHA", okIf(fullSHA.MatchString(info.Revision), "revision %q is not 40 lowercase hex digits", info.Revision), info.Revision)
	if !r.OK() {
		return r
	}
	r.add("build source", okIf(info.Ref == "origin/main" && info.Package == macbuild.Package, "unexpected build source %q %q", info.Ref, info.Package), info.Ref+" "+info.Package)
	r.add("architecture count", okIf(len(info.Binaries) == len(macbuild.Arches), "want exactly one binary per architecture"), fmt.Sprint(len(info.Binaries)))
	r.add("folder name matches revision", okIf(filepath.Base(filepath.Clean(dir)) == info.Revision,
		"folder %q holds build.json for %s: mixed revisions", filepath.Base(dir), info.Revision), filepath.Base(dir))
	if out, err := Git(repo, "rev-parse", "--verify", info.Revision+"^{commit}"); err != nil {
		r.add("revision exists in the repository", err, "")
	} else {
		r.add("revision exists in the repository", okIf(strings.TrimSpace(string(out)) == info.Revision, "resolves to %s", strings.TrimSpace(string(out))), info.Revision)
	}

	listed := map[string]bool{}
	for _, a := range macbuild.Arches {
		var b *macbuild.Binary
		for i := range info.Binaries {
			if info.Binaries[i].Arch == a {
				b = &info.Binaries[i]
			}
		}
		if b == nil {
			r.add(a+" listed in build.json", fmt.Errorf("missing"), "")
			continue
		}

		r.add(a+" file name", okIf(b.File == macbuild.BinaryName(a), "file %q, want %q", b.File, macbuild.BinaryName(a)), b.File)
		if b.File != macbuild.BinaryName(a) {
			continue
		}
		listed[b.File] = true
		path := filepath.Join(dir, b.File)
		if st, err := os.Lstat(path); err != nil || !st.Mode().IsRegular() {
			r.add(a+" file", fmt.Errorf("expected a regular file at %s", path), "")
			continue
		}
		r.add(a+" Mach-O executable"+map[bool]string{true: " with ad-hoc signature"}[a == "arm64"], macbuild.Verify(path, a), "")
		sum, err := sha256File(path)
		if err == nil && sum != b.SHA256 {
			err = fmt.Errorf("sha256 %s, build.json says %s", sum, b.SHA256)
		}
		r.add(a+" SHA-256", err, sum)
		r.embedded(a, path, info.Revision, repo)
	}
	// Reject strays: any other game binary in the folder is a mixed revision.
	ents, _ := os.ReadDir(dir)
	for _, e := range ents {
		if strings.HasPrefix(e.Name(), "game-") && !listed[e.Name()] {
			r.add("unlisted binary "+e.Name(), fmt.Errorf("not in build.json"), "")
		}
	}
	r.notices(info.Revision, repo)
	return r
}

func (r *Report) embedded(arch, path, rev, repo string) {
	bin, err := os.ReadFile(path)
	if err != nil {
		r.add(arch+" embedded assets", err, "")
		return
	}
	var files []string
	for _, p := range EmbeddedPaths {
		out, err := Git(repo, "ls-tree", "-r", "--name-only", rev, "--", p)
		if err != nil {
			r.add(arch+" embedded assets", err, "")
			return
		}
		if len(out) == 0 {
			r.add(arch+" embedded assets", fmt.Errorf("missing source path %s", p), "")
			return
		}
		for _, f := range strings.Fields(string(out)) {
			files = append(files, f)
		}
	}
	if len(files) == 0 {
		r.add(arch+" embedded assets", fmt.Errorf("no embedded files found at %s", rev), "")
		return
	}
	var missing []string
	for _, f := range files {
		body, err := Git(repo, "show", rev+":"+f)
		if err != nil {
			missing = append(missing, f+" (unreadable)")
			continue
		}
		if !bytes.Contains(bin, body) {
			missing = append(missing, f)
		}
	}
	var err2 error
	if len(missing) > 0 {
		err2 = fmt.Errorf("not embedded: %s", strings.Join(missing, ", "))
	}
	r.add(arch+" embedded assets", err2, fmt.Sprintf("%d files byte-identical to %s", len(files), rev[:12]))
}

// notices lists each module the revision requires from go.mod. It does not
// check licence texts. The game bundles no NOTICE file of its own, so
// the report records the module list for the owner rather than inventing one.
func (r *Report) notices(rev, repo string) {
	mod, err := Git(repo, "show", rev+":go.mod")
	if err != nil {
		r.add("module notices", err, "")
		return
	}
	var mods []string
	for _, line := range strings.Split(string(mod), "\n") {
		f := strings.Fields(strings.TrimPrefix(strings.TrimSpace(line), "require "))
		if len(f) >= 2 && !strings.HasPrefix(line, "module") && !strings.HasPrefix(line, "go ") && strings.Contains(f[0], ".") {
			mods = append(mods, f[0]+"@"+f[1])
		}
	}
	r.add("module list from go.mod", okIf(len(mods) > 0, "no modules"), strings.Join(mods, " "))
}

func okIf(ok bool, format string, args ...any) error {
	if ok {
		return nil
	}
	return fmt.Errorf(format, args...)
}

func sha256File(p string) (string, error) {
	b, err := os.ReadFile(p)
	if err != nil {
		return "", err
	}
	s := sha256.Sum256(b)
	return hex.EncodeToString(s[:]), nil
}

// Markdown renders the report.
func (r Report) Markdown() string {
	var b strings.Builder
	fmt.Fprintf(&b, "## Build verification\n\n- Revision: `%s`\n- Folder: `%s`\n- Result: **%s**\n\n| Check | Result | Detail |\n|---|---|---|\n",
		r.Revision, r.Dir, map[bool]string{true: "PASS", false: "FAIL"}[r.OK()])
	for _, c := range r.Checks {
		fmt.Fprintf(&b, "| %s | %s | %s |\n", c.Name, map[bool]string{true: "pass", false: "FAIL"}[c.OK], strings.ReplaceAll(c.Detail, "|", "/"))
	}
	return b.String()
}
