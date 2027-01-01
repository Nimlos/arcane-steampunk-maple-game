package main

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/view"
)

func (g *game) localPage(offset int, from string) menu.LocalPage {
	s := g.route
	chart := g.journey.chart.Browse(s.Discovery, s.Map.ID, expeditionGuide(s).target, offset)
	if page := chart.Local(s, from); page != nil {
		return page
	}
	return nil
}

// The detail lens follows the point while the diagram always shows the
// whole room. Cabins pan their windows instead of their floor.
func (g *game) drawLocal(b blockout, state menu.AtlasState) {
	l := state.Local.(*atlas.Local)
	room, p := l.Room, l.Points[state.Point]
	s := g.route
	here := room.ID == s.Map.ID
	stop := atlas.Stop{ID: room.ID, Camera: max(0, min(room.Width-view.Width, p.X-view.Width/2))}
	x := p.X - stop.Camera
	if room.ID == "cabin" {
		stop.Camera = view.Width / 2
	}
	const scale = 468.0 / view.Width
	top := max(0, min(room.Floor-166, p.Y-123))
	g.atlasScene(b.dst, stop, image.Rect(10, 40, 478, 180), scale, 0, top, true)
	b.plaque(18, 47, 194, 24, 4, dialogueNavy)
	b.label(47, 59, 12, mint, "LOCAL")
	b.label(137, 59, 14, ivory, room.Name)
	b.plaque(412, 47, 58, 24, 4, dialogueNavy)
	b.label(441, 59, 13, gold, fmt.Sprintf("%d / %d", state.Point+1, len(l.Points)))
	// Point at the actual door, prop or person in the illustrated view.
	px := 10 + int(float64(x)*scale)
	py := max(83, 40+int(float64(p.Y-top)*scale)-40)
	b.shape(dialogueNavy, px-8, py-6, px+8, py-6, px, py+5)
	b.shape(gold, px-6, py-5, px+6, py-5, px, py+3)

	b.rect(10, 180, 468, 128, dialogueNavy)
	b.rect(10, 180, 468, 1, copper)
	b.localTerrain(l, state.Point, s, here)

	const mid = 562
	b.label(mid, 56, 13, gold, p.Label())
	b.label(mid, 74, 12, mint, [...]string{"Landmark", "NPC", "Portal"}[p.Kind])
	b.plaque(496, 87, 132, 66, 2, copper)
	switch {
	case p.Kind != atlas.Portal:
		left := max(0, min(view.Width-128, x-64))
		if p.Note.Panorama || (room.ID == "sluice" && p.Name == "Broken iris") {
			g.atlasPreview(b.dst, stop)
			break
		}
		g.atlasScene(b.dst, stop, image.Rect(498, 89, 626, 151), 1, left, max(0, p.Y-55), true)
	case p.Preview != nil:
		g.atlasPreview(b.dst, *p.Preview)
	default:
		b.rect(498, 89, 128, 62, dialogueNavy)
		b.label(mid, 120, 28, gold, "?")
	}
	heading, note := localNote(s, room, p)
	b.label(mid, 171, 13, ivory, heading)
	b.line(501, 188, 623, 188, 1, copper)
	b.atlasGoal(mid, 188)
	b.atlasParagraph(207, note)
	status := "Visited"
	if here {
		status = "Current area"
	}
	if p.Kind == atlas.Portal {
		switch {
		case p.Follow:
			status = "Visited"
		case p.Preview != nil:
			status = "Charted"
		default:
			status = "Uncharted"
		}
	}
	b.plaque(504, 271, 116, 24, 4, 0x342440)
	b.label(mid, 283, 13, mint, status)
}

