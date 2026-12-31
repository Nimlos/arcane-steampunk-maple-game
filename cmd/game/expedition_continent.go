package main

import (
	"image"
	"strings"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/vector"
)

var atlasContinent *ebiten.Image

// Both close-ups and labels use the same integer projection as the terrain.
type worldLens struct {
	origin image.Point
	scale  int
}

func lensFor(a menu.AtlasState) worldLens {
	origin := image.Pt(10, 40)
	if !a.Inspect {
		return worldLens{origin, 1}
	}
	p := a.World.Regions[a.Region].Anchor.Project().Mul(2)
	offset := image.Pt(min(continent.Width, max(0, p.X-continent.Width/2)), min(continent.Height, max(0, p.Y-continent.Height/2)))
	return worldLens{origin.Sub(offset), 2}
}

func (l worldLens) pin(p continent.Point) image.Point {
	return l.origin.Add(p.Project().Mul(l.scale))
}

// The ferry's window already tracks progress in both directions. The three
// hunts share the landing's shore at this scale.
func (l worldLens) you(c *continent.Chart, s *expedition.Session) image.Point {
	city := l.pin(c.Regions[c.Home].Sites[0].Point)
	bank := l.pin(c.Landing)
	if s.Map.Site != nil {
		return l.pin(s.Map.Site.Point)
	}
	switch s.Map.ID {
	case "station", "plaza", "terminal":
		return city
	case "cabin":
		return city.Add(bank.Sub(city).Mul(s.WindowX()).Div(view.WorldWidth))
	}
	return bank
}

func travellerRegion(c *continent.Chart, s *expedition.Session) int {
	if s.Map.Site != nil {
		for i, r := range c.Regions {
			if r.ID == s.Map.Site.Region {
				return i
			}
		}
	}
	return c.Home
}

func (b blockout) worldMap(a menu.AtlasState, s *expedition.Session) {
	if atlasContinent == nil {
		atlasContinent = atlasSheet("map-continent/continent")
	}
	region := a.World.Regions[a.Region]
	lens := lensFor(a)
	m := blockout{dst: b.dst.SubImage(image.Rect(10, 40, 478, 308)).(*ebiten.Image)}
	var op ebiten.DrawImageOptions
	op.GeoM.Scale(float64(lens.scale), float64(lens.scale))
	op.GeoM.Translate(float64(lens.origin.X), float64(lens.origin.Y))
	m.dst.DrawImage(atlasContinent, &op)
	m.regionOutline(lens, region)
	m.worldRoutes(lens, a, s)

	// Connect the regions' anchors. No docks or land trails are implied.
	service := a.World.Ferry
	coast := a.Region == service[0] || a.Region == service[1]
	if !a.Inspect || coast {
		from := lens.pin(a.World.Regions[service[0]].Anchor)
		to := lens.pin(a.World.Regions[service[1]].Anchor)
		m.atlasPath(atlas.Stop{X: from.X, Y: from.Y}, atlas.Stop{X: to.X, Y: to.Y}, a.Tick, true)
	}
	selected := inspectedSite(a)
	for i, r := range a.World.Regions {
		if a.Inspect && i != a.Region {
			continue
		}
		for j, site := range r.Sites {
			p := lens.pin(site.Point)
			focus := selected == &r.Sites[j]
			m.settlement(p, site.Kind, focus)
			if a.Inspect {
				m.worldLabel(lens.siteLabel(r, j), site.Label, focus)
			}
		}
		if !a.Inspect {
			m.worldLabel(lens.regionLabel(a.World, i), r.Label, i == a.Region)
		}
	}
	if !a.Inspect || a.Region == travellerRegion(a.World, s) {
		m.locationRing(lens.you(a.World, s), lens.ringRadius())
	}
	if a.Inspect {
		title := "Region  /  " + region.Label
		w := int((engineMetrics{}).Advance(title, 14)) + 20
		m.plaque(17, 47, w, 26, 5, dialogueNavy)
		m.label(17+w/2, 60, 14, gold, title)
		if a.Region == a.World.Home {
			bank := lens.pin(a.World.Landing)
			m.rect(bank.X-4, bank.Y-4, 8, 8, dialogueNavy)
			m.rect(bank.X-2, bank.Y-2, 4, 4, mint)
			m.worldLabel(bank.Add(image.Pt(86, 0)), s.Name("landing"), false)
		}
		if coast {
			for end, index := range service {
				r := a.World.Regions[index]
				m.worldLabel(lens.pin(r.Anchor).Add(image.Pt(0, 48*end-24)), r.Label, a.Region == index)
			}
		}
	} else {
		m.plaque(17, 47, 83, 24, 5, dialogueNavy)
		m.atlasGoal(31, 59)
		m.label(65, 59, 15, gold, "World")
	}
	m.worldKey()
	b.worldNotes(a, s, coast, selected)
}

