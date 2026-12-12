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

func TestPlayableLoadsTuningFromJSON(t *testing.T) {
	got, err := Default()
	if err != nil {
		t.Fatal(err)
	}
	want := Tuning{Player: Player{WidthPx: 24, HeightPx: 48, WalkSpeed: 512, JumpSpeed: 1760, Gravity: 88}}
	if got != want {
		t.Errorf("Default() = %+v, want %+v", got, want)
	}

	// The values come from the file, not from the code.
	fsys := fstest.MapFS{"t.json": {Data: []byte(`{"player": {
		"width_px": 1, "height_px": 2, "walk_speed": 3, "jump_speed": 4, "gravity": 5}}`)}}
	got, err = Load(fsys, "t.json")
	if err != nil {
		t.Fatal(err)
	}
	if want := (Player{1, 2, 3, 4, 5}); got.Player != want {
		t.Errorf("Load() = %+v, want %+v", got.Player, want)
	}
}

func TestLoadFileReadsFromDisk(t *testing.T) {
	path := filepath.Join(t.TempDir(), "tuning.json")
	if err := os.WriteFile(path, []byte(`{"player": {
		"width_px": 1, "height_px": 2, "walk_speed": 3, "jump_speed": 4, "gravity": 5}}`), 0o644); err != nil {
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
		{"unknown key", `{"player": {` + valid + `, "run_speed": 9}}`, `unknown field "run_speed"`},
		{"missing key", `{"player": {"width_px": 24}}`, "player.height_px: is 0"},
		{"negative", `{"player": {` + strings.Replace(valid, "88", "-1", 1) + `}}`, "player.gravity: is -1"},
		{"trailing data", `{"player": {` + valid + `}} {}`, "unexpected data"},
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
		{"bad value", `{"player": {` + strings.Replace(valid, "88", "0", 1) + `}}`, "player.gravity", "is 0, want a whole number above 0"},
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
