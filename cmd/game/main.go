// Command game runs the game. It turns the keyboard and gamepad into one
// simulation command per tick and draws the simulation's state.
//
// The connected world starts at Central Station in Caelbridge. Tap Up at a
// marked exit to travel. ARCANE_EXPEDITION=caelbridge selects the isolated
// eight-map trip. Set it to terminal for the ferry, landing for the orchard job,
// current for the last contract, or reedbank, orchard or sluice for practice.
//
// ARCANE_EXPEDITION=machinist or vanguard opens that Reedbank job trial directly.
// ARCANE_EXPEDITION=ferns opens the H3 traversal playtest.
// J or the left face button talks in town and attacks in a hunt. At level 1,
// choose Heavy Strike or Palm Wave in Skills or with Enter or Start in the
// field. Use the learned skill with L or the top face button. Tab or Back
// pauses play for the menu. LB and RB move between tabs. Hold R or Start for
// one second to restart from the selected start. V toggles the blockout.
//
// ARCANE_EXPEDITION=pump opens the pumping-station playtest. Here 1, 2 and
// 3 select the expedition, platform practice and the small-monster arena.
// LB and RB cycle rooms. Restart affects only the current room. V cycles
// the grey box, the illustrated Traveller and the collision view. K removes
// the nearest monster until it respawns. Keys 4, 6, 7 and 8 open the scene,
// Settings preview, Settings cabinet and combat HUD studies respectively.
package main

import (
	"image"
	"image/color"
	"log"
	"os"
	"strings"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/machinist"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/vanguard"
	"arcanesteampunk/internal/view"
)

// tuningEnv names the environment variable that points the game at a tuning
// JSON file on disk, read instead of the built-in data/tuning.json.
const tuningEnv = "ARCANE_TUNING"

// mapEnv names the environment variable that points the game at a Tiled map on
// disk, read instead of the built-in data/maps/box-expedition.tmj.
const mapEnv = "ARCANE_MAP"

// stickDeadZone is how far the stick must tilt before the player walks.
const stickDeadZone = 0.3

var (
	backgroundColor = color.Gray{Y: 48}
	groundColor     = color.Gray{Y: 96}
	playerColor     = color.Gray{Y: 192}
	// protectedColor is the player's box while a contact hit protects them.
	protectedColor = color.RGBA{R: 232, G: 150, B: 150, A: 255}
	// The monsters' boxes, one color per kind, and the band on the side each
	// one faces.
	monsterColors = map[string]color.Color{
		level.KindOrdinary: color.RGBA{R: 200, G: 150, B: 60, A: 255},
		level.KindTough:    color.RGBA{R: 160, G: 56, B: 48, A: 255},
	}
	facingColor = color.Gray{Y: 24}
	// The outline of the swing's attack box: dim while it winds up, bright
	// on its impact tick, which also draws the hit's burst. A miss's dashes
	// are dimmer.
	swingColor  = color.RGBA{R: 120, G: 170, B: 210, A: 255}
	impactColor = color.RGBA{R: 230, G: 240, B: 255, A: 255}
	missColor   = color.Gray{Y: 200}
	// A skill's swing is outlined in brass, so it reads apart from a basic
	// swing.
	skillSwingColor = color.RGBA{R: 210, G: 170, B: 80, A: 255}
	// The skill slot's text dims while the skill can't be used.
	dimTextColor = color.Gray{Y: 110}
	// The skill choice: the panel, an option's box, and the selected one.
	panelColor    = color.Gray{Y: 16}
	optionColor   = color.Gray{Y: 90}
	selectedColor = color.RGBA{R: 230, G: 196, B: 80, A: 255}
	selectedFill  = color.RGBA{R: 60, G: 50, B: 24, A: 255}
	// The HUD strip and the health bars.
	stripColor     = color.Gray{Y: 24}
	stripEdgeColor = color.Gray{Y: 150}
	barBorderColor = color.Gray{Y: 8}
	barEmptyColor  = color.Gray{Y: 60}
	barFillColor   = color.RGBA{R: 220, G: 110, B: 100, A: 255}
	// The progress strip: the empty and earned parts of the XP bar and the
	// level square, and the unspent skill and attribute points.
	xpEmptyColor    = color.Gray{Y: 72}
	xpColor         = color.RGBA{R: 230, G: 196, B: 80, A: 255}
	skillPointColor = color.RGBA{R: 120, G: 210, B: 230, A: 255}
	attrPointColor  = color.RGBA{R: 140, G: 220, B: 120, A: 255}
)

// The progress strip's layout, in pixels: its top-left corner, the size of
// the level square and of each point's square, the XP bar's width, and the
// gap between parts.
const (
	progressX, progressY = 4, 4
	progressSquare       = 4
	progressBarWidth     = 64
	progressGap          = 2
)

// attackKey swings the melee attack on the keyboard.
const attackKey = ebiten.KeyJ

// attackButton swings the melee attack on a gamepad: the left face button.
const attackButton = ebiten.StandardGamepadButtonRightLeft

// skillKey and skillButton use the learned skill: L, and the top face button
// (Y on a standard layout).
const (
	skillKey    = ebiten.KeyL
	skillButton = ebiten.StandardGamepadButtonRightTop
)

