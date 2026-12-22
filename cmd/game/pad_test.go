package main

import (
	"testing"

	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
)

// route applies one pad sample ahead of the shared gate, as Update does.
func route(g *menu.Gate, s licpad.Sample) (sim.Command, bool) {
	var c sim.Command
	var b menu.Buttons
	padApply(s, &c, &b, g.Menu.SettingsActive())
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
	padApply(licpad.Sample{X: 4000, Y: 2048, Buttons: licpad.ButtonBottom}, &c, &b, false)
	if c.Move != -1 || !c.Jump || !b.Confirm || !b.Right {
		t.Fatalf("pad should not override an existing move: %+v %+v", c, b)
	}
}

func TestNativeZLAndZRChangeInventoryCategory(t *testing.T) {
	m := menu.New(menu.Fixture())
	m.UseInventoryGrid()
	m.UseSkillsScreen()
	g := menu.NewGate(m)
	tap := func(mask uint32) {
		for _, bits := range []uint32{mask, 0} {
			route(g, licpad.Sample{X: 2048, Y: 2048, Buttons: bits})
		}
	}
	tap(licpad.ButtonMinus)
	tap(licpad.ButtonR)
	if !m.InventoryActive() || m.Category() != 0 {
		t.Fatalf("Inventory did not open on Gear: category %d", m.Category())
	}
	tap(licpad.ButtonZR)
	if m.Category() != 1 {
		t.Fatalf("ZR: category %d, want 1", m.Category())
	}
	tap(licpad.ButtonZL)
	if m.Category() != 0 {
		t.Fatalf("ZL: category %d, want 0", m.Category())
	}
}

func TestNativeSettingsRoundTrip(t *testing.T) {
	g := menu.NewGate(menu.New(menu.Fixture()))
	tap := func(mask uint32) {
		t.Helper()
		for _, bits := range []uint32{mask, 0} {
			if c, play := route(g, licpad.Sample{X: 2048, Y: 2048, Buttons: bits}); play || c != (sim.Command{}) {
				t.Fatalf("pad %x leaked into gameplay", bits)
			}
		}
	}
	tap(licpad.ButtonMinus)
	tap(licpad.ButtonL)
	if !g.Menu.SettingsActive() {
		t.Fatal("Settings did not open")
	}
	s := g.Menu.Settings
	tap(licpad.ButtonZR)
	if !s.M.ManualPause {
		t.Fatal("ZR did not pause")
	}
	tap(licpad.ButtonWest)
	tap(licpad.ButtonWest)
	tap(licpad.ButtonBottom)
	tap(licpad.ButtonWest)
	tap(licpad.ButtonLeftFace)
	if s.M.Value("interface.self") != 90 || s.M.Dirty() {
		t.Fatal("Undo lost the applied value")
	}
	tap(licpad.ButtonWest)
	tap(licpad.ButtonTop)
	if len(s.Modal().Options) == 0 {
		t.Fatal("Defaults did not open")
	}
	tap(licpad.ButtonRight)
	tap(licpad.ButtonLeftFace)
	tap(licpad.ButtonR)
	if g.Menu.Tab != 0 {
		t.Fatal("R did not return to Character")
	}
}

func TestMotionCycleOnPress(t *testing.T) {
	look := traveller{study: travellerview.Spring}
	for _, want := range []travellerview.Study{
		travellerview.Smooth, travellerview.Relaxed, travellerview.Compact, travellerview.Current,
		travellerview.Agile, travellerview.Expressive, travellerview.Spring,
	} {
		for _, held := range []bool{true, true, false} {
			look.cycleStudy(held)
			if look.study != want {
				t.Fatalf("want %v, got %v", want, look.study)
			}
		}
	}
}

func TestSpringRunOutsideComparison(t *testing.T) {
	look := traveller{study: travellerview.Compact}
	for _, comparing := range []bool{false, true} {
		look.comparing = comparing
		for room := range playtest.Count {
			want := travellerview.Spring
			if comparing && room == playtest.Platform {
				want = travellerview.Compact
			}
			if got := look.movement(room); got != want {
				t.Errorf("room %d comparing %v: got %v want %v", room, comparing, got, want)
			}
		}
	}
}

func TestNativeTravelInput(t *testing.T) {
	g := menu.NewGate(menu.New(menu.Fixture()))
	for _, tc := range []struct {
		x, y int
		bits uint32
		want sim.Command
	}{
		{2048, 2662, 0, sim.Command{}},
		{2048, 2663, 0, sim.Command{Up: true}},
		{4000, 4000, 0, sim.Command{Move: 1, Up: true}},
		{2048, 100, 0, sim.Command{}},
		{2048, 2048, licpad.ButtonUp | licpad.ButtonWest, sim.Command{Move: -1, Up: true}},
		{2048, 2048, licpad.ButtonLeftFace | licpad.ButtonTop, sim.Command{Attack: true, Skill: true}},
		{2048, 2048, licpad.ButtonPlus, sim.Command{Restart: true, Menu: true}},
	} {
		c, ok := route(g, licpad.Sample{X: tc.x, Y: tc.y, Buttons: tc.bits})
		if !ok || c != tc.want {
			t.Errorf("pad %+v mapped to %+v", tc, c)
		}
	}
}
