package candidate

import (
	"context"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"

	"arcanesteampunk/internal/macbuild"
)

// Group is one acceptance area and the automated tests that cover it. Every
// group runs against the exported revision, never the working checkout.
type Group struct {
	Name     string
	Packages []string
	Run      string // a go test -run expression
}

// Each named test must pass. A lone dot runs a whole package.
var Groups = []Group{
	{"All eight Caelbridge areas, ferry and return", []string{"./cmd/game", "./internal/expedition", "./internal/sim"},
		`TestRoundTrip|TestNavigationFerry|TestFieldActionFerryDoor|TestFerryRoundTrip|TestCrossingReportsAFailedReturn|TestVoyagePause|TestContractReplay|TestSluiceContractReplay|TestOrchardContractReplay`},
	{"Skills, bindings, MP and low MP", []string{"./internal/sim", "./internal/playtest", "./cmd/game"},
		`TestSkillMPBoundary|TestChooseEachSkillWithTheSelectionCommands|TestBindingSurvivesAFallAndClearsOnRestart|TestBindRejectsUnlearnedAndInvalidChoices|TestEveryRoomRestartsAtFullMana|TestPadRejectsUnlearnedAndUnaffordableSkill|TestChordNeedsAFreshPressAfterModifierChangeMenuExitFocusLossAndReconnect`},
	{"Journal focus, menu round trips, rings and points", []string{"./internal/combathud", "./internal/sim", "./cmd/game"},
		`TestOpenEachNumberedObjectiveAndReturnToTheSameEntry|TestSpendCommitsOnceRejectsOverspendAndKeepsTheSkillPoint|TestLoanRingWithTwoStrengthAndThreeVitality|TestPadMenuOpenConfirmCancelDoesNotLeakIntoGameplay`},
	{"Pause, defeat, restart and reconnect", []string{"./internal/sim", "./internal/replay", "./internal/expedition", "./internal/combathud", "./cmd/game"},
		`TestLethalHitReturnsToTheSpawn|TestRestartHold59_60_61|TestDefeatCarriesSpentManaAndBindingToPlaza|TestReconnectAndHeldButtonRelease|TestPadNeutralReleaseReconnectAndFocusLoss`},
	{"Pumping station: evasion, Heavy Strike, Sweep and illustrated against grey-box", []string{"./internal/replay", "./internal/glasswater", "./cmd/game"},
		`TestRoutesLevel0EvadeHeavyStrikeAndSweep|TestRoutesSameOutcomeWithBothRenderers|TestSkillSweepSpringScenario|TestSpringRunOutsideComparison`},
	{"Warnings at 100%, 50% and 0% effects, HUD scales", []string{"./internal/combathud"},
		`TestEnemyWarningsRemainWithPlayerEffectsAtZero|TestEnemyWarningsHoldAtFullHalfAndZeroEffects|TestHUDReadableAtNativeAndIntegerScales|TestReviewScales`},
	{"Music loops and independent volume and mute", []string{"./internal/menu", "./cmd/game"},
		`TestSoundVolumeUsesAppliedSliders|TestMusicVolumeTracksAppliedSettings|TestMusicAndEffectsMuteAreIndependent|TestTripVolumes|TestStationSampleRate|TestSoundTravel|TestDisabledSound|TestFieldStream|TestAreaPlayback`},
	{"Mac packaging pipeline", []string{"./internal/macbuild"}, `.`},
}

// Bench is a benchmark package. Only CPU submission is measured here: the
// benchmarks run without a window or GPU, so whole-frame timing stays with
// the owner's hardware session.
var Bench = []string{"./internal/scenestudy", "./internal/glasswater", "./internal/travellerview"}

// Env is the test environment recorded with every result.
type Env struct {
	Revision string
	Go       string
	OS, Arch string
	CPUs     int
	At       time.Time
}

// Result is one command's outcome.
type Result struct {
	Name     string
	OK       bool
	Duration time.Duration
	Output   string
}

// A pre-merge candidate lacks the two test files delivered with this tool.
// Supply just those probes, never replacing files from the build revision.
func addProbes(repo, dir string) error {
	root, err := Git(repo, "rev-parse", "--show-toplevel")
	if err != nil {
		return err
	}
	for _, pkg := range []string{"combathud", "menu"} {
		name := filepath.Join("internal", pkg, "candidate_test.go")
		dst := filepath.Join(dir, name)
		if _, err := os.Stat(dst); err == nil {
			continue
		} else if !os.IsNotExist(err) {
			return err
		}
		b, err := os.ReadFile(filepath.Join(strings.TrimSpace(string(root)), name))
		if err != nil {
			return err
		}
		if err := os.WriteFile(dst, b, 0o644); err != nil {
			return err
		}
	}
	return nil
}

