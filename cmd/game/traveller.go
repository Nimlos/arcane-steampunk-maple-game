package main

import (
	"image"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/colorm"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/avatar"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
)

// The V key cycles the look: the grey boxes, which are the default, the
// animated traveller and Dewclaws, and the same over the collision boxes of
// the player and the monsters. The choice is drawing only: the simulation and its commands are the same in each. Setting
// ARCANE_TRAVELLER to 1 starts on the traveller.
const (
	viewKey      = ebiten.KeyV
	travellerEnv = "ARCANE_TRAVELLER"
)

type lookMode int

const (
	lookBox lookMode = iota
	lookTraveller
	lookTravellerBox
	lookCount
)

// traveller holds what drawing the traveller needs: the atlas texture, built
// once, and one animation per room so a room resumes where it paused.
type traveller struct {
	appearance appearance.Look
	revisions  map[string]*ebiten.Image
	history    map[string]*ebiten.Image // A–F, uploaded only for the comparison room
	comparing  bool
	study      travellerview.Study
	switchHeld bool
	atlas      *travellerframes.Atlas
	sheet      *ebiten.Image
	// fx is the overlay strip texture of each effect.
	fx    map[*travellerframes.Effect]*ebiten.Image
	anims [playtest.Count]*travellerview.Anim
	mode  lookMode
	// herds is one creature animation set per room, and sheets one texture
	// per monster kind.
	herds  [playtest.Count]*creatureview.Herd
	sheets map[string]*ebiten.Image
	// scene is the expedition's Glasswater backdrop.
	scene *sceneView
	// selfEffects is the committed "Your effects" intensity, 0 to 100. It
	// scales the opacity of the player's Heavy Strike and Palm Wave overlays
	// only, never the body, the monsters or the hit flashes.
	selfEffects int
}

func newTraveller(s *playtest.Session) (*traveller, error) {
	t, err := loadTraveller()
	if err != nil {
		return nil, err
	}
	if s.Current == playtest.Platform {
		if t.history, err = loadMotion(true, nil); err != nil {
			return nil, err
		}
	}
	if t.scene, err = newSceneView(); err != nil {
		return nil, err
	}
	cur := s.Current
	for r := range playtest.Count {
		s.Current = r
		t.anims[r] = travellerview.New(t.atlas, s.World())
		t.herds[r] = creatureview.New(s.World())
	}
	s.Current = cur
	return t, nil
}

// loadMotion keeps the original character in all historical comparisons.
func loadMotion(historical bool, look *appearance.Look) (map[string]*ebiten.Image, error) {
	gridSheet, study := art.TravellerSheet, travellerview.FieldSheet
	if historical {
		gridSheet, study = art.MotionSheet, travellerview.StudySheet
	}
	motion, err := study()
	if err != nil {
		return nil, err
	}
	if look != nil && !historical {
		motion, err = avatar.Dress("study", motion, *look)
		if err != nil {
			return nil, err
		}
	}
	sheets := map[string]*ebiten.Image{"study": ebiten.NewImageFromImage(motion)}
	if historical {
		_, img, err := travellerframes.Load()
		if err != nil {
			return nil, err
		}
		sheets[""] = ebiten.NewImageFromImage(img)
	}
	for _, grid := range []struct {
		name       string
		cols, rows int
	}{
		{"walk", 12, 1}, {"stride", 29, 1}, {"air", 59, 1}, {"combat", 55, 50},
		{"combat-layers", travellerview.LayerColumns, travellerview.LayerRows},
	} {
		img, err := gridSheet(grid.name, grid.cols, grid.rows)
		if err != nil {
			return nil, err
		}
		if look != nil && !historical {
			img, err = avatar.Dress(grid.name, img, *look)
			if err != nil {
				return nil, err
			}
		}
		sheets[grid.name] = ebiten.NewImageFromImage(img)
	}
	return sheets, nil
}

// The historical playtests keep the original studies for comparison.
func loadTraveller() (*traveller, error) {
	return loadPlayer(nil)
}

