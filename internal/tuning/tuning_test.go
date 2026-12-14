package tuning

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/fstest"
)

// monsters is a valid "monsters" key for the inline tuning files, so a test of
// the player's keys has a whole file.
const monsters = `"monsters": {
	"ordinary": {"width_px": 6, "height_px": 7, "walk_speed": 8, "turn_pause_ticks": 9, "respawn_ticks": 10},
	"tough": {"width_px": 11, "height_px": 12, "walk_speed": 13, "turn_pause_ticks": 14, "respawn_ticks": 15}}`

func TestPlayableLoadsTuningFromJSON(t *testing.T) {
	got, err := Default()
	if err != nil {
		t.Fatal(err)
	}
	want := Tuning{
		Player: Player{WidthPx: 24, HeightPx: 48, WalkSpeed: 512, JumpSpeed: 1760, Gravity: 88},
		Monsters: Monsters{
			Ordinary: Monster{WidthPx: 20, HeightPx: 16, WalkSpeed: 128, TurnPauseTicks: 30, RespawnTicks: 300},
			Tough:    Monster{WidthPx: 40, HeightPx: 32, WalkSpeed: 192, TurnPauseTicks: 45, RespawnTicks: 600},
		},
	}
	if got != want {
		t.Errorf("Default() = %+v, want %+v", got, want)
	}

	// The values come from the file, not from the code.
	fsys := fstest.MapFS{"t.json": {Data: []byte(`{"player": {
		"width_px": 1, "height_px": 2, "walk_speed": 3, "jump_speed": 4, "gravity": 5}, ` + monsters + `}`)}}
	got, err = Load(fsys, "t.json")
	if err != nil {
		t.Fatal(err)
	}
	if want := (Player{1, 2, 3, 4, 5}); got.Player != want {
		t.Errorf("Load() = %+v, want %+v", got.Player, want)
	}
	if want := (Monsters{Monster{6, 7, 8, 9, 10}, Monster{11, 12, 13, 14, 15}}); got.Monsters != want {
		t.Errorf("Load() = %+v, want %+v", got.Monsters, want)
	}
}

func TestLoadFileReadsFromDisk(t *testing.T) {
	path := filepath.Join(t.TempDir(), "tuning.json")
	if err := os.WriteFile(path, []byte(`{"player": {
		"width_px": 1, "height_px": 2, "walk_speed": 3, "jump_speed": 4, "gravity": 5}, `+monsters+`}`), 0o644); err != nil {
		t.Fatal(err)
	}
	got, err := LoadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	if want := (Player{1, 2, 3, 4, 5}); got.Player != want {
		t.Errorf("LoadFile() = %+v, want %+v", got.Player, want)
	}
}

func TestInvalidJSONErrorIdentifiesFile(t *testing.T) {
	const valid = `"width_px": 24, "height_px": 48, "walk_speed": 512, "jump_speed": 1760, "gravity": 88`
	tests := []struct {
		name, json string
		// want is a part of the message after the file name.
		want string
	}{
		{"syntax error", "{\n  \"player\": {" + valid + ",}\n}", "line 2, column"},
		{"truncated", `{"player": {` + valid, "unexpected end of file"},
		{"empty", "", "empty file"},
		{"wrong type", `{"player": {"width_px": "wide"}}`, "line 1, column"},
		{"unknown key", `{"player": {` + valid + `, "run_speed": 9}, ` + monsters + `}`, `unknown field "run_speed"`},
		{"missing key", `{"player": {"width_px": 24}, ` + monsters + `}`, "player.height_px: is 0"},
		{"negative", `{"player": {` + strings.Replace(valid, "88", "-1", 1) + `}, ` + monsters + `}`, "player.gravity: is -1"},
		{"trailing data", `{"player": {` + valid + `}, ` + monsters + `} {}`, "unexpected data"},
		{"missing monsters", `{"player": {` + valid + `}}`, "monsters.ordinary.width_px: is 0"},
		{"unknown monster kind", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"tough"`, `"boss"`, 1) + `}`, `unknown field "boss"`},
		{"renamed monster key", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"respawn_ticks": 15`, `"respawn": 15`, 1) + `}`, `unknown field "respawn"`},
		{"missing monster key", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "respawn_ticks": 15`, ``, 1) + `}`, "monsters.tough.respawn_ticks: is 0"},
		{"zero monster value", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"turn_pause_ticks": 14`, `"turn_pause_ticks": 0`, 1) + `}`, "monsters.tough.turn_pause_ticks: is 0"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			const file = "data/broken.json"
			_, err := Load(fstest.MapFS{file: {Data: []byte(tt.json)}}, file)
			if err == nil {
				t.Fatal("no error")
			}
			var te *Error
			if !errors.As(err, &te) || te.File != file {
				t.Fatalf("error %q does not name the file %s", err, file)
			}
			msg := err.Error()
			if !strings.HasPrefix(msg, file+": ") || !strings.Contains(msg, tt.want) {
				t.Errorf("error is %q, want %q, then a message with %q", msg, file+": ", tt.want)
			}
		})
	}
}

func TestMissingFileErrorIdentifiesFile(t *testing.T) {
	_, err := Load(fstest.MapFS{}, "nope.json")
	if err == nil || !strings.HasPrefix(err.Error(), "nope.json: ") || !errors.Is(err, fs.ErrNotExist) {
		t.Errorf("error is %v, want one that names nope.json and wraps fs.ErrNotExist", err)
	}
	_, err = LoadFile(filepath.Join(t.TempDir(), "gone.json"))
	if err == nil || !strings.Contains(err.Error(), "gone.json: ") {
		t.Errorf("error is %v, want one that names gone.json", err)
	}
}

// TestErrorsSayWhere checks that an error splits into the place in the file
// and the reason, so a tool can report them apart.
func TestErrorsSayWhere(t *testing.T) {
	const valid = `"width_px": 24, "height_px": 48, "walk_speed": 512, "jump_speed": 1760, "gravity": 88`
	tests := []struct {
		name, json, where, reason string
	}{
		{"syntax error", "{\n  \"player\": {,}\n}", "line 2, column 14", "invalid character"},
		{"bad value", `{"player": {` + strings.Replace(valid, "88", "0", 1) + `}, ` + monsters + `}`, "player.gravity", "is 0, want a whole number above 0"},
		{"bad monster value", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"respawn_ticks": 10`, `"respawn_ticks": -3`, 1) + `}`, "monsters.ordinary.respawn_ticks", "is -3, want a whole number above 0"},
		{"empty", "", "", "empty file"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := Parse("t.json", []byte(tt.json))
			var te *Error
			if !errors.As(err, &te) {
				t.Fatalf("got %v, want an *Error", err)
			}
			if te.Where != tt.where || !strings.Contains(te.Err.Error(), tt.reason) {
				t.Errorf("got where %q, reason %q; want %q, %q", te.Where, te.Err, tt.where, tt.reason)
			}
		})
	}
}
