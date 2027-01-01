package main

import (
	"fmt"
	"image"
	"image/png"
	"log"
	"math"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"

	"github.com/hajimehoshi/ebiten/v2"
)

type atlasGuide struct {
	target, title, direction string
}

func expeditionGuide(s *expedition.Session) atlasGuide {
	guide := contractGuide(s.Quests)
	if s.Hidden(guide.target) {
		return atlasGuide{"", "Journal", "Explore to discover your destination."}
	}
	return guide
}

func contractTarget(j *quest.Journal, id string) string {
	switch {
	case j.Ready(id):
		return "landing"
	case id == expedition.ContractID:
		return "reedbank"
	case id == expedition.OrchardContractID:
		return "orchard"
	case id == expedition.SluiceContractID:
		return "sluice"
	}
	return ""
}

func contractGuide(j *quest.Journal) atlasGuide {
	for _, id := range j.Tracker() {
		if id == "" {
			continue
		}
		q, _ := j.Quest(id)
		return atlasGuide{contractTarget(j, id), q.Title, j.ActiveObjective(id)}
	}
	if len(j.Flat(quest.Active)) > 0 {
		return atlasGuide{"", "Journal", "Track your contract to mark it on this chart."}
	}
	if offers := j.Flat(quest.Available); len(offers) > 0 {
		q := offers[0].Quest
		target := "landing"
		if q.ID == expedition.ContractID {
			target = "plaza"
		}
		return atlasGuide{target, "Available", "Speak to the " + q.Giver + " at " + q.Location + "."}
	}
	if j.Status(expedition.SluiceContractID) == quest.Completed {
		return atlasGuide{"", "Reports filed", "The clerk and conductor have news of the orchard."}
	}
	return atlasGuide{"", "Exploration", "Visit the Commission in Founders’ Plaza for work."}
}

func atlasDescription(stop atlas.Stop, s *expedition.Session, target string) string {
	if stop.Ferry && s.Map.ID == stop.ID {
		to := "Glasswater"
		if s.Origin == "landing" {
			to = "Caelbridge"
		}
		if s.Elapsed >= expedition.ArrivalTick {
			return "Docked at " + to + ". Use the left door."
		}
		return "Bound for " + to + ". Leave by the left door after docking."
	}
	return stop.Description(s.Discovery, target)
}

func atlasStatus(stop atlas.Stop, s *expedition.Session, target string) string {
	switch {
	case stop.ID == s.Map.ID:
		return "You are here"
	case s.StationDiscovered(stop.ID):
		return "Station found"
	case stop.Knowledge(s.Visited) == atlas.Visited:
		return "Visited"
	case stop.Charted && stop.Station:
		return "Charted station"
	case stop.Charted:
		return "Charted"
	case stop.ID == target:
		return "Contract destination"
	}
	return "Uncharted"
}

var atlasRegion, atlasMarkers *ebiten.Image

func atlasSheet(path string) *ebiten.Image {
	f, err := art.FS.Open("studies/" + path + ".png")
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()
	im, err := png.Decode(f)
	if err != nil {
		log.Fatal(err)
	}
	return ebiten.NewImageFromImage(im)
}

// Resolve both atlas views during Update so scene errors reach RunGame.
func (g *game) prepareAtlas(state menu.AtlasState) error {
	s, a := g.route, g.journey
	var selected, preview string
	if state.Local != nil {
		local := state.Local.(*atlas.Local)
		selected = local.Room.ID
		if dest := local.Points[state.Point].Preview; dest != nil {
			preview = dest.ID
		}
	} else if state.World == nil {
		browse := a.chart.Browse(s.Discovery, s.Map.ID, expeditionGuide(s).target, state.Offset)
		stop := a.chart.Stops[browse.Selected]
		if stop.Knowledge(s.Visited) != atlas.Unknown {
			selected = stop.ID
		}
	}
	return a.prepareScenery(s.Map.ID, selected, preview)
}

