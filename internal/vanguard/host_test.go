package vanguard

import (
	"testing"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"
)

func TestTrialVisits(t *testing.T) {
	g := testGame(t)
	if g.Active() || (*Game)(nil).Active() {
		t.Fatal("only Start should take control")
	}
	g.Start(Preferences{Pad: true, SelfEffects: 50})
	g.update(buttons{VanguardInput: sim.VanguardInput{Attack: true}})
	if !g.Active() || !g.pad || g.effectLevel() != 50 || !g.ready || g.Tick != 0 {
		t.Fatal("lost the profile settings or started on a held menu action")
	}
	g.update(buttons{selectMode: true, mode: trial.Flank, changeKit: true, watch: true, delay: true, mute: true, music: true})
	g.update(buttons{})
	if !g.watch || !g.Kit.Opening || !g.Late || g.Tick != 1 {
		t.Fatal("expected the opening kit in the late Flank demo")
	}
	g.update(buttons{exit: true, pause: true})
	if !g.paused || !g.Active() {
		t.Fatal("first Escape should pause")
	}
	g.update(buttons{exit: true, lost: true})
	if !g.Active() {
		t.Fatal("losing focus or a controller should never leave the trial")
	}
	g.update(buttons{exit: true, pause: true})
	if g.Active() {
		t.Fatal("second Escape should return to the profile")
	}
	g.Start(Preferences{})
	if !g.Active() || g.pad || g.detail != 2 || g.paused || !g.ready || g.quiet || g.noScore || g.clock != 0 ||
		g.Mode != trial.Catch || g.Kit.Opening || g.Late || g.watch || g.Tick != 0 || g.Stats != (trial.Tally{}) {
		t.Fatal("a previous loan leaked into a new one")
	}
}

func TestChangePlayerAcrossLoans(t *testing.T) {
	look := appearance.Look{1, 1, 1, 1, 2, 2}
	g, err := New(Options{Look: &look})
	if err != nil {
		t.Fatal(err)
	}
	body, loaded, scene := g.body[0], g.loaded[0], g.scene
	if err := g.Dress(look); err != nil || g.body[0] != body || g.loaded[0] != loaded {
		t.Fatal("unchanged appearance was reloaded")
	}
	look[appearance.Body] = 0
	if err := g.Dress(look); err != nil {
		t.Fatal(err)
	}
	if g.body[0] == body || g.loaded[0] == loaded || g.scene != scene || g.look == nil || *g.look != look {
		t.Fatal("changing the body must update the charged and uncharged sprites and keep the hunt")
	}
}

func TestStandaloneEscapeResumes(t *testing.T) {
	g := testGame(t)
	g.standalone = true
	g.Start(Preferences{SelfEffects: 100})
	g.update(buttons{VanguardInput: sim.VanguardInput{Attack: true}})
	if g.detail != 0 || !g.World.Player.Swing.Active {
		t.Fatal("the standalone trial must accept the first attack")
	}
	esc := buttons{pause: true, exit: true}
	g.update(esc)
	g.update(esc)
	if !g.Active() || g.paused {
		t.Fatal("the standalone guide has no profile to return to")
	}
	g.update(buttons{effects: true})
	if g.effectLevel() != 35 {
		t.Fatal("lost the study's reduced effect level")
	}
}

func TestNativeController(t *testing.T) {
	g := testGame(t)
	g.Start(Preferences{})
	sample := func(pad *licpad.Sample) buttons {
		var b buttons
		var raw chord.Raw
		g.readNative(&b, &raw, pad)
		g.padActions(&b, raw)
		return b
	}
	press := func(mask uint32) buttons {
		return sample(&licpad.Sample{X: 2048, Y: 2048, Buttons: mask})
	}
	g.update(press(0))
	g.update(press(licpad.ButtonPlus))
	g.update(press(licpad.ButtonPlus))
	if !g.pad || g.Tick != 2 {
		t.Fatal("holding Start retried the drill")
	}
	g.update(press(licpad.ButtonL))
	g.update(press(licpad.ButtonL))
	g.update(press(licpad.ButtonUp | licpad.ButtonLeftStick))
	g.update(press(licpad.ButtonRightStick))
	if g.Mode != trial.Flank || !g.Late || !g.Kit.Opening || !g.watch {
		t.Fatal("native pad could not select and watch a drill")
	}
	b := sample(&licpad.Sample{X: 0, Y: 0, Buttons: licpad.ButtonZL | licpad.ButtonTop})
	if b.Move != -1 || !b.Down || b.Skill != sim.Deadweight || press(licpad.ButtonTop).Skill != 0 {
		t.Fatal("native chord lost direction or cast twice")
	}
	b = press(licpad.ButtonEast | licpad.ButtonDown | licpad.ButtonBottom | licpad.ButtonR | licpad.ButtonLeftFace)
	if b.Move != 1 || !b.Down || !b.Jump || !b.Guard || !b.Attack {
		t.Fatal("missing native movement or combat action")
	}
	g.update(sample(nil))
	if !g.paused || !g.Active() || sample(nil).lost {
		t.Fatal("disconnect should pause once")
	}
	g.update(press(licpad.ButtonMinus))
	g.update(press(licpad.ButtonMinus))
	if g.paused {
		t.Fatal("holding Back paused the game again")
	}
	g.update(press(0))
	g.update(press(licpad.ButtonMinus))
	g.update(press(licpad.ButtonRight))
	if g.Active() {
		t.Fatal("the right face must exit the guide")
	}
}