func checkGroup(g Group, r *Result) {
	if !r.OK {
		return
	}
	passed := map[string]bool{}
	for _, line := range strings.Split(r.Output, "\n") {
		if name, ok := strings.CutPrefix(line, "--- PASS: "); ok {
			test, _, _ := strings.Cut(name, " ")
			passed[test] = true
		}
	}
	for _, name := range strings.Split(g.Run, "|") {
		if !passed[name] && !(name == "." && len(passed) > 0) {
			r.OK = false
			r.Output += "\ncandidate: required test did not pass: " + name
		}
	}
}

// Regress exports the revision and runs every group, the full suite and the
// benchmarks there. A missing or skipped named test fails its group.
func Regress(ctx context.Context, repo, rev string, log io.Writer) (Env, []Result, error) {
	tmp, err := os.MkdirTemp("", "candidate-")
	if err != nil {
		return Env{}, nil, err
	}
	defer os.RemoveAll(tmp)
	if err := macbuild.Export(ctx, repo, rev, tmp); err != nil {
		return Env{}, nil, err
	}
	if err := addProbes(repo, tmp); err != nil {
		return Env{}, nil, err
	}
	env := Env{Revision: rev, OS: runtime.GOOS, Arch: runtime.GOARCH, CPUs: runtime.NumCPU(), At: time.Now().UTC()}
	if v, err := exec.CommandContext(ctx, "go", "version").Output(); err == nil {
		env.Go = strings.TrimSpace(string(v))
	}
	var res []Result
	run := func(name string, args ...string) {
		fmt.Fprintf(log, "candidate: %s\n", name)
		start := time.Now()
		cmd := exec.CommandContext(ctx, "go", args...)
		cmd.Dir = tmp
		cmd.Env = append(os.Environ(), "GOWORK=off")
		out, err := cmd.CombinedOutput()
		r := Result{Name: name, OK: err == nil, Duration: time.Since(start), Output: string(out)}
		res = append(res, r)
	}
	for _, g := range Groups {
		args := append([]string{"test", "-count=1", "-v", "-run", g.Run}, g.Packages...)
		run(g.Name, args...)
		checkGroup(g, &res[len(res)-1])
	}
	run("Full suite (go test ./...)", "test", "-count=1", "./...")
	run("Benchmarks, CPU only", append([]string{"test", "-run", "^$", "-bench", ".", "-benchmem", "-count=3"}, Bench...)...)
	run("Logic stays free of Ebitengine", "list", "-deps", "./internal/...")
	last := &res[len(res)-1]
	if last.OK && strings.Contains(last.Output, "hajimehoshi/ebiten") {
		last.OK = false
	}
	last.Output = fmt.Sprintf("%d lines of dependencies, ebiten present: %v", strings.Count(last.Output, "\n"), !last.OK)
	return env, res, nil
}

// Summary renders the regression results with every command's environment.
func Summary(env Env, res []Result) string {
	var b strings.Builder
	fmt.Fprintf(&b, "## Automated regression\n\n- Revision: `%s`\n- Go: %s on %s/%s, %d CPUs\n- Run at: %s\n- The benchmarks measure CPU work only. Display, GPU and device audio require hardware checks.\n\n| Group | Result | Seconds |\n|---|---|---|\n",
		env.Revision, env.Go, env.OS, env.Arch, env.CPUs, env.At.Format(time.RFC3339))
	for _, r := range res {
		fmt.Fprintf(&b, "| %s | %s | %.1f |\n", r.Name, map[bool]string{true: "pass", false: "FAIL"}[r.OK], r.Duration.Seconds())
	}
	for _, r := range res {
		if strings.HasPrefix(r.Name, "Benchmarks") {
			b.WriteString("\n### CPU submission and logic (ns/op, B/op, allocs/op)\n\n```text\n")
			for _, l := range strings.Split(r.Output, "\n") {
				if strings.HasPrefix(l, "Benchmark") || strings.HasPrefix(l, "goos") || strings.HasPrefix(l, "cpu") {
					b.WriteString(l + "\n")
				}
			}
			b.WriteString("```\n")
		}
	}
	for _, r := range res {
		if !r.OK {
			fmt.Fprintf(&b, "\n### Failure: %s\n\n```text\n%s\n```\n", r.Name, tail(r.Output, 4000))
		}
	}
	return b.String()
}

func tail(s string, n int) string {
	if len(s) > n {
		return s[len(s)-n:]
	}
	return s
}
