package main

import (
	"image"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestMinimapRoute(t *testing.T) {
	rooms, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, room := range rooms {
		t.Run(room.ID, func(t *testing.T) {
			if !fonts.Fits(engineMetrics{}, room.Name, minimapTitleSize, 107) {
				t.Errorf("title extends past the brass inset: %s", room.Name)
			}
			s := &expedition.Session{Map: room, World: &sim.World{}}
			move := func(x, y int) image.Point {
				s.World.Player.X, s.World.Player.Y = x*sim.Unit, y*sim.Unit
				p, _ := minimapMarkers(s)
				return p
			}
			// The camera can scroll past the midpoint of the longer maps.
			// The pin should still show the full room, even in a jump.
			for x, want := range map[int]int{-1: 15, room.Width / 2: 67, room.Width + 1: 119} {
				if got := move(x, room.Floor); got != image.Pt(want, 44) {
					t.Errorf("pin at x=%d: %v", x, got)
				}
			}
			if top := move(0, 0).Y; top-6 < 24 || top >= minimapFloor {
				t.Errorf("jump overlaps the title or floor at y=%d", top)
			}
			for _, shelf := range room.Shelves {
				left := minimapPoint(room, shelf[0], shelf[2])
				right := minimapPoint(room, shelf[1], shelf[2])
				at := (shelf[0] + shelf[1]) / 2
				p := move(at, shelf[2])
				if p.Y != left.Y || p.Y >= minimapFloor || p.X <= left.X || p.X >= right.X {
					t.Errorf("pin %v missed shelf %v..%v", p, left, right)
				}
				if jump := move(at, shelf[2]-64); jump.Y != p.Y-4 {
					t.Errorf("jump above %v clipped at %v", p, jump)
				}
			}
			if room.ID != "cabin" {
				_, exits := minimapMarkers(s)
				if len(exits) != len(room.Exits) {
					t.Errorf("missing exit at first visit: %v", exits)
				}
				return
			}
			for from, to := range map[string]string{"terminal": "landing", "landing": "terminal"} {
				s.Origin = from
				s.Elapsed = expedition.ArrivalTick - 1
				if _, exits := minimapMarkers(s); len(exits) != 0 {
					t.Errorf("door shown before arrival from %s", from)
				}
				s.Elapsed++
				if _, exits := minimapMarkers(s); len(exits) != 1 || exits[0].To != to {
					t.Errorf("docked at %s with exits %v", to, exits)
				}
			}
		})
	}
}
