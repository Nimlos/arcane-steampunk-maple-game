//go:build combatstudy

package main

import (
	"image"
	"log"
	"os"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/docs/art/studies/brass-disc"
	"arcanesteampunk/docs/art/studies/palm-pressure"
	"arcanesteampunk/docs/art/studies/strike-pressure"
	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
	"arcanesteampunk/spikes/02-combat"
)

func main() {
	crash := desktopCrashLog()
	crash.note("Starting combat study")
	ebiten.SetTPS(sim.TicksPerSecond)
	if err := setGameWindow(" · Combat study"); err != nil {
		log.Fatal(err)
	}
	ebiten.SetWindowSize(2*view.Width, 2*view.Height)
	ebiten.SetWindowSizeLimits(view.Width, view.Height, -1, -1)
	ebiten.SetWindowResizingMode(ebiten.WindowResizingModeEnabled)
	g, err := newAttackStudy()
	if err != nil {
		log.Fatal(err)
	}
	err = ebiten.RunGame(g)
	if g.sound != nil {
		if closeErr := g.sound.close(); closeErr != nil {
			log.Print(closeErr)
		}
	}
	if err != nil {
		log.Fatal(err)
	}
	crash.cleanExit()
}

type attackStudy struct {
	*game
	tune                          tuning.Tuning
	ground                        *level.Map
	round                         *combat.Round
	strips                        [combat.Moves]*ebiten.Image
	sparks                        []discSpark
	trail                         [3]image.Point
	trailSteps                    int
	impact                        travellerframes.Tag
	controls                      studyButtons
	padHints, guide, paused, demo bool
	original, bounds, muted       bool
	hideResult, waitForRelease    bool
	effects                       int
}

func newAttackStudy() (*attackStudy, error) {
	g := &attackStudy{game: &game{pad: newPadInput(), gate: menu.NewRouter(menu.New(menu.Fixture()))}, effects: 100}
	var err error
	if g.tune, err = tuning.Default(); err != nil {
		return nil, err
	}
	if g.ground, err = level.Default(); err != nil {
		return nil, err
	}
	if g.look, err = loadTraveller(); err != nil {
		return nil, err
	}
	if g.look.scene, err = newSceneView(); err != nil {
		return nil, err
	}
	g.impact, _ = g.look.atlas.Tag("Impact")
	for i, load := range [...]func() (image.Image, error){heavy.Load, palm.Load, disc.Load} {
		img, err := load()
		if err != nil {
			return nil, err
		}
		g.strips[i] = ebiten.NewImageFromImage(img)
	}
	if g.sound, err = newGameSound(false, os.Getenv("ARCANE_NO_AUDIO") == "1"); err != nil {
		return nil, err
	}
	g.resetRound(combat.Heavy, combat.Lineup)
	return g, nil
}

func (g *attackStudy) resetRound(move combat.Move, setup combat.Setup) {
	g.round = combat.New(g.tune, g.ground, move, setup)
	g.look.anims[playtest.Expedition] = travellerview.New(g.look.atlas, g.round.World)
	g.look.herds[playtest.Expedition] = creatureview.New(g.round.World)
	g.look.scene.ticks = 0
	g.demo, g.sparks = false, nil
	g.trailSteps = 0
	if g.sound != nil {
		g.sound.reset(true)
	}
}

// Read the same standard and native controllers as the expedition. Only
// the physical d-pad can start a trial or change the comparison. A slight
// vertical tilt while moving on the stick must not reset a fight.
type studyButtons struct {
	prev, next, setup, reset, guide, demo, compare, pause, step bool
}

func (g *attackStudy) input() (sim.Command, studyButtons) {
	g.gamepadIDs = ebiten.AppendGamepadIDs(g.gamepadIDs[:0])
	c, raw := readCommand(g.gamepadIDs)
	b := readMenu(g.gamepadIDs, false)
	g.pad.tick(g.gamepadIDs, &c, &b, &raw, false)
	c.Attack = c.Attack || raw.Face[chord.Left]
	c.Skill = c.Skill || raw.Face[chord.Top]
	if c.Move == 0 && ebiten.IsKeyPressed(ebiten.KeyA) != ebiten.IsKeyPressed(ebiten.KeyD) {
		c.Move = 1
		if ebiten.IsKeyPressed(ebiten.KeyA) {
			c.Move = -1
		}
	}
	held := studyButtons{prev: b.PrevTab, next: b.NextTab, setup: raw.Face[chord.Right],
		reset: c.Restart, guide: b.Toggle, pause: raw.ZL, step: raw.ZR}
	for _, id := range g.gamepadIDs {
		button := func(k ebiten.StandardGamepadButton) bool {
			return ebiten.IsStandardGamepadButtonPressed(id, k) || inpututil.IsStandardGamepadButtonJustPressed(id, k)
		}
		held.demo = held.demo || button(ebiten.StandardGamepadButtonLeftTop)
		held.compare = held.compare || button(ebiten.StandardGamepadButtonLeftBottom)
	}
	if g.pad != nil && licpad.Ready(g.pad.status) {
		held.demo = held.demo || g.pad.current.Buttons&licpad.ButtonUp != 0
		held.compare = held.compare || g.pad.current.Buttons&licpad.ButtonDown != 0
	}
	var keys [8]ebiten.Key
	if len(inpututil.AppendPressedKeys(keys[:0])) != 0 {
		g.padHints = false
	} else if b.Device == settings.Controller {
		g.padHints = true
	}
	was := g.controls
	g.controls = held
	key := inpututil.IsKeyJustPressed
	return sim.Command{Move: c.Move, Jump: c.Jump, Attack: c.Attack, Skill: c.Skill}, studyButtons{
		prev: held.prev && !was.prev, next: held.next && !was.next,
		setup: key(ebiten.KeyC) || held.setup && !was.setup, reset: held.reset && !was.reset,
		guide:   held.guide && !was.guide || key(ebiten.KeyEscape),
		demo:    key(ebiten.KeyT) || held.demo && !was.demo,
		compare: key(ebiten.KeyB) || held.compare && !was.compare,
		pause:   key(ebiten.KeyP) || held.pause && !was.pause,
		step:    key(ebiten.KeyPeriod) || held.step && !was.step,
	}
}

