package vanguard

import (
	"testing"

	"arcanesteampunk/internal/chord"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"
)

func testGame(t *testing.T) *Game {
	t.Helper()
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	return &Game{Trial: r, ready: true}
}

func TestControllerPressAndRelease(t *testing.T) {
	g := testGame(t)
	press := func(zl bool, faces ...int) buttons {
		var b buttons
		raw := chord.Raw{ZL: zl}
		for _, i := range faces {
			raw.Face[i] = true
		}
		g.padActions(&b, raw)
		return b
	}
	for _, tc := range []struct {
		zl    bool
		face  int
		skill sim.VanguardMove
	}{
		{false, chord.Top, sim.KeelCut}, {false, chord.Right, sim.LiftStep},
		{true, chord.Top, sim.Deadweight}, {true, chord.Right, sim.Breakwater},
	} {
		if b := press(tc.zl, tc.face); b.Skill != tc.skill || b.Attack {
			t.Fatalf("%+v started %+v", tc, b)
		}
		for _, zl := range []bool{tc.zl, !tc.zl, tc.zl} {
			if b := press(zl, tc.face); b.Skill != 0 || b.Attack {
				t.Fatalf("held or changed chord retriggered %+v", b)
			}
		}
		press(false)
	}
	for range 50 {
		if !press(false, chord.Left).Attack {
			t.Fatal("free attack stopped repeating")
		}
	}
	press(false)
	press(false, chord.Right)
	press(false, chord.Right, chord.Top)
	if press(false, chord.Right).Skill != 0 {
		t.Fatal("releasing Top retriggered Right")
	}
}

func TestPauseRetryAndKit(t *testing.T) {
	g := testGame(t)
	g.update(buttons{watch: true})
	for range 106 {
		g.update(buttons{})
	}
	if g.Kit.Weight != sim.BallastTicks || g.Stats.Catches != 1 {
		t.Fatal("no catch")
	}
	g.Suspend()
	before := g.Stats
	for range 220 {
		g.update(buttons{VanguardInput: sim.VanguardInput{Jump: true}})
	}
	if g.Stats != before || g.Kit.Weight != sim.BallastTicks {
		t.Fatal("time passed during pause")
	}
	g.update(buttons{selectMode: true, mode: trial.Flank})
	if !g.ready || g.watch || g.paused || g.Kit.Weight != 0 || g.Stats != (trial.Tally{}) {
		t.Fatal("drill change leaked a previous run")
	}
	g.update(buttons{delay: true})
	g.update(buttons{changeKit: true})
	attack := buttons{VanguardInput: sim.VanguardInput{Attack: true}}
	g.update(attack)
	if !g.ready || !g.Kit.Opening || !g.Late {
		t.Fatal("held action skipped ready screen or lost preferences")
	}
	g.update(buttons{})
	g.update(attack)
	if g.ready || !g.World.Player.Swing.Active {
		t.Fatal("fresh attack failed to begin")
	}
	g.update(buttons{pause: true})
	attack.pause = true
	g.update(attack)
	if !g.neutral || g.buttons.Attack {
		t.Fatal("resume forwarded held attack")
	}
	g.update(buttons{retry: true})
	g.update(buttons{watch: true})
	for range g.DemoTicks() + 90 {
		g.update(buttons{})
	}
	if !g.ready || g.watch || g.Tick != 0 || g.Kit.Action != 0 || !g.Late || !g.Kit.Opening {
		t.Fatal("demo did not return a clean player attempt")
	}
}

func TestMutedCuesStillShowCorrectState(t *testing.T) {
	g := testGame(t)
	g.update(buttons{mute: true, effects: true, watch: true})
	g.update(buttons{effects: true})
	for range 105 {
		g.update(buttons{})
	}
	if !g.quiet || g.detail != 2 || g.fx.bonus != 2 || g.fx.block == 0 || g.Kit.Weight != 180 {
		t.Fatal("catch lost with effects disabled")
	}
	for range 44 {
		g.update(buttons{})
	}
	if g.fx.notice != "Double impact" || g.Kit.Weight != 0 || g.Stats.Kills != 1 {
		t.Fatal("missing second contact")
	}
}
