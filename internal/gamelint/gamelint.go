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
	"strconv"
	"strings"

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
	// RuleCombat is COMBAT-001: the player and both monster kinds can deal
	// damage.
	RuleCombat = "combat.combat-001"
	// RuleProgress is PROG-001: training in the starting hunting ground
	// earns level 1 and unlocks either starting skill.
	RuleProgress = "progress.prog-001"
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
	{Rule: RuleCombat, Needs: []string{RuleTuningLoad, RuleMapLoad, RuleSpawnHasRoom}, Run: checkCombat},
	{Rule: RuleProgress, Needs: []string{RuleTuningLoad, RuleMapLoad, RuleSpawnHasRoom}, Run: checkProgress},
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
		"Edit the file to match data/README.md: every key under \"player\" and \"monsters\" is a whole number above 0, and no key is missing or unknown.")}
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

// JumpLocation is the location of a tuning.jump-lands diagnostic: both fields
// whose relationship it checks.
const JumpLocation = "player.jump_speed, player.gravity"

// checkJump checks the rule from data/README.md that player.jump_speed is a
// multiple of player.gravity, so a jump's upward speed falls to zero on a whole
// tick and the jump lands on the tick it reaches the ground. The diagnostic
// names both fields and hints at a value for either that fixes it.
func checkJump(in *Inputs) []Diagnostic {
	p := in.Tuning.Player
	j, g := p.JumpSpeed, p.Gravity
	if j%g == 0 {
		return nil
	}
	// jumpMultiples always gives at least one value, so the jump-speed clause
	// always has an example; the gravity clause is added when a divisor is near.
	fix := fmt.Sprintf("Set player.jump_speed to a multiple of player.gravity %d, such as %s", g, examples(jumpMultiples(j, g)))
	if s := examples(gravityDivisors(j, g)); s != "" {
		fix += fmt.Sprintf(", or set player.gravity to a whole number that divides player.jump_speed %d, such as %s", j, s)
	}
	fix += "."
	return []Diagnostic{{
		File:     in.Files.Tuning,
		Location: JumpLocation,
		Reason: fmt.Sprintf("player.jump_speed %d is not a multiple of player.gravity %d (it leaves %d over), "+
			"so a jump doesn't land on the tick it reaches the ground", j, g, j%g),
		Fix: fix,
	}}
}

// jumpMultiples returns the multiples of g nearest j, one below and one
// above, leaving out any that is 0 or doesn't fit in an int. It always returns
// at least one: when the lower multiple is 0, the upper is g, which fits.
func jumpMultiples(j, g int) []int {
	var out []int
	lower := j / g * g
	if lower > 0 {
		out = append(out, lower)
	}
	if lower <= math.MaxInt-g {
		out = append(out, lower+g)
	}
	return out
}

// divisorSpan is how far from gravity gravityDivisors looks, so a huge value
// can't make gamelint slow.
const divisorSpan = 1 << 16

// gravityDivisors returns the divisors of j nearest g, one below and one
// above, looking at most divisorSpan away. When g is above j, the nearest
// divisor is j itself and none lies above, so it returns j without a search.
func gravityDivisors(j, g int) []int {
	if g > j {
		return []int{j}
	}
	var out []int
	for d := g - 1; d >= 1 && g-d <= divisorSpan; d-- {
		if j%d == 0 {
			out = append(out, d)
			break
		}
	}
	if g < j {
		hi := j
		if j-g > divisorSpan {
			hi = g + divisorSpan
		}
		for d := g + 1; d <= hi; d++ {
			if j%d == 0 {
				out = append(out, d)
				break
			}
		}
	}
	return out
}

