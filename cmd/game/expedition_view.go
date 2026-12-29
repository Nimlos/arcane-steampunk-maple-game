package main

import (
	"fmt"
	"image"
	"image/color"
	"strings"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/vector"
)

// This blockout keeps all interactive geometry at its collision size. The
// backdrop consists of flat landmarks for testing orientation and sightlines.
type blockout struct {
	dst  *ebiten.Image
	x, y int // local origin in screen pixels
}

const (
	ink    = 0x221e39
	slate  = 0x41385e
	copper = 0xc47646
	gold   = 0xffc971
	ivory  = 0xfff4d1
	mint   = 0x86efd4
	lilac  = 0xab80dd
	lake   = 0x4a92ac
	fern   = 0x39757a
)

func pigment(hex int) color.NRGBA {
	return color.NRGBA{R: byte(hex >> 16), G: byte(hex >> 8), B: byte(hex), A: 255}
}

func (b blockout) rect(x, y, w, h, c int) {
	vector.FillRect(b.dst, float32(b.x+x), float32(b.y+y), float32(w), float32(h), pigment(c), false)
}

func (b blockout) dot(x, y, r, c int) {
	vector.FillCircle(b.dst, float32(b.x+x), float32(b.y+y), float32(r), pigment(c), false)
}

func (b blockout) line(x, y, u, v, width, c int) {
	vector.StrokeLine(b.dst, float32(b.x+x), float32(b.y+y), float32(b.x+u), float32(b.y+v), float32(width), pigment(c), false)
}

func (b blockout) label(x, y, size, c int, name string) {
	drawHUDLabel(b.dst, combathud.Label{X: float64(b.x + x), Y: float64(b.y + y), Size: float64(size), Color: pigment(c), Text: name})
}

func (g *game) drawExpedition(screen *ebiten.Image) {
	s := g.route
	f := hud.BuildAt(s.World, s.CameraX(), 0)
	world := screen.SubImage(hud.World).(*ebiten.Image)
	b := blockout{dst: world, x: -f.CamX}
	ui := blockout{dst: screen}
	console := &g.journey.hud
	showField := s.Dialogue == nil && f.Choice == nil
	focus := -1
	if showField && g.gate.Menu.TrackerVisible() {
		focus = g.shortcut.focused(s.Quests)
	}
	if area := g.journey.areas[s.Map.ID]; area != nil && !g.journey.boxes {
		area.draw(world, f.CamX, s)
		g.journey.fieldProps(world, s, f.CamX)
	} else {
		b.backdrop(s)
		b.terrain(s)
	}
	if !g.journey.boxes {
		console.instruments(ui, s.World)
		minimap := g.gate.Menu.MinimapVisible()
		if showField && minimap {
			console.drawMinimap(ui, s)
		}
		if focus >= 0 {
			console.drawSeals(ui, s.Quests, focus, minimap)
		}
	}
	if f.Choice == nil {
		b.signs(s, g.journey)
	}
	// Passers-by on the shelves and jumping travellers stay in front.
	if x, y, visible, near := s.Core(); visible && !s.World.Choice.Open {
		b.fieldMarker(x, y, "Bitten core", "Inspect", near)
	}
	if x, y, action, near := s.SluiceTarget(); action != "" && s.Dialogue == nil && !s.World.Choice.Open {
		name := "Watch ledge"
		if action == "Gate" {
			name = "Gate wheel"
		}
		b.fieldMarker(x, y, name, action, near)
	}
	if g.journey.boxes {
		b.actors(s)
		drawFeedback(world, f)
	} else {
		g.journey.drawActors(world, s, g.look, f.CamX)
		// Illustrated attacks already show their reach and impact.
		placeFieldBars(s.World, f)
		for _, mb := range f.Monsters {
			drawBar(world, mb.Bar)
		}
		if showField {
			console.drawWarnings(blockout{dst: world}, s.World, f)
		}
	}
	b.conversation(s, g.journey)
	if f.Choice != nil {
		blockout{dst: world}.fieldChoice(s.World, f.Choice, g.journey.dispatch)
	}
	drawRestart(world, f.Restart)
	if g.journey.boxes {
		strip := blockout{dst: screen, y: view.StripTop}
		strip.status(s, f, g.gate.Menu.TrackerVisible())
		return
	}
	console.drawNavigation(ui, s, focus)
	console.drawActions(ui, s, f, focus >= 0)
}

