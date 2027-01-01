// Command drop-the-keel tries a single loaned Vanguard kit at Reedbank.
// All drill state is local to this process.
package main

import (
	"log"
	"os"
	"slices"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
	"arcanesteampunk/spikes/drop-the-keel/trial"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
)

type game struct {
	*trial.Trial
	images
	fx                                          effects
	sound                                       *mixer
	pads                                        []ebiten.GamepadID
	chords                                      chord.Guard
	face                                        [chord.Faces]bool
	pad, paused, ready, watch, neutral, focused bool
	quiet, noScore                              bool
	clock, detail, finish                       int
	buttons                                     sim.VanguardInput
}

type buttons struct {
	sim.VanguardInput
	pause, start, retry, watch, changeKit, delay, mute, music, effects bool
	selectMode, lost                                                   bool
	mode                                                               trial.Mode
}

func (g *game) read() buttons {
	edge := inpututil.IsKeyJustPressed
	held := func(k ebiten.Key) bool { return ebiten.IsKeyPressed(k) || edge(k) }
	if len(inpututil.AppendJustPressedKeys(nil)) > 0 {
		g.pad = false
	}
	var b buttons
	if held(ebiten.KeyArrowLeft) || held(ebiten.KeyA) {
		b.Move--
	}
	if held(ebiten.KeyArrowRight) || held(ebiten.KeyD) {
		b.Move++
	}
	b.Down = held(ebiten.KeyArrowDown) || held(ebiten.KeyS)
	b.Attack, b.Jump, b.Guard = held(ebiten.KeyJ), held(ebiten.KeySpace), held(ebiten.KeyG)
	// Send only the fresh skill press so releasing a second held key
	// cannot retrigger the first.
	for i, k := range [...]ebiten.Key{ebiten.KeyL, ebiten.KeyK, ebiten.KeyI, ebiten.KeyU} {
		if edge(k) {
			b.Skill = sim.VanguardMove(i + 1)
			break
		}
	}
	for i, k := range [...]ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3, ebiten.KeyDigit4, ebiten.KeyDigit5} {
		if edge(k) {
			b.mode, b.selectMode = trial.Mode(i), true
		}
	}
	b.pause = edge(ebiten.KeyTab) || edge(ebiten.KeyEscape) || edge(ebiten.KeyP)
	b.start, b.retry, b.watch = edge(ebiten.KeyEnter), edge(ebiten.KeyR), edge(ebiten.KeyE)
	b.changeKit, b.delay = edge(ebiten.KeyF), edge(ebiten.KeyC)
	b.mute, b.music, b.effects = edge(ebiten.KeyM), edge(ebiten.KeyB), edge(ebiten.KeyV)
	ids := ebiten.AppendGamepadIDs(nil)
	for _, id := range g.pads {
		if !slices.Contains(ids, id) {
			b.lost = true
		}
	}
	g.pads = ids
	var raw chord.Raw
	for _, id := range ids {
		press := func(key ebiten.StandardGamepadButton) bool {
			hit := inpututil.IsStandardGamepadButtonJustPressed(id, key)
			if hit {
				g.pad = true
			}
			return hit
		}
		down := func(key ebiten.StandardGamepadButton) bool {
			return press(key) || ebiten.IsStandardGamepadButtonPressed(id, key)
		}
		x := ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickHorizontal)
		if down(ebiten.StandardGamepadButtonLeftLeft) || x < -.35 {
			b.Move, g.pad = -1, true
		}
		if down(ebiten.StandardGamepadButtonLeftRight) || x > .35 {
			b.Move, g.pad = 1, true
		}
		b.Down = b.Down || down(ebiten.StandardGamepadButtonLeftBottom) || ebiten.StandardGamepadAxisValue(id, ebiten.StandardGamepadAxisLeftStickVertical) > .55
		b.Jump = b.Jump || down(ebiten.StandardGamepadButtonRightBottom)
		b.Guard = b.Guard || down(ebiten.StandardGamepadButtonFrontTopRight)
		b.changeKit = b.changeKit || press(ebiten.StandardGamepadButtonLeftTop)
		b.watch = b.watch || press(ebiten.StandardGamepadButtonRightStick)
		b.delay = b.delay || press(ebiten.StandardGamepadButtonLeftStick)
		if press(ebiten.StandardGamepadButtonFrontTopLeft) {
			b.mode, b.selectMode = (g.Mode+1)%trial.Modes, true
		}
		if press(ebiten.StandardGamepadButtonCenterRight) {
			if g.ready {
				b.start = true
			} else {
				b.retry = true
			}
		}
		b.pause = b.pause || press(ebiten.StandardGamepadButtonCenterLeft)
		raw.Face[chord.Right] = raw.Face[chord.Right] || down(ebiten.StandardGamepadButtonRightRight)
		raw.Face[chord.Top] = raw.Face[chord.Top] || down(ebiten.StandardGamepadButtonRightTop)
		raw.Face[chord.Left] = raw.Face[chord.Left] || down(ebiten.StandardGamepadButtonRightLeft)
		raw.ZL = raw.ZL || down(ebiten.StandardGamepadButtonFrontBottomLeft)
	}
	g.padActions(&b, raw)
	return b
}