// examples writes vs as "a or b", "a", or "".
func examples(vs []int) string {
	var s []string
	for _, v := range vs {
		s = append(s, strconv.Itoa(v))
	}
	return strings.Join(s, " or ")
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
	// sim.New also builds every monster, so its body must fit the map too.
	for _, k := range []struct {
		name string
		m    tuning.Monster
	}{{"ordinary", in.Tuning.Monsters.Ordinary}, {"tough", in.Tuning.Monsters.Tough}} {
		if pw, ph := m.PixelW(), m.PixelH(); k.m.WidthPx > pw || k.m.HeightPx > ph {
			return []Diagnostic{{
				File:     in.Files.Map,
				Location: "monster markers",
				Reason:   fmt.Sprintf("the %s monster's %dx%d-pixel body is larger than the %dx%d-pixel map", k.name, k.m.WidthPx, k.m.HeightPx, pw, ph),
				Fix:      fmt.Sprintf("Make monsters.%s.width_px and height_px smaller than the map in %s, or make the map larger in Tiled.", k.name, in.Files.Tuning),
			}}
		}
	}
	// The body and the terrain are the simulation's own, so the check finds
	// exactly the overlaps the game's collisions would.
	w := sim.New(*in.Tuning, m)
	tx, ty, stuck := w.Overlap()
	if !stuck {
		return nil
	}
	l, t, r, b := w.Bounds()
	body := fmt.Sprintf("the player's %dx%d-pixel body, standing at the spawn at (%d, %d), covers (%s, %s) to (%s, %s)",
		p.WidthPx, p.HeightPx, s.X, s.Y, pixels(l), pixels(t), pixels(r), pixels(b))
	ts := m.TileSize
	tile := fmt.Sprintf("tile (%d, %d)", tx, ty)
	var reason, fix string
	switch {
	case tx < 0 || tx >= m.W:
		side := "left"
		if tx >= m.W {
			side = "right"
		}
		reason = fmt.Sprintf("%s and crosses the map's %s side, a wall, at %s, which covers (%d, %d) to (%d, %d)",
			body, side, tile, tx*ts, ty*ts, (tx+1)*ts, (ty+1)*ts)
		fix = fmt.Sprintf("Move the spawn in Tiled away from the map's %s side, so the %dx%d-pixel body above it fits inside the map and clear of tiles, or make the body narrower in %s.",
			side, p.WidthPx, p.HeightPx, in.Files.Tuning)
	default:
		reason = fmt.Sprintf("%s and overlaps the solid %s, which covers (%d, %d) to (%d, %d)",
			body, tile, tx*ts, ty*ts, (tx+1)*ts, (ty+1)*ts)
		fix = fmt.Sprintf("In Tiled, clear the terrain at %s or move the spawn to where the %dx%d-pixel body above it is clear of tiles and the map's sides, or make the body smaller in %s.",
			tile, p.WidthPx, p.HeightPx, in.Files.Tuning)
	}
	return []Diagnostic{{
		File:     in.Files.Map,
		Location: fmt.Sprintf("spawn at (%d, %d), %s", s.X, s.Y, tile),
		Reason:   reason,
		Fix:      fix,
	}}
}

// pixels writes a length in simulation units as pixels, with a fraction only
// when it has one, such as 124 or 123.5.
func pixels(u int) string {
	return strconv.FormatFloat(float64(u)/sim.Unit, 'f', -1, 64)
}

// checkReach is REACH-001. It walks the level-0 player, with the tuning as
// is, from the spawn in the yard across the pipe to the spring and back in
// one world, with ordinary commands and at most sim.LegTicks ticks a leg. The
// monsters roam and their touches hit and shove the player. Each leg must end
// standing in its area without a respawn, a defeat, or a teleport: a move
// farther than a walk, a shove, and falling allow.
func checkReach(in *Inputs) []Diagnostic {
	err := sim.New(*in.Tuning, in.Map).Cross(sim.ExpeditionLegs, sim.LegTicks)
	var le *sim.LegError
	if err == nil {
		return nil
	} else if !errors.As(err, &le) {
		return []Diagnostic{{File: in.Files.Map, Reason: err.Error(), Fix: "Report this as a bug in gamelint."}}
	}
	feet := le.Last.Feet()
	fix := fmt.Sprintf("Open the map in Tiled and clear the way near (%d, %d): a walking player must reach the %s, "+
		"climbing no step higher than a jump and falling off no edge of the map, or change the jump in %s.",
		feet.X, feet.Y, le.Leg.To, in.Files.Tuning)
	if le.Defeated {
		fix = fmt.Sprintf("A walking player must survive the monsters' touches on the way: in %s, lower "+
			"monsters.<kind>.contact_damage or raise player.max_hp or player.protection_ticks, or move the monsters "+
			"near (%d, %d) in Tiled.", in.Files.Tuning, feet.X, feet.Y)
	}
	return []Diagnostic{{
		File:     in.Files.Map,
		Location: fmt.Sprintf("leg %s, tick %d, feet at (%d, %d)", le.Leg, le.Tick, feet.X, feet.Y),
		Reason:   fmt.Sprintf("walking from the %s across the %s to the %s: %s", le.Leg.From, le.Leg.Via, le.Leg.To, le.Reason),
		Fix:      fix,
	}}
}