func (b blockout) terrain(s *expedition.Session) {
	m := s.Map
	base, lip := slate, gold
	if len(m.Patrols) > 0 {
		base, lip = 0x274758, 0xace49a
	}
	b.rect(0, m.Floor, m.Width, view.WorldHeight-m.Floor, base)
	b.rect(0, m.Floor, m.Width, 3, lip)
	b.rect(0, m.Floor+4, m.Width, 2, ink)
	for x := -b.x / 32 * 32; x < view.Width-b.x; x += 32 {
		b.rect(x, m.Floor+6, 2, 12, ink)
		b.rect(x+15, m.Floor+18, 2, 24, ink)
	}
	for _, e := range m.Shelves {
		left, right, y := e[0], e[1], e[2]
		if right+b.x <= 0 || left+b.x >= view.Width {
			continue
		}
		b.rect(left, y, right-left, 10, base)
		b.rect(left, y, right-left, 3, lip)
		for x := left + 8; x < right; x += 16 {
			b.rect(x, y+9, 4, 4+(x*13)%11, fern)
		}
	}
}

// Keep the clock, fork and boarding hall visible. The
// HUD carries destination text, leaving just the marker above the plate.
func compactSigns(id string) bool {
	return id == "station" || id == "plaza" || id == "terminal" || id == "cabin" || id == "landing"
}

// In a room with two exits the player can walk past both exits. List the nearer
// plate first when the two markers are on the same side.
func exitDirections(s *expedition.Session, left, right string) string {
	exits := s.Exits()
	if len(exits) < 2 {
		return toward(s, left, right)
	}
	x := s.World.Player.X
	if x < (min(exits[0].X, exits[1].X)-expedition.ExitHalfWidth)*sim.Unit {
		return "Right   " + left + " and " + right
	}
	if x > (max(exits[0].X, exits[1].X)+expedition.ExitHalfWidth)*sim.Unit {
		return "Left   " + right + " and " + left
	}
	return "Left  " + left + "     Right  " + right
}

// The enamel indicator sits on the door frame. At a berth it lines
// up with the arch on the same hull, regardless of quay height.
func signHeight(room, to string) int {
	switch {
	case room == "cabin":
		return 79
	case room == "terminal" && to == "plaza":
		// Seat the casing on the kiosk canopy, clear of the clock.
		return 115
	case to == "cabin":
		return 89
	case room == "plaza" && to == "terminal":
		return 60
	default:
		return 71
	}
}

func (b blockout) travelSign(sheet *ebiten.Image, x, y int, ready bool) {
	cell := image.Rect(0, 0, 40, 24)
	if ready {
		cell = cell.Add(image.Pt(40, 0))
	}
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(b.x+x-20), float64(y-12))
	b.dst.DrawImage(sheet.SubImage(cell).(*ebiten.Image), &op)
}

func (b blockout) signs(s *expedition.Session, art *expeditionArt) {
	near, ok := s.AtExit()
	for _, e := range s.Exits() {
		x, y := e.X, s.Map.Floor
		if x+b.x < 0 || x+b.x >= view.Width {
			continue
		}
		ready := ok && near == e
		c := 0x73caff
		if ready {
			c = gold
		}
		b.rect(x-expedition.ExitHalfWidth, y, 2*expedition.ExitHalfWidth, 5, c)
		if compactSigns(s.Map.ID) {
			b.travelSign(art.gangway, x, y-signHeight(s.Map.ID, e.To), ready)
			continue
		}
		name := s.Name(e.To)
		if ready {
			name = "UP   " + name
		}
		w := int((engineMetrics{}).Advance(name, 13)) + 30
		l := min(max(x-w/2, 4-b.x), view.Width-4-w-b.x)
		top := y - 96
		b.rect(l, top, w, 23, ink)
		b.dot(l+10, top+11, 4, c)
		b.label(l+w/2+6, top+11, 13, ivory, name)
		b.line(x-6, top+28, x, top+34, 3, c)
		b.line(x+6, top+28, x, top+34, 3, c)
	}
}

