package hud

import (
	"encoding/json"
	"os"
	"reflect"
	"testing"
)

// The offline inspection overlay shows half-health bars at spawn. Keep its
// world-space rectangles in sync with the real camera, collision and HUD.
func TestSceneBars(t *testing.T) {
	w := newWorld(t)
	var bars [][5]int
	for i := range w.Monsters {
		m := &w.Monsters[i]
		m.HP = m.Body.MaxHP / 2
		w.Player.X = m.X
		f := Build(w)
		bar, ok := barsOf(f)[i]
		if !ok {
			t.Fatalf("monster %d has no visible bar", i)
		}
		r := bar.Rect
		bars = append(bars, [5]int{r.Min.X + f.CamX, r.Min.Y + f.CamY, r.Max.X + f.CamX, r.Max.Y + f.CamY, bar.Fill})
		m.HP = m.Body.MaxHP
	}
	blob, err := os.ReadFile("../../tools/art/spawn-bars.json")
	if err != nil {
		t.Fatal(err)
	}
	var want [][5]int
	if err := json.Unmarshal(blob, &want); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(bars, want) || World.Dx() != 640 || World.Dy() != 306 || Strip.Dy() != 54 {
		b, _ := json.Marshal(bars)
		t.Fatalf("refresh the expedition HUD reference and inspect viewport changes: %s", b)
	}
}
