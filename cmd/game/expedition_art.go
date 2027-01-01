package main

import (
	"fmt"
	"image"
	"image/png"
	"io/fs"
	"slices"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
)

type landscape struct {
	huntPath  string
	study     *scenestudy.Study
	textures  [][]*ebiten.Image
	placed    []scenestudy.Placement
	tick      int
	conductor conductorPose
	usher     usherPose
	steward   stewardPose
	speaker   speakerLook
}

// A room owns its monster animation clock. The traveller starts a fresh
// animation at each arrival so it can't interpolate a stride across a door.
type expeditionArt struct {
	chart    *atlas.Chart
	hud      fieldHUD
	areas    map[string]*landscape
	hunts    [3]*landscape // live room, local map and portal preview
	player   *travellerview.Anim
	herds    map[*sim.World]*creatureview.Herd
	species  map[string]*ebiten.Image
	feeder   *ebiten.Image
	dispatch *ebiten.Image
	gangway  *ebiten.Image
	boxes    bool

	wheel      *ebiten.Image
	wheelTicks int // remaining in the one-shot turn
}

func newExpeditionArt(s *expedition.Session, t *traveller) (*expeditionArt, error) {
	chart, err := atlas.Load(s.Route())
	if err != nil {
		return nil, err
	}
	a := &expeditionArt{chart: chart, areas: make(map[string]*landscape), herds: make(map[*sim.World]*creatureview.Herd), species: make(map[string]*ebiten.Image)}
	loader := scenestudy.NewLoader(art.FS)
	uploaded := make(map[*image.NRGBA]*ebiten.Image)
	for _, room := range s.Route() {
		if room.Grey() {
			continue
		}
		id := room.ID
		path := "scenes/expedition-" + id + "/scene.json"
		if room.Location != nil && room.Location.Authored {
			path = "scenes/" + id + "/game.json"
		} else if id == expedition.FernPools {
			path = "scenes/fern-pools/game.json"
		} else if room.Site != nil {
			scene := id
			if room.Location != nil {
				scene = room.Location.Scene
			}
			path = "scenes/" + scene + "/game.json"
			if _, err := fs.Stat(art.Hunts, path); err != nil {
				return nil, err
			}
			a.areas[id] = &landscape{huntPath: path}
			continue
		}
		study, err := loader.LoadLayers(path, view.Width, view.Height)
		if err != nil {
			return nil, err
		}
		l := &landscape{}
		l.upload(study, uploaded)
		a.areas[id] = l
	}
	if err := a.prepareHunts(s.Map.ID, "", ""); err != nil {
		return nil, err
	}
	for name, file := range map[string]string{"Dormouse": "bellfruit-dormouse/dormouse", "River ram": "sluice-river-ram/ram"} {
		sheet, err := loadStudySheet(file, creatureview.Frames*creatureview.CellW, creatureview.CellH)
		if err != nil {
			return nil, err
		}
		a.species[name] = sheet
	}
	a.feeder, err = loadStudySheet("expedition-feeder/feeder", 288, 64)
	if err != nil {
		return nil, err
	}
	a.wheel, err = loadStudySheet("caelbridge-wheel/lock", 576, 64)
	if err != nil {
		return nil, err
	}
	a.dispatch, err = loadStudySheet("caelbridge-dispatch/dispatch", 568, 140)
	if err != nil {
		return nil, err
	}
	gangway, err := decodeStudySheet("caelbridge-gangway/gangway", 80, 24)
	if err != nil {
		return nil, err
	}
	a.gangway = ebiten.NewImageFromImage(gangway)
	a.hud, err = newFieldHUD(gangway)
	if err != nil {
		return nil, err
	}
	a.arrive(s.World, t)
	return a, nil
}