func (b blockout) actors(s *expedition.Session) {
	w := s.World
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed {
			continue
		}
		l, t, r, d := m.Bounds()
		x, y, width, height := pixels(l), pixels(t), pixels(r)-pixels(l), pixels(d)-pixels(t)
		c := 0xe76546
		if m.Chasing {
			c = 0xd53858
		}
		if m.Stagger > 0 {
			c = ivory
		}
		b.rect(x, y, width, height, ink)
		b.rect(x+2, y+2, width-4, height-4, c)
		face := pixels(m.X) + m.Dir*(width/2-5)
		eye := y + height/2
		switch s.Map.Patrols[i].Name {
		case "River ram":
			if m.Pause > 0 {
				eye += 6
			}
			b.dot(face-m.Dir*8, eye-5, 8, gold)
			b.dot(face-m.Dir*8, eye-5, 4, ink)
		case "Dormouse":
			b.dot(pixels(m.X)-m.Dir*5, y+5, 4, 0xbfe977)
		case "Dewclaw":
			b.rect(face-2, y+1, 4, 3, gold)
		}
		b.rect(face-2, eye-2, 4, 4, ink)
		b.rect(face-1, eye-1, 2, 2, ivory)
	}
	p := w.Player
	x, y := pixels(p.X-w.Body.Width/2), pixels(p.Y-w.Body.Height)
	width, height := pixels(w.Body.Width), pixels(w.Body.Height)
	c := mint
	if p.Protected > 0 {
		c = 0xff776a
	}
	b.rect(x, y, width, height, ink)
	b.rect(x+2, y+2, width-4, height-8, c)
	b.rect(x+2, y+8, width-4, 9, ink)
	b.rect(pixels(p.X)+p.Facing*5-3, y+10, 6, 5, ivory)
	b.rect(x, y+18, width, 4, gold)
	b.rect(x+2, y+height-13, width-4, 3, slate)
}

func expeditionVitals(f hud.Frame) string {
	label := "HP  " + f.HPText + "     " + f.MPText
	if fonts.Fits(engineMetrics{}, label, 13, 168) {
		return label
	}
	// Keep both current values visible even with unusually large pools.
	hp, _, _ := strings.Cut(f.HPText, "/")
	mp, _, _ := strings.Cut(f.MPText, "/")
	return "HP  " + hp + "     " + mp
}

func expeditionSkillHint(skill sim.Skill, p *hud.Prompt) string {
	if p.Button != hud.SkillButtonLabel {
		return fmt.Sprintf("%s %s/%s %s", skill, p.Button, p.Key, p.Status)
	}
	return fmt.Sprintf("%s   %s %s    %s", skill, p.Button, p.Key, p.Status)
}

