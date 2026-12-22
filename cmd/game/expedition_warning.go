package main

import (
	"image"
	"slices"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

// The Settings warning's oval touches the bottom corners of its badge.
// Take just the opaque exclamation seal. Pursuit is contact danger.
var pursuitSeal = [...]image.Rectangle{
	image.Rect(123, 83, 139, 100),
	image.Rect(124, 100, 138, 101),
	image.Rect(126, 101, 136, 102),
}

const sealW, sealH = 16, 19

// Draw last at full strength, independent of the Traveller's effect opacity.
func (h *fieldHUD) drawWarnings(b blockout, w *sim.World, f hud.Frame) {
	var placed [4]image.Rectangle
	for _, r := range pursuitWarnings(placed[:0], w, f) {
		for _, crop := range pursuitSeal {
			p := r.Min.Add(crop.Min.Sub(pursuitSeal[0].Min))
			b.stamp(h.warning, crop, p.X, p.Y)
		}
	}
}

// A chase follows a surviving hit. Use the visible wound bars to anchor the
// seals. Slide sideways around the Traveller, neighbouring bars and seals.
// Moving up instead could cover the bitten core or an exit sign.
func pursuitWarnings(targets []image.Rectangle, w *sim.World, f hud.Frame) []image.Rectangle {
	px, py := pixels(w.Player.X)-f.CamX, pixels(w.Player.Y)-f.CamY
	hero := image.Rect(0, 0, travellerframes.CellW, travellerframes.CellH).
		Add(image.Pt(px-travellerframes.AnchorX, py-travellerframes.AnchorY))
	for _, bar := range f.Monsters {
		m := &w.Monsters[bar.Index]
		if !m.Chasing || m.Stagger > 0 || m.Removed || m.HP <= 0 {
			continue
		}
		// Adjacent bars can stack. Stay on the same row above the animal.
		x := pixels(m.X) - f.CamX - sealW/2
		y := pixels(m.Y-m.Body.Height) - f.CamY - hud.MonsterBarGap - hud.MonsterBarH - sealH - 1
		targets = append(targets, image.Rect(x, y, x+sealW, y+sealH))
	}
	// Give clipped seals first choice of space at the edge, then work
	// out from the Traveller so the innermost pursuer stays close.
	priority := func(r image.Rectangle) int {
		edge := min(r.Min.X, hud.World.Max.X-r.Max.X)
		if edge < len(targets)*sealW {
			return edge - len(targets)*sealW
		}
		return max(px-r.Min.X, r.Max.X-px)
	}
	slices.SortStableFunc(targets, func(a, b image.Rectangle) int { return priority(a) - priority(b) })
	placed := targets[:0]
monster:
	for _, target := range targets {
		// Find the nearest free slot on this row. A fixed search radius
		// can hide the second pursuer beside the Traveller or a screen edge.
		for d := 0; d < hud.World.Dx(); d++ {
			for _, dx := range [...]int{d, -d} {
				r := target.Add(image.Pt(dx, 0))
				gap := r.Inset(-1)
				if r.In(hud.World) && !gap.Overlaps(hero) && clearSeal(gap, f.Monsters, placed) {
					placed = append(placed, r)
					continue monster
				}
			}
		}
	}
	return placed
}

func clearSeal(r image.Rectangle, bars []hud.MonsterBar, placed []image.Rectangle) bool {
	for _, bar := range bars {
		if r.Overlaps(bar.Rect) {
			return false
		}
	}
	for _, prev := range placed {
		if r.Overlaps(prev) {
			return false
		}
	}
	return true
}
