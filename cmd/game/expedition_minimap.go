package main

import (
	"image"

	"arcanesteampunk/internal/expedition"
)

const (
	minimapLeft      = 15
	minimapRight     = 119
	minimapFloor     = 44
	minimapTitleSize = 11
)

// Project the whole room, independent of the scrolling camera. Each tile
// of height becomes one pixel here. Leave the title clear even
// at the peak of a jump from the highest ledge.
func minimapPoint(room *expedition.Map, x, y int) image.Point {
	x = max(0, min(x, room.Width))
	tile := room.Level.TileSize
	rise := (max(0, room.Floor-y) + tile/2) / tile
	return image.Pt(
		minimapLeft+(x*(minimapRight-minimapLeft)+room.Width/2)/room.Width,
		max(30, minimapFloor-rise),
	)
}

// On the ferry only the door to the arrival shore appears, and only once
// docked. Exit dots sit below the floor, clear of the Traveller above it.
func minimapMarkers(s *expedition.Session) (image.Point, []expedition.Exit) {
	p := s.World.Player
	return minimapPoint(s.Map, pixels(p.X), pixels(p.Y)), s.Exits()
}

func (h *fieldHUD) drawMinimap(b blockout, s *expedition.Session) {
	const terrain, portal, player = 0x83bfae, 0x7bf9ff, 0xffcf70
	b.stamp(h.console, image.Rect(6, 4, 129, 58), 6, 4)
	b.hudText(67, 17, minimapTitleSize, ivory, s.Map.Name)
	b.rect(minimapLeft, minimapFloor, minimapRight-minimapLeft+1, 2, terrain)
	for _, bank := range s.Map.Banks {
		a := minimapPoint(s.Map, bank[0], bank[2])
		z := minimapPoint(s.Map, bank[1], bank[2])
		b.rect(a.X, a.Y, max(1, z.X-a.X), minimapFloor-a.Y, terrain)
	}
	for _, shelf := range s.Map.Shelves {
		left := minimapPoint(s.Map, shelf[0], shelf[2])
		right := minimapPoint(s.Map, shelf[1], shelf[2])
		b.rect(left.X, left.Y, max(1, right.X-left.X), 2, terrain)
	}
	p, exits := minimapMarkers(s)
	for _, exit := range exits {
		x := minimapPoint(s.Map, exit.X, s.Map.Floor).X
		b.rect(x-1, minimapFloor+2, 3, 5, portal)
		b.rect(x-2, minimapFloor+3, 5, 3, portal)
	}
	b.rect(p.X-3, p.Y-6, 6, 6, dialogueShade)
	b.rect(p.X-2, p.Y-5, 4, 5, player)
}