// The skill choice's buttons: Enter or Start opens it, Enter or the bottom
// face button (A) confirms, and Escape or the right face button (B) cancels.
const (
	menuKey       = ebiten.KeyEnter
	menuButton    = ebiten.StandardGamepadButtonCenterRight
	confirmButton = ebiten.StandardGamepadButtonRightBottom
	cancelKey     = ebiten.KeyEscape
	cancelButton  = ebiten.StandardGamepadButtonRightRight
)

// restartKey and restartButton restart the expedition when held: R, and
// Start, which also opens the skill choice.
const (
	restartKey    = ebiten.KeyR
	restartButton = menuButton
)

// debugRemoveKey removes the monster nearest the player.
const debugRemoveKey = ebiten.KeyK

type game struct {
	crash      *crashLog
	title      *splash
	session    *playtest.Session
	route      *expedition.Session
	helpHeld   bool
	journey    *expeditionArt
	fitting    fittingRoom
	machinist  *machinist.Game
	vanguard   *vanguard.Game
	sound      *gameSound
	gate       *menu.Router
	pads       menu.PadWatch
	gamepadIDs []ebiten.GamepadID
	pad        *padInput
	study      studyScreen
	proof      proofScreen
	preview    previewScreen
	cabinet    settingsProof
	combat     hudStudy
	shortcut   journalShortcut
	settingsUI settingsScreen
	look       *traveller
	chord      chord.Guard
	focusSeen  bool
}

type splash struct {
	frame *ebiten.Image
	ticks int
}

func (g *game) titleActive() bool {
	if g.title == nil {
		return false
	}
	g.title.ticks++
	if g.title.ticks <= 2*sim.TicksPerSecond && !g.skipTitle() {
		return true
	}
	// Let the first action reach the game on the same tick.
	g.title = nil
	return false
}

func (g *game) skipTitle() bool {
	if len(inpututil.AppendJustPressedKeys(nil)) > 0 || inpututil.IsMouseButtonJustPressed(ebiten.MouseButtonLeft) ||
		len(inpututil.AppendJustPressedTouchIDs(nil)) > 0 || (g.pad != nil && g.pad.current.Buttons != 0) {
		return true
	}
	for _, id := range g.gamepadIDs {
		if len(inpututil.AppendJustPressedGamepadButtons(id, nil)) > 0 {
			return true
		}
	}
	return false
}

// The chord modifiers on a standard layout: ZL and ZR, the lower front
// buttons.
const (
	chordZLButton = ebiten.StandardGamepadButtonFrontBottomLeft
	chordZRButton = ebiten.StandardGamepadButtonFrontBottomRight
)

// applyChord runs the pad's raw buttons through the chord guard and adds what
// it lets through to c: ordinary face actions, the modifiers and the chord
// face. A tick without the window focus lets nothing through, and whatever is
// held then needs a fresh press.
func (g *game) applyChord(c *sim.Command, raw chord.Raw) {
	focused := ebiten.IsFocused()
	g.focusSeen = g.focusSeen || focused
	raw.Blocked = g.focusSeen && !focused
	chordInto(c, g.chord.Step(raw))
}

// chordInto adds the guard's output to c.
func chordInto(c *sim.Command, o chord.Out) {
	c.Attack = c.Attack || o.Plain[chord.Left]
	c.Skill = c.Skill || o.Plain[chord.Top]
	c.Cancel = c.Cancel || o.Plain[chord.Right]
	c.ZL, c.ZR = o.ZL, o.ZR
	c.Face = sim.Face(o.Chord)
}

// Set only in the standalone browser playtest.
var expeditionHelpOpen func() bool