func (g *attackStudy) Update() error {
	defer func() {
		g.look.selfEffects = 0
		if g.original && g.round.Move != combat.Disc {
			g.look.selfEffects = g.effects
		}
	}()
	var sound soundTick
	if g.sound != nil {
		defer g.sound.update(g.gate.Menu, &sound)
	}
	c, b := g.input()
	key := inpututil.IsKeyJustPressed
	if !c.Skill {
		g.waitForRelease = false
	}
	if b.guide {
		g.guide = !g.guide
		g.waitForRelease = c.Skill
		return nil
	}
	if (key(ebiten.KeyM) || g.guide && b.compare) && g.sound != nil {
		g.muted = !g.muted
		g.sound.reset(false)
	}
	if key(ebiten.KeyF) || g.guide && b.demo {
		g.effects -= 50
		if g.effects < 0 {
			g.effects = 100
		}
	}
	if key(ebiten.KeyV) {
		g.bounds = !g.bounds
	}
	if key(ebiten.KeyH) || g.guide && b.setup {
		g.hideResult = !g.hideResult
	}
	if g.guide {
		return nil
	}
	move, setup := g.round.Move, g.round.Setup
	switch {
	case b.prev:
		move = (move + combat.Moves - 1) % combat.Moves
	case b.next:
		move = (move + 1) % combat.Moves
	case b.setup:
		setup = (setup + 1) % combat.Setups
	case b.compare && move != combat.Disc:
		g.original = !g.original
	}
	for i, k := range [...]ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if key(k) {
			move = combat.Move(i)
		}
	}
	if b.pause {
		g.paused = !g.paused
		return nil
	}
	if b.reset || b.demo || move != g.round.Move || setup != g.round.Setup {
		g.resetRound(move, setup)
		g.waitForRelease = c.Skill
		g.demo = b.demo
		if !b.demo {
			g.paused = false
			return nil
		}
	}
	if b.step {
		g.paused = true
	}
	if g.paused && !b.step && !b.demo {
		return nil
	}
	c.Skill = c.Skill && !g.waitForRelease
	if g.demo {
		if !b.demo && (c != (sim.Command{}) || g.round.Ticks >= 72) {
			g.demo = false
		} else {
			c = setup.Demo(g.round.Ticks)
		}
	}
	g.advance(c, &sound)
	return nil
}

func (g *attackStudy) advance(c sim.Command, tick *soundTick) {
	r := g.round
	from := r.World.Player.Feet()
	r.Step(c)
	g.look.scene.step()
	step := g.look.observe(playtest.Expedition, r.World, c)
	g.observeDisc()
	if g.sound != nil && !g.muted && !g.paused {
		tick.live = true
		tick.cues = g.sound.events.observe(r.World, nil, g.look.herds[playtest.Expedition], step, from)
		if r.Move == combat.Disc {
			discSounds(&tick.cues, r, from)
		}
	}
}

// Keep the mixer's two-voice limit across a basic and a disc impact on
// the same tick. The turn uses cloth and the catch a quiet brass tap.
func discSounds(f *soundFrame, r *combat.Round, from level.Point) {
	d, w := &r.Disc, r.World
	if len(d.Hits) != 0 {
		hits := d.Hits
		if w.AttackPhase() == sim.AttackImpact {
			hits = append(hits, w.Player.Swing.Hits...)
		}
		f.impactSounds(w, nil, from, hits)
		f[scuttle] = gesture{}
	}
	if f[sleeve].id == noSound && w.HitBy < 0 {
		switch {
		case d.Turned:
			f[sleeve] = gesture{swingSound, (d.X - w.Player.X) / sim.Unit, .11}
		case d.Caught:
			f[sleeve] = gesture{id: pipeSound, gain: .16}
		}
	}
}
