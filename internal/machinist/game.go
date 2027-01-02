// Package machinist runs the Reedbank job trial. The game and the
// stand-alone listening comparison share one controller and renderer.
package machinist

import (
	"slices"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/trialaudio"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
)

// Options selects the sound bank and how the player leaves the trial.
// With nil Audio the trial never opens an audio device.
type Options struct {
	Look       *appearance.Look
	Audio      func(name string) ([]byte, error)
	Standalone bool
}

// Preferences come from the expedition on each visit. The two volume
// gains already include the master slider. SelfEffects is a percentage.
type Preferences struct {
	Pad            bool
	Music, Effects float64
	SelfEffects    int
}

// Game owns a separate expedition. Reopening reuses the loaded art and voices.
type Game struct {
	standalone, active bool
	selfEffects        int
	native             bool
	buttons            uint32
	*trial.Trial
	artwork
	player                       *travellerview.Anim
	herd                         *creatureview.Herd
	pads                         []ebiten.GamepadID
	chords                       chord.Guard
	paused, focused, onPad       bool
	tick, hoverTick, noticeTicks int
	notice                       string
	sound                        *trialSound
	demo                         bool
	newCopper                    bool
	prevChord                    int
	fx                           effects
}

// New loads the presentation once. Call Start for each visit.
func New(options Options) (*Game, error) {
	r, err := trial.New()
	if err != nil {
		return nil, err
	}
	g := &Game{Trial: r, standalone: options.Standalone}
	if options.Look != nil {
		look := *options.Look
		g.operator.look = &look
	}
	if err := g.load(); err != nil {
		return nil, err
	}
	if options.Audio != nil {
		g.sound, err = loadSound(options, trialaudio.NewLoader())
		if err != nil {
			return nil, err
		}
	}
	return g, nil
}

// Start always lends the complete rank I kit.
func (g *Game) Start(p Preferences) {
	g.active, g.paused, g.demo, g.onPad = true, false, false, p.Pad
	g.selfEffects = p.SelfEffects
	g.native, g.buttons, g.pads = false, 0, nil
	g.chords, g.prevChord = chord.Guard{}, 0
	g.newCopper, g.Kit.EnhancedGlass, g.Kit.Full = true, true, true
	g.Reset(trial.Trio, sim.Command{})
	g.arrive()
	if g.sound != nil {
		g.sound.start(p.Music, p.Effects)
	}
}

func (g *Game) Active() bool { return g != nil && g.active }

// Suspend lets browser help take the same pause as a lost controller.
func (g *Game) Suspend() {
	g.paused = true
	g.sound.pause()
	if !g.demo {
		g.Interrupt(sim.Command{})
	}
}

func (g *Game) leave() {
	g.sound.pause()
	g.active = false
}

func (*Game) Layout(int, int) (int, int) { return view.Width, view.Height }

func (g *Game) arrive() {
	g.player = travellerview.New(g.atlas, g.World)
	g.herd = creatureview.New(g.World)
	g.tick, g.hoverTick, g.noticeTicks = 0, 0, 0
	g.sound.pause()
	g.fx = effects{}
}

func (g *Game) Update() error { return g.UpdateWithPad(nil) }

