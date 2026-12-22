package main

import (
	"image"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
)

// Lift a wounded monster's bar clear of the Traveller at close quarters.
// Keep it centred over the monster. A jump must not carry the bar along.
func placeFieldBars(w *sim.World, f hud.Frame) {
	if !w.Player.Grounded || len(f.Monsters) == 0 {
		return
	}
	l, t, r, b := w.Bounds()
	body := image.Rect(pixels(l), pixels(t), pixels(r), pixels(b)).Sub(image.Pt(f.CamX, f.CamY))
	for i := range f.Monsters {
		rect := f.Monsters[i].Rect
		if !rect.Overlaps(body) {
			continue
		}
		rect = rect.Sub(image.Pt(0, rect.Max.Y-body.Min.Y+1))
		// Adjacent monsters can reach the same spot. Leave one pixel
		// between their bars, as in the original HUD stack.
	search:
		for rect.Min.Y >= 0 {
			for j, other := range f.Monsters {
				if i != j && rect.Overlaps(other.Rect) {
					rect = rect.Sub(image.Pt(0, rect.Max.Y-other.Rect.Min.Y+1))
					continue search
				}
			}
			f.Monsters[i].Rect = rect
			break
		}
	}
}