// Keep each room's clock and poses even when its scenery is out of view.
// Only the opening route shares a loader across rooms. Each hunt owns its
// images so evicting it cannot invalidate another room's textures.
func (a *expeditionArt) prepareHunts(live, selected, preview string) error {
	next := [3]*landscape{a.areas[live], a.areas[selected], a.areas[preview]}
	for _, old := range a.hunts {
		if old == nil || old.huntPath == "" || slices.Contains(next[:], old) {
			continue
		}
		for _, frames := range old.textures {
			for _, img := range frames {
				img.Deallocate()
			}
		}
		old.study, old.textures, old.placed = nil, nil, nil
	}
	a.hunts = next
	for _, l := range next {
		if l == nil || l.huntPath == "" || l.study != nil {
			continue
		}
		study, err := scenestudy.LoadLayers(art.Hunts, l.huntPath, view.Width, view.Height)
		if err != nil {
			return fmt.Errorf("expedition: %s: %w", l.huntPath, err)
		}
		l.upload(study, make(map[*image.NRGBA]*ebiten.Image))
	}
	return nil
}

func (l *landscape) upload(study *scenestudy.Study, uploaded map[*image.NRGBA]*ebiten.Image) {
	l.study = study
	for i, sp := range study.Sprites {
		frames := make([]*ebiten.Image, len(sp.Frames))
		for j, f := range sp.Frames {
			if uploaded[f] == nil {
				uploaded[f] = ebiten.NewImageFromImage(f)
			}
			frames[j] = uploaded[f]
		}
		l.textures = append(l.textures, frames)
		// Placement only needs the sizes and clip after upload.
		study.Sprites[i].Frames = nil
	}
}

func loadStudySheet(file string, w, h int) (*ebiten.Image, error) {
	img, err := decodeStudySheet(file, w, h)
	if err != nil {
		return nil, err
	}
	return ebiten.NewImageFromImage(img), nil
}

func decodeStudySheet(file string, w, h int) (image.Image, error) {
	f, err := art.FS.Open("studies/" + file + ".png")
	if err != nil {
		return nil, err
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		return nil, err
	}
	if img.Bounds() != image.Rect(0, 0, w, h) {
		return nil, fmt.Errorf("expedition: invalid %s sheet %v", file, img.Bounds())
	}
	return img, nil
}

func (a *expeditionArt) arrive(w *sim.World, t *traveller) {
	a.wheelTicks = 0
	a.player = travellerview.New(t.atlas, w)
	if a.herds[w] == nil {
		a.herds[w] = creatureview.New(w)
	}
}

func (a *expeditionArt) step(s *expedition.Session, c sim.Command, t *traveller) (step travellerview.Cue, advanced bool) {
	id := s.Map.ID
	source, choosing, area := s.World, s.World.Choice.Open, a.areas[id]
	talking := s.Dialogue != nil
	closed := s.GateClosed()
	s.Step(c)
	// The confirmation sits above the wheel. Let the turn play through
	// that message and its dismissal while the room and patrol stay still.
	if id == "sluice" && !closed && s.GateClosed() {
		a.wheelTicks = wheelTurnTicks
	} else if a.wheelTicks > 0 && !choosing && !source.Choice.Open {
		a.wheelTicks--
	}
	if s.Dialogue != nil {
		switch id {
		case "station":
			area.conductor.listen()
		case "landing":
			area.steward.listen()
		}
	}
	if talking || s.Dialogue != nil {
		return
	}
	if source.Restarted {
		clear(a.herds)
		for _, l := range a.areas {
			l.tick = 0
			l.conductor = conductorPose{}
			l.usher = usherPose{}
			l.steward = stewardPose{}
			l.speaker = speakerLook{}
		}
	} else if !choosing && !source.Choice.Open {
		advanced = true
		a.herds[source].Observe(source)
		if area != nil {
			area.tick = (area.tick + 1) % scenestudy.AmbientTicks
		}
		if source == s.World {
			step = a.player.Observe(source, c)
			if s.Map.ID == "terminal" {
				for _, exit := range s.Exits() {
					if exit.To == "cabin" {
						area.usher.step(pixels(source.Player.X)-exit.X, source.Player.Grounded)
					}
				}
			}
			if name, x, _, _ := s.Speaker(); name != "" {
				dx := pixels(source.Player.X) - x
				switch id {
				case "station":
					area.conductor.step(-dx, source.Player.Grounded)
				case "landing":
					area.steward.step(dx, source.Player.Grounded)
				}
				area.speaker.observe(dx, area.conductor.greeted || area.steward.greeted)
			}
		} else if id == "landing" {
			area.steward = stewardPose{}
			area.speaker = speakerLook{}
		}
	}
	if source != s.World {
		a.arrive(s.World, t)
	}
	return
}