func (g *game) Update() error {
	g.recordArea()
	var sound soundTick
	if g.sound != nil {
		defer g.sound.update(g.gate.Menu, &sound)
	}
	if g.route != nil && expeditionHelpOpen != nil && expeditionHelpOpen() {
		// Hold input until neutral on return, including a held gamepad.
		if g.machinist.Active() {
			g.machinist.Suspend()
		}
		if g.vanguard.Active() {
			g.vanguard.Suspend()
		}
		g.helpHeld = true
		return nil
	}
	g.gamepadIDs = ebiten.AppendGamepadIDs(g.gamepadIDs[:0])
	if g.machinist.Active() {
		return g.updateMachinist()
	}
	if g.vanguard.Active() {
		return g.updateVanguard()
	}
	if g.route != nil {
		if g.gate.Menu.Quests != g.route.Quests {
			// Restart creates a new run, with its starting kit.
			g.gate.Menu.UseLiveJournal(g.route.Quests)
		}
		g.gate.Menu.SyncKit(expeditionKit(g.route))
	}
	// Room shortcuts are edge-triggered. Consume the entire menu tick,
	// including opening and closing, before checking for room switches.
	cmd, raw := readCommand(g.gamepadIDs)
	buttons := readMenu(g.gamepadIDs, g.gate.Menu.SettingsActive())
	wasSettings := g.gate.Menu.SettingsActive()
	g.pad.tick(g.gamepadIDs, &cmd, &buttons, &raw, wasSettings)
	if g.titleActive() {
		return nil
	}
	g.applyChord(&cmd, raw)
	if g.gate.Menu.CharacterActive() || g.gate.Menu.SkillsActive() || g.gate.Menu.JournalActive() {
		readCharacter(&buttons)
	}
	if wasSettings {
		g.settingsUI.pointer(&buttons)
		buttons.SettingsInput.Disconnected = len(g.gamepadIDs) < g.settingsUI.pads
	}
	g.settingsUI.pads = len(g.gamepadIDs)
	connected := g.pads.Update(len(g.gamepadIDs), len(inpututil.AppendPressedKeys(nil)) > 0)
	if g.route != nil && !g.prepareJournal(cmd, &buttons, readSealKeys()) {
		return nil
	}
	c, play := g.gate.Route(cmd, buttons, connected)
	g.pad.routed(c, g.gate.Menu.Open)
	if g.route != nil && g.gate.Menu.TakeMachinistRequest() {
		return g.openMachinist()
	}
	if g.route != nil && g.gate.Menu.TakeVanguardRequest() {
		return g.openVanguard()
	}
	if g.route != nil && g.gate.Menu.CharacterActive() {
		if err := g.updateFitting(); err != nil {
			return err
		}
	}
	if g.route != nil && g.gate.Menu.Open {
		// A quest can be abandoned in the Journal. Re-evaluate the speaker
		// on the next talk press instead of resuming a stale offer.
		g.route.Dialogue = nil
	}
	if g.look != nil {
		g.look.selfEffects = g.gate.Menu.SelfEffects()
	}
	if g.gate.Menu.SettingsActive() {
		if !wasSettings {
			g.settingsUI.view = menu.NewSettingsView(engineMetrics{})
			g.settingsUI.slider = nil
		}
		return g.settingsUI.update(g.gate.Menu.Settings)
	}
	// The expedition has its own HUD and skips the playtest's study shortcuts.
	if g.route != nil {
		g.journey.hud.controls(c, buttons.Device)
		if g.openTrackedQuest(c, buttons, play) {
			return nil
		}
		if !play {
			if g.gate.Menu.MapActive() {
				state, _ := g.gate.Menu.Atlas()
				return g.prepareAtlas(state)
			}
			return nil
		}
		if inpututil.IsKeyJustPressed(viewKey) {
			g.journey.boxes = !g.journey.boxes
		}
		w, area := g.route.World, g.route.Map
		from := w.Player.Feet()
		step, advanced := g.journey.step(g.route, c, g.look)
		if area != g.route.Map {
			g.recordArea()
		}
		if s := g.sound; s != nil {
			sound.live, sound.area = !w.Choice.Open && fieldAudio(g.route.Map), g.route.Map.ID
			if w != g.route.World {
				s.reset(w.Restarted)
			}
			// A lethal contact returns the player to the city on this
			// tick. Read the old world's confirmed results exactly once.
			if advanced && fieldAudio(area) && (w == g.route.World || w.HitBy >= 0) {
				sound.cues = s.events.observe(w, area, g.journey.herds[w], step, from)
				sound.cues.hoist(g.route)
				if area.ID == "station" && !g.journey.boxes {
					sound.platform = g.journey.areas[area.ID]
				}
			}
		}
		if g.gate.Menu.Quests != g.route.Quests {
			// Restart creates a new run, including a new quest journal.
			g.gate.Menu.UseLiveJournal(g.route.Quests)
		}
		return g.journey.prepareScenery(g.route.Map.ID, "", "")
	}
	if g.gate.Menu.TakeHUDRequest() {
		g.combat.view(g.gate.Menu, g.combat.input(buttons, g.gamepadIDs))
		return nil
	}
	var hudIn combathud.Input
	if g.combat.open || inpututil.IsKeyJustPressed(hudStudyKey) {
		hudIn = g.combat.input(buttons, g.gamepadIDs)
	}
	if !play {
		g.combat.update(g.gate.Menu, hudIn, false)
		return nil
	}
	if g.combat.update(g.gate.Menu, hudIn, true) {
		return nil
	}
	if g.preview.update() {
		return nil
	}
	if g.study.update(c.Move) {
		return nil
	}
	if g.proof.update() {
		return nil
	}
	if g.cabinet.update() {
		return nil
	}
	if inpututil.IsKeyJustPressed(viewKey) {
		g.look.mode = (g.look.mode + 1) % lookCount
	}
	room := g.roomInput()
	if room != g.session.Current {
		g.session.Current = room
		if g.sound != nil {
			g.sound.reset(false)
			sound.live = !g.session.World().Choice.Open
		}
		return nil
	}
	if room == playtest.Platform && g.look.comparing {
		g.look.cycleStudy(c.Cancel || ebiten.IsKeyPressed(ebiten.KeyM))
	}
	w := g.session.World()
	from, choosing := w.Player.Feet(), w.Choice.Open
	g.session.Step(c)
	if room == playtest.Expedition {
		g.gate.Menu.ObserveExpedition(w.SpringReached, w.Restarted)
		g.look.scene.step()
	}
	step := g.look.observe(room, w, c)
	if s := g.sound; s != nil {
		sound.live = !w.Choice.Open
		if w.Restarted {
			s.reset(true)
		} else if !choosing && sound.live {
			sound.cues = s.events.observe(w, nil, g.look.herds[room], step, from)
		}
	}
	return nil
}