// UpdateWithPad also accepts the game's native pad when it owns input.
// Ebitengine supplies the keyboard and standard controllers in both builds.
func (g *Game) UpdateWithPad(pad *licpad.Sample) error {
	ids := ebiten.AppendGamepadIDs(nil)
	lost := g.native && pad == nil
	g.native = pad != nil
	for _, id := range g.pads {
		if !slices.Contains(ids, id) {
			lost = true
		}
	}
	g.pads = ids
	key := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || inpututil.IsKeyJustPressed(k) }
	press := inpututil.IsKeyJustPressed
	c := sim.Command{Jump: key(ebiten.KeySpace), Skill: key(ebiten.KeyL), Attack: key(ebiten.KeyJ), Guard: key(ebiten.KeyG)}
	if key(ebiten.KeyArrowLeft) || key(ebiten.KeyA) {
		c.Move--
	}
	if key(ebiten.KeyArrowRight) || key(ebiten.KeyD) {
		c.Move++
	}
	if len(inpututil.AppendJustPressedKeys(nil)) > 0 {
		g.onPad = false
	}
	exit := press(ebiten.KeyEscape)
	pause, retry := press(ebiten.KeyTab) || press(ebiten.KeyEscape) || press(ebiten.KeyP), press(ebiten.KeyR)
	mode := g.Mode
	compare := mode.Passive() && press(ebiten.KeyC)
	selectDrill := false
	change, demo, mute := press(ebiten.KeyF), press(ebiten.KeyE), press(ebiten.KeyM)
	c.Wheel, c.Grenade, c.Assembly = key(ebiten.KeyK), key(ebiten.KeyI), key(ebiten.KeyU)
	c.Drop = key(ebiten.KeyArrowDown) || key(ebiten.KeyS)
	for i, k := range [trial.Modes]ebiten.Key{
		ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3, ebiten.KeyDigit4,
		ebiten.KeyDigit5, ebiten.KeyDigit6, ebiten.KeyDigit7, ebiten.KeyDigit8, ebiten.KeyDigit9,
	} {
		if press(k) {
			mode, selectDrill = trial.Mode(i), true
		}
	}
	var raw chord.Raw
	for _, id := range ids {
		edge := func(b ebiten.StandardGamepadButton) bool {
			hit := inpututil.IsStandardGamepadButtonJustPressed(id, b)
			g.onPad = g.onPad || hit
			return hit
		}
		down := func(b ebiten.StandardGamepadButton) bool {
			return edge(b) || ebiten.IsStandardGamepadButtonPressed(id, b)
		}
		exit = exit || edge(ebiten.StandardGamepadButtonRightRight)
		x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal)
		if down(ebiten.StandardGamepadButtonLeftLeft) || x < -0.3 {
			c.Move = -1
			g.onPad = true
		}
		if down(ebiten.StandardGamepadButtonLeftRight) || x > .3 {
			c.Move = 1
			g.onPad = true
		}
		c.Jump = c.Jump || down(ebiten.StandardGamepadButtonRightBottom)
		c.Guard = c.Guard || down(ebiten.StandardGamepadButtonFrontTopRight)
		c.Drop = c.Drop || down(ebiten.StandardGamepadButtonLeftBottom) || ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical) > .5
		change = change || edge(ebiten.StandardGamepadButtonLeftTop)
		demo = demo || edge(ebiten.StandardGamepadButtonRightStick)
		mute = mute || edge(ebiten.StandardGamepadButtonLeftStick)
		raw.Face[chord.Right] = raw.Face[chord.Right] || down(ebiten.StandardGamepadButtonRightRight)
		raw.Face[chord.Top] = raw.Face[chord.Top] || down(ebiten.StandardGamepadButtonRightTop)
		raw.Face[chord.Left] = raw.Face[chord.Left] || down(ebiten.StandardGamepadButtonRightLeft)
		raw.ZL = raw.ZL || down(ebiten.StandardGamepadButtonFrontBottomLeft)
		raw.ZR = raw.ZR || down(ebiten.StandardGamepadButtonFrontBottomRight)
		if edge(ebiten.StandardGamepadButtonFrontTopLeft) {
			mode, selectDrill = (g.Mode+1)%trial.Modes, true
		}
		retry = retry || edge(ebiten.StandardGamepadButtonCenterRight)
		pause = pause || edge(ebiten.StandardGamepadButtonCenterLeft)
	}
	if pad != nil {
		held, fresh := pad.Buttons, pad.Buttons&^g.buttons
		g.buttons = held
		x, y := pad.Axis()
		switch {
		case x < -.3 || held&licpad.ButtonWest != 0:
			c.Move, g.onPad = -1, true
		case x > .3 || held&licpad.ButtonEast != 0:
			c.Move, g.onPad = 1, true
		}
		g.onPad = g.onPad || fresh != 0
		c.Jump = c.Jump || held&licpad.ButtonBottom != 0
		c.Guard = c.Guard || held&licpad.ButtonR != 0
		c.Drop = c.Drop || held&licpad.ButtonDown != 0 || y < -.5
		change = change || fresh&licpad.ButtonUp != 0
		raw.Face[chord.Right] = raw.Face[chord.Right] || held&licpad.ButtonRight != 0
		raw.Face[chord.Top] = raw.Face[chord.Top] || held&licpad.ButtonTop != 0
		raw.Face[chord.Left] = raw.Face[chord.Left] || held&licpad.ButtonLeftFace != 0
		raw.ZL = raw.ZL || held&licpad.ButtonZL != 0
		raw.ZR = raw.ZR || held&licpad.ButtonZR != 0
		if fresh&licpad.ButtonL != 0 {
			mode, selectDrill = (g.Mode+1)%trial.Modes, true
		}
		retry = retry || fresh&licpad.ButtonPlus != 0
		pause = pause || fresh&licpad.ButtonMinus != 0
		exit = exit || fresh&licpad.ButtonRight != 0
	} else {
		g.buttons = 0
	}
	out := g.chords.Step(raw)
	c.Attack = c.Attack || out.Plain[chord.Left]
	c.Skill, c.Wheel = c.Skill || out.Plain[chord.Top], c.Wheel || out.Plain[chord.Right]
	c.ZL, c.ZR = raw.ZL, raw.ZR
	if out.ZL && !out.ZR {
		c.Grenade = c.Grenade || out.Chord == chord.Right+1
		c.Assembly = c.Assembly || out.Chord == chord.Top+1
		if mode.Passive() && out.Chord == chord.Left+1 && g.prevChord != out.Chord {
			compare = true
		}
	}
	// Releasing the modifier while the face is still down cancels the hold.
	c.CancelAssembly = g.prevChord == chord.Top+1 && raw.Face[chord.Top] && !c.Assembly
	g.prevChord = out.Chord
	if g.standalone && press(ebiten.KeyV) {
		g.sound.compare()
		g.notice, g.noticeTicks = g.sound.mixName()+" sound edits", 120
	}
	if press(ebiten.KeyB) && g.sound != nil {
		g.sound.toggleMusic()
		g.notice, g.noticeTicks = "Music on", 120
		if g.sound.musicOff {
			g.notice = "Music off"
		}
	}
	if mute {
		g.sound.toggle()
		g.notice, g.noticeTicks = "Muted", 60
		if g.sound.enabled() {
			g.notice = "Sound on"
		}
	}
	g.focused = g.focused || ebiten.IsFocused()
	unfocused := g.focused && !ebiten.IsFocused()
	switch {
	case !g.standalone && g.paused && exit && !lost && !unfocused:
		g.leave()
	case lost || unfocused || pause:
		g.paused = lost || unfocused || !g.paused
		g.sound.pause()
		if !g.demo {
			g.Interrupt(c)
		}
		g.chords.Reset(raw)
		g.noticeTicks = 0
	case retry || change || demo || selectDrill || compare:
		g.paused = false
		if change && !selectDrill {
			g.Kit.Full = !g.Kit.Full
			if mode.Passive() {
				mode = trial.PickOne
			}
		}
		if compare && !selectDrill {
			switch mode {
			case trial.Copper:
				g.newCopper = !g.newCopper
			case trial.Glass:
				g.Kit.EnhancedGlass = !g.Kit.EnhancedGlass
			}
		}
		g.demo = demo || (mode.Passive() && (selectDrill || compare))
		if g.demo && !mode.Passive() {
			mode = trial.Escape
		}
		if g.demo {
			// Live buttons held during selection must not filter scripted inputs.
			c = sim.Command{}
			if mode.Passive() && g.sound != nil {
				g.sound.take = 0
			}
		}
		g.chords.Reset(raw)
		g.Reset(mode, c)
		g.arrive()
	case !g.paused:
		// The tools float even while the practice clock waits for input.
		g.hoverTick++
		if g.demo {
			duration := 215
			if g.Mode.Passive() {
				if g.hoverTick <= passiveLead {
					return nil
				}
				duration = passiveSteps
				// Leave the result visible before restoring the manual drill.
				if g.tick == duration && g.hoverTick < passiveLead+duration+passiveResult {
					return nil
				}
			}
			if g.tick >= duration {
				g.demo = false
				g.Reset(g.Mode, c)
				g.arrive()
				return nil
			}
			if g.Mode.Passive() {
				c = trial.PassiveDemo(g.Mode, g.tick)
			} else {
				c = trial.Demo(g.tick+1, true)
			}
		}
		w := g.World
		command := g.Step(c)
		if w != g.World {
			g.arrive()
			g.notice, g.noticeTicks = "Defeat   ·   Back on the trail", 75
		} else if !g.Ready {
			g.player.Observe(w, command)
			g.herd.Observe(w)
			g.sound.update(g.Trial)
			g.feedback()
			g.tick++
		}
	}
	return nil
}
