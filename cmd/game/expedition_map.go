package main

import (
	"fmt"
	"image"
	"image/png"
	"log"
	"math"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"

	"github.com/hajimehoshi/ebiten/v2"
)

// Screen positions on the Commission's illustrated regional chart. The
// order follows the playable exits, including the walkable ferry saloon.
type atlasStop struct {
	id, label, detail            string
	x, y, labelDY, glyph, camera int
}

var atlasRoute = [...]atlasStop{
	{"station", "Station", "Go right through the sunlit arch to the plaza.", 52, 248, 28, 6, 0},
	{"plaza", "Plaza", "Find the clerk just past the crystal fountain.", 76, 158, -28, 2, 0},
	{"terminal", "Terminal", "Board under the bright arch by the koi’s head.", 161, 185, -28, 4, 160},
	{"cabin", "Koi Ferry", "When the ship docks, use the door on the left.", 245, 175, 28, 3, 320},
	{"landing", "Landing", "Ferry to the left. Follow the pier right to the trail.", 352, 185, 28, 4, 0},
	{"reedbank", "Reedbank", "Dewclaws patrol the bank. Head east past the willow.", 426, 123, 28, 5, 960},
	{"orchard", "Orchard", "Dormice feed below the picking shelves. Follow the roots east.", 354, 84, 28, 5, 320},
	{"sluice", "Sluice", "Two ledges overlook the river ram and broken iris.", 246, 94, -28, 1, 320},
}

type atlasGuide struct {
	target, title, direction string
}

