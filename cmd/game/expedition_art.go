package main

import (
	"errors"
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
	"github.com/hajimehoshi/ebiten/v2/vector"
)

type landscape struct {
	files     fs.FS
	scenePath string
	study     *scenestudy.Study
	textures  [][]*ebiten.Image
	placed    []scenestudy.Placement
	tick      int
	hoistRest int // room tick when the last signal ended
	guide     guidePose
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
	resident [3]*landscape // live room, local map and portal preview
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
		if id == expedition.FernPools {
			path = "scenes/fern-pools/game.json"
		} else if room.Site != nil {
			var files fs.FS = art.Hunts
			scene := id
			if room.Location != nil {
				scene = room.Location.Scene
				if room.Location.Authored {
					files = art.FS
				}
			}
			path = "scenes/" + scene + "/game.json"
			_, err := fs.Stat(files, path)
			if errors.Is(err, fs.ErrNotExist) && room.Location != nil && room.Location.Authored {
				// Towns can share the studio layout when the game needs no overrides.
				path = "scenes/" + scene + "/scene.json"
				_, err = fs.Stat(files, path)
			}
			if err != nil {
				return nil, err
			}
			a.areas[id] = &landscape{files: files, scenePath: path}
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
	if err := a.prepareScenery(s.Map.ID, "", ""); err != nil {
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
// The opening route shares a loader. Each on-demand location owns its
// images, even when a town and a hunting ground use the same drawing.
func (a *expeditionArt) prepareScenery(live, selected, preview string) error {
	next := [3]*landscape{a.areas[live], a.areas[selected], a.areas[preview]}
	for _, old := range a.resident {
		if old == nil || old.scenePath == "" || slices.Contains(next[:], old) {
			continue
		}
		for _, frames := range old.textures {
			for _, img := range frames {
				img.Deallocate()
			}
		}
		old.study, old.textures, old.placed = nil, nil, nil
	}
	a.resident = next
	for _, l := range next {
		if l == nil || l.scenePath == "" || l.study != nil {
			continue
		}
		study, err := scenestudy.LoadLayers(l.files, l.scenePath, view.Width, view.Height)
		if err != nil {
			return fmt.Errorf("expedition: %s: %w", l.scenePath, err)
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
	signalling := s.HoistTick() >= 0
	fromX := source.Player.X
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
		case expedition.Keelward, expedition.Veyra:
			_, x, _, _ := s.Speaker()
			visitor := pixels(source.Player.X)
			space := 17
			if id == expedition.Veyra {
				space = 54
			}
			area.guide.listen(x, visitor, space)
			area.speaker.observe(visitor-area.guide.watchAt, false)
		}
	}
	if talking || s.Dialogue != nil {
		if id == expedition.Veyra && s.HoistTick() == 0 {
			// Turn from the listener to the cart before raising the claw.
			area.speaker = speakerLook{}
		}
		return
	}
	if source.Restarted {
		clear(a.herds)
		for _, l := range a.areas {
			l.tick, l.hoistRest = 0, 0
			l.guide = guidePose{}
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
			if signalling && s.HoistTick() < 0 {
				area.hoistRest = area.tick
			}
		}
		if source == s.World {
			step = a.player.Observe(source, c)
			if id == expedition.Keelward || id == expedition.Veyra {
				area.guide.step(source.Player.X != fromX || !source.Player.Grounded, s.HoistTick() >= 0)
			}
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
				case expedition.Keelward, expedition.Veyra:
					dx -= area.guide.shift
				}
				area.speaker.observe(dx, area.conductor.greeted || area.steward.greeted)
			}
		} else if id == "landing" {
			area.steward = stewardPose{}
			area.speaker = speakerLook{}
		} else if id == expedition.Keelward || id == expedition.Veyra {
			area.guide = guidePose{}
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

// Mirror about the centre of the cell so the boots and desk stay put.
func (look speakerLook) pose(layer string, width int, frame *int) ebiten.GeoM {
	var m ebiten.GeoM
	if !look.near {
		return m
	}
	facingRight := false
	switch layer {
	case "NPC clerk":
		*frame = 0 // Quill still, eyes up.
	case "NPC conductor", "NPC steward", "NPC captain":
	case "NPC Edda":
		facingRight = true
	default:
		return m
	}
	if look.right != facingRight {
		m.Scale(-1, 1)
		m.Translate(float64(width), 0)
	}
	return m
}

// The field and atlas share the same room time and interactive poses.
func (a *landscape) place(dst []scenestudy.Placement, id string, cam int, s *expedition.Session) []scenestudy.Placement {
	ms := a.tick * 1000 / sim.TicksPerSecond
	if id == expedition.Keelward || id == expedition.Veyra {
		ps := a.study.Place(dst, cam, ms)
		// Looking at the other city on the atlas must never trigger its hoist.
		tick := -1
		if id == s.Map.ID {
			tick = s.HoistTick()
		}
		if id == expedition.Veyra {
			a.market(ps, cam, tick, s)
			return ps
		}
		// The last 20 poses of each strip play together on a fresh signal.
		// Use only the leading loop at rest, including in a remote preview.
		idle := (a.tick - a.hoistRest + scenestudy.AmbientTicks) % scenestudy.AmbientTicks / poseTicks
		for i, p := range ps {
			var loop int
			switch a.study.Scene.Layers[p.Layer].ID {
			case "Regulator":
				loop = 20
			case "NPC captain":
				ps[i].X += a.guide.shift
				loop = 40
			default:
				continue
			}
			ps[i].Frame = idle % loop
			if tick >= 0 {
				ps[i].Frame = loop + tick/poseTicks
			}
		}
		return ps
	}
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
		if p.Opacity == 0 {
			continue
		}
		var op ebiten.DrawImageOptions
		l := &a.study.Scene.Layers[p.Layer]
		op.GeoM = a.speaker.pose(l.ID, a.study.Sprites[p.Layer].W, &p.Frame)
		img, x := a.layer(s.Map.ID, s.GateClosed(), p)
		if img == nil {
			continue
		}
		// Wheel and boot shadows move with the load, including the last
		// few pixels as the platform comes level with the street.
		for _, sh := range l.Shadows {
			k := l.ScalePct()
			c := sh.Color
			c.A = uint8(int(c.A) * p.Opacity / 100)
			vector.FillRect(dst, float32(x+(sh.X*k+50)/100), float32(p.Y+(sh.Y*k+50)/100),
				float32(max(1, (sh.W*k+50)/100)), float32(max(1, (sh.H*k+50)/100)), c, false)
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
	if x, ok := a.talkTarget(s); ok {
		idle, _ := t.atlas.Tag("Idle")
		frame := idle.First
		if s.Dialogue == nil && a.player.State() == travellerview.Idle {
			frame = a.player.Frame()
		}
		var op ebiten.DrawImageOptions
		op.GeoM = t.dialogueTransform(feet, x-cam, a.player.Facing())
		dst.DrawImage(t.sheet.SubImage(t.atlas.Rect(frame)).(*ebiten.Image), &op)
		return
	}
	t.drawAnim(dst, a.player, feet, image.Pt(cam, 0), travellerview.Spring, s.Map.Site != nil)
}

func (a *expeditionArt) talkTarget(s *expedition.Session) (int, bool) {
	if s.Map.ID == expedition.Keelward || s.Map.ID == expedition.Veyra {
		x := a.areas[s.Map.ID].guide.watchAt
		return x, x != 0
	}
	if s.Dialogue == nil {
		return 0, false
	}
	_, x, _, ok := s.Speaker()
	return x, ok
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
