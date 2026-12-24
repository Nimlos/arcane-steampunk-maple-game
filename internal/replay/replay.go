// Package replay turns a capture scenario, a scenarios/<name>.json file, into
// the simulation commands the game builds from the same inputs, one per tick.
// Tests and checks replay a scenario through the simulation with it, so a
// route the capture shows is the route they check.
//
// It maps inputs the way cmd/game reads the devices: the arrow keys, the
// d-pad, and the left stick walk, Space and the gamepad's A button jump, J
// and the gamepad's X button (its left face button) attack, L and the
// gamepad's Y button (its top face button) use the learned skill, Enter and
// Start open the skill choice, Enter and A confirm it, Escape and B cancel
// it, R and Start hold to restart the expedition, and K removes the nearest
// monster on the tick after it goes down.
// Up on the keyboard, d-pad or left stick marks a travel request.
// Other inputs change no command.
package replay

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"strings"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/sim"
)

// stickDeadZone is how far the stick must tilt before the player walks, as in
// cmd/game.
const stickDeadZone = 0.3

// Script is a scenario's inputs as commands.
type Script struct {
	// Card and Criterion are the scenario's card and acceptance criterion.
	Card      int
	Criterion string
	// Commands has one command per tick the scenario advances, in order.
	Commands []sim.Command
	// Snapshots maps each snapshot's name to how many ticks ran before it:
	// the world after stepping Commands[:n] is the one the snapshot draws.
	Snapshots map[string]int
}

type scenario struct {
	Card      int               `json:"card"`
	Criterion string            `json:"criterion"`
	Screen    [2]int            `json:"screen"`
	Route     string            `json:"route"`
	Steps     []json.RawMessage `json:"steps"`
}

type step struct {
	Advance  *int    `json:"advance"`
	Press    *string `json:"press"`
	Release  *string `json:"release"`
	Snapshot *string `json:"snapshot"`
	Stick    *struct {
		Stick string  `json:"stick"`
		X     float64 `json:"x"`
		Y     float64 `json:"y"`
	} `json:"stick"`
}

// Load reads and parses the scenario file name in fsys.
func Load(fsys fs.FS, name string) (Script, error) {
	b, err := fs.ReadFile(fsys, name)
	if err != nil {
		return Script{}, err
	}
	s, err := Parse(b)
	if err != nil {
		return Script{}, fmt.Errorf("%s: %w", name, err)
	}
	return s, nil
}

// Parse parses a scenario and converts its steps to commands.
func Parse(b []byte) (Script, error) {
	var sc scenario
	d := json.NewDecoder(bytes.NewReader(b))
	d.DisallowUnknownFields()
	if err := d.Decode(&sc); err != nil {
		return Script{}, err
	}
	s := Script{Card: sc.Card, Criterion: sc.Criterion, Snapshots: map[string]int{}}
	held := map[string]bool{}
	var guard chord.Guard
	removeFresh := false
	var stickX, stickY float64
	for i, raw := range sc.Steps {
		var st step
		sd := json.NewDecoder(bytes.NewReader(raw))
		sd.DisallowUnknownFields()
		if err := sd.Decode(&st); err != nil {
			return Script{}, fmt.Errorf("step %d: %w", i+1, err)
		}
		switch {
		case st.Advance != nil:
			if *st.Advance < 1 {
				return Script{}, fmt.Errorf("step %d: advance %d, want at least 1", i+1, *st.Advance)
			}
			for range *st.Advance {
				s.Commands = append(s.Commands, command(held, stickX, stickY, removeFresh, &guard))
				removeFresh = false
			}
		case st.Press != nil:
			in := normalize(*st.Press)
			if !held[in] && in == "key:k" {
				removeFresh = true
			}
			held[in] = true
		case st.Release != nil:
			in := normalize(*st.Release)
			delete(held, in)
			if in == "key:k" {
				removeFresh = false
			}
		case st.Stick != nil:
			if st.Stick.Stick == "left" {
				stickX, stickY = st.Stick.X, st.Stick.Y
			}
		case st.Snapshot != nil:
			if _, dup := s.Snapshots[*st.Snapshot]; dup {
				return Script{}, fmt.Errorf("step %d: snapshot %q twice", i+1, *st.Snapshot)
			}
			s.Snapshots[*st.Snapshot] = len(s.Commands)
		default:
			return Script{}, fmt.Errorf("step %d: %w", i+1, errors.New("no known key"))
		}
	}
	return s, nil
}

// normalize lowercases a key's name, which scenarios match without case.
// Gamepad buttons keep theirs.
func normalize(in string) string {
	if strings.HasPrefix(in, "key:") {
		return strings.ToLower(in)
	}
	return in
}

// command builds one tick's command from the held inputs, as cmd/game does:
// a tilted stick wins over the arrow keys.
func command(held map[string]bool, stickX, stickY float64, removeFresh bool, guard *chord.Guard) sim.Command {
	c := sim.Command{
		Up:            held["key:arrowup"] || held["gamepad:Up"] || stickY <= -stickDeadZone,
		Jump:          held["key:space"] || held["gamepad:A"],
		Attack:        held["key:j"],
		Skill:         held["key:l"],
		Menu:          held["key:enter"] || held["gamepad:Start"],
		Confirm:       held["key:enter"] || held["gamepad:A"],
		Cancel:        held["key:escape"],
		Restart:       held["key:r"] || held["gamepad:Start"],
		RemoveNearest: removeFresh,
	}
	// The gamepad's face buttons and ZL and ZR go through the chord guard, as
	// cmd/game sends them: X swings, Y uses the skill and B cancels, unless
	// ZL or ZR is in play.
	var raw chord.Raw
	raw.ZL, raw.ZR = held["gamepad:LT"], held["gamepad:RT"]
	raw.Face[chord.Left], raw.Face[chord.Top], raw.Face[chord.Right] = held["gamepad:X"], held["gamepad:Y"], held["gamepad:B"]
	o := guard.Step(raw)
	c.Attack = c.Attack || o.Plain[chord.Left]
	c.Skill = c.Skill || o.Plain[chord.Top]
	c.Cancel = c.Cancel || o.Plain[chord.Right]
	c.ZL, c.ZR, c.Face = o.ZL, o.ZR, sim.Face(o.Chord)
	switch {
	case stickX <= -stickDeadZone:
		c.Move = -1
	case stickX >= stickDeadZone:
		c.Move = 1
	}
	if c.Move == 0 {
		if held["key:arrowleft"] || held["gamepad:Left"] {
			c.Move--
		}
		if held["key:arrowright"] || held["gamepad:Right"] {
			c.Move++
		}
		c.Move = max(-1, min(c.Move, 1))
	}
	return c
}
