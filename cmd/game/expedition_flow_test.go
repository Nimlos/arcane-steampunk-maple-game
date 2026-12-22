package main

import (
	"image"
	"testing"

	"arcanesteampunk/internal/scenestudy"

	"github.com/hajimehoshi/ebiten/v2"
)

func TestOrchardGateFlow(t *testing.T) {
	frame := ebiten.NewImage(960, 1)
	area := landscape{study: &scenestudy.Study{}, textures: [][]*ebiten.Image{{frame}}}
	area.study.Scene.Layers = make([]scenestudy.Layer, 1)
	p := scenestudy.Placement{X: -120}

	for _, tc := range []struct {
		room, layer string
		dries       bool
	}{
		{"orchard", "Violet current", true},
		{"orchard", "Rind sap", true},
		{"orchard", "Core sap", true},
		{"orchard", "Forked rind", false},
		{"orchard", "Bitten core", false},
		{"sluice", "Violet current", false},
		{"sluice", "West mist", true},
		{"sluice", "East mist", false},
	} {
		area.study.Scene.Layers[0].ID = tc.layer
		for _, closed := range []bool{false, true} {
			img, x := area.layer(tc.room, closed, p)
			if closed && tc.dries {
				if img != nil {
					t.Errorf("%s %s still visible after closure", tc.room, tc.layer)
				}
			} else if img != frame || x != p.X {
				t.Errorf("%s %s missing or displaced with gate closed=%t", tc.room, tc.layer, closed)
			}
		}
	}

	area.study.Scene.Layers[0].ID = "Spillways"
	if img, x := area.layer("sluice", false, p); img != frame || x != p.X {
		t.Error("both spillways should flow before closure")
	}
	if img, x := area.layer("sluice", true, p); img == nil || img.Bounds() != image.Rect(528, 0, 960, 1) || x != p.X+528 {
		t.Error("only the east spillway should remain in place after closure")
	}
}
