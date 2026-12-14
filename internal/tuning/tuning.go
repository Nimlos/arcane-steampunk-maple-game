// Package tuning loads the box playtest's tuning values from JSON.
package tuning

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"

	"arcanesteampunk/data"
)

// Tuning is every tuning value the playable uses.
type Tuning struct {
	Player   Player   `json:"player"`
	Monsters Monsters `json:"monsters"`
}

// Player tunes the player's body, movement, health, and how a monster's touch
// moves them. Speeds are in sub-pixels per tick, where a pixel is 256
// sub-pixels, times are in ticks, and health is in hit points.
type Player struct {
	WidthPx   int `json:"width_px"`
	HeightPx  int `json:"height_px"`
	WalkSpeed int `json:"walk_speed"`
	JumpSpeed int `json:"jump_speed"`
	Gravity   int `json:"gravity"`
	// MaxHP is the player's full health, which they start with.
	MaxHP int `json:"max_hp"`
	// ProtectionTicks is how long a contact hit protects the player from
	// every monster's touch: a hit on tick T protects until tick T + this.
	ProtectionTicks int `json:"protection_ticks"`
	// KnockbackSpeed is how far a contact hit shoves the player sideways,
	// away from the monster, on each tick of the shove.
	KnockbackSpeed int `json:"knockback_speed"`
	// KnockbackTicks is how many ticks the shove lasts.
	KnockbackTicks int `json:"knockback_ticks"`
}

// Monsters tunes each kind of monster. The map's monster markers name their
// kind, and each kind has its own key here.
type Monsters struct {
	// Ordinary is the common monster of the yard and the spring.
	Ordinary Monster `json:"ordinary"`
	// Tough is the tough monster that roams the pipe.
	Tough Monster `json:"tough"`
}

// Monster tunes one kind of monster's body, roaming, and respawn. Speeds are
// in sub-pixels per tick and times in ticks.
type Monster struct {
	WidthPx   int `json:"width_px"`
	HeightPx  int `json:"height_px"`
	WalkSpeed int `json:"walk_speed"`
	// TurnPauseTicks is how long the monster stands at the end of its patrol
	// before it walks back.
	TurnPauseTicks int `json:"turn_pause_ticks"`
	// RespawnTicks is how long a removed monster stays away before it comes
	// back at its marker.
	RespawnTicks int `json:"respawn_ticks"`
	// ContactDamage is how many hit points the monster's touch costs the
	// player.
	ContactDamage int `json:"contact_damage"`
}

// Error is a tuning file that could not be read, parsed, or checked.
type Error struct {
	// File is the name of the tuning file.
	File string
	// Where is the place in the file, such as "line 2, column 5" or
	// "player.gravity", or "" when the error is about the whole file.
	Where string
	// Err is the reason, without the file or the place.
	Err error
}

func (e *Error) Error() string {
	if e.Where == "" {
		return e.File + ": " + e.Err.Error()
	}
	return e.File + ": " + e.Where + ": " + e.Err.Error()
}

func (e *Error) Unwrap() error { return e.Err }

// Default loads the tuning built into the game.
func Default() (Tuning, error) {
	return Load(data.FS, data.TuningFile)
}

// Load reads the tuning file name from fsys.
func Load(fsys fs.FS, name string) (Tuning, error) {
	b, err := fs.ReadFile(fsys, name)
	if err != nil {
		return Tuning{}, &Error{File: name, Err: err}
	}
	return Parse(name, b)
}

// LoadFile reads the tuning file at path on disk.
func LoadFile(path string) (Tuning, error) {
	b, err := os.ReadFile(path)
	if err != nil {
		return Tuning{}, &Error{File: path, Err: err}
	}
	return Parse(path, b)
}

// Parse decodes the tuning in b, read from the file name, and checks it. Every
// error is an *Error that names the file.
func Parse(name string, b []byte) (Tuning, error) {
	var t Tuning
	err := decode(b, &t)
	if err == nil {
		err = t.check()
	}
	if err != nil {
		e := &Error{File: name, Err: err}
		var l *located
		if errors.As(err, &l) {
			e.Where, e.Err = l.where, l.err
		}
		return Tuning{}, e
	}
	return t, nil
}

// located is an error at a place in the file.
type located struct {
	where string
	err   error
}

func (l *located) Error() string { return l.where + ": " + l.err.Error() }

func (l *located) Unwrap() error { return l.err }

func at(where string, err error) error { return &located{where: where, err: err} }

// decode decodes exactly one JSON value with no unknown keys. A syntax or type
// error says where in the file it is.
func decode(b []byte, v any) error {
	d := json.NewDecoder(bytes.NewReader(b))
	d.DisallowUnknownFields()
	err := d.Decode(v)
	if err == nil {
		if _, extra := d.Token(); extra != io.EOF {
			return errors.New("unexpected data after the JSON value")
		}
		return nil
	}
	var syntax *json.SyntaxError
	var typ *json.UnmarshalTypeError
	switch {
	case errors.As(err, &syntax):
		line, col := position(b, syntax.Offset)
		return at(fmt.Sprintf("line %d, column %d", line, col), err)
	case errors.As(err, &typ):
		line, col := position(b, typ.Offset)
		return at(fmt.Sprintf("line %d, column %d", line, col), err)
	case errors.Is(err, io.EOF):
		return errors.New("empty file")
	case errors.Is(err, io.ErrUnexpectedEOF):
		return errors.New("unexpected end of file")
	}
	return err
}

// position returns the 1-based line and column of the byte before offset, the
// last byte the decoder read.
func position(b []byte, offset int64) (line, col int) {
	n := int(min(max(offset, 1), int64(len(b))))
	before := b[:max(n-1, 0)]
	line = bytes.Count(before, []byte("\n")) + 1
	col = n - bytes.LastIndexByte(before, '\n') - 1
	return line, col
}

// check reports a value the game can't use. A missing key reads as zero, so it
// fails here too.
func (t Tuning) check() error {
	type field struct {
		key string
		v   int
	}
	p := t.Player
	fields := []field{
		{"player.width_px", p.WidthPx},
		{"player.height_px", p.HeightPx},
		{"player.walk_speed", p.WalkSpeed},
		{"player.jump_speed", p.JumpSpeed},
		{"player.gravity", p.Gravity},
		{"player.max_hp", p.MaxHP},
		{"player.protection_ticks", p.ProtectionTicks},
		{"player.knockback_speed", p.KnockbackSpeed},
		{"player.knockback_ticks", p.KnockbackTicks},
	}
	for _, k := range []struct {
		name string
		m    Monster
	}{
		{"ordinary", t.Monsters.Ordinary},
		{"tough", t.Monsters.Tough},
	} {
		prefix := "monsters." + k.name + "."
		fields = append(fields,
			field{prefix + "width_px", k.m.WidthPx},
			field{prefix + "height_px", k.m.HeightPx},
			field{prefix + "walk_speed", k.m.WalkSpeed},
			field{prefix + "turn_pause_ticks", k.m.TurnPauseTicks},
			field{prefix + "respawn_ticks", k.m.RespawnTicks},
			field{prefix + "contact_damage", k.m.ContactDamage},
		)
	}
	for _, f := range fields {
		if f.v <= 0 {
			return at(f.key, fmt.Errorf("is %d, want a whole number above 0", f.v))
		}
	}
	return nil
}