func loadPlayer(look *appearance.Look) (*traveller, error) {
	atlas, img, err := travellerframes.FieldAtlas()
	if err != nil {
		return nil, err
	}
	if look != nil {
		img, err = avatar.Dress(avatar.Field, img, *look)
		if err != nil {
			return nil, err
		}
	}
	motion, err := loadMotion(false, look)
	if err != nil {
		return nil, err
	}
	t := &traveller{
		atlas:       atlas,
		revisions:   motion,
		sheet:       ebiten.NewImageFromImage(img),
		sheets:      map[string]*ebiten.Image{},
		study:       travellerview.Spring,
		selfEffects: 100,
	}
	for _, grid := range []struct {
		name       string
		cols, rows int
	}{
		{level.KindOrdinary, 44, 1}, {level.KindTough, 64, 1},
	} {
		img, err := art.MotionSheet(grid.name, grid.cols, grid.rows)
		if err != nil {
			return nil, err
		}
		t.revisions[grid.name] = ebiten.NewImageFromImage(img)
	}
	heavy, palm, err := travellerframes.LoadEffects()
	if err != nil {
		return nil, err
	}
	t.fx = map[*travellerframes.Effect]*ebiten.Image{
		&travellerframes.Heavy: ebiten.NewImageFromImage(heavy),
		&travellerframes.Palm:  ebiten.NewImageFromImage(palm),
	}
	for _, kind := range level.MonsterKinds {
		sh, err := creatureview.Sheet(kind)
		if err != nil {
			return nil, err
		}
		t.sheets[kind] = ebiten.NewImageFromImage(sh)
	}
	if look != nil {
		t.appearance = *look
	}
	return t, nil
}

// Keep combat, movement and the menu on the same live textures. Write only
// the affected regions of each cel, leaving the renderer and clocks in place.
func (t *traveller) dress(look appearance.Look) error {
	if t.appearance == look {
		return nil
	}
	upload := newOutfitUpload()
	defer upload.src.Deallocate()
	for _, name := range []string{avatar.Field, "study", "walk", "air", "stride", "combat", "combat-layers"} {
		dst := t.revisions[name]
		if name == avatar.Field {
			dst = t.sheet
		}
		profile, err := avatar.Load(name)
		if err != nil {
			return err
		}
		if err := upload.apply(dst, profile, look); err != nil {
			return err
		}
	}
	t.appearance = look
	return nil
}

// observe advances the room's animation after its world stepped.
func (t *traveller) observe(room playtest.Room, w *sim.World, c sim.Command) travellerview.Cue {
	step := t.anims[room].Observe(w, c)
	t.herds[room].Observe(w)
	return step
}

// drawMonsters draws each monster's current Dewclaw frame with its anchor at
// the monster's feet, defeated ones too: the defeat pose holds until the
// respawn. The frames carry their own facing, so nothing is mirrored.
func (t *traveller) drawMonsters(dst *ebiten.Image, room playtest.Room, w *sim.World, cam image.Point) {
	for i := range w.Monsters {
		m := &w.Monsters[i]
		p := t.herds[room].Pose(i)
		sheet := t.sheets[m.Kind()]
		frame := p.Frame
		if cell, ok := t.herds[room].Drawing(i); ok {
			sheet, frame = t.revisions[m.Kind()], cell
		}
		src := sheet.SubImage(creatureview.Rect(frame)).(*ebiten.Image)
		op := &ebiten.DrawImageOptions{}
		op.GeoM.Translate(float64(pixels(m.X)-cam.X-creatureview.AnchorX), float64(pixels(m.Y)-cam.Y-creatureview.AnchorY))
		dst.DrawImage(src, op)
	}
}

func (t *traveller) draw(dst *ebiten.Image, room playtest.Room, feet, cam image.Point) {
	t.drawAnim(dst, t.anims[room], feet, cam, t.movement(room), false)
}

// drawAnim mirrors every body layer around the same foot anchor. The
// traveller stays opaque during contact protection. Effects and confirmed
// hit flashes draw once, over the complete pose.
func (t *traveller) drawAnim(dst *ebiten.Image, a *travellerview.Anim, feet, cam image.Point, movement travellerview.Study, rim bool) {
	t.paintPose(dst, a, feet, movement, rim)
	t.drawFlashes(dst, a, cam)
}