func expeditionGuide(s *expedition.Session) atlasGuide {
	j := s.Quests
	for _, id := range j.Tracker() {
		if id == "" {
			continue
		}
		q, _ := j.Quest(id)
		target := ""
		switch {
		case j.Ready(id):
			target = "landing"
		case id == expedition.ContractID:
			target = "reedbank"
		case id == expedition.OrchardContractID:
			target = "orchard"
		case id == expedition.SluiceContractID:
			target = "sluice"
		}
		return atlasGuide{target, q.Title, j.ActiveObjective(id)}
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

// The Commission knows the transport line. Beyond the pier, reveal visited
// hunts and the next unknown stop. A contract may name a goal in advance
// without revealing its terrain, creatures or the intervening names.
func chartStops(s *expedition.Session, target string) (here, count int) {
	count = 5
	for i, stop := range atlasRoute {
		if stop.id == s.Map.ID {
			here = i
		}
		if stop.id == target {
			count = max(count, i+1)
		}
		if s.Visited[stop.id] {
			count = max(count, i+2)
		}
	}
	return here, min(count, len(atlasRoute))
}

func (stop atlasStop) known(s *expedition.Session) bool {
	switch stop.id {
	case "reedbank", "orchard", "sluice":
		return s.Visited[stop.id]
	}
	return true
}

func (stop atlasStop) description(s *expedition.Session, target string) string {
	if !stop.known(s) {
		return "Visit this area to add its landscape to the chart."
	}
	if target == "landing" || target == "plaza" {
		switch stop.id {
		case "sluice":
			return "Cross the ram’s path and head left to the orchard."
		case "orchard":
			return "Take the high path west to Reedbank Trail."
		case "reedbank":
			return "Head left along the bank to the pier."
		case "terminal":
			if target == "plaza" {
				return "Take the arch on the left back to the plaza."
			}
		}
	}
	if stop.id == "plaza" && target != "" && target != "plaza" {
		return "The koi pennant marks the way to the terminal."
	}
	if stop.id == "cabin" && s.Map.ID == "cabin" {
		to := "Glasswater"
		if s.Origin == "landing" {
			to = "Caelbridge"
		}
		if s.Elapsed >= expedition.ArrivalTick {
			return "Docked at " + to + ". Use the left door."
		}
		return "Bound for " + to + ". Leave by the left door after docking."
	}
	return stop.detail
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
	guide := expeditionGuide(s)
	here, n := chartStops(s, guide.target)
	index := ((here+state.Offset)%n + n) % n
	var paper ebiten.DrawImageOptions
	paper.GeoM.Translate(10, 40)
	paper.ColorScale.Scale(.8, .83, .9, 1)
	screen.DrawImage(atlasRegion, &paper)
	for i := 1; i < n; i++ {
		phase := state.Tick
		if i <= here {
			phase = 119 - phase
		}
		if s.Map.ID == "cabin" && (i == 3 || i == 4) {
			phase = state.Tick
			if s.Origin == "landing" {
				phase = 119 - phase
			}
		}
		b.atlasPath(atlasRoute[i-1], atlasRoute[i], phase, i == 3 || i == 4)
	}
	for i, stop := range atlasRoute[:n] {
		b.atlasPoint(stop, i == here, i == index, stop.id == guide.target, stop.known(s))
	}
	b.plaque(18, 48, 184, 28, 6, dialogueNavy)
	b.label(70, 62, 15, ivory, "Glasswater")
	b.label(155, 62, 12, mint, fmt.Sprintf("%d / %d visited", len(s.Visited), len(atlasRoute)))
	b.plaque(213, 273, 256, 26, 6, dialogueNavy)
	b.shape(mint, 225, 282, 237, 282, 231, 291)
	b.label(256, 286, 13, ivory, "You")
	b.dot(296, 286, 6, gold)
	b.dot(296, 286, 4, dialogueNavy)
	b.label(337, 286, 13, ivory, "Selected")
	b.atlasGoal(388, 286)
	b.label(427, 286, 13, ivory, "Contract")

	stop := atlasRoute[index]
	title, status := "Unknown", "Uncharted"
	if stop.known(s) || stop.id == guide.target {
		title = s.Name(stop.id)
	}
	switch {
	case index == here:
		status = "You are here"
	case s.Visited[stop.id]:
		status = "Visited"
	case stop.known(s):
		status = "Charted"
	case stop.id == guide.target:
		status = "Contract destination"
	}
	const mid = 562
	b.label(mid, 55, 14, gold, title)
	b.label(mid, 74, 12, mint, status)
	b.plaque(496, 87, 132, 66, 2, copper)
	if stop.known(s) {
		g.atlasPreview(screen, stop)
	} else {
		b.rect(498, 89, 128, 62, dialogueNavy)
		b.label(mid, 120, 28, gold, "?")
	}
	b.atlasParagraph(168, stop.description(s, guide.target))
	b.line(501, 226, 623, 226, 1, copper)
	b.atlasGoal(mid, 226)
	b.label(mid, 243, 14, gold, guide.title)
	b.atlasParagraph(260, guide.direction)
	if g.gate.Holding() {
		b.label(320, 340, 13, gold, "Reconnect the controller and release every button")
		return true
	}
	toggle := "Tab"
	if profile == settings.Controller {
		toggle = "Back"
	}
	b.label(70, 340, 13, ivory, "← →   Browse")
	b.label(192, 340, 13, ivory, keys[settings.A]+"   Find me")
	b.label(320, 340, 13, ivory, keys[settings.B]+"   Character")
	b.label(452, 340, 13, ivory, keys[settings.L]+" / "+keys[settings.R]+"   Tabs")
	b.label(572, 340, 13, ivory, toggle+"   Close")
	return true
}

func (b blockout) atlasParagraph(y int, text string) {
	for i, line := range fonts.Wrap(engineMetrics{}, text, 12, 124) {
		b.label(562, y+i*14, 12, ivory, line)
	}
}

// Use the same landscape layers in miniature. Read the paused clocks and
// clip each layer to the inset so looking ahead never advances a room.
func (g *game) atlasPreview(screen *ebiten.Image, stop atlasStop) {
	dst := screen.SubImage(image.Rect(498, 89, 626, 151)).(*ebiten.Image)
	area := g.journey.areas[stop.id]
	for _, p := range area.place(nil, stop.id, stop.camera, g.route) {
		img, x := area.layer(stop.id, g.route.GateClosed(), p)
		if img == nil {
			continue
		}
		var op ebiten.DrawImageOptions
		op.Filter = ebiten.FilterLinear
		op.GeoM.Translate(float64(x), float64(p.Y))
		op.GeoM.Scale(.2, .2)
		op.GeoM.Translate(498, 89)
		op.ColorScale.ScaleAlpha(float32(p.Opacity) / 100)
		dst.DrawImage(img, &op)
	}
}

func (b blockout) atlasPath(a, z atlasStop, phase int, ferry bool) {
	color := gold
	if ferry {
		color = mint
	}
	point := func(t float64) (int, int) {
		x := float64(a.x) + float64(z.x-a.x)*t
		y := float64(a.y) + float64(z.y-a.y)*t - 36*t*(1-t)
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

func (b blockout) atlasPoint(stop atlasStop, here, selected, goal, known bool) {
	x, y := stop.x, stop.y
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
		u := stop.glyph * 20
		b.dst.DrawImage(atlasMarkers.SubImage(image.Rect(u, 0, u+20, 20)).(*ebiten.Image), &op)
	} else {
		b.label(x, y, 14, ivory, "?")
	}
	if here {
		dir := 1
		if stop.labelDY > 0 {
			dir = -1
		}
		b.shape(dialogueNavy, x-9, y+dir*27, x+9, y+dir*27, x, y+dir*15)
		b.shape(mint, x-7, y+dir*26, x+7, y+dir*26, x, y+dir*17)
	}
	if !known && !goal {
		return
	}
	text := stop.label
	w := int((engineMetrics{}).Advance(text, 12)) + 14
	if goal {
		w += 15
	}
	y += stop.labelDY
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