// readCommand reads the devices. A tilted stick wins over the arrow keys. The
// gamepad's ZL, ZR and face buttons come back as raw, for the chord guard: the
// gamepad faces swing, use the skill and cancel only through it.
func readCommand(gamepads []ebiten.GamepadID) (sim.Command, chord.Raw) {
	var raw chord.Raw
	// A press shorter than a tick shows only as just pressed.
	key := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || inpututil.IsKeyJustPressed(k) }
	c := sim.Command{
		Up:            key(ebiten.KeyArrowUp),
		Jump:          key(ebiten.KeySpace),
		Attack:        key(attackKey),
		Skill:         key(skillKey),
		Menu:          key(menuKey),
		Confirm:       key(menuKey),
		Cancel:        key(cancelKey),
		Restart:       key(restartKey),
		RemoveNearest: inpututil.IsKeyJustPressed(debugRemoveKey),
	}
	dpad := 0
	for _, id := range gamepads {
		button := func(b ebiten.StandardGamepadButton) bool {
			return ebiten.IsStandardGamepadButtonPressed(id, b) || inpututil.IsStandardGamepadButtonJustPressed(id, b)
		}
		if ebiten.IsStandardGamepadButtonPressed(id, confirmButton) {
			c.Jump = true
		}
		raw.Face[chord.Left] = raw.Face[chord.Left] || button(attackButton)
		raw.Face[chord.Top] = raw.Face[chord.Top] || button(skillButton)
		raw.Face[chord.Right] = raw.Face[chord.Right] || button(cancelButton)
		raw.ZL = raw.ZL || button(chordZLButton)
		raw.ZR = raw.ZR || button(chordZRButton)
		c.Up = c.Up || button(ebiten.StandardGamepadButtonLeftTop) || ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical) <= -stickDeadZone
		c.Menu = c.Menu || button(menuButton)
		c.Confirm = c.Confirm || button(confirmButton)
		c.Restart = c.Restart || button(restartButton)
		if button(ebiten.StandardGamepadButtonLeftLeft) {
			dpad--
		}
		if button(ebiten.StandardGamepadButtonLeftRight) {
			dpad++
		}
		switch x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal); {
		case x <= -stickDeadZone:
			c.Move = -1
		case x >= stickDeadZone:
			c.Move = 1
		}
	}
	if c.Move == 0 {
		if ebiten.IsKeyPressed(ebiten.KeyArrowLeft) {
			dpad--
		}
		if ebiten.IsKeyPressed(ebiten.KeyArrowRight) {
			dpad++
		}
		c.Move = max(-1, min(dpad, 1))
	}
	return c, raw
}

func (g *game) Draw(screen *ebiten.Image) {
	if g.machinist.Active() {
		g.machinist.Draw(screen)
		return
	}
	if g.vanguard.Active() {
		g.vanguard.Draw(screen)
		return
	}
	if g.title != nil {
		screen.DrawImage(g.title.frame, nil)
		return
	}
	if g.helpHeld && (expeditionHelpOpen == nil || !expeditionHelpOpen()) {
		defer func() {
			fillRect(screen, image.Rect(140, 145, 500, 177), panelColor)
			blockout{dst: screen}.label(320, 161, 15, ivory, "Release all controls to resume")
		}()
	}
	if g.gate.Menu.SettingsActive() {
		g.settingsUI.draw(screen)
		return
	}
	if g.gate.Menu.Open {
		if g.drawExpeditionProfile(screen) || g.drawExpeditionMap(screen) || g.drawExpeditionReference(screen) {
			return
		}
		g.drawMenu(screen, g.gate)
		return
	}
	if g.route != nil {
		g.drawExpedition(screen)
		if g.gate.Holding() {
			fillRect(screen, image.Rect(140, 145, 500, 174), panelColor)
			ebitenutil.DebugPrintAt(screen, "Reconnect controller and release all buttons", 154, 151)
		}
		return
	}
	if g.combat.open {
		g.combat.draw(screen, g.gate.Menu)
		return
	}
	if g.preview.open {
		g.preview.draw(screen)
		return
	}
	if g.study.open {
		g.study.draw(screen)
		return
	}
	if g.proof.open {
		g.proof.draw(screen)
		return
	}
	if g.cabinet.open {
		g.cabinet.draw(screen)
		return
	}
	w := g.session.World()
	f := hud.Build(w)
	// The world and its feedback draw only into the viewport above the strip.
	world := screen.SubImage(hud.World).(*ebiten.Image)
	drawWorld(world, w, f, g.look, g.session.Current)
	drawFeedback(world, f)
	drawRooms(world, g.session.Current)
	if g.session.Current != playtest.Platform {
		drawProgress(world, w.Progress, w.Progression)
	} else {
		if g.look.comparing {
			ebitenutil.DebugPrintAt(world, "MOTION   "+g.look.study.String()+"     M / RIGHT FACE   CHANGE", 189, 30)
		}
		flag := playtest.Turnaround()
		x, y := flag.X-f.CamX, flag.Y-f.CamY
		fillRect(world, image.Rect(x, y-48, x+2, y), selectedColor)
		fillRect(world, image.Rect(x, y-48, x+22, y-36), selectedColor)
	}
	drawChoice(world, f.Choice)
	drawSpring(world, f.Spring)
	drawRestart(world, f.Restart)
	drawStrip(screen.SubImage(hud.Strip).(*ebiten.Image), f, g.session.Current)
}