func (t *traveller) drawPose(dst *ebiten.Image, a *travellerview.Anim, feet image.Point, movement travellerview.Study) {
	t.paintPose(dst, a, feet, movement, false)
}

func (t *traveller) paintPose(dst *ebiten.Image, a *travellerview.Anim, feet image.Point, movement travellerview.Study, rim bool) {
	body := a.Body(movement)
	sheet := t.sheet
	if movement != travellerview.Spring && t.history != nil {
		sheet = t.history[body.Sheet]
	} else if body.Sheet != "" {
		sheet = t.revisions[body.Sheet]
	}
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Translate(float64(-t.atlas.AnchorX), float64(-t.atlas.AnchorY))
	if a.Facing() < 0 {
		op.GeoM.Scale(-1, 1)
	}
	op.GeoM.Translate(float64(feet.X), float64(feet.Y))
	for _, cell := range body.Cells[:body.Count] {
		var rect image.Rectangle
		if body.Sheet == "" {
			rect = t.atlas.Rect(cell)
		} else {
			cols := sheet.Bounds().Dx() / travellerframes.CellW
			x, y := cell%cols*travellerframes.CellW, cell/cols*travellerframes.CellH
			rect = image.Rect(x, y, x+travellerframes.CellW, y+travellerframes.CellH)
		}
		img := sheet.SubImage(rect).(*ebiten.Image)
		// A thin warm edge keeps the single traversal sprite legible against dark roots.
		if rim && body.Count == 1 {
			var light colorm.ColorM
			light.Scale(0, 0, 0, 0.64)
			light.Translate(1, .86, .54, 0)
			for _, off := range [...]image.Point{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
				edge := colorm.DrawImageOptions{GeoM: op.GeoM}
				edge.GeoM.Translate(float64(off.X), float64(off.Y))
				colorm.DrawImage(dst, img, light, &edge)
			}
		}
		dst.DrawImage(img, op)
	}
	if e, pose := a.Effect(); e != nil && t.selfEffects > 0 {
		// The overlay sits at its approved offset from the foot anchor and
		// mirrors around the same anchor as the traveller.
		eo := &ebiten.DrawImageOptions{}
		eo.GeoM.Translate(float64(e.OffX), float64(e.OffY))
		if a.Facing() < 0 {
			eo.GeoM.Scale(-1, 1)
		}
		eo.GeoM.Translate(float64(feet.X), float64(feet.Y))
		eo.ColorScale.ScaleAlpha(float32(t.selfEffects) / 100)
		dst.DrawImage(t.fx[e].SubImage(e.Rect(pose)).(*ebiten.Image), eo)
	}
}

func (t *traveller) drawFlashes(dst *ebiten.Image, a *travellerview.Anim, cam image.Point) {
	for _, f := range a.Flashes() {
		t.drawFlash(dst, f, a.Facing(), cam)
	}
}

func (t *traveller) drawFlash(dst *ebiten.Image, f travellerview.Flash, dir int, cam image.Point) {
	img := t.sheet.SubImage(t.atlas.Rect(f.Frame)).(*ebiten.Image)
	fo := &ebiten.DrawImageOptions{}
	fo.GeoM.Translate(float64(-travellerview.FlashSparkX), float64(-travellerview.FlashSparkY))
	if dir < 0 {
		fo.GeoM.Scale(-1, 1)
	}
	fo.GeoM.Translate(float64(hud.Pixels(f.X)-cam.X), float64(hud.Pixels(f.Y)-cam.Y))
	dst.DrawImage(img, fo)
}

// The study uses the routed right face button, including the native pad.
// Leave the three drawing modes (V) and all simulation commands intact.
func (t *traveller) cycleStudy(held bool) {
	if held && !t.switchHeld {
		t.study = (t.study + 1) % travellerview.StudyCount
	}
	t.switchHeld = held
}

// Comparisons stay in room 2. Every other room uses the Spring run.
func (t *traveller) movement(room playtest.Room) travellerview.Study {
	if t.comparing && room == playtest.Platform {
		return t.study
	}
	return travellerview.Spring
}
