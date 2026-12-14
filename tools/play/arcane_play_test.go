package play

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

const (
	rev1 = "1111111111111111111111111111111111111111"
	rev2 = "2222222222222222222222222222222222222222"
)

// fakeSSH stands in for "ssh -T <host> <command>". It logs each call, refuses
// the host "unreachable", and runs the command in the fake desktop's home folder.
// FAKE_TRANSFER=fail or corrupt breaks the download (the cat command).
const fakeSSH = `#!/bin/sh
[ "$1" = -T ] || { echo "fake ssh: want -T, got $1" >&2; exit 254; }
host=$2
shift 2
printf '%s\t%s\n' "$host" "$*" >>"$FAKE_LOG"
if [ "$host" = unreachable ]; then
	echo "ssh: Could not resolve hostname $host" >&2
	exit 255
fi
cd "$FAKE_HOME" || exit 254
case "$*" in
cat\ *)
	case ${FAKE_TRANSFER:-ok} in
	fail) printf 'partial'; echo "client_loop: send disconnect: Broken pipe" >&2; exit 255 ;;
	corrupt) sh -c "$*"; printf 'x'; exit 0 ;;
	esac
	;;
esac
exec sh -c "$*"
`

// fakeGo stands in for "go run ./cmd/macbuild -arch <arch>" on the desktop. It
// publishes FAKE_REV's folder with a "binary" that records its start in
// GAME_MARKER, or fails like macbuild when FAKE_BUILD=fail.
const fakeGo = `#!/bin/sh
[ "$1 $2 $3" = "run ./cmd/macbuild -arch" ] || { echo "fake go: unexpected $*" >&2; exit 3; }
[ -f go.mod ] || { echo "fake go: not in the checkout" >&2; exit 3; }
if [ "${FAKE_BUILD:-ok}" = fail ]; then
	echo "macbuild: FAILED at build (revision $FAKE_REV): cmd/game/main.go:1: syntax error" >&2
	exit 1
fi
d="$FAKE_OUT/$FAKE_REV"
mkdir -p "$d"
{
	echo '#!/bin/sh'
	echo "echo '$FAKE_REV $4' >>\"\$GAME_MARKER\""
} >"$d/game-darwin-$4"
echo "$d"
`

type desktop struct {
	t      *testing.T
	root   string
	bin    string // the fake ssh and go
	home   string // the desktop's home folder
	log    string // one line per ssh call
	marker string // one line per game start
	dir    string // ARCANE_PLAY_DIR
}

func newDesktop(t *testing.T) *desktop {
	t.Helper()
	root := t.TempDir()
	d := &desktop{
		t:      t,
		root:   root,
		bin:    filepath.Join(root, "bin"),
		home:   filepath.Join(root, "desktop"),
		log:    filepath.Join(root, "ssh.log"),
		marker: filepath.Join(root, "game.log"),
		dir:    filepath.Join(root, "mac", "play"),
	}
	repo := filepath.Join(d.home, "github", "arcane-steampunk-maple-game")
	must(t, os.MkdirAll(repo, 0o755))
	must(t, os.WriteFile(filepath.Join(repo, "go.mod"), []byte("module arcanesteampunk\n"), 0o644))
	must(t, os.MkdirAll(d.bin, 0o755))
	must(t, os.WriteFile(filepath.Join(d.bin, "ssh"), []byte(fakeSSH), 0o755))
	must(t, os.WriteFile(filepath.Join(d.bin, "go"), []byte(fakeGo), 0o755))
	return d
}

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}

type result struct {
	code   int
	stdout string
	stderr string
}

