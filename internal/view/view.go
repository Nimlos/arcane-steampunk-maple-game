// Package view places the game's fixed-size picture on the display.
package view

// Width and Height are the size of the game's picture in pixels.
const (
	Width  = 640
	Height = 360
)

// The picture is split into the world, drawn at the top, and a fixed HUD strip
// across the bottom. WorldWidth and WorldHeight are the world's part: the
// camera centers on it, stops at the map's edges with it, and every world
// drawing is clipped to it. The strip covers rows StripTop to Height-1.
const (
	WorldWidth  = Width
	WorldHeight = 306
	StripTop    = WorldHeight
)

// Fit returns the largest whole-number scale at which the picture fits a display
// of w by h pixels, and the offset that centers it. The scale is at least 1, so a
// smaller display crops the picture and the offset is negative.
func Fit(w, h int) (scale, x, y int) {
	scale = max(1, min(w/Width, h/Height))
	return scale, (w - Width*scale) / 2, (h - Height*scale) / 2
}
