package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"regexp"
	"strings"

	"github.com/hajimehoshi/ebiten/v2"
)

// MaxTicks caps the total of a scenario's advance steps: one minute of game time at 60 ticks per
// second.
const MaxTicks = 3600

// maxScreenSide caps each side of the screen, so a scenario can't make the host allocate a huge image.
const maxScreenSide = 4096

// maxSnapshots caps a scenario's snapshot steps, so one scenario can't fill the disk with frames.
const maxSnapshots = 24

// Scenario is one scripted run of the guest, read from a scenarios/*.json file.
type Scenario struct {
	Route     string // Empty keeps the caller’s route (pump in the factory).
	Card      int
	Criterion string
	Screen    [2]int
	Steps     []Step
}

// Step is one action. Exactly one of its fields is set.
type Step struct {
	Advance  int
	Press    string
	Release  string
	Snapshot string
	Stick    *Stick
}

// Stick sets one analog stick of the gamepad. Stick is "left" or "right"; X and Y are in -1..1.
type Stick struct {
	Stick string  `json:"stick"`
	X     float64 `json:"x"`
	Y     float64 `json:"y"`
}

// rawScenario and rawStep are the JSON shapes. Pointers tell a missing field from a zero one.
type rawScenario struct {
	Route     json.RawMessage `json:"route"`
	Card      int             `json:"card"`
	Criterion string          `json:"criterion"`
	Screen    []int           `json:"screen"`
	Steps     []rawStep       `json:"steps"`
}

type rawStep struct {
	Advance  *int    `json:"advance"`
	Press    *string `json:"press"`
	Release  *string `json:"release"`
	Snapshot *string `json:"snapshot"`
	Stick    *Stick  `json:"stick"`
}

var snapshotName = regexp.MustCompile(`^[a-z0-9-]+$`)

// ParseScenario decodes and checks a scenario. Its errors are one line each, without a "scenario:"
// prefix; the host adds that.
func ParseScenario(data []byte) (Scenario, error) {
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.DisallowUnknownFields()
	var raw rawScenario
	if err := dec.Decode(&raw); err != nil {
		return Scenario{}, fmt.Errorf("invalid JSON: %v", err)
	}
	if _, err := dec.Token(); !errors.Is(err, io.EOF) {
		return Scenario{}, errors.New("invalid JSON: data after the scenario object")
	}

	if len(raw.Screen) != 2 || raw.Screen[0] < 1 || raw.Screen[1] < 1 ||
		raw.Screen[0] > maxScreenSide || raw.Screen[1] > maxScreenSide {
		return Scenario{}, fmt.Errorf("screen must be two integers from 1 to %d, got %v", maxScreenSide, raw.Screen)
	}
	s := Scenario{
		Card:      raw.Card,
		Criterion: raw.Criterion,
		Screen:    [2]int{raw.Screen[0], raw.Screen[1]},
		Steps:     make([]Step, 0, len(raw.Steps)),
	}

	// Explicit null, empty strings and arbitrary environment values are invalid.
	if raw.Route != nil {
		if err := json.Unmarshal(raw.Route, &s.Route); err != nil || (s.Route != "pump" && s.Route != "caelbridge") {
			return Scenario{}, errors.New("route must be pump or caelbridge")
		}
	}

	ticks := 0
	snapshots := map[string]bool{}
	for i, r := range raw.Steps {
		step, err := parseStep(r)
		if err != nil {
			return Scenario{}, fmt.Errorf("step %d: %v", i+1, err)
		}
		if step.Advance > 0 {
			// Each advance is at most MaxTicks here, so the sum can't overflow.
			if step.Advance > MaxTicks || ticks+step.Advance > MaxTicks {
				return Scenario{}, fmt.Errorf("step %d: the advance steps total more than %d ticks", i+1, MaxTicks)
			}
			ticks += step.Advance
		}
		if step.Snapshot != "" {
			if snapshots[step.Snapshot] {
				return Scenario{}, fmt.Errorf("step %d: duplicate snapshot %q", i+1, step.Snapshot)
			}
			if len(snapshots) == maxSnapshots {
				return Scenario{}, fmt.Errorf("step %d: more than %d snapshots", i+1, maxSnapshots)
			}
			snapshots[step.Snapshot] = true
		}
		s.Steps = append(s.Steps, step)
	}
	if len(snapshots) == 0 {
		return Scenario{}, errors.New("no snapshot step")
	}
	return s, nil
}