// Keep the free attack repeatable. Skills are single presses even when
// another face is released first or the modifier changes under the thumb.
func (g *game) padActions(b *buttons, raw chord.Raw) {
	out := g.chords.Step(raw)
	b.Attack = b.Attack || out.Plain[chord.Left]
	switch {
	case !g.face[chord.Top] && out.Plain[chord.Top]:
		b.Skill = sim.KeelCut
	case !g.face[chord.Right] && out.Plain[chord.Right]:
		b.Skill = sim.LiftStep
	case !g.face[chord.Right] && out.ZL && out.Chord == chord.Right+1:
		b.Skill = sim.Breakwater
	case !g.face[chord.Top] && out.ZL && out.Chord == chord.Top+1:
		b.Skill = sim.Deadweight
	}
	g.face = raw.Face
}

func (g *game) reset(m trial.Mode, watch bool) {
	g.Reset(m)
	g.fx = effects{}
	g.buttons = sim.VanguardInput{}
	g.ready, g.watch, g.neutral, g.finish = !watch, watch, true, 0
	g.sound.pause()
}

func (g *game) suspend() {
	g.neutral, g.paused = true, true
	g.sound.pause()
}

func (g *game) Update() error {
	b := g.read()
	focus := ebiten.IsFocused()
	g.focused = g.focused || focus
	if b.lost || g.focused && !focus {
		g.suspend()
		return nil
	}
	g.update(b)
	return nil
}

func (g *game) update(b buttons) {
	if b.mute {
		g.quiet = !g.quiet
	}
	if b.music {
		g.noScore = !g.noScore
	}
	if b.effects {
		g.detail = (g.detail + 1) % 3
	}
	if b.pause {
		g.paused = !g.paused
		g.neutral = true
	}
	if b.selectMode || b.retry || b.watch || b.changeKit || (b.delay && g.Mode == trial.Flank) {
		mode := g.Mode
		if b.selectMode {
			mode = b.mode
		}
		if b.changeKit {
			g.Kit.Opening = !g.Kit.Opening
		}
		if b.delay && mode == trial.Flank {
			g.Late = !g.Late
		}
		g.paused = false
		g.reset(mode, b.watch)
		return
	}
	if g.paused {
		g.sound.pause()
		return
	}
	g.clock++
	if g.neutral {
		if b.VanguardInput == (sim.VanguardInput{}) {
			g.neutral = false
		}
		b.VanguardInput = sim.VanguardInput{}
	}
	if g.ready && !b.start && b.VanguardInput == (sim.VanguardInput{}) {
		g.sound.background(g.quiet, g.noScore || g.Tick == 0)
		return
	}
	g.ready = false
	g.sound.background(g.quiet, g.noScore)
	in := b.VanguardInput
	if g.watch {
		if g.Tick >= g.DemoTicks() {
			g.finish++
			if g.finish >= 90 {
				g.reset(g.Mode, false)
			}
			return
		}
		in = g.Demo()
	}
	g.buttons = in
	last := g.World
	wasGrounded := last.Player.Grounded
	x := last.Player.X
	g.Step(in)
	if last != g.World {
		g.fx = effects{}
		g.neutral = true
		g.sound.stopFX()
		if !g.quiet && g.sound != nil {
			g.sound.running = true
			g.sound.damage.play(1)
		}
		if g.Mode != trial.Hunt {
			g.ready = true
		}
		return
	}
	g.animate(x)
	if !g.quiet {
		g.sound.play(g.Trial, wasGrounded)
	}
}

func (*game) Layout(int, int) (int, int) { return view.Width, view.Height }

func newGame(audio bool) (*game, error) {
	r, err := trial.New()
	if err != nil {
		return nil, err
	}
	g := &game{Trial: r, ready: true}
	if err := g.load(); err != nil {
		return nil, err
	}
	if audio {
		if g.sound, err = newMixer(); err != nil {
			return nil, err
		}
	}
	return g, nil
}

func main() {
	g, err := newGame(os.Getenv("ARCANE_SILENT") != "1" && os.Getenv("ARCANE_NO_AUDIO") != "1")
	if err != nil {
		log.Fatal(err)
	}
	ebiten.SetWindowSize(view.Width*2, view.Height*2)
	ebiten.SetWindowTitle("Vanguard  ·  Drop the Keel")
	ebiten.SetRunnableOnUnfocused(true)
	if err := ebiten.RunGame(g); err != nil {
		log.Fatal(err)
	}
}
