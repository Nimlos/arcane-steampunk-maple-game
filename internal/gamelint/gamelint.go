// Package gamelint checks the game's data files without a display and reports
// every problem it finds as one stable JSON report.
//
// The checks run in the order of Checks. A check names the checks it needs;
// when one of them failed or was skipped, the check is skipped and the report
// says why. Every other check runs, so one run reports all independent
// failures.
package gamelint

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"math"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// The rule IDs, one per check.
const (
	RuleTuningLoad   = "tuning.load"
	RuleTuningJump   = "tuning.jump-lands"
	RuleMapLoad      = "map.load"
	RuleSpawnHasRoom = "map.spawn-room"
	// RuleReach is REACH-001: the expedition can be crossed both ways.
	RuleReach = "map.reach-001"
)

// The default files, relative to the repository root.
const (
	DefaultTuning = "data/tuning.json"
	DefaultMap    = "data/maps/box-expedition.tmj"
)

// The status of a check in a report.
const (
	StatusPass = "pass"
	StatusFail = "fail"
	StatusSkip = "skip"
)

// Files names the files to check, relative to the root of the file system.
type Files struct {
	Tuning string
	Map    string
}

// DefaultFiles are the files the game builds in.
var DefaultFiles = Files{Tuning: DefaultTuning, Map: DefaultMap}

// Inputs are the files and the data the load checks read from them. A check
// that needs a loaded value lists its load check in Needs, so it only runs
// when the value is set.
type Inputs struct {
	FS    fs.FS
	Files Files

	Tuning *tuning.Tuning
	Map    *level.Map
}

// Diagnostic is one problem in a file.
type Diagnostic struct {
	// Rule is the ID of the check that found the problem.
	Rule string `json:"rule"`
	// File is the file with the problem, relative to the repository root.
	File string `json:"file"`
	// Location is the place in the file, such as "line 2, column 5" or
	// "player.gravity", or "" when the problem is about the whole file.
	Location string `json:"location"`
	// Reason says what is wrong.
	Reason string `json:"reason"`
	// Fix says how to fix it.
	Fix string `json:"fix"`
}

// Check is one rule over the inputs.
type Check struct {
	// Rule is the check's ID.
	Rule string
	// Needs lists the rules of earlier checks that must pass first.
	Needs []string
	// Run returns the check's problems. A load check also fills in Inputs.
	Run func(in *Inputs) []Diagnostic
}

// Checks are every check, in the order they run.
var Checks = []Check{
	{Rule: RuleTuningLoad, Run: loadTuning},
	{Rule: RuleMapLoad, Run: loadMap},
	{Rule: RuleTuningJump, Needs: []string{RuleTuningLoad}, Run: checkJump},
	{Rule: RuleSpawnHasRoom, Needs: []string{RuleTuningLoad, RuleMapLoad}, Run: checkSpawnRoom},
	{Rule: RuleReach, Needs: []string{RuleTuningLoad, RuleMapLoad, RuleSpawnHasRoom}, Run: checkReach},
}

// CheckResult is how one check went.
type CheckResult struct {
	Rule   string `json:"rule"`
	Status string `json:"status"`
	// SkippedBecause lists the needed checks that failed or were skipped.
	SkippedBecause []string `json:"skipped_because,omitempty"`
}

// Report is the result of one run.
type Report struct {
	// OK reports whether every check passed.
	OK          bool          `json:"ok"`
	Checks      []CheckResult `json:"checks"`
	Diagnostics []Diagnostic  `json:"diagnostics"`
}

// Run runs checks, in order, on files in fsys.
func Run(fsys fs.FS, files Files, checks []Check) Report {
	in := &Inputs{FS: fsys, Files: files}
	r := Report{OK: true, Checks: []CheckResult{}, Diagnostics: []Diagnostic{}}
	status := map[string]string{}
	for _, c := range checks {
		res := CheckResult{Rule: c.Rule, Status: StatusPass}
		for _, need := range c.Needs {
			if status[need] != StatusPass {
				res.SkippedBecause = append(res.SkippedBecause, need)
			}
		}
		if len(res.SkippedBecause) > 0 {
			res.Status = StatusSkip
		} else if ds := c.Run(in); len(ds) > 0 {
			res.Status = StatusFail
			for _, d := range ds {
				d.Rule = c.Rule
				r.Diagnostics = append(r.Diagnostics, d)
			}
		}
		if res.Status != StatusPass {
			r.OK = false
		}
		status[c.Rule] = res.Status
		r.Checks = append(r.Checks, res)
	}
	return r
}

// Write writes r as indented JSON with a final newline. The same report always
// gives the same bytes.
func Write(w io.Writer, r Report) error {
	b, err := json.MarshalIndent(r, "", "  ")
	if err != nil {
		return err
	}
	_, err = w.Write(append(b, '\n'))
	return err
}

func loadTuning(in *Inputs) []Diagnostic {
	t, err := tuning.Load(in.FS, in.Files.Tuning)
	if err == nil {
		in.Tuning = &t
		return nil
	}
	d := Diagnostic{File: in.Files.Tuning, Reason: err.Error(), Fix: loadFix(err,
		"Edit the file to match data/README.md: every key under \"player\" is a whole number above 0, and no key is missing or unknown.")}
	var te *tuning.Error
	if errors.As(err, &te) {
		d.Location, d.Reason = te.Where, te.Err.Error()
	}
	return []Diagnostic{d}
}

