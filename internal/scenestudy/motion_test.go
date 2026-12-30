package scenestudy

import (
	"encoding/json"
	"strings"
	"testing"
	"testing/fstest"
)

func TestLayerMotion(t *testing.T) {
	var st Study
	err := json.Unmarshal([]byte(`{"layers":[{"x":20,"y":10,"parallax":50,"opacity":50,
		"motion":{"periodMs":12,"offsetMs":2,"keys":[[0,-3,0,50],[4,0,5,51],[8,3,0,100]]}}]}`), &st.Scene)
	if err != nil {
		t.Fatal(err)
	}
	data, err := json.Marshal(st.Scene)
	if err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(data, &st.Scene); err != nil {
		t.Fatal(err)
	}
	st.Sprites = []Sprite{{}}
	buf := make([]Placement, 1)
	for _, tc := range []struct{ ms, x, y, opacity int }{
		{0, 14, 13, 26}, // dx -1.5 rounds to -1, alpha 50.5 rounds to 51 before scaling
		{2, 15, 15, 26},
		{4, 17, 13, 38},
		{6, 18, 10, 50},
		{8, 15, 10, 38}, // final key back to first
		{10, 12, 10, 25},
		{12, 14, 13, 26},
	} {
		got := st.Place(buf, 10, tc.ms)[0]
		want := Placement{X: tc.x, Y: tc.y, Opacity: tc.opacity}
		if got != want {
			t.Errorf("at %d ms got %+v, want %+v", tc.ms, got, want)
		}
	}
	if n := testing.AllocsPerRun(100, func() { st.Place(buf, 10, 8) }); n != 0 {
		t.Fatalf("%v allocations per tick", n)
	}

	// Crossing reaches X=99 at 6 ms. Motion then pushes the layer beyond
	// the viewport without wrapping the crossing early.
	st.Scene.Width = 100
	l := &st.Scene.Layers[0]
	l.X = 98
	l.Animation = &Animation{TravelMs: 110}
	st.Sprites[0] = Sprite{W: 10, Clip: Clip{Frames: 12, FrameMs: 1}}
	if p := st.Place(buf, 10, 6)[0]; p.X != 102 || p.Frame != 6 {
		t.Fatalf("motion with crossing and clip: %+v", p)
	}
}

func TestInvalidLayerMotion(t *testing.T) {
	for _, motion := range []string{
		`{"periodMs":0,"keys":[[0,0,0,0],[1,1,1,1]]}`,
		`{"periodMs":3600001,"keys":[[0,0,0,0],[1,1,1,1]]}`,
		`{"periodMs":2,"offsetMs":-1,"keys":[[0,0,0,0],[1,1,1,1]]}`,
		`{"periodMs":2,"offsetMs":3600001,"keys":[[0,0,0,0],[1,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0]]}`,
		`{"periodMs":3,"keys":[[1,0,0,0],[2,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0],[0,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0],[2,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0],[1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0],[1,1,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,0],[1,null,1,1]]}`,
		`{"periodMs":2,"keys":[[0,4097,0,0],[1,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,-4097,0],[1,1,1,1]]}`,
		`{"periodMs":2,"keys":[[0,0,0,101],[1,1,1,1]]}`,
	} {
		scene := `{"width":1,"height":1,"layers":[{"motion":` + motion + `}]}`
		files := fstest.MapFS{"scene.json": {Data: []byte(scene)}}
		_, err := LoadLayers(files, "scene.json", 1, 1)
		if err == nil || !strings.Contains(err.Error(), "motion") {
			t.Errorf("expected motion error for %s, got %v", motion, err)
		}
	}
}