// run runs arcane_play with args. env adds or overrides variables; a value of
// "-" removes the variable.
func (d *desktop) run(env map[string]string, args ...string) result {
	d.t.Helper()
	script, err := filepath.Abs("arcane_play")
	must(d.t, err)
	vars := map[string]string{
		"PATH":             d.bin + string(os.PathListSeparator) + os.Getenv("PATH"),
		"HOME":             filepath.Join(d.root, "mac"),
		"FAKE_HOME":        d.home,
		"FAKE_LOG":         d.log,
		"FAKE_OUT":         filepath.Join(d.home, ".cache", "arcanesteampunk", "macos"),
		"FAKE_REV":         rev1,
		"GAME_MARKER":      d.marker,
		"ARCANE_PLAY_DIR":  d.dir,
		"ARCANE_PLAY_ARCH": "arm64",
	}
	for k, v := range env {
		if v == "-" {
			delete(vars, k)
		} else {
			vars[k] = v
		}
	}
	cmd := exec.Command("sh", append([]string{script}, args...)...)
	for k, v := range vars {
		cmd.Env = append(cmd.Env, k+"="+v)
	}
	var out, errb strings.Builder
	cmd.Stdout, cmd.Stderr = &out, &errb
	err = cmd.Run()
	code := 0
	if ee, ok := err.(*exec.ExitError); ok {
		code = ee.ExitCode()
	} else if err != nil {
		d.t.Fatal(err)
	}
	return result{code, out.String(), errb.String()}
}

func (d *desktop) read(path string) string {
	b, err := os.ReadFile(path)
	if os.IsNotExist(err) {
		return ""
	}
	must(d.t, err)
	return string(b)
}

func (d *desktop) sshCalls() []string {
	s := strings.TrimSpace(d.read(d.log))
	if s == "" {
		return nil
	}
	return strings.Split(s, "\n")
}

func (d *desktop) starts() []string {
	s := strings.TrimSpace(d.read(d.marker))
	if s == "" {
		return nil
	}
	return strings.Split(s, "\n")
}

func (d *desktop) downloads() int {
	n := 0
	for _, c := range d.sshCalls() {
		if strings.Contains(c, "\tcat ") {
			n++
		}
	}
	return n
}

func (d *desktop) installedFiles() []string {
	entries, err := os.ReadDir(filepath.Join(d.dir, "builds"))
	must(d.t, err)
	var names []string
	for _, e := range entries {
		names = append(names, e.Name())
	}
	return names
}

func (d *desktop) leftovers() []string {
	matches, err := filepath.Glob(filepath.Join(d.dir, "*.*"))
	must(d.t, err)
	return matches
}

func wantCode(t *testing.T, r result, code int) {
	t.Helper()
	if r.code != code {
		t.Fatalf("exit %d, want %d\nstdout: %s\nstderr: %s", r.code, code, r.stdout, r.stderr)
	}
}

// Criterion 2: select the Mac architecture, invoke the desktop build, transfer
// the binary, show its revision, and launch it locally.
func TestBuildsOnTheDesktopTransfersAndLaunchesTheLatestRevision(t *testing.T) {
	d := newDesktop(t)
	r := d.run(nil)
	wantCode(t, r, 0)

	calls := d.sshCalls()
	if len(calls) != 2 {
		t.Fatalf("ssh calls = %q, want a build and a download", calls)
	}
	build := calls[0]
	for _, want := range []string{"home\t", "cd 'github/arcane-steampunk-maple-game'", "go run ./cmd/macbuild -arch arm64"} {
		if !strings.Contains(build, want) {
			t.Errorf("build call %q lacks %q", build, want)
		}
	}
	if !strings.Contains(calls[1], rev1+"/game-darwin-arm64") {
		t.Errorf("download call %q doesn't fetch the built arm64 binary", calls[1])
	}
	if got := d.starts(); len(got) != 1 || got[0] != rev1+" arm64" {
		t.Errorf("game starts = %q, want one start of %s", got, rev1)
	}
	if !strings.Contains(r.stderr, "starting revision "+rev1+" (darwin/arm64)") {
		t.Errorf("stderr doesn't show the revision:\n%s", r.stderr)
	}
	if got := d.read(filepath.Join(d.dir, "current")); !strings.HasPrefix(got, rev1+" arm64 ") {
		t.Errorf("current = %q", got)
	}
	if l := d.leftovers(); len(l) != 0 {
		t.Errorf("temporary files left: %q", l)
	}
}

func TestBuildsTheSelectedArchitecture(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(map[string]string{"ARCANE_PLAY_ARCH": "amd64"}), 0)
	if c := d.sshCalls(); !strings.Contains(c[0], "-arch amd64") || !strings.Contains(c[1], "game-darwin-amd64") {
		t.Errorf("ssh calls = %q, want amd64", c)
	}
	if got := d.starts(); len(got) != 1 || got[0] != rev1+" amd64" {
		t.Errorf("game starts = %q", got)
	}
}