// Keep travel and combat status below the world. The highest jump leaves
// less than eight pixels at the top of the frame.
func (b blockout) status(s *expedition.Session, f hud.Frame, showTracker bool) {
	b.rect(0, 0, view.Width, view.Height-view.StripTop, ink)
	b.rect(0, 0, view.Width, 2, copper)
	for _, x := range []int{185, 401} {
		b.rect(x, 10, 1, 34, slate)
	}
	g := s.World.Progress
	b.label(94, 16, 13, ivory, expeditionVitals(f))
	b.rect(18, 26, 152, 5, slate)
	b.rect(18, 26, hud.Fill(f.Player.HP, f.Player.MaxHP, 152), 5, 0xff8167)
	b.label(94, 42, 12, gold, fmt.Sprintf("Lv %d     XP %d / %d", g.Level, g.XP, s.World.Progression.Level1XP))
	nameY, noteY, nameSize := 17, 38, 17
	if showTracker {
		// Each job unlocks after the previous report leaves the tracker.
		for _, row := range s.Quests.TrackerModel() {
			if row.ID == "" {
				continue
			}
			nameY, noteY, nameSize = 11, 27, 15
			goal := fmt.Sprintf("Reedbank   Dewclaw  %d/%d", row.Progress, row.Goal)
			switch {
			case s.Quests.Ready(row.ID):
				goal = "Report at Glasswater Landing"
			case row.ID == expedition.SluiceContractID:
				goal = s.SluiceHint()
			case row.ID == expedition.OrchardContractID:
				goal = s.OrchardHint()
			}
			b.label(293, 43, 12, gold, fmt.Sprintf("%d   %s", row.Number, goal))
			break
		}
	}
	b.label(293, nameY, nameSize, ivory, s.Map.Name)
	note := "Safe stop"
	primary, secondary := "Move  Left / Right    Jump  A / Space", "Travel  Up     Menu  Back / Tab"
	if len(s.Map.Patrols) > 0 {
		note = "Hunt   /   " + s.Map.Patrols[0].Name
		primary = "Jump  A / Space     Attack  X / J"
		if s.Map.ID == "reedbank" && s.Vein {
			note = "Hidden vein discovered"
		}
		if s.Map.ID == "sluice" && pixels(s.World.Player.X) >= s.Map.Width-160 {
			note = "Lookout   /   Return left"
			if s.GateClosed() {
				note = "Feeder shut   /   Return left"
			}
			if _, _, action, near := s.SluiceTarget(); action == "Gate" {
				note = "Lookout arch"
				if near {
					note = "UP   Gate wheel"
				}
			} else if action == "Watch" {
				note = "Climb ledges on left"
			}
		}
		if g.Level == 0 && g.XP > 0 && g.XP < s.World.Progression.Level1XP {
			secondary = fmt.Sprintf("%d XP to first skill   ·   Menu Back / Tab", s.World.Progression.Level1XP-g.XP)
		}
	}
	interact := ""
	if _, _, _, near := s.Core(); near {
		interact = "Inspect fruit"
	}
	if _, _, action, near := s.SluiceTarget(); near {
		interact = action
	}
	if interact != "" {
		primary = "Up   " + interact + "     X / J   Attack"
		secondary = "Jump   A / Space     Menu   Back / Tab"
	}
	if f.Choice != nil {
		primary = fmt.Sprintf("Skill points    %d  →  %d", g.SkillPoints, g.SkillPoints-1)
		secondary = "Menu   Back / Tab"
	} else if s.World.CanChoose() {
		secondary = "Choose skill   Start / Enter"
	} else if len(s.Map.Patrols) > 0 && f.Skill != nil {
		secondary = expeditionSkillHint(g.Skill, f.Skill)
	}
	if s.Map.ID == "cabin" {
		t := s.Elapsed
		switch {
		case t < expedition.CountdownTicks:
			note = fmt.Sprintf("Departure in %d s", (expedition.CountdownTicks-t+sim.TicksPerSecond-1)/sim.TicksPerSecond)
		case t < expedition.ArrivalTick:
			note = "To Glasswater"
			if s.Origin == "landing" {
				note = "To Caelbridge"
			}
			b.rect(199, 51, 188, 2, slate)
			b.rect(199, 51, 188*(t-expedition.CountdownTicks)/(expedition.ArrivalTick-expedition.CountdownTicks), 2, mint)
		default:
			note = "Docked   /   Exit on the left"
		}
	}
	switch s.Map.ID {
	case "station":
		if len(s.Exits()) == 0 {
			note = ""
		} else if s.World.Player.X > (s.Map.Exits[0].X+expedition.ExitHalfWidth)*sim.Unit {
			note = "Left   Founders’ Plaza"
		} else {
			note = "Right   Founders’ Plaza"
		}
	case "plaza":
		note = exitDirections(s, "Station", "Ferry")
	case "terminal":
		note = exitDirections(s, "Plaza", "Glasswater")
	case "landing":
		note = exitDirections(s, "Ferry", "Reedbank")
	}
	noteColor := mint
	if compactSigns(s.Map.ID) {
		if exit, ok := s.AtExit(); ok {
			target := s.Name(exit.To)
			if exit.To == "cabin" {
				target = exit.Via
			}
			note, noteColor = "UP   "+target, gold
		}
	}
	if s.Dialogue != nil {
		q, _ := s.Quests.Quest(s.Dialogue.Contract)
		primary = q.Title
		switch s.Quests.Status(q.ID) {
		case quest.Available:
			secondary = "Contract offered"
			if q.ID == expedition.ContractID && s.Map.ID != "plaza" {
				primary, secondary = "Conversation", "Menu   Back / Tab"
			}
		case quest.Active:
			secondary = "Contract active"
			if s.Quests.Ready(q.ID) {
				secondary = "Ready to report"
			}
		case quest.Completed:
			secondary = "Contract complete"
		}
	}
	b.label(293, noteY, 13, noteColor, note)
	b.label(520, 17, 13, ivory, primary)
	b.label(520, 38, 13, gold, secondary)
}
