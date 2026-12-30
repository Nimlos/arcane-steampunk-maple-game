package scenestudy

import (
	"fmt"
	"reflect"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

func TestFernArtMatchesTraversal(t *testing.T) {
	scene, err := LoadLayers(art.FS, "scenes/fern-pools/game.json", view.Width, view.Height)
	if err != nil {
		t.Fatal(err)
	}
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewFernPools(tune)
	if err != nil {
		t.Fatal(err)
	}
	for i, ledge := range s.Map.Shelves {
		j := layerIndex(t, scene, fmt.Sprintf("ledge-%d", i+1))
		l := scene.Scene.Layers[j]
		if l.X != ledge[0] || l.X+scene.Sprites[j].W != ledge[1] || l.Y+4 != ledge[2] || l.ParallaxPct() != 100 {
			t.Errorf("art drift on shelf %d", i)
		}
	}
	bridge := scene.Scene.Layers[layerIndex(t, scene, "bridge-1")]
	if bridge.Y+26 != s.Map.Floor {
		t.Fatal("bridge height differs from bank")
	}
	bank := scene.Sprites[layerIndex(t, scene, "bank-6")].Frames[0]
	if bank.NRGBAAt(320, 25).A != 0 || bank.NRGBAAt(80, 25).A == 0 {
		t.Fatal("bank should open only below the bridge")
	}
	for _, cam := range s.Map.CameraStops {
		if !reflect.DeepEqual(scene.Place(nil, cam, 0), scene.Place(nil, cam, 2400)) {
			t.Fatalf("ambient animation drift at %d", cam)
		}
	}
}
