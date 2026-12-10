// Package view places the game's fixed-size picture on the display.
package view

// Width and Height are the size of the game's picture in pixels.
const (
	Width  = 640
	Height = 360
)

// Fit returns the largest whole-number scale at which the picture fits a display
// of w by h pixels, and the offset that centers it. The scale is at least 1, so a
// smaller display crops the picture and the offset is negative.
func Fit(w, h int) (scale, x, y int) {
	scale = max(1, min(w/Width, h/Height))
	return scale, (w - Width*scale) / 2, (h - Height*scale) / 2
}