// drawWorld draws the terrain, the monsters, and the player into dst, the
// world viewport, with the camera at (f.CamX, f.CamY).
func drawWorld(dst *ebiten.Image, w *sim.World, f hud.Frame, look *traveller, room playtest.Room) {
	dst.Fill(backgroundColor)
	m, p, b := w.Map, w.Player, w.Body
	camX, camY := f.CamX, f.CamY

	// The Glasswater scene's art replaces the grey terrain.
	art := look.sceneActive(room, m)
	if art {
		look.scene.draw(dst, camX, camY)
	}

	// Draw only the tiles in the viewport.
	ts := m.TileSize
	for ty := max(0, camY/ts); ty <= min(m.H-1, (camY+view.WorldHeight)/ts); ty++ {
		for tx := max(0, camX/ts); tx <= min(m.W-1, (camX+view.WorldWidth)/ts); tx++ {
			if !art && m.SolidAt(tx, ty) {
				x, y := tx*ts-camX, ty*ts-camY
				fillRect(dst, image.Rect(x, y, x+ts, y+ts), groundColor)
			}
		}
	}

	// In the illustrated looks the monsters are Dewclaws. The collision look
	// keeps each monster's box as an outline over its sprite.
	if look.mode != lookBox {
		look.drawMonsters(dst, room, w, image.Pt(camX, camY))
	}
	// A monster is a box of its kind's color, with a dark band on the side
	// it faces so the player can read where it walks next.
	const band = 3
	for i := range w.Monsters {
		mo := &w.Monsters[i]
		if mo.Removed {
			continue
		}
		l, t, r, b := mo.Bounds()
		box := image.Rect(pixels(l)-camX, pixels(t)-camY, pixels(r)-camX, pixels(b)-camY)
		if look.mode == lookTraveller {
			continue
		}
		if look.mode == lookTravellerBox {
			outline(dst, box, impactColor)
			continue
		}
		fillRect(dst, box, monsterColors[mo.Kind()])
		// A bright inset leaves the silhouette and direction visible.
		if mo.Stagger > 0 {
			fillRect(dst, box.Inset(3), color.RGBA{R: 255, G: 222, B: 163, A: 255})
			outline(dst, box, impactColor)
		}
		face := box
		if mo.Dir < 0 {
			face.Max.X = face.Min.X + band
		} else {
			face.Min.X = face.Max.X - band
		}
		fillRect(dst, face, facingColor)
	}

	if art && look.mode == lookTravellerBox {
		outlineTerrain(dst, m, camX, camY)
		defer drawAnchors(dst, w, camX, camY)
	}
	if look.mode != lookBox {
		feet := image.Pt(pixels(p.X)-camX, pixels(p.Y)-camY)
		look.draw(dst, room, feet, image.Pt(camX, camY))
		if look.mode == lookTravellerBox {
			left, top := pixels(p.X-b.Width/2)-camX, pixels(p.Y-b.Height)-camY
			outline(dst, image.Rect(left, top, left+pixels(b.Width), top+pixels(b.Height)), impactColor)
		}
		return
	}

	// The player's box turns red while a contact hit protects them.
	pc := color.Color(playerColor)
	if p.Protected > 0 {
		pc = protectedColor
	}
	left, top := pixels(p.X-b.Width/2)-camX, pixels(p.Y-b.Height)-camY
	box := image.Rect(left, top, left+pixels(b.Width), top+pixels(b.Height))
	fillRect(dst, box, pc)

	// The visor follows the player even when an active swing still faces the old way.
	const visorWidth = 8
	x := box.Max.X - visorWidth
	if p.Facing < 0 {
		x = box.Min.X
	}
	visor := image.Rect(x, top+7, x+visorWidth, top+15)
	fillRect(dst, visor.Intersect(box), facingColor)
}

// drawFeedback draws the wounded monsters' bars and the swing's cues into
// dst, the world viewport, which clips them.
func drawFeedback(dst *ebiten.Image, f hud.Frame) {
	for _, mb := range f.Monsters {
		drawBar(dst, mb.Bar)
	}

	c := f.Cue
	// The swing's shape: its attack box, dim while it winds up and bright on
	// its impact tick.
	if !c.Box.Empty() {
		sc := color.Color(swingColor)
		if c.Skill != sim.NoSkill {
			sc = skillSwingColor
		}
		if c.Phase == sim.AttackImpact {
			sc = impactColor
		}
		outline(dst, c.Box, sc)
		if c.Skill != sim.NoSkill {
			// A skill's box has a second outline inside the first.
			outline(dst, c.Box.Inset(2), sc)
		}
	}
	switch c.Result {
	case hud.HitCue:
		// A hit is a solid burst at each monster it hit; a killing blow adds
		// a square ring where it fell.
		for _, tg := range c.Targets {
			at := tg.At
			fillRect(dst, image.Rect(at.X-7, at.Y-1, at.X+8, at.Y+2), impactColor)
			fillRect(dst, image.Rect(at.X-1, at.Y-7, at.X+2, at.Y+8), impactColor)
			for d := 2; d <= 5; d++ {
				for _, q := range [][2]int{{d, d}, {-d, d}, {d, -d}, {-d, -d}} {
					fillRect(dst, image.Rect(at.X+q[0], at.Y+q[1], at.X+q[0]+1, at.Y+q[1]+1), impactColor)
				}
			}
			if tg.Killed {
				outline(dst, image.Rect(at.X-11, at.Y-11, at.X+12, at.Y+12), impactColor)
			}
		}
	case hud.MissCue:
		// A miss is hollow: three thin dashes trailing back from the front
		// of the attack box, with gaps between them, and nothing filled.
		at := c.At
		for _, dy := range []int{-6, 0, 6} {
			for x := 0; x < 10; x += 4 {
				x0 := at.X - c.Dir*x
				fillRect(dst, image.Rect(min(x0, x0-c.Dir*2), at.Y+dy, max(x0, x0-c.Dir*2)+1, at.Y+dy+1), missColor)
			}
		}
	}
}

