package combathud_test

import (
	"bytes"
	"encoding/json"
	"fmt"
	"image"
	"image/png"
	"os"
	"path/filepath"
	"testing"

	"arcanesteampunk/internal/combathud"
	gameview "arcanesteampunk/internal/view"
)

// Criterion 4, as a separate review test: every 2x and 3x capture scenario is at
// its 16-snapshot limit, so the 2x and 3x comparison is made here. It replays the
// buttons of the 1x game capture (restart-combat-choice, hud-study) to check
// that capture's state, and that the game presents 1280x720 and 1920x1080 at
// whole scales 2 and 3. The game draws everything, live text included, on its
// 640x360 screen, so enlarging the capture with nearest sampling gives the
// picture presented at those sizes. To write it as hud-study-1x.png to -3x.png,
// point HUD_CAPTURE at the factory's frame of hud-study:
//
//	HUD_CAPTURE=/frames/restart-combat-choice/hud-study.png HUD_REVIEW_DIR=/some/dir \
//	  go test ./internal/combathud -run TestReviewScales -count=1
//
// HUD_CAPTURE must be an absolute path.
func TestReviewScales(t *testing.T) {
	raw, err := os.ReadFile("../../scenarios/restart-combat-choice.json")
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
	m, s := setup()
	open, found := false, false
	var in combathud.Input
	for _, st := range sc.Steps {
		if st.Press == "key:Digit8" {
			open, s = true, combathud.New(100)
		}
		if !open {
			continue
		}
		if st.Snapshot == "hud-study" {
			found = true
			break
		}
		if st.Press == "gamepad:X" {
			in.Effects = true
		} else if st.Release == "gamepad:X" {
			in.Effects = false
		}
		for range st.Advance {
			s.Step(in, m.Quests.Tracker())
		}
	}
	if !found || sc.Screen != [2]int{640, 360} {
		t.Fatalf("no 640x360 hud-study capture: found %v screen %v", found, sc.Screen)
	}
	if s.Focus != 0 || s.Layer != combathud.Main || s.Busy || s.Effects != 0 {
		t.Fatalf("focus %d layer %v busy %v effects %d", s.Focus, s.Layer, s.Busy, s.Effects)
	}
	for _, n := range []int{2, 3} {
		size := combathud.Screen.Size().Mul(n)
		if scale, x, y := gameview.Fit(size.X, size.Y); scale != n || x != 0 || y != 0 {
			t.Errorf("Fit %v: scale %d at %d,%d, want %d at 0,0", size, scale, x, y, n)
		}
	}
	capture, dir := os.Getenv("HUD_CAPTURE"), os.Getenv("HUD_REVIEW_DIR")
	if capture == "" && dir == "" {
		return
	}
	if capture == "" || dir == "" {
		t.Fatal("set both HUD_CAPTURE and HUD_REVIEW_DIR")
	}
	f, err := os.Open(capture)
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	src, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	if src.Bounds() != combathud.Screen {
		t.Fatalf("capture is %v, want %v", src.Bounds(), combathud.Screen)
	}
	for _, n := range []int{1, 2, 3} {
		big := image.NewRGBA(image.Rectangle{Max: combathud.Screen.Size().Mul(n)})
		for y := range big.Rect.Dy() {
			for x := range big.Rect.Dx() {
				big.Set(x, y, src.At(x/n, y/n))
			}
		}
		var buf bytes.Buffer
		if err := png.Encode(&buf, big); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(dir, fmt.Sprintf("hud-study-%dx.png", n)), buf.Bytes(), 0o644); err != nil {
			t.Fatal(err)
		}
	}
}