func TestDetectsTheMacArchitecture(t *testing.T) {
	cases := []struct{ machine, arm64, want string }{
		{"arm64", "", "arm64"},
		{"x86_64", "", "amd64"},
		{"x86_64", "0", "amd64"},
		{"x86_64", "1", "arm64"}, // a Rosetta shell on Apple silicon
	}
	for _, c := range cases {
		d := newDesktop(t)
		must(t, os.WriteFile(filepath.Join(d.bin, "uname"), []byte("#!/bin/sh\necho "+c.machine+"\n"), 0o755))
		sysctl := "#!/bin/sh\nexit 1\n"
		if c.arm64 != "" {
			sysctl = "#!/bin/sh\necho " + c.arm64 + "\n"
		}
		must(t, os.WriteFile(filepath.Join(d.bin, "sysctl"), []byte(sysctl), 0o755))
		r := d.run(map[string]string{"ARCANE_PLAY_ARCH": "-"}, "--arch")
		wantCode(t, r, 0)
		if got := strings.TrimSpace(r.stdout); got != c.want {
			t.Errorf("uname -m %s, hw.optional.arm64 %q: arch %q, want %q", c.machine, c.arm64, got, c.want)
		}
	}
}

func TestRefusesAnUnknownArchitecture(t *testing.T) {
	d := newDesktop(t)
	r := d.run(map[string]string{"ARCANE_PLAY_ARCH": "386"})
	wantCode(t, r, 1)
	if len(d.sshCalls()) != 0 || len(d.starts()) != 0 {
		t.Errorf("an unknown architecture reached the desktop or started the game")
	}
}

// Criterion 3: repeat launches.
func TestRepeatLaunchOfTheSameRevisionDownloadsNothing(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(nil), 0)
	r := d.run(nil)
	wantCode(t, r, 0)
	if n := d.downloads(); n != 1 {
		t.Errorf("downloads = %d over two runs of one revision, want 1", n)
	}
	if got := d.starts(); len(got) != 2 {
		t.Errorf("game starts = %q, want two", got)
	}
	if !strings.Contains(r.stderr, "already installed") {
		t.Errorf("stderr doesn't say the copy is reused:\n%s", r.stderr)
	}
}

func TestANewRevisionReplacesTheInstalledCopy(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(nil), 0)
	r := d.run(map[string]string{"FAKE_REV": rev2})
	wantCode(t, r, 0)
	if got := d.starts(); len(got) != 2 || got[1] != rev2+" arm64" {
		t.Errorf("game starts = %q, want rev2 second", got)
	}
	if got := d.installedFiles(); len(got) != 1 || got[0] != rev2+"-arm64" {
		t.Errorf("installed files = %q, want only the new revision", got)
	}
}

// Criterion 3: a failed build or transfer keeps the previous copy and starts
// nothing.
func TestFailuresKeepThePreviousCopyAndStartNothing(t *testing.T) {
	cases := []struct {
		name string
		env  map[string]string
		msg  string
	}{
		{"failed build", map[string]string{"FAKE_BUILD": "fail"}, "the build on home failed"},
		{"failed transfer", map[string]string{"FAKE_TRANSFER": "fail"}, "the download from home failed"},
		{"damaged transfer", map[string]string{"FAKE_TRANSFER": "corrupt"}, "the download is damaged"},
		{"unreachable desktop", map[string]string{"ARCANE_PLAY_HOST": "unreachable"}, "the build on unreachable failed"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			d := newDesktop(t)
			wantCode(t, d.run(nil, "--fetch-only"), 0)
			installed := filepath.Join(d.dir, "builds", rev1+"-arm64")
			before := d.read(installed)
			current := d.read(filepath.Join(d.dir, "current"))

			c.env["FAKE_REV"] = rev2
			r := d.run(c.env)
			wantCode(t, r, 1)
			if got := d.starts(); len(got) != 0 {
				t.Errorf("the game started after a failure: %q", got)
			}
			for _, want := range []string{"FAILED: " + c.msg, "revision " + rev1 + ", darwin/arm64) is unchanged", "arcane_play --last"} {
				if !strings.Contains(r.stderr, want) {
					t.Errorf("stderr lacks %q:\n%s", want, r.stderr)
				}
			}
			if strings.Contains(r.stderr, "starting revision") {
				t.Errorf("stderr says it started:\n%s", r.stderr)
			}
			if d.read(installed) != before || d.read(filepath.Join(d.dir, "current")) != current {
				t.Errorf("the installed copy changed")
			}
			if got := d.installedFiles(); len(got) != 1 {
				t.Errorf("installed files = %q", got)
			}
			if l := d.leftovers(); len(l) != 0 {
				t.Errorf("temporary files left: %q", l)
			}
		})
	}
}