// On World only the region is selected. Inspection can focus one site,
// except in the Reef shallows, where there are no settlements.
func inspectedSite(a menu.AtlasState) *continent.Site {
	sites := a.World.Regions[a.Region].Sites
	if !a.Inspect || len(sites) == 0 {
		return nil
	}
	return &sites[a.Site]
}

// Match the atlas study's quadratic curves between successive midpoints.
// Layer the outline below pins, labels, the ferry and the location ring.
func (b blockout) regionOutline(l worldLens, r continent.Region) {
	var path vector.Path
	start := l.pin(r.Outline[0][0])
	path.MoveTo(float32(start.X), float32(start.Y))
	for _, edge := range r.Outline {
		prev := l.pin(edge[0])
		for i, point := range edge[1:] {
			next := l.pin(point)
			mid := prev.Add(next)
			x, y := float32(mid.X)/2, float32(mid.Y)/2
			if i == 0 {
				path.LineTo(x, y)
			} else {
				path.QuadTo(float32(prev.X), float32(prev.Y), x, y)
			}
			prev = next
		}
		path.LineTo(float32(prev.X), float32(prev.Y))
	}
	path.Close()

	// Leave the selected landscape at full brightness, as in the field guide.
	var shade vector.Path
	shade.AddPath(&path, nil)
	bounds := b.dst.Bounds()
	x0, y0 := float32(bounds.Min.X), float32(bounds.Min.Y)
	x1, y1 := float32(bounds.Max.X), float32(bounds.Max.Y)
	shade.MoveTo(x0, y0)
	shade.LineTo(x1, y0)
	shade.LineTo(x1, y1)
	shade.LineTo(x0, y1)
	shade.Close()
	var dim vector.DrawPathOptions
	dim.ColorScale.ScaleWithColor(pigment(dialogueNavy))
	dim.ColorScale.ScaleAlpha(0.42)
	vector.FillPath(b.dst, &shade, &vector.FillOptions{FillRule: vector.FillRuleEvenOdd}, &dim)

	stroke := func(width float32, color int) {
		var op vector.DrawPathOptions
		op.ColorScale.ScaleWithColor(pigment(color))
		vector.StrokePath(b.dst, &path, &vector.StrokeOptions{Width: width, LineJoin: vector.LineJoinRound}, &op)
	}
	stroke(4, dialogueNavy)
	stroke(2, gold)
}

func (l worldLens) regionLabel(c *continent.Chart, i int) image.Point {
	p := l.origin.Add(c.Regions[i].Caption())
	if i == c.Home {
		// Clear the inlet without moving the D-pad target between the two sites.
		p.X -= 51
	}
	return p
}

func (l worldLens) siteLabel(r continent.Region, i int) image.Point {
	site := r.Sites[i]
	p := l.pin(site.Point)
	// Keep paired labels apart and leave space under the region heading.
	dy := 24
	if site.ID == "caelbridge" {
		dy = -34 // space for the traveller's ring
	} else if p.Y >= 110 && len(r.Sites) == 2 && site.Point[1] < r.Sites[1-i].Point[1] {
		dy = -24
	}
	return p.Add(image.Pt(0, dy))
}

// Leave the gold selection visible even at the opposite end of the inlet.
func (l worldLens) ringRadius() int {
	return 8 + 7*l.scale
}

func (b blockout) locationRing(p image.Point, radius int) {
	x, y := float32(b.x+p.X), float32(b.y+p.Y)
	vector.StrokeCircle(b.dst, x, y, float32(radius), 4, pigment(dialogueNavy), false)
	vector.StrokeCircle(b.dst, x, y, float32(radius), 2, pigment(mint), false)
}