// A speaker notices the traveller before the talk prompt appears. Keep
// attention through small steps at the boundary and hold the last facing
// when both people occupy the same column.
type speakerLook struct {
	near, right bool
}

func (look *speakerLook) observe(dx int, greeted bool) {
	switch {
	case greeted || dx >= -48 && dx <= 48:
		look.near = true
	case dx < -64 || dx > 64:
		*look = speakerLook{}
	}
	if look.near && dx != 0 {
		look.right = dx > 0
	}
}

// The three speakers face left in their strips. Mirror about the centre
// of the cell so the boots and the clerk's desk anchor stay put.
func (look speakerLook) pose(layer string, width int, frame *int) ebiten.GeoM {
	var m ebiten.GeoM
	if !look.near {
		return m
	}
	switch layer {
	case "NPC clerk":
		*frame = 0 // Quill still, eyes up.
	case "NPC conductor", "NPC steward":
	default:
		return m
	}
	if look.right {
		m.Scale(-1, 1)
		m.Translate(float64(width), 0)
	}
	return m
}

// All three views use room time for ambient animation. Only the panorama
// and the door follow the voyage clock, which stops at the dock.
func (a *landscape) place(dst []scenestudy.Placement, id string, cam int, s *expedition.Session) []scenestudy.Placement {
	ms := a.tick * 1000 / sim.TicksPerSecond
	if id != "cabin" || s.Map.ID != "cabin" {
		return a.study.Place(dst, cam, ms)
	}
	ps := a.study.Place(dst, s.WindowX(), ms)
	for i, p := range ps {
		if a.study.Scene.Layers[p.Layer].ID != "Left door" {
			continue
		}
		ps[i].Frame = 0
		if s.Elapsed >= expedition.ArrivalTick {
			ps[i].Frame = 1
		}
		break
	}
	return ps
}

func (a *landscape) draw(dst *ebiten.Image, cam int, s *expedition.Session) {
	a.placed = a.place(a.placed, s.Map.ID, cam, s)
	for _, p := range a.placed {
		var op ebiten.DrawImageOptions
		op.GeoM = a.speaker.pose(a.study.Scene.Layers[p.Layer].ID, a.study.Sprites[p.Layer].W, &p.Frame)
		img, x := a.layer(s.Map.ID, s.GateClosed(), p)
		if img == nil {
			continue
		}
		op.GeoM.Translate(float64(x), float64(p.Y))
		op.ColorScale.ScaleAlpha(float32(p.Opacity) / 100)
		dst.DrawImage(img, &op)
	}
}

// layer applies world changes to both the playable view and the atlas inset.
func (a *landscape) layer(id string, closed bool, p scenestudy.Placement) (*ebiten.Image, int) {
	if id == "station" && a.study.Scene.Layers[p.Layer].ID == "NPC conductor" {
		p.Frame = a.conductor.frame()
	} else if id == "terminal" && a.study.Scene.Layers[p.Layer].ID == "NPC usher" {
		p.Frame = a.usher.frame()
	} else if id == "landing" && a.study.Scene.Layers[p.Layer].ID == "NPC steward" {
		p.Frame = a.steward.frame()
	}
	img := a.textures[p.Layer][p.Frame]
	if p.X >= view.Width || p.X+img.Bounds().Dx() <= 0 {
		return nil, 0
	}
	// The two curtains share one transparent layer. The west channel
	// feeds the orchard. The eastern river still flows after closure.
	if closed {
		switch a.study.Scene.Layers[p.Layer].ID {
		case "Spillways":
			const split = 528 // centre of the broken iris on the 960px layer
			img = img.SubImage(image.Rect(split, 0, img.Bounds().Max.X, img.Bounds().Max.Y)).(*ebiten.Image)
			p.X += split
		case "West mist":
			if id == "sluice" {
				return nil, 0
			}
		case "Violet current", "Rind sap", "Core sap":
			if id == "orchard" {
				return nil, 0
			}
		}
	}
	return img, p.X
}