// drawStrip draws the HUD strip into dst: the player's health on the left,
// the basic attack's prompt in the center, and the skill slot on the right.
func drawStrip(dst *ebiten.Image, f hud.Frame, room playtest.Room) {
	dst.Fill(stripColor)
	s := hud.Strip
	fillRect(dst, image.Rect(s.Min.X, s.Min.Y, s.Max.X, s.Min.Y+1), stripEdgeColor)

	if room == playtest.Platform {
		ebitenutil.DebugPrintAt(dst, "MOVE   LEFT / RIGHT", 20, 325)
		ebitenutil.DebugPrintAt(dst, "JUMP   SPACE / A", 252, 325)
		ebitenutil.DebugPrintAt(dst, "RESET   HOLD R / START", 476, 325)
		return
	}
	ebitenutil.DebugPrintAt(dst, "HP", hud.HPLabelAt.X, hud.HPLabelAt.Y)
	drawBar(dst, f.Player)
	ebitenutil.DebugPrintAt(dst, f.HPText, hud.HPTextAt.X, hud.HPTextAt.Y)

	ebitenutil.DebugPrintAt(dst, f.MPText, hud.MPTextAt.X, hud.MPTextAt.Y)

	ebitenutil.DebugPrintAt(dst, hud.PromptLabel, hud.PromptAt.X, hud.PromptAt.Y)
	outline(dst, hud.PromptButton, stripEdgeColor)
	ebitenutil.DebugPrintAt(dst, hud.PromptButtonLabel, hud.PromptButton.Min.X+4, hud.PromptAt.Y)
	ebitenutil.DebugPrintAt(dst, hud.PromptKeyLabel, hud.PromptKeyAt.X, hud.PromptKeyAt.Y)

	if p := f.Skill; p != nil {
		drawPrompt(dst, p)
	} else if room == playtest.Expedition {
		ebitenutil.DebugPrintAt(dst, "SKILLS AT LEVEL 1", 465, 316)
		ebitenutil.DebugPrintAt(dst, "ENTER / START", 465, 334)
	}
}

// drawPrompt draws a prompt of the skill slot: dim while its action can't be
// used, which its status says.
func drawPrompt(dst *ebiten.Image, p *hud.Prompt) {
	text := func(s string, at image.Point) {
		if p.Ready {
			ebitenutil.DebugPrintAt(dst, s, at.X, at.Y)
			return
		}
		printDim(dst, s, at)
	}
	text(p.Label, p.LabelAt)
	edge := color.Color(stripEdgeColor)
	if !p.Ready {
		edge = dimTextColor
	}
	outline(dst, p.ButtonBox, edge)
	text(p.Button, p.ButtonAt)
	text(p.Key, p.KeyAt)
	if p.Status != "" {
		text(p.Status, p.StatusAt)
	}
}

// printDim draws debug text at at in dimTextColor.
func printDim(dst *ebiten.Image, s string, at image.Point) {
	r := hud.TextRect(at, s)
	img := ebiten.NewImage(r.Dx(), r.Dy())
	defer img.Deallocate()
	ebitenutil.DebugPrint(img, s)
	op := &ebiten.DrawImageOptions{}
	op.ColorScale.ScaleWithColor(dimTextColor)
	op.GeoM.Translate(float64(at.X), float64(at.Y))
	dst.DrawImage(img, op)
}

// drawChoice draws the open skill choice into dst, the world viewport: a
// dark panel with the title, the two options with their effects, the
// selected one outlined and filled in brass, and the buttons' hint.
func drawChoice(dst *ebiten.Image, p *hud.ChoicePanel) {
	if p == nil {
		return
	}
	fillRect(dst, p.Rect, panelColor)
	outline(dst, p.Rect, stripEdgeColor)
	ebitenutil.DebugPrintAt(dst, p.Title, p.TitleAt.X, p.TitleAt.Y)
	for _, o := range p.Options {
		if o.Selected {
			fillRect(dst, o.Rect, selectedFill)
			outline(dst, o.Rect, selectedColor)
			outline(dst, o.Rect.Inset(1), selectedColor)
		} else {
			outline(dst, o.Rect, optionColor)
		}
		for k, line := range o.Lines {
			ebitenutil.DebugPrintAt(dst, line, o.LinesAt.X, o.LinesAt.Y+k*hud.GlyphH)
		}
	}
	ebitenutil.DebugPrintAt(dst, p.Hint, p.HintAt.X, p.HintAt.Y)
}

// drawRestart draws the restart meter into dst, the world viewport, while the
// restart button is held: its label over a bar that fills toward the restart.
func drawRestart(dst *ebiten.Image, m *hud.RestartMeter) {
	if m == nil {
		return
	}
	fillRect(dst, m.Rect().Inset(-2), panelColor)
	ebitenutil.DebugPrintAt(dst, m.Label, m.LabelAt.X, m.LabelAt.Y)
	fillRect(dst, m.Bar.Rect, barBorderColor)
	fillRect(dst, m.Bar.Inside(), barEmptyColor)
	fillRect(dst, m.Bar.Filled(), selectedColor)
}

// drawSpring draws the spring's arrival banner into dst, the world viewport:
// a dark box outlined in brass with the text in it.
func drawSpring(dst *ebiten.Image, b *hud.Banner) {
	if b == nil {
		return
	}
	fillRect(dst, b.Rect, panelColor)
	outline(dst, b.Rect, selectedColor)
	ebitenutil.DebugPrintAt(dst, b.Text, b.At.X, b.At.Y)
}