func TestAFailedFirstRunInstallsAndStartsNothing(t *testing.T) {
	d := newDesktop(t)
	r := d.run(map[string]string{"FAKE_BUILD": "fail"})
	wantCode(t, r, 1)
	if len(d.starts()) != 0 || len(d.installedFiles()) != 0 {
		t.Errorf("a failed first run installed or started something")
	}
	if !strings.Contains(r.stderr, "no copy is installed yet") {
		t.Errorf("stderr:\n%s", r.stderr)
	}
}

func TestLastStartsTheInstalledCopyWithoutTheDesktop(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(nil, "--fetch-only"), 0)
	calls := len(d.sshCalls())
	r := d.run(map[string]string{"ARCANE_PLAY_HOST": "unreachable", "FAKE_REV": rev2}, "--last")
	wantCode(t, r, 0)
	if len(d.sshCalls()) != calls {
		t.Errorf("--last contacted the desktop")
	}
	if got := d.starts(); len(got) != 1 || got[0] != rev1+" arm64" {
		t.Errorf("game starts = %q", got)
	}
	if !strings.Contains(r.stderr, "starting revision "+rev1) {
		t.Errorf("stderr:\n%s", r.stderr)
	}
}

func TestLastWithNothingInstalledFails(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(nil, "--last"), 1)
}

func TestFetchOnlyPrintsTheBinaryAndStartsNothing(t *testing.T) {
	d := newDesktop(t)
	r := d.run(nil, "--fetch-only")
	wantCode(t, r, 0)
	want := filepath.Join(d.dir, "builds", rev1+"-arm64")
	if strings.TrimSpace(r.stdout) != want {
		t.Errorf("stdout = %q, want %q", r.stdout, want)
	}
	if len(d.starts()) != 0 {
		t.Errorf("--fetch-only started the game")
	}
	if fi, err := os.Stat(want); err != nil || fi.Mode()&0o111 == 0 {
		t.Errorf("the installed binary isn't executable: %v", err)
	}
}

func TestDefaultsToTheMacCacheFolderAndTheHomeHost(t *testing.T) {
	d := newDesktop(t)
	wantCode(t, d.run(map[string]string{"ARCANE_PLAY_DIR": "-"}, "--fetch-only"), 0)
	want := filepath.Join(d.root, "mac", "Library", "Caches", "arcanesteampunk", "play", "current")
	if _, err := os.Stat(want); err != nil {
		t.Errorf("no install in the default folder: %v", err)
	}
	if c := d.sshCalls(); !strings.HasPrefix(c[0], "home\t") {
		t.Errorf("default host: %q", c[0])
	}
}

func TestQuotesTheRemoteCheckoutPath(t *testing.T) {
	d := newDesktop(t)
	odd := filepath.Join(d.home, "my game's checkout")
	must(t, os.MkdirAll(odd, 0o755))
	must(t, os.WriteFile(filepath.Join(odd, "go.mod"), nil, 0o644))
	wantCode(t, d.run(map[string]string{"ARCANE_PLAY_REPO": "~/my game's checkout"}), 0)
	if len(d.starts()) != 1 {
		t.Errorf("the game didn't start")
	}
}

func TestScriptsAreExecutableAndParse(t *testing.T) {
	for _, f := range []string{"arcane_play", "smoke_test.sh"} {
		fi, err := os.Stat(f)
		must(t, err)
		if fi.Mode()&0o111 == 0 {
			t.Errorf("%s is not executable", f)
		}
		if out, err := exec.Command("sh", "-n", f).CombinedOutput(); err != nil {
			t.Errorf("sh -n %s: %v\n%s", f, err, out)
		}
	}
}
