// Command game runs the game. It turns the keyboard and gamepad into one
// simulation command per tick and draws the simulation's state.
//
// J on the keyboard, or the left face button on a gamepad, swings the
// starting melee attack. Tap it for one swing, or hold it to swing again as
// soon as the next swing is ready.
//
// The K key is a debug key: it removes the monster nearest the player, which
// comes back at its marker after its kind's respawn delay.
//
// A monster's touch costs the player health and shoves them away; the
// player's box turns red while the hit protects them.
//
// A placeholder strip at the top left shows the player's progress until the
// HUD (#76) takes it over: a square that fills at level 1, an XP bar toward
// level 1, and one small square per unspent skill point and attribute point.
package main

import (
	"image"
	"image/color"
	"log"
	"os"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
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
	// The outline of the swing's attack box: dim while it winds up and
	// recovers, bright on its impact tick. Attack feedback is #76's.
	swingColor  = color.RGBA{R: 120, G: 170, B: 210, A: 255}
	impactColor = color.RGBA{R: 230, G: 240, B: 255, A: 255}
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
	stripX, stripY = 4, 4
	stripSquare    = 4
	stripBarWidth  = 64
	stripGap       = 2
)

// attackKey swings the melee attack on the keyboard.
const attackKey = ebiten.KeyJ

// attackButton swings the melee attack on a gamepad: the left face button.
const attackButton = ebiten.StandardGamepadButtonRightLeft

// debugRemoveKey removes the monster nearest the player.
const debugRemoveKey = ebiten.KeyK

type game struct {
	world      *sim.World
	gamepadIDs []ebiten.GamepadID
}

func (g *game) Update() error {
	g.gamepadIDs = ebiten.AppendGamepadIDs(g.gamepadIDs[:0])
	g.world.Step(readCommand(g.gamepadIDs))
	return nil
}

// readCommand reads the devices. A tilted stick wins over the arrow keys.
func readCommand(gamepads []ebiten.GamepadID) sim.Command {
	// A press shorter than a tick shows only as just pressed.
	c := sim.Command{
		Jump:          ebiten.IsKeyPressed(ebiten.KeySpace) || inpututil.IsKeyJustPressed(ebiten.KeySpace),
		Attack:        ebiten.IsKeyPressed(attackKey) || inpututil.IsKeyJustPressed(attackKey),
		RemoveNearest: inpututil.IsKeyJustPressed(debugRemoveKey),
	}
	for _, id := range gamepads {
		if ebiten.IsStandardGamepadButtonPressed(id, ebiten.StandardGamepadButtonRightBottom) {
			c.Jump = true
		}
		if ebiten.IsStandardGamepadButtonPressed(id, attackButton) ||
			inpututil.IsStandardGamepadButtonJustPressed(id, attackButton) {
			c.Attack = true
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
			c.Move--
		}
		if ebiten.IsKeyPressed(ebiten.KeyArrowRight) {
			c.Move++
		}
	}
	return c
}

func (g *game) Draw(screen *ebiten.Image) {
	screen.Fill(backgroundColor)
	w := g.world
	m, p, b := w.Map, w.Player, w.Body
	camX, camY := view.Camera(pixels(p.X), pixels(p.Y-b.Height/2), m.PixelW(), m.PixelH())

	// Draw only the tiles in the picture.
	ts := m.TileSize
	for ty := max(0, camY/ts); ty <= min(m.H-1, (camY+view.Height)/ts); ty++ {
		for tx := max(0, camX/ts); tx <= min(m.W-1, (camX+view.Width)/ts); tx++ {
			if m.SolidAt(tx, ty) {
				x, y := tx*ts-camX, ty*ts-camY
				fillRect(screen, image.Rect(x, y, x+ts, y+ts), groundColor)
			}
		}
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
		fillRect(screen, box, monsterColors[mo.Kind()])
		face := box
		if mo.Dir < 0 {
			face.Max.X = face.Min.X + band
		} else {
			face.Min.X = face.Max.X - band
		}
		fillRect(screen, face, facingColor)
	}

	// The player's box turns red while a contact hit protects them. The
	// health readout belongs to the HUD; sim.World.HP gives it.
	pc := color.Color(playerColor)
	if p.Protected > 0 {
		pc = protectedColor
	}
	left, top := pixels(p.X-b.Width/2)-camX, pixels(p.Y-b.Height)-camY
	fillRect(screen, image.Rect(left, top, left+pixels(b.Width), top+pixels(b.Height)), pc)

	// While a swing is under way, outline its attack box from where the
	// player stands now.
	if phase := w.AttackPhase(); phase != sim.AttackReady {
		sc := color.Color(swingColor)
		if phase == sim.AttackImpact {
			sc = impactColor
		}
		l, t, r, bt := w.AttackBox(p.Swing.Dir)
		outline(screen, image.Rect(pixels(l)-camX, pixels(t)-camY, pixels(r)-camX, pixels(bt)-camY), sc)
	}

	drawProgress(screen, w.Progress, w.Progression)
}

// drawProgress draws the placeholder progress strip: the level square, empty
// at level 0 and filled at level 1, the XP bar beside it, and under them one
// square per unspent skill point, then one per unspent attribute point.
func drawProgress(screen *ebiten.Image, g sim.Progress, pb sim.ProgressBody) {
	lvl := image.Rect(stripX, stripY, stripX+stripSquare, stripY+stripSquare)
	if g.Level > 0 {
		fillRect(screen, lvl, xpColor)
	} else {
		outline(screen, lvl, xpColor)
	}
	barX := lvl.Max.X + stripGap
	bar := image.Rect(barX, stripY, barX+stripBarWidth, stripY+stripSquare)
	fillRect(screen, bar, xpEmptyColor)
	filled := bar
	filled.Max.X = barX + stripBarWidth*min(g.XP, pb.Level1XP)/max(pb.Level1XP, 1)
	fillRect(screen, filled, xpColor)

	x, y := stripX, lvl.Max.Y+stripGap
	for _, pts := range []struct {
		n int
		c color.Color
	}{{g.SkillPoints, skillPointColor}, {g.AttributePoints, attrPointColor}} {
		for range pts.n {
			fillRect(screen, image.Rect(x, y, x+stripSquare, y+stripSquare), pts.c)
			x += stripSquare + stripGap
		}
		x += stripGap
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
func pixels(n int) int {
	return (n + sim.Unit/2) / sim.Unit
}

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

func main() {
	t, err := loadTuning(os.Getenv(tuningEnv))
	if err != nil {
		log.Fatal(err)
	}

	m, err := loadMap(os.Getenv(mapEnv))
	if err != nil {
		log.Fatal(err)
	}

	ebiten.SetTPS(sim.TicksPerSecond)
	ebiten.SetWindowTitle("Arcane Steampunk")
	ebiten.SetWindowSize(2*view.Width, 2*view.Height)
	ebiten.SetWindowSizeLimits(view.Width, view.Height, -1, -1)
	ebiten.SetWindowResizingMode(ebiten.WindowResizingModeEnabled)
	if err := ebiten.RunGame(&game{world: sim.New(t, m)}); err != nil {
		log.Fatal(err)
	}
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