func (a *expeditionArt) drawActors(dst *ebiten.Image, s *expedition.Session, t *traveller, cam int) {
	w := s.World
	herd := a.herds[w]
	for i := range w.Monsters {
		m := &w.Monsters[i]
		pose := herd.Pose(i)
		// The dormice and Dewclaws share stats but have different drawings.
		sheet := a.species[s.Map.Patrols[i].Name]
		frame := pose.Frame
		if sheet == nil {
			sheet = t.sheets[m.Kind()]
			if cell, ok := herd.Drawing(i); ok {
				sheet, frame = t.revisions[m.Kind()], cell
			}
		}
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(float64(pixels(m.X)-cam-creatureview.AnchorX), float64(pixels(m.Y)-creatureview.AnchorY))
		dst.DrawImage(sheet.SubImage(creatureview.Rect(frame)).(*ebiten.Image), &op)
	}
	feet := image.Pt(pixels(w.Player.X)-cam, pixels(w.Player.Y))
	// Settle a running stride for conversation without moving the traveller.
	if s.Dialogue != nil {
		if _, x, _, ok := s.Speaker(); ok {
			idle, _ := t.atlas.Tag("Idle")
			var op ebiten.DrawImageOptions
			op.GeoM = t.dialogueTransform(feet, x-cam, a.player.Facing())
			dst.DrawImage(t.sheet.SubImage(t.atlas.Rect(idle.First)).(*ebiten.Image), &op)
			return
		}
	}
	t.drawAnim(dst, a.player, feet, image.Pt(cam, 0), travellerview.Spring, s.Map.Site != nil)
}

// Face the speaker in screen space, keeping the same foot anchor as drawAnim.
// When both anchors coincide, keep the direction of approach.
func (t *traveller) dialogueTransform(feet image.Point, speakerX, facing int) ebiten.GeoM {
	var m ebiten.GeoM
	m.Translate(float64(-t.atlas.AnchorX), float64(-t.atlas.AnchorY))
	if speakerX < feet.X || (speakerX == feet.X && facing < 0) {
		m.Scale(-1, 1)
	}
	m.Translate(float64(feet.X), float64(feet.Y))
	return m
}

// feederCell draws a single part of the expedition prop sheet at native scale.
func (a *expeditionArt) feederCell(dst *ebiten.Image, src image.Rectangle, x, y int) {
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(x), float64(y))
	dst.DrawImage(a.feeder.SubImage(src).(*ebiten.Image), &op)
}

const wheelTurnTicks = 12 * poseTicks

func (a *expeditionArt) wheelCell(closed bool) (*ebiten.Image, int) {
	if a.wheelTicks > 0 {
		return a.wheel, (wheelTurnTicks - a.wheelTicks) / poseTicks
	}
	if closed {
		return a.feeder, 1
	}
	return a.feeder, 0
}

func (a *expeditionArt) fieldProps(dst *ebiten.Image, s *expedition.Session, cam int) {
	switch s.Map.ID {
	case "sluice":
		// The wheel stands to the left of the operator at the lookout arch.
		sheet, frame := a.wheelCell(s.GateClosed())
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(float64(expedition.GateWheelX-24-cam), 192)
		dst.DrawImage(sheet.SubImage(image.Rect(frame*48, 0, (frame+1)*48, 64)).(*ebiten.Image), &op)
		for _, pos := range a.areas["sluice"].placed {
			if a.areas["sluice"].study.Scene.Layers[pos.Layer].ID != "Spillways" {
				continue
			}
			if s.GateClosed() {
				a.feederCell(dst, image.Rect(96, 0, 144, 64), pos.X+354, 74)
			} else {
				a.feederCell(dst, image.Rect(156, 4, 180, 28), pos.X+366, 75)
			}
			a.feederCell(dst, image.Rect(156, 36, 180, 60), pos.X+644, 121)
		}
	case "landing":
		if s.Quests.Status(expedition.SluiceContractID) == quest.Completed {
			a.feederCell(dst, image.Rect(240, 0, 288, 64), 280-cam, 192)
			a.feederCell(dst, image.Rect(240, 0, 288, 64), 309-cam, 192)
		}
	case "station":
		if s.Quests.Status(expedition.SluiceContractID) == quest.Completed {
			a.feederCell(dst, image.Rect(192, 0, 240, 64), 285-cam, s.Map.Floor-64)
		}
	}
}