// drawBar draws a health bar: a dark border, an empty inside, and the health
// filled in light from the left, so it reads without color.
func drawBar(dst *ebiten.Image, b hud.Bar) {
	fillRect(dst, b.Rect, barBorderColor)
	fillRect(dst, b.Inside(), barEmptyColor)
	fillRect(dst, b.Filled(), barFillColor)
}

// drawProgress draws the placeholder progress strip into dst, the world
// viewport: the level square, empty at level 0 and filled at level 1, the XP
// bar beside it, and under them one square per unspent skill point, then one
// per unspent attribute point.
func drawProgress(dst *ebiten.Image, g sim.Progress, pb sim.ProgressBody) {
	lvl := image.Rect(progressX, progressY, progressX+progressSquare, progressY+progressSquare)
	if g.Level > 0 {
		fillRect(dst, lvl, xpColor)
	} else {
		outline(dst, lvl, xpColor)
	}
	barX := lvl.Max.X + progressGap
	bar := image.Rect(barX, progressY, barX+progressBarWidth, progressY+progressSquare)
	fillRect(dst, bar, xpEmptyColor)
	filled := bar
	filled.Max.X = barX + progressBarWidth*min(g.XP, pb.Level1XP)/max(pb.Level1XP, 1)
	fillRect(dst, filled, xpColor)

	x, y := progressX, lvl.Max.Y+progressGap
	for _, pts := range []struct {
		n int
		c color.Color
	}{{g.SkillPoints, skillPointColor}, {g.AttributePoints, attrPointColor}} {
		for range pts.n {
			fillRect(dst, image.Rect(x, y, x+progressSquare, y+progressSquare), pts.c)
			x += progressSquare + progressGap
		}
		x += progressGap
	}
}

// outline draws the one-pixel border of r inside dst.
func outline(dst *ebiten.Image, r image.Rectangle, c color.Color) {
	fillRect(dst, image.Rect(r.Min.X, r.Min.Y, r.Max.X, r.Min.Y+1), c)
	fillRect(dst, image.Rect(r.Min.X, r.Max.Y-1, r.Max.X, r.Max.Y), c)
	fillRect(dst, image.Rect(r.Min.X, r.Min.Y, r.Min.X+1, r.Max.Y), c)
	fillRect(dst, image.Rect(r.Max.X-1, r.Min.Y, r.Max.X, r.Max.Y), c)
}

// pixels converts a simulation length to the nearest pixel.
func pixels(n int) int { return hud.Pixels(n) }

// fillRect fills the part of r inside dst.
func fillRect(dst *ebiten.Image, r image.Rectangle, c color.Color) {
	r = r.Intersect(dst.Bounds())
	if r.Empty() {
		return
	}
	dst.SubImage(r).(*ebiten.Image).Fill(c)
}

func (g *game) Layout(outsideWidth, outsideHeight int) (int, int) {
	return view.Width, view.Height
}

// DrawFinalScreen scales the picture by a whole number and centers it on black.
// Ebitengine's own presentation would also scale by fractions.
func (g *game) DrawFinalScreen(screen ebiten.FinalScreen, offscreen *ebiten.Image, _ ebiten.GeoM) {
	screen.Fill(color.Black)
	size := screen.Bounds().Size()
	scale, x, y := view.Fit(size.X, size.Y)
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Scale(float64(scale), float64(scale))
	op.GeoM.Translate(float64(x), float64(y))
	screen.DrawImage(offscreen, op)
}

func runGame() {
	crash := desktopCrashLog()
	crash.note("Loading tuning")

	t, err := loadTuning(os.Getenv(tuningEnv))
	if err != nil {
		log.Fatal(err)
	}

	crash.note("Setting up window and session")
	ebiten.SetTPS(sim.TicksPerSecond)
	if err := setGameWindow(""); err != nil {
		log.Fatal(err)
	}
	ebiten.SetWindowSize(2*view.Width, 2*view.Height)
	ebiten.SetWindowSizeLimits(view.Width, view.Height, -1, -1)
	ebiten.SetWindowResizingMode(ebiten.WindowResizingModeEnabled)
	mm := menu.New(menu.Fixture())
	mm.UseCharacterScreen()
	mm.UseInventoryGrid()
	mm.UseSkillsScreen()
	mm.UseJournalScreen()
	g := &game{gate: menu.NewRouter(mm), pad: newPadInput(), crash: crash}
	release := len(os.Args) == 3 && os.Args[1] == "--release-screenshots"
	if err := g.startSession(t, release); err != nil {
		log.Fatal(err)
	}
	if g.route != nil {
		crash.note("Loading art for %s", g.route.Map.ID)
		mm.UseLiveJournal(g.route.Quests)
		worldMap, err := continent.Load()
		if err != nil {
			log.Fatal(err)
		}
		mm.UseWorldMap(worldMap)
		mm.UseWorldRegion(func() int { return travellerRegion(worldMap, g.route) })
		// Travel and restart replace the active world.
		mm.UseExpedition(func() *sim.World { return g.route.World })
		mm.Wardrobe.Look = loadAppearance()
		g.look, err = loadPlayer(&mm.Wardrobe.Look)
		if err != nil {
			log.Fatal(err)
		}
		g.journey, err = newExpeditionArt(g.route, g.look)
		if err != nil {
			log.Fatal(err)
		}
		mm.UseLocalMap(g.localPage)
		g.title, err = newTitle(os.Getenv("ARCANE_EXPEDITION"))
		if err != nil {
			log.Fatal(err)
		}
	} else {
		crash.note("Loading pumping station art")
		mm.BeginExpedition()
		mm.UseExpedition(g.session.Live)
		if g.look, err = newTraveller(g.session); err != nil {
			log.Fatal(err)
		}
		if !release && os.Getenv(travellerEnv) == "1" {
			g.look.mode = lookTraveller
		}
		if g.session.Current == playtest.Platform {
			g.look.comparing = true
			g.look.mode = lookTraveller
		}
	}
	crash.note("Setting up audio")
	g.sound, err = newGameSound(g.route != nil, release || os.Getenv("ARCANE_NO_AUDIO") == "1")
	if err != nil {
		log.Fatal(err)
	}
	if !release {
		switch os.Getenv("ARCANE_EXPEDITION") {
		case "machinist":
			err = g.startMachinist()
		case "vanguard":
			err = g.startVanguard()
		case "appearance":
			g.gate.Route(sim.Command{}, menu.Buttons{Toggle: true, Device: settings.Keyboard}, true)
			mm.Wardrobe.Edit()
			err = g.updateFitting()
		}
		if err != nil {
			log.Fatal(err)
		}
	}
	var app ebiten.Game = g
	if release {
		ebiten.SetRunnableOnUnfocused(true)
		app = &captureGame{game: g, dir: os.Args[2]}
	}
	crash.note("Starting game loop")
	err = ebiten.RunGame(app)
	crash.note("Game loop returned")
	if g.sound != nil {
		if closeErr := g.sound.close(); closeErr != nil {
			log.Printf("closing audio: %v", closeErr)
		}
	}
	if err != nil {
		log.Fatal(err)
	}
	crash.cleanExit()
}