func (g *game) drawExpeditionMap(screen *ebiten.Image) bool {
	m, s := g.gate.Menu, g.route
	if s == nil || !m.MapActive() {
		return false
	}
	if atlasRegion == nil {
		atlasRegion = atlasSheet("map-01-region/region")
		atlasMarkers = atlasSheet("map-01-markers/markers")
	}
	state, profile := m.Atlas()
	keys := profile.Glyph
	drawOps(screen, invscreen.Bar(menu.TabNames, m.Tab, keys[settings.L], keys[settings.R]))
	drawOps(screen, invscreen.Panel(image.Rect(4, 34, 484, 314)))
	drawOps(screen, invscreen.Panel(image.Rect(489, 34, 636, 314)))
	drawOps(screen, invscreen.FooterFrame())
	b := blockout{dst: screen}
	owner := g.gate.Owner()
	for i, p := range owner.Prompts {
		if owner.Kind == menu.OwnerReconnect {
			b.label(320, 340, 13, gold, p.Label)
			break
		}
		b.label((2*i+1)*320/len(owner.Prompts), 340, 13, ivory, p.Glyph+"  "+p.Label)
	}
	if state.Local != nil {
		g.drawLocal(b, state)
		return true
	}
	if state.World != nil {
		b.worldMap(state, s)
		return true
	}
	guide := expeditionGuide(s)
	chart := g.journey.chart
	browse := chart.Browse(s.Discovery, s.Map.ID, guide.target, state.Offset)
	if s.Room(chart.Stops[browse.Selected].ID).Location != nil {
		b.connections(s, chart, browse)
	} else {
		var paper ebiten.DrawImageOptions
		paper.GeoM.Translate(10, 40)
		paper.ColorScale.Scale(.8, .83, .9, 1)
		screen.DrawImage(atlasRegion, &paper)
		for _, link := range browse.Links {
			from, to := chart.Stops[link.From], chart.Stops[link.To]
			if s.Room(from.ID).Location != nil || s.Room(to.ID).Location != nil {
				continue
			}
			phase := state.Tick
			if browse.Reverse(link, s.Origin) {
				phase = 119 - phase
			}
			b.atlasPath(from, to, phase, from.Ferry || to.Ferry)
		}
		for i, stop := range chart.Stops {
			if browse.Visible[i] && s.Room(stop.ID).Location == nil {
				b.atlasPoint(stop, stop.ID == s.Map.ID, i == browse.Selected, stop.ID == guide.target, stop.Knowledge(s.Visited) != atlas.Unknown)
			}
		}
		b.plaque(18, 48, 184, 28, 6, dialogueNavy)
		b.label(70, 62, 15, ivory, chart.Title)
		b.label(155, 62, 12, mint, fmt.Sprintf("%d / %d visited", len(s.Visited), len(chart.Progress(s.Visited))))
		b.plaque(213, 273, 256, 26, 6, dialogueNavy)
		b.shape(mint, 225, 282, 237, 282, 231, 291)
		b.label(256, 286, 13, ivory, "You")
		b.dot(296, 286, 6, gold)
		b.dot(296, 286, 4, dialogueNavy)
		b.label(337, 286, 13, ivory, "Selected")
		b.atlasGoal(388, 286)
		b.label(427, 286, 13, ivory, "Contract")

	}
	if browse.Hunt != nil {
		b.atlasHunt(*browse.Hunt, s.World.Progress.Level)
	}
	stop := chart.Stops[browse.Selected]
	title := "Unknown"
	if stop.Knowledge(s.Visited) != atlas.Unknown || stop.ID == guide.target {
		title = s.Name(stop.ID)
	}
	status := atlasStatus(stop, s, guide.target)
	const mid = 562
	b.label(mid, 55, 14, gold, title)
	b.label(mid, 74, 12, mint, status)
	b.plaque(496, 87, 132, 66, 2, copper)
	if stop.Knowledge(s.Visited) != atlas.Unknown {
		g.atlasPreview(screen, stop)
	} else {
		b.rect(498, 89, 128, 62, dialogueNavy)
		b.label(mid, 120, 28, gold, "?")
	}
	b.atlasParagraph(168, atlasDescription(stop, s, guide.target))
	b.line(501, 226, 623, 226, 1, copper)
	b.atlasGoal(mid, 226)
	b.label(mid, 243, 14, gold, guide.title)
	b.atlasParagraph(260, guide.direction)

	return true
}

func huntLevels(h atlas.Hunt, level int) (suggested, you, fit string) {
	suggested = fmt.Sprintf("Suggested Lv %d", h.Min)
	if h.Max != h.Min {
		suggested += fmt.Sprintf("–%d", h.Max)
	}
	you = fmt.Sprintf("You  Lv %d", level)
	fit = "In range"
	if level < h.Min {
		fit = "Below range"
	} else if level > h.Max {
		fit = "Above range"
	}
	return suggested, you, fit
}

// Leave the preview and live contract visible while comparing hunts.
func (b blockout) atlasHunt(h atlas.Hunt, level int) {
	suggested, you, fit := huntLevels(h, level)
	b.plaque(90, 217, 216, 52, 6, gold)
	b.plaque(91, 218, 214, 50, 5, dialogueNavy)
	b.rect(225, 222, 1, 24, copper)
	b.label(158, 227, 13, gold, suggested)
	b.label(158, 240, 12, ivory, h.Encounter)
	b.label(265, 227, 13, ivory, you)
	tone := mint
	if level < h.Min {
		tone = gold
	}
	b.label(265, 240, 12, tone, fit)
	b.rect(98, 248, 200, 1, copper)
	b.label(198, 258, 12, ivory, h.Advice)
}

func (b blockout) atlasParagraph(y int, text string) {
	for i, line := range fonts.Wrap(engineMetrics{}, text, 12, 124) {
		b.label(562, y+i*14, 12, ivory, line)
	}
}