func loadMap(in *Inputs) []Diagnostic {
	m, err := level.Load(in.FS, in.Files.Map)
	if err == nil {
		in.Map = m
		return nil
	}
	d := Diagnostic{File: in.Files.Map, Reason: err.Error(), Fix: loadFix(err,
		"Open the map in Tiled, fix the named layer or object, and save; data/README.md lists the map's rules.")}
	var le *level.Error
	if errors.As(err, &le) {
		d.Location, d.Reason = le.Where, le.Err.Error()
	}
	return []Diagnostic{d}
}

// loadFix is the fix for a file that failed to load with err. A missing file
// or bad JSON has its own fix; any other error gets fix, the file's own.
func loadFix(err error, fix string) string {
	var syntax *json.SyntaxError
	var typ *json.UnmarshalTypeError
	switch {
	case errors.Is(err, fs.ErrNotExist):
		return "Restore the file from git, or run gamelint with the flag that names its path."
	case errors.As(err, &syntax), errors.Is(err, io.ErrUnexpectedEOF):
		return "Fix the JSON syntax, such as a missing or extra comma, quote, or bracket."
	case errors.As(err, &typ):
		return "Give the field named in the reason the type it asks for."
	}
	return fix
}

// checkJump checks the rule from data/README.md that a jump lands on the tick
// it reaches the ground.
func checkJump(in *Inputs) []Diagnostic {
	p := in.Tuning.Player
	if p.JumpSpeed%p.Gravity == 0 {
		return nil
	}
	lower, upper := p.JumpSpeed/p.Gravity*p.Gravity, (p.JumpSpeed/p.Gravity+1)*p.Gravity
	return []Diagnostic{{
		File:     in.Files.Tuning,
		Location: "player.jump_speed",
		Reason:   fmt.Sprintf("is %d, not a multiple of player.gravity %d, so a jump doesn't land on the tick it reaches the ground", p.JumpSpeed, p.Gravity),
		Fix:      fmt.Sprintf("Set player.jump_speed to a multiple of player.gravity, such as %d or %d.", lower, upper),
	}}
}

// checkSpawnRoom checks that the player's body, standing at the spawn, is
// clear of the terrain and the map's side walls.
func checkSpawnRoom(in *Inputs) []Diagnostic {
	p, m, s := in.Tuning.Player, in.Map, in.Map.Spawn
	// The simulation counts lengths in units of 1/sim.Unit pixel. Check the
	// sizes before building the world, so a huge value in either file gives a
	// diagnostic and not an overflow, a crash, or a walk over every row of
	// the body. Compare by division, so nothing here overflows either.
	const limit = math.MaxInt32 / sim.Unit
	if m.TileSize > limit || m.W > limit/m.TileSize || m.H > limit/m.TileSize {
		return []Diagnostic{{
			File:     in.Files.Map,
			Location: "",
			Reason:   fmt.Sprintf("the map is %dx%d tiles of %d pixels, larger than the %d pixels a side the simulation can measure", m.W, m.H, m.TileSize, limit),
			Fix:      fmt.Sprintf("Make the map's tiles and its width and height in tiles smaller in Tiled, so each side is at most %d pixels.", limit),
		}}
	}
	if pw, ph := m.PixelW(), m.PixelH(); p.WidthPx > pw || p.HeightPx > ph {
		return []Diagnostic{{
			File:     in.Files.Map,
			Location: fmt.Sprintf("spawn at (%d, %d)", s.X, s.Y),
			Reason:   fmt.Sprintf("the player's %dx%d-pixel body is larger than the %dx%d-pixel map", p.WidthPx, p.HeightPx, pw, ph),
			Fix:      fmt.Sprintf("Make the body smaller than the map in %s, or make the map larger in Tiled.", in.Files.Tuning),
		}}
	}
	if !sim.New(*in.Tuning, m).Stuck() {
		return nil
	}
	return []Diagnostic{{
		File:     in.Files.Map,
		Location: fmt.Sprintf("spawn at (%d, %d)", s.X, s.Y),
		Reason:   fmt.Sprintf("the player's %dx%d-pixel body, standing at the spawn, overlaps solid terrain or the map's side", p.WidthPx, p.HeightPx),
		Fix:      fmt.Sprintf("Move the spawn in Tiled to where the %dx%d-pixel body above it is clear of tiles and the map's sides, or make the body smaller in %s.", p.WidthPx, p.HeightPx, in.Files.Tuning),
	}}
}

// checkReach is REACH-001. It walks the level-0 player, with the tuning as
// is, from the spawn in the yard across the pipe to the spring and back in
// one world, with ordinary commands and at most sim.LegTicks ticks a leg. Each
// leg must end standing in its area without a respawn or a teleport.
func checkReach(in *Inputs) []Diagnostic {
	err := sim.New(*in.Tuning, in.Map).Cross(sim.ExpeditionLegs, sim.LegTicks)
	var le *sim.LegError
	if err == nil {
		return nil
	} else if !errors.As(err, &le) {
		return []Diagnostic{{File: in.Files.Map, Reason: err.Error(), Fix: "Report this as a bug in gamelint."}}
	}
	feet := le.Last.Feet()
	return []Diagnostic{{
		File:     in.Files.Map,
		Location: fmt.Sprintf("leg %s, tick %d, feet at (%d, %d)", le.Leg, le.Tick, feet.X, feet.Y),
		Reason:   fmt.Sprintf("walking from the %s across the %s to the %s: %s", le.Leg.From, le.Leg.Via, le.Leg.To, le.Reason),
		Fix: fmt.Sprintf("Open the map in Tiled and clear the way near (%d, %d): a walking player must reach the %s, "+
			"climbing no step higher than a jump and falling off no edge of the map, or change the jump in %s.",
			feet.X, feet.Y, le.Leg.To, in.Files.Tuning),
	}}
}
