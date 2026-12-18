package main

import (
	"testing"

	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
)

// route applies one pad sample ahead of the shared gate, as Update does.
func route(g *menu.Gate, s licpad.Sample) (sim.Command, bool) {
	var c sim.Command
	var b menu.Buttons
	applyPad(s, &c, &b)
	return g.Route(c, b)
}

func TestPadMenuOpenConfirmCancelDoesNotLeakIntoGameplay(t *testing.T) {
	g := menu.NewGate(menu.New(menu.Fixture()))
	neutral := licpad.Sample{X: 2048, Y: 2048}
	minus := licpad.Sample{X: 2048, Y: 2048, Buttons: licpad.ButtonMinus}
	bottom := licpad.Sample{X: 2048, Y: 2048, Buttons: licpad.ButtonBottom}
	right := licpad.Sample{X: 2048, Y: 2048, Buttons: licpad.ButtonRight}

	if c, play := route(g, bottom); !play || !c.Jump {
		t.Fatalf("bottom outside the menu should jump: %+v play=%t", c, play)
	}
	route(g, neutral)
	if _, play := route(g, minus); play || !g.Menu.Open {
		t.Fatal("minus should open the menu and pause the world")
	}
	route(g, neutral)
	for _, s := range []licpad.Sample{bottom, neutral, right, neutral} {
		if c, play := route(g, s); play || c.Jump || c.Attack {
			t.Fatalf("menu input leaked into gameplay: %+v play=%t", c, play)
		}
	}
	for i := 0; i < 6 && g.Menu.Open; i++ {
		route(g, right)
		route(g, neutral)
	}
	if g.Menu.Open {
		t.Fatal("cancel did not close the menu")
	}
	// After closing, the pad's cancel and confirm do not act on the world.
	if c, play := route(g, neutral); !play || c.Jump || c.Attack {
		t.Fatalf("held cancel acted in gameplay: %+v play=%t", c, play)
	}
}

func TestPadAddsToOtherDevicesWithoutDuplicates(t *testing.T) {
	c := sim.Command{Move: -1, Jump: true}
	var b menu.Buttons
	applyPad(licpad.Sample{X: 4000, Y: 2048, Buttons: licpad.ButtonBottom}, &c, &b)
	if c.Move != -1 || !c.Jump || !b.Confirm || !b.Right {
		t.Fatalf("pad should not override an existing move: %+v %+v", c, b)
	}
}
