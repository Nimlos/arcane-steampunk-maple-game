package combathud_test

import (
	"bytes"
	"encoding/json"
	"os"
	"reflect"
	"testing"

	"arcanesteampunk/internal/combathud"
)

// Criterion 4: the 1x, 2x and 3x captures show one state, so the pictures
// differ only in scale. Player effects are at zero, as the approved assembly
// shows none. effects is the player effects setting each script has
// applied when it opens the study.
func TestCapturesShowTheSameStateAtEachScale(t *testing.T) {
	var want view // the 1x capture
	for _, c := range []struct {
		scenario, snapshot string
		screen             [2]int
		effects            int
	}{
		{"restart-combat-choice", "hud-study", [2]int{640, 360}, 100},
		{"ui-menu-lists", "hud-study-2x", [2]int{1280, 720}, 90},
		{"ui-menu-sizes", "hud-study-3x", [2]int{1920, 1080}, 90},
	} {
		raw, err := os.ReadFile("../../scenarios/" + c.scenario + ".json")
		if err != nil {
			t.Fatal(err)
		}
		var sc struct {
			Screen [2]int
			Steps  []struct {
				Advance                  int
				Press, Release, Snapshot string
			}
		}
		if err := json.Unmarshal(raw, &sc); err != nil {
			t.Fatal(err)
		}
		if sc.Screen != c.screen {
			t.Errorf("%s: screen %v, want %v", c.scenario, sc.Screen, c.screen)
		}
		m, s := setup()
		open, found := false, false
		var in combathud.Input
		for _, st := range sc.Steps {
			if st.Press == "key:Digit8" {
				open, s = true, combathud.New(c.effects)
			}
			if !open {
				continue
			}
			if st.Snapshot == c.snapshot {
				found = true
				break
			}
			switch {
			case st.Press == "gamepad:X":
				in.Effects = true
			case st.Release == "gamepad:X":
				in.Effects = false
			case st.Press != "" && st.Press != "key:Digit8", st.Release != "" && st.Release != "key:Digit8":
				t.Fatalf("%s: unexpected step %+v in the study", c.scenario, st)
			}
			for range st.Advance {
				s.Step(in, m.Quests.Tracker())
			}
		}
		if !found {
			t.Errorf("%s: no %s after the study opens", c.scenario, c.snapshot)
			continue
		}
		got := compose(m, s)
		if want.pix == nil {
			want = got
		}
		if s.Focus != 0 || s.Layer != combathud.Main || s.Busy || s.Effects != 0 {
			t.Errorf("%s %s: focus %d layer %v busy %v effects %d", c.scenario, c.snapshot, s.Focus, s.Layer, s.Busy, s.Effects)
		}
		if !bytes.Equal(got.pix.Pix, want.pix.Pix) || !reflect.DeepEqual(got.Labels, want.Labels) {
			t.Errorf("%s %s: not the 1x picture, elapsed %d", c.scenario, c.snapshot, s.Elapsed)
		}
	}
}
