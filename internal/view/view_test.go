package view

import "testing"

func TestPictureScalesByWholeNumbers(t *testing.T) {
	tests := []struct{ w, h, scale, x, y int }{
		{640, 360, 1, 0, 0},
		{1280, 720, 2, 0, 0},     // Switch handheld
		{1920, 1080, 3, 0, 0},    // Switch docked
		{1279, 719, 1, 319, 179}, // just short of 2x
		{1280, 800, 2, 0, 40},
		{1000, 600, 1, 180, 120},
		{2000, 1200, 3, 40, 60},
		{600, 300, 1, -20, -30},
	}
	for _, tt := range tests {
		scale, x, y := Fit(tt.w, tt.h)
		if scale != tt.scale || x != tt.x || y != tt.y {
			t.Errorf("Fit(%d, %d) = %d, %d, %d, want %d, %d, %d", tt.w, tt.h, scale, x, y, tt.scale, tt.x, tt.y)
		}
	}
}

func TestCameraFollowsAndStopsAtMapEdges(t *testing.T) {
	// The world viewport is 640x306: the HUD strip takes the picture's
	// bottom 54 rows.
	tests := []struct{ x, y, mapW, mapH, cx, cy int }{
		{100, 100, 1280, 368, 0, 0},     // near the top-left corner
		{640, 300, 1280, 368, 320, 62},  // mid-map, near the bottom
		{1250, 200, 1280, 368, 640, 47}, // near the right edge
		{700, 184, 1280, 368, 380, 31},  // inside on both axes
		{700, 360, 1280, 368, 380, 62},  // the camera stops at the map's bottom
		{50, 50, 320, 200, -160, -53},   // a map smaller than the viewport is centered
		{50, 50, 640, 306, 0, 0},        // a map exactly the viewport's size
		{50, 50, 640, 300, 0, -3},       // a map just shorter than the viewport
	}
	for _, tt := range tests {
		cx, cy := Camera(tt.x, tt.y, tt.mapW, tt.mapH)
		if cx != tt.cx || cy != tt.cy {
			t.Errorf("Camera(%d, %d, %d, %d) = %d, %d, want %d, %d", tt.x, tt.y, tt.mapW, tt.mapH, cx, cy, tt.cx, tt.cy)
		}
	}
}

func TestStripSplitsThePicture(t *testing.T) {
	if WorldWidth != Width || StripTop != WorldHeight || Height-StripTop != 54 {
		t.Errorf("world %dx%d, strip from row %d; want 640x306 and a 54-row strip", WorldWidth, WorldHeight, StripTop)
	}
}
