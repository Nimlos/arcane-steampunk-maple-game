// Command settingsqa replays the Settings review-checklist cases through the
// production packages, demonstrates the failing checks, samples performance and
// prints the commands for the existing scenarios. It opens no window. See
// docs/production/settings/qa-driver.md.
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"os"
	"sort"
	"strings"

	"arcanesteampunk/internal/settingsqa"
)

func main() {
	if len(os.Args) < 2 {
		usage()
	}
	cmd, args := os.Args[1], os.Args[2:]
	var err error
	var code int
	switch cmd {
	case "replay":
		code, err = replay(args)
	case "verify":
		code, err = verify(args)
	case "perf":
		code, err = perf(args)
	case "commands":
		fmt.Print(commands)
	default:
		usage()
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "settingsqa:", err)
		os.Exit(2)
	}
	os.Exit(code)
}

func usage() {
	fmt.Fprintln(os.Stderr, "usage: settingsqa replay|verify|perf|commands [flags]")
	os.Exit(2)
}

func flags(name string) (*flag.FlagSet, *string) {
	fs := flag.NewFlagSet(name, flag.ExitOnError)
	rev := fs.String("rev", "unknown", "source revision to key outputs by (git rev-parse HEAD)")
	return fs, rev
}

func replay(args []string) (int, error) {
	fs, rev := flags("replay")
	set := fs.String("set", "all", "functional, capture or all")
	out := fs.String("out", "", "write the JSON report here instead of stdout")
	fs.Parse(args)
	cases := settingsqa.All()
	switch *set {
	case "functional":
		cases = settingsqa.Functional()
	case "capture":
		cases = settingsqa.Capture()
	}
	r := settingsqa.Run(cases, settingsqa.Options{Rev: *rev})
	type row struct {
		Key         string
		Facts       map[string]string
		LayoutHash  string
		PreviewHash string
	}
	var rows []row
	for _, o := range r.Observations {
		rows = append(rows, row{o.Key.String(), o.Facts, o.LayoutHash, o.PreviewHash})
	}
	var fails []string
	for _, f := range r.Failures {
		fails = append(fails, f.String())
	}
	b, err := json.MarshalIndent(map[string]any{"rev": *rev, "digest": r.Digest(), "failures": fails, "observations": rows}, "", " ")
	if err != nil {
		return 2, err
	}
	if *out == "" {
		fmt.Println(string(b))
	} else if err := os.WriteFile(*out, append(b, '\n'), 0o644); err != nil {
		return 2, err
	}
	fmt.Fprintf(os.Stderr, "%d outputs, %d failures, digest %s\n", len(rows), len(fails), r.Digest())
	if len(fails) > 0 {
		return 1, nil
	}
	return 0, nil
}

// verify proves the driver is repeatable and that each defect is caught. It
// exits 0 only when the clean run passes twice with one digest and every
// injected defect fails.
func verify(args []string) (int, error) {
	fs, rev := flags("verify")
	fs.Parse(args)
	ok := true
	say := func(pass bool, format string, a ...any) {
		mark := "ok  "
		if !pass {
			mark, ok = "FAIL", false
		}
		fmt.Printf("%s %s\n", mark, fmt.Sprintf(format, a...))
	}
	o := settingsqa.Options{Rev: *rev}
	a, b := settingsqa.Run(settingsqa.All(), o), settingsqa.Run(settingsqa.All(), o)
	say(len(a.Failures) == 0, "clean replay: %d outputs, %d failures", len(a.Observations), len(a.Failures))
	say(a.Digest() == b.Digest(), "repeat run agrees: %s", a.Digest()[:16])
	for _, f := range []settingsqa.Fault{settingsqa.FaultWrongUndo, settingsqa.FaultHeldLeak} {
		o.Fault = f
		r := settingsqa.Run(settingsqa.Functional(), o)
		say(len(r.Failures) > 0, "defect %s fails %d checks", f, len(r.Failures))
	}
	fl, res, err := settingsqa.CheckWarning()
	if err != nil {
		return 2, err
	}
	say(len(fl) == 0, "warning layer unchanged: %d opaque pixels over %d renders", res.Danger, res.Renders)
	fmt.Printf("     %d translucent warning pixels may differ with the background (expected, not compared)\n", res.Background)
	fl, _, err = settingsqa.CheckWarningChanged()
	if err != nil {
		return 2, err
	}
	say(len(fl) > 0, "defect changed-warning fails %d checks", len(fl))
	fl, err = settingsqa.GripDefect()
	if err != nil {
		return 2, err
	}
	say(len(fl) > 0, "defect clipped-grip fails %d checks", len(fl))
	if !ok {
		return 1, nil
	}
	return 0, nil
}

func perf(args []string) (int, error) {
	fs, rev := flags("perf")
	ticks := fs.Int("ticks", 3600, "ticks per workload (3600 is 60 s of game time)")
	warm := fs.Int("warm", 600, "warm-up ticks per workload")
	opens := fs.Int("opens", 30, "open cycles for the retained-growth check")
	fs.Parse(args)
	r, err := settingsqa.Sample(settingsqa.PerfOptions{Rev: *rev, Ticks: *ticks, Warm: *warm, Opens: *opens})
	if err != nil {
		return 2, err
	}
	b, _ := json.MarshalIndent(r, "", " ")
	fmt.Println(string(b))
	var names []string
	for _, m := range r.Missing {
		names = append(names, m.Metric)
	}
	sort.Strings(names)
	fmt.Fprintf(os.Stderr, "UNAVAILABLE (not measured here): %s\n", strings.Join(names, "; "))
	return 0, nil
}

const commands = `# Settings QA commands. Run from the repository root, in this order.

# 1. Repository checks and the Settings driver (no window)
bash factory/checks.sh
go test ./internal/settingsqa ./internal/menu/... ./internal/uiparts/...
go run ./cmd/settingsqa verify -rev "$(git rev-parse HEAD)"
go run ./cmd/settingsqa replay -rev "$(git rev-parse HEAD)" -out "$TMPDIR/settingsqa-replay.json"

# 2. Existing menu scenarios and the #76 gameplay regression (headless host, needs xvfb-run)
work=$(mktemp -d)
(cd factory/capture && go build -o "$work/host" .)
go build -tags ebitenginevmguest -o "$work/game" ./cmd/game
for s in ui-menu-lists ui-menu-navigation ui-menu-sizes \
         controls-walk-jump melee-moving melee-defeat restart-combat-choice \
         hud-attack-ordinary hud-attack-tough hud-camera-limits hud-contact; do
  xvfb-run -a "$work/host" -env ARCANE_EXPEDITION=pump -scenario "scenarios/$s.json" -out "$work/out/$s" -sock "$work/s" -- "$work/game"
done
go test ./internal/replay/...

# 3. Performance sampling, same build and host for baseline and Settings
go run ./cmd/settingsqa perf -rev "$(git rev-parse HEAD)" > "$TMPDIR/settingsqa-perf.json"
# The JSON lists every metric it cannot measure under "Missing". Fill those from the game.
`