func localNote(s *expedition.Session, room *expedition.Map, p atlas.Point) (string, string) {
	if p.Kind == atlas.Portal {
		if p.Preview == nil {
			return "Unknown", "Cross this exit in the field to chart the way."
		}
		dest := s.Name(p.Preview.ID)
		switch {
		case room.ID == "cabin":
			if s.Map.ID != "cabin" {
				return dest, "The door opens on this side after the crossing."
			}
			if s.Elapsed < expedition.ArrivalTick {
				return dest, ferryNavigation(s).cue + ". Door closed until docking."
			}
			return dest, "Docked. Tap Up at the left door to step ashore."
		case p.Preview.Ferry:
			return dest, "Tap Up at the boarding gate to ride the koi ferry."
		case !p.Follow:
			return dest, "Visit this area to add its local map."
		default:
			return dest, "Browse the far side here. To travel, tap Up at the exit in the field."
		}
	}
	if room.ID == "sluice" && p.Name == "Lookout arch" && s.GateClosed() {
		return "Orchard gate", "The feeder is shut. The river still flows."
	}
	return p.Note.Heading, p.Note.Detail
}

func localPosition(room *expedition.Map, x, y int) image.Point {
	return image.Pt(28+(432*x+room.Width/2)/room.Width, 256-(room.Floor-y)/4)
}

func localPins(l *atlas.Local) []image.Point {
	pins := make([]image.Point, len(l.Points))
	for i, p := range l.Points {
		a := localPosition(l.Room, p.X, p.Y)
		a.Y -= 14
		// Lift the second pin in a close pair, retaining its exact x.
		for _, q := range pins[:i] {
			if a.X-q.X < 24 && a.Y-q.Y < 24 && a.Y-q.Y > -24 {
				a.Y = q.Y - 25
			}
		}
		pins[i] = a
	}
	return pins
}

func (b blockout) localTerrain(l *atlas.Local, focus int, s *expedition.Session, here bool) {
	room := l.Room
	for x := 28; x <= 460; x += 24 {
		for y := 196; y < 256; y += 16 {
			b.rect(x, y, 1, 1, 0x64516b)
		}
	}
	b.rect(28, 256, 433, 5, slate)
	b.rect(28, 256, 433, 1, ivory)
	for _, bank := range room.Banks {
		a := localPosition(room, bank[0], bank[2])
		z := localPosition(room, bank[1], bank[2])
		b.rect(a.X, a.Y, z.X-a.X, 257-a.Y, slate)
		b.rect(a.X, a.Y, z.X-a.X, 1, ivory)
	}
	for _, shelf := range room.Shelves {
		a := localPosition(room, shelf[0], shelf[2])
		z := localPosition(room, shelf[1], shelf[2])
		b.rect(a.X, a.Y, z.X-a.X, 3, 0x83bfae)
	}
	pins := localPins(l)
	for i, p := range l.Points {
		pin := pins[i]
		base := localPosition(room, p.X, p.Y)
		b.rect(pin.X, pin.Y, 1, base.Y-pin.Y, copper)
	}
	for i, p := range l.Points {
		pin := pins[i]
		b.localSymbol(pin.X, pin.Y, p.Kind, i == focus)
	}
	if here {
		player := s.World.Player
		a := localPosition(room, pixels(player.X), pixels(player.Y))
		b.localArrow(a.X, a.Y+10)
	}
	b.line(25, 276, 463, 276, 1, slate)
	b.localSymbol(55, 292, atlas.Portal, false)
	b.label(87, 292, 13, ivory, "Exit")
	b.localSymbol(140, 292, atlas.NPC, false)
	b.label(173, 292, 13, ivory, "NPC")
	b.localSymbol(226, 292, atlas.Landmark, false)
	b.label(277, 292, 13, ivory, "Landmark")
	b.localArrow(372, 292)
	b.label(412, 292, 13, ivory, "You")
}

func (b blockout) localArrow(x, y int) {
	b.shape(dialogueNavy, x-9, y+6, x+9, y+6, x, y-7)
	b.shape(mint, x-7, y+5, x+7, y+5, x, y-5)
}

func (b blockout) localSymbol(x, y int, kind atlas.PointKind, selected bool) {
	border := ivory
	if selected {
		b.dot(x, y, 13, gold)
		b.dot(x, y, 11, dialogueNavy)
		border = gold
	}
	b.dot(x, y, 9, border)
	b.dot(x, y, 8, ink)
	switch kind {
	case atlas.Portal:
		b.dot(x, y, 4, 0x76dcff)
	case atlas.NPC:
		b.dot(x, y-2, 3, 0xe5b2ff)
		b.rect(x-4, y+2, 8, 3, 0xe5b2ff)
	default:
		b.atlasGoal(x, y)
	}
}