// startSession selects one simulation before we load its art. The legacy
// playtest controls still select the pump when no route is requested.
// Release captures always use the built-in pumping station.
func (g *game) startSession(t tuning.Tuning, release bool) error {
	route := os.Getenv("ARCANE_EXPEDITION")
	path := os.Getenv(mapEnv)
	motion := os.Getenv("ARCANE_MOTION") == "1"
	switch {
	case release:
		route, path, motion = "pump", "", false
	case route == "machinist" || route == "vanguard" || route == "appearance":
		route = "world"
	case route == "":
		route = "world"
		if path != "" || motion || os.Getenv(travellerEnv) == "1" || os.Getenv(frameStatsEnv) == "1" {
			route = "pump"
		}
	}
	if route == "pump" {
		m, err := loadMap(path)
		if err != nil {
			return err
		}
		g.session = playtest.New(t, m)
		if motion {
			g.session.Current = playtest.Platform
		}
		return nil
	}

	if route == "world" || strings.HasPrefix(route, "world/") {
		var err error
		_, start, _ := strings.Cut(route, "/")
		g.route, err = expedition.NewWorld(t, start)
		return err
	}
	start := map[string]func(tuning.Tuning) (*expedition.Session, error){
		"caelbridge": expedition.New,
		"terminal":   expedition.NewTerminal,
		"landing":    expedition.NewLanding,
		"current":    expedition.NewCurrent,
		"ferns":      expedition.NewFernPools,
		"reedbank":   expedition.NewReedbank,
		"orchard":    expedition.NewOrchard,
		"sluice":     expedition.NewSluice,
	}[route]
	if start == nil {
		start = func(t tuning.Tuning) (*expedition.Session, error) { return expedition.NewHunt(t, route) }
	}
	s, err := start(t)
	if err != nil {
		return err
	}
	g.route = s
	return nil
}

// loadTuning reads the tuning file at path, or the built-in one when path is
// empty.
func loadTuning(path string) (tuning.Tuning, error) {
	if path == "" {
		return tuning.Default()
	}
	return tuning.LoadFile(path)
}

// loadMap reads the Tiled map at path, or the built-in expedition when path is
// empty.
func loadMap(path string) (*level.Map, error) {
	if path == "" {
		return level.Default()
	}
	return level.LoadFile(path)
}

func (g *game) roomInput() playtest.Room {
	for i, key := range [...]ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if inpututil.IsKeyJustPressed(key) {
			return playtest.Room(i)
		}
	}
	r := g.session.Current
	for _, id := range g.gamepadIDs {
		if inpututil.IsStandardGamepadButtonJustPressed(id, ebiten.StandardGamepadButtonFrontTopLeft) {
			return (r + playtest.Count - 1) % playtest.Count
		}
		if inpututil.IsStandardGamepadButtonJustPressed(id, ebiten.StandardGamepadButtonFrontTopRight) {
			return (r + 1) % playtest.Count
		}
	}
	return r
}

func drawRooms(dst *ebiten.Image, current playtest.Room) {
	ebitenutil.DebugPrintAt(dst, "LB", 153, 6)
	for i, label := range [...]string{"1 EXPEDITION", "2 PLATFORM", "3 ARENA"} {
		x := 176 + i*96
		r := image.Rect(x, 4, x+92, 24)
		fillRect(dst, r, panelColor)
		if playtest.Room(i) == current {
			fillRect(dst, r, selectedFill)
			outline(dst, r, selectedColor)
		}
		ebitenutil.DebugPrintAt(dst, label, x+(92-len(label)*hud.GlyphW)/2, 6)
	}
	ebitenutil.DebugPrintAt(dst, "RB", 473, 6)
}