// checkCombat is COMBAT-001. In duels run by the game's own simulation, the
// level-0 player's basic attack must damage a monster of each kind, and a
// monster of each kind must damage the player by touch. It gives one
// diagnostic for each kind and direction that failed, in the order of
// level.MonsterKinds, player to monster before monster to player. Each names
// the monster's kind and the direction of the damage.
func checkCombat(in *Inputs) []Diagnostic {
	var ds []Diagnostic
	for _, e := range sim.CheckCombat(*in.Tuning, in.Map) {
		d := Diagnostic{File: in.Files.Map}
		what := fmt.Sprintf("the level-0 basic attack doesn't damage the %s monster", e.Kind)
		if e.Direction == sim.MonsterToPlayer {
			what = fmt.Sprintf("the %s monster's touch doesn't damage the player", e.Kind)
		}
		d.Reason = what + ": " + e.Reason
		if e.Tried > 1 {
			d.Reason += fmt.Sprintf(", and the map's other %d %s monsters failed too", e.Tried-1, e.Kind)
		}
		mk := e.Marker
		switch e.Cause {
		case sim.NoMonster:
			d.Location = fmt.Sprintf("%s monster, %s", e.Kind, e.Direction)
			d.Fix = fmt.Sprintf("In Tiled, place a monster with kind %q on ground where the player can stand beside it.", e.Kind)
		case sim.NoRoom:
			d.Location = fmt.Sprintf("%s monster %d at (%d, %d), %s", e.Kind, mk.ID, mk.At.X, mk.At.Y, e.Direction)
			d.Fix = fmt.Sprintf("In Tiled, move the %s monster at (%d, %d) or clear the terrain beside it, so the player "+
				"can stand on its ground next to it with no wall between them.", e.Kind, mk.At.X, mk.At.Y)
		default:
			d.Location = fmt.Sprintf("%s monster %d at (%d, %d), %s, tick %d", e.Kind, mk.ID, mk.At.X, mk.At.Y, e.Direction, e.Tick)
			d.Fix = fmt.Sprintf("Check attack.damage and attack.reach_px in %s, and report this as a bug in the game's attack.", in.Files.Tuning)
			if e.Direction == sim.MonsterToPlayer {
				d.Fix = fmt.Sprintf("Check monsters.%s.contact_damage in %s, and report this as a bug in the game's contact damage.", e.Kind, in.Files.Tuning)
			}
		}
		ds = append(ds, d)
	}
	return ds
}

// checkProgress is PROG-001. With the game's own Step and XP, a fresh
// expedition's level-0 player defeats the ordinary monsters in the yard, where
// it starts, with the basic attack until level 1; then, from copies of that
// level-1 state, chooses, learns, and uses each starting skill with the
// choice's commands. It gives the training's failure, or one diagnostic for
// each starting skill that is unavailable, in the choice's order.
func checkProgress(in *Inputs) []Diagnostic {
	var ds []Diagnostic
	for _, e := range sim.CheckProgression(*in.Tuning, in.Map) {
		ds = append(ds, progressDiagnostic(e, in.Files))
	}
	return ds
}

// progressDiagnostic is the PROG-001 diagnostic for e, in the files f.
func progressDiagnostic(e *sim.ProgressError, f Files) Diagnostic {
	mk := e.Marker
	d := Diagnostic{Rule: RuleProgress, File: f.Map}
	switch e.Cause {
	case sim.NotFresh:
		d.Location = "fresh expedition"
		d.Reason = "a fresh expedition doesn't start at level 0: " + e.Reason
		d.Fix = "Report this as a bug in the game's progression."
	case sim.NoTrainingMonster:
		d.Location = fmt.Sprintf("%s, ordinary monsters", sim.TrainingArea)
		d.Reason = "training can't reach level 1: " + e.Reason
		d.Fix = fmt.Sprintf("In Tiled, place a monster with kind %q and area %q on ground in the %s where the player can stand beside it.",
			"ordinary", sim.TrainingArea, sim.TrainingArea)
	case sim.NoTrainingDefeat:
		d.Location = fmt.Sprintf("ordinary monster %d at (%d, %d), defeat %d", mk.ID, mk.At.X, mk.At.Y, e.Defeats+1)
		if e.Tick > 0 {
			d.Location += fmt.Sprintf(", tick %d", e.Tick)
		}
		d.Reason = fmt.Sprintf("training can't reach level 1 from %d XP: %s", e.Progress.XP, e.Reason)
		d.Fix = fmt.Sprintf("In Tiled, give the %s an ordinary monster the player can stand beside, or check monsters.ordinary.hp and "+
			"contact_damage against attack.damage and player.max_hp in %s, so the basic attack defeats it.", sim.TrainingArea, f.Tuning)
	case sim.NoLevel1:
		d.File = f.Tuning
		d.Location = "progression.level_1_xp, monsters.ordinary.xp"
		d.Reason = "training can't reach level 1: " + e.Reason
		d.Fix = fmt.Sprintf("Lower progression.level_1_xp or raise monsters.ordinary.xp in %s, so level 1 takes at most %d defeats of ordinary monsters.",
			f.Tuning, sim.TrainingMaxDefeats)
	default:
		d.Location = fmt.Sprintf("skill choice, %s, tick %d", e.Skill, e.Tick)
		d.Reason = fmt.Sprintf("a level-1 player can't choose %s: %s", e.Skill, e.Reason)
		d.Fix = "Report this as a bug in the game's skill choice: both starting skills must be choosable at level 1."
	}
	return d
}
