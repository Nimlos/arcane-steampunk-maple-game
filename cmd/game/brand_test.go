//go:build !ebitenginevmguest && !js

package main

import (
	"bytes"
	"image"
	"image/png"
	"testing"

	"arcanesteampunk/internal/view"
)

func TestTitleArt(t *testing.T) {
	frame, err := titleFrame()
	if err != nil {
		t.Fatal(err)
	}
	if frame.Bounds() != image.Rect(0, 0, view.Width, view.Height) || !frame.Opaque() {
		t.Fatal("title must cover the entire game view")
	}
	icon, err := png.DecodeConfig(bytes.NewReader(compassPNG))
	if err != nil || icon.Width != icon.Height {
		t.Fatalf("want a square PNG icon, got %v, %v", icon, err)
	}
}

func TestDirectStartsSkipTitle(t *testing.T) {
	for _, route := range []string{"world", "orchard"} {
		if title, err := newTitle(route); title != nil || err != nil {
			t.Fatalf("direct start %q got title %v, error %v", route, title, err)
		}
	}
}