// Use the same landscape layers in miniature. Read the paused clocks and
// clip each layer to the inset so looking ahead never advances a room.
func (g *game) atlasPreview(screen *ebiten.Image, stop atlas.Stop) {
	g.atlasScene(screen, stop, image.Rect(498, 89, 626, 151), .2, 0, 0, false)
}

func (g *game) atlasScene(screen *ebiten.Image, stop atlas.Stop, frame image.Rectangle, scale float64, left, top int, local bool) {
	dst := screen.SubImage(frame).(*ebiten.Image)
	area := g.journey.areas[stop.ID]
	if area == nil {
		dst.Fill(pigment(greySky))
		m := g.route.Room(stop.ID)
		b := blockout{dst: dst, x: frame.Min.X, y: frame.Min.Y}
		y := int(float64(m.Floor-top) * scale)
		b.rect(0, y, frame.Dx(), max(0, frame.Dy()-y), greyFloor)
		for _, e := range m.Exits {
			if g.route.VisibleExit(m.ID, e) {
				x := int(float64(e.X-stop.Camera-left) * scale)
				b.rect(x-2, y-14, 4, 14, mint)
			}
		}
		return
	}
	draw := func(img *ebiten.Image, x, y, opacity int) {
		var op ebiten.DrawImageOptions
		op.Filter = ebiten.FilterLinear
		op.GeoM.Translate(float64(x-left), float64(y-top))
		op.GeoM.Scale(scale, scale)
		op.GeoM.Translate(float64(frame.Min.X), float64(frame.Min.Y))
		op.ColorScale.ScaleAlpha(float32(opacity) / 100)
		dst.DrawImage(img, &op)
	}
	for _, p := range area.place(nil, stop.ID, stop.Camera, g.route) {
		// Keep the glow that hints at the vein out of the route preview.
		if area.study.Scene.Layers[p.Layer].ID == "Heartwood pulse" && !(local && g.route.Vein) {
			continue
		}
		img, x := area.layer(stop.ID, g.route.GateClosed(), p)
		if img == nil {
			continue
		}
		draw(img, x, p.Y, p.Opacity)
	}
	if local && stop.ID == "sluice" {
		sheet, cell := g.journey.wheelCell(g.route.GateClosed())
		wheel := sheet.SubImage(image.Rect(cell*48, 0, (cell+1)*48, 64)).(*ebiten.Image)
		draw(wheel, expedition.GateWheelX-24-stop.Camera, 192, 100)
	}
}

func (b blockout) atlasPath(a, z atlas.Stop, phase int, ferry bool) {
	color := gold
	if ferry {
		color = mint
	}
	point := func(t float64) (int, int) {
		x := float64(a.X) + float64(z.X-a.X)*t
		y := float64(a.Y) + float64(z.Y-a.Y)*t - 36*t*(1-t)
		return int(math.Round(x)), int(math.Round(y))
	}
	for i := 1; i < 12; i++ {
		x, y := point(float64(i) / 12)
		b.dot(x, y, 3, dialogueNavy)
		b.dot(x, y, 2, color)
	}
	x, y := point(float64(phase) / 120)
	b.dot(x, y, 3, ivory)
}

func (b blockout) atlasPoint(stop atlas.Stop, here, selected, goal, known bool) {
	x, y := stop.X, stop.Y
	edge := ivory
	if selected {
		edge = gold
		b.dot(x, y, 16, dialogueNavy)
		b.dot(x, y, 15, gold)
		b.dot(x, y, 13, dialogueNavy)
	}
	b.dot(x, y, 11, edge)
	b.dot(x, y, 10, dialogueNavy)
	if known {
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(float64(x-10), float64(y-10))
		u := stop.Glyph * 20
		b.dst.DrawImage(atlasMarkers.SubImage(image.Rect(u, 0, u+20, 20)).(*ebiten.Image), &op)
	} else {
		b.label(x, y, 14, ivory, "?")
	}
	if here {
		dir := 1
		if stop.LabelDY > 0 {
			dir = -1
		}
		b.shape(dialogueNavy, x-9, y+dir*27, x+9, y+dir*27, x, y+dir*15)
		b.shape(mint, x-7, y+dir*26, x+7, y+dir*26, x, y+dir*17)
	}
	if !known && !goal {
		return
	}
	text := stop.Label
	w := int((engineMetrics{}).Advance(text, 12)) + 14
	if goal {
		w += 15
	}
	y += stop.LabelDY
	b.plaque(x-w/2, y-10, w, 20, 4, edge)
	fill := dialogueNavy
	if selected {
		fill = 0x49304b
	}
	b.plaque(x-w/2+1, y-9, w-2, 18, 3, fill)
	if goal {
		b.atlasGoal(x-w/2+10, y)
		x += 7
	}
	b.label(x, y, 12, edge, text)
}

func (b blockout) atlasGoal(x, y int) {
	b.shape(gold, x-6, y, x, y-6, x+6, y, x, y+6)
	b.shape(ink, x-3, y, x, y-3, x+3, y, x, y+3)
}