// parseStep checks one step on its own.
func parseStep(r rawStep) (Step, error) {
	n := 0
	for _, set := range []bool{r.Advance != nil, r.Press != nil, r.Release != nil, r.Snapshot != nil, r.Stick != nil} {
		if set {
			n++
		}
	}
	if n != 1 {
		return Step{}, fmt.Errorf("a step needs exactly one action (advance, press, release, stick or snapshot), got %d", n)
	}

	switch {
	case r.Advance != nil:
		if *r.Advance < 1 {
			return Step{}, fmt.Errorf("advance must be at least 1, got %d", *r.Advance)
		}
		return Step{Advance: *r.Advance}, nil
	case r.Press != nil:
		if _, err := parseInput(*r.Press); err != nil {
			return Step{}, err
		}
		return Step{Press: *r.Press}, nil
	case r.Release != nil:
		if _, err := parseInput(*r.Release); err != nil {
			return Step{}, err
		}
		return Step{Release: *r.Release}, nil
	case r.Snapshot != nil:
		if !snapshotName.MatchString(*r.Snapshot) {
			return Step{}, fmt.Errorf("snapshot name %q must match %s", *r.Snapshot, snapshotName)
		}
		return Step{Snapshot: *r.Snapshot}, nil
	default:
		st := *r.Stick
		if st.Stick != "left" && st.Stick != "right" {
			return Step{}, fmt.Errorf("stick must be \"left\" or \"right\", got %q", st.Stick)
		}
		if st.X < -1 || st.X > 1 || st.Y < -1 || st.Y > 1 {
			return Step{}, fmt.Errorf("stick x and y must be in -1..1, got %v, %v", st.X, st.Y)
		}
		return Step{Stick: &st}, nil
	}
}

// input is a parsed press or release target: a keyboard key, or a standard-layout gamepad button.
type input struct {
	key    ebiten.Key
	button ebiten.StandardGamepadButton
	isPad  bool
}

// gamepadButtons maps the scenario's gamepad button names to the standard layout.
var gamepadButtons = map[string]ebiten.StandardGamepadButton{
	"A":     ebiten.StandardGamepadButtonRightBottom,
	"B":     ebiten.StandardGamepadButtonRightRight,
	"X":     ebiten.StandardGamepadButtonRightLeft,
	"Y":     ebiten.StandardGamepadButtonRightTop,
	"LB":    ebiten.StandardGamepadButtonFrontTopLeft,
	"RB":    ebiten.StandardGamepadButtonFrontTopRight,
	"LT":    ebiten.StandardGamepadButtonFrontBottomLeft,
	"RT":    ebiten.StandardGamepadButtonFrontBottomRight,
	"Back":  ebiten.StandardGamepadButtonCenterLeft,
	"Start": ebiten.StandardGamepadButtonCenterRight,
	"Up":    ebiten.StandardGamepadButtonLeftTop,
	"Down":  ebiten.StandardGamepadButtonLeftBottom,
	"Left":  ebiten.StandardGamepadButtonLeftLeft,
	"Right": ebiten.StandardGamepadButtonLeftRight,
}

// parseInput reads "key:<name>" (an ebiten.Key name, matched without case, for example key:Space or
// key:ArrowRight) or "gamepad:<button>" (a name in gamepadButtons, matched exactly).
func parseInput(name string) (input, error) {
	if k, ok := strings.CutPrefix(name, "key:"); ok {
		var key ebiten.Key
		if err := key.UnmarshalText([]byte(k)); err != nil {
			return input{}, fmt.Errorf("unknown key %q", k)
		}
		return input{key: key}, nil
	}
	if b, ok := strings.CutPrefix(name, "gamepad:"); ok {
		button, ok := gamepadButtons[b]
		if !ok {
			return input{}, fmt.Errorf("unknown gamepad button %q (want A, B, X, Y, LB, RB, LT, RT, Back, Start, Up, Down, Left or Right)", b)
		}
		return input{button: button, isPad: true}, nil
	}
	return input{}, fmt.Errorf("unknown input %q (want key:<name> or gamepad:<button>)", name)
}
