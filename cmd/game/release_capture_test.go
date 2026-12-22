package main

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/menu"
)

func TestReleaseCaptureKeyboardPrompts(t *testing.T) {
	m := menu.New(menu.Fixture())
	m.UseCharacterScreen()
	m.UseInventoryGrid()
	c := captureGame{game: &game{gate: menu.NewRouter(m)}, stage: 1}
	for tab, name := range []string{"menu", "next-tab"} {
		if err := c.Update(); err != nil {
			t.Fatal(err)
		}
		if !m.Open || m.Tab != tab || c.pending != name {
			t.Fatalf("want %s on tab %d, got %q on tab %d", name, tab, c.pending, m.Tab)
		}
		var ops []charscreen.Op
		if m.CharacterActive() {
			ops = m.CharacterOps()
		} else {
			ops = m.InventoryOps(engineMetrics{})
		}
		if !slices.ContainsFunc(ops, func(op charscreen.Op) bool {
			return op.Kind == charscreen.Text && op.Text == "E"
		}) {
			t.Errorf("%s is missing the keyboard prompt for the next tab", name)
		}
		c.pending = "" // Draw finished writing the image.
	}
}