func (b blockout) settlement(p image.Point, kind string, focus bool) {
	x, y := p.X, p.Y
	if focus {
		b.dot(x, y, 9, dialogueNavy)
		b.dot(x, y, 8, gold)
	}
	if kind == "city" {
		b.shape(dialogueNavy, x-7, y, x, y-7, x+7, y, x, y+7)
		b.shape(gold, x-5, y, x, y-5, x+5, y, x, y+5)
		b.rect(x-1, y-1, 2, 2, ink)
	} else {
		b.dot(x, y, 5, dialogueNavy)
		b.dot(x, y, 3, ivory)
	}
}

func (b blockout) worldLabel(p image.Point, label string, selected bool) {
	if selected {
		w := int((engineMetrics{}).Advance(label, 12)) + 14
		b.plaque(p.X-w/2, p.Y-9, w, 18, 4, gold)
		b.plaque(p.X-w/2+1, p.Y-8, w-2, 16, 3, 0x49304b)
		b.label(p.X, p.Y, 12, gold, label)
		return
	}
	drawHUDLabel(b.dst, combathud.Label{X: float64(p.X), Y: float64(p.Y), Text: label, Size: 12, Color: pigment(ivory), Edge: pigment(dialogueShade)})
}

func (b blockout) worldKey() {
	// Southern coasts run underneath the key.
	bg := pigment(dialogueNavy)
	bg.A = 175
	vector.FillRect(b.dst, 17, 277, 286, 24, bg, false)
	b.locationRing(image.Pt(32, 289), 6)
	b.label(55, 289, 12, ivory, "You")
	b.settlement(image.Pt(86, 289), "city", false)
	b.label(111, 289, 12, ivory, "City")
	b.settlement(image.Pt(141, 289), "town", false)
	b.label(168, 289, 12, ivory, "Town")
	for x := 200; x <= 210; x += 5 {
		b.dot(x, 289, 2, mint)
	}
	b.label(247, 289, 12, ivory, "Ferry")
}

func (b blockout) worldNotes(a menu.AtlasState, s *expedition.Session, coast bool, site *continent.Site) {
	const mid = 562
	r := a.World.Regions[a.Region]
	b.label(mid, 54, 12, mint, "Meridian Commission")
	b.label(mid, 75, 13, gold, r.Label)
	b.line(501, 88, 623, 88, 1, copper)
	b.atlasParagraph(102, r.Detail)
	b.line(501, 166, 623, 166, 1, copper)
	b.atlasGoal(mid, 166)
	if site != nil {
		title := "Town"
		if site.Kind == "city" {
			title = "City"
		}
		b.label(mid, 182, 12, mint, title)
		b.label(mid, 200, 13, gold, site.Label)
		b.atlasParagraph(219, site.Detail)
		if site.ID == "caelbridge" {
			b.label(mid, 294, 12, mint, "Glasswater chart")
		} else {
			status := "Provisional site"
			if id := strings.ToLower(site.ID); s.Visited[id] {
				status = "Visited"
			} else if s.Room(id) != nil {
				status = "Charted"
			}
			b.label(mid, 294, 12, 0xccbedf, status)
		}
		return
	}
	b.label(mid, 184, 13, gold, "Settlements")
	if len(r.Sites) == 0 {
		b.label(mid, 205, 12, ivory, "None charted")
	}
	for i, site := range r.Sites {
		y := 205 + 19*i
		b.settlement(image.Pt(508, y), site.Kind, false)
		b.label(572, y, 12, ivory, site.Label)
	}
	b.line(501, 241, 623, 241, 1, copper)
	if coast {
		b.label(mid, 257, 13, mint, "Scheduled ferry")
		b.label(mid, 275, 12, ivory, "Basalt to Reef")
		status := "Dock uncharted"
		if s.Visited["basalt-dock"] {
			status = "Dock discovered"
		}
		b.label(mid, 293, 12, 0xccbedf, status)
	} else {
		b.label(mid, 259, 13, mint, "You are here")
		b.label(mid, 278, 13, ivory, s.Name(s.Map.ID))
		b.label(mid, 295, 12, 0xccbedf, a.World.Regions[travellerRegion(a.World, s)].Label)
	}
}
