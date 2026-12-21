package menu

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/charscreen"
)

func rowText(f Frame, i int) string { return f.Rows[i].Text }

func hasLine(f Frame, prefix string) bool {
	return slices.ContainsFunc(f.Detail, func(s string) bool { return strings.HasPrefix(s, prefix) })
}

// The #257 captures reach the states they are named for, through the same
// gate the game uses.
func TestCharacterScenario(t *testing.T) {
	get := func(scenario, shot string) *charscreen.State {
		t.Helper()
		_, s := replayScenario(t, scenario)
		c := s[shot].Char
		if c == nil || !s[shot].Menu.Open || s[shot].Menu.Tab != 0 {
			t.Fatalf("%s %s: not on the Character screen", scenario, shot)
		}
		return c
	}
	check := func(scenario, shot string, ok func(*charscreen.State) bool) {
		t.Helper()
		if c := get(scenario, shot); !ok(c) {
			t.Errorf("%s %s: %+v", scenario, shot, *c)
		}
	}
	const pipe = "hud-pipe-1000x600"
	check(pipe, "char-shield", func(c *charscreen.State) bool { return c.Pair == 0 && c.Slot == 5 })
	check(pipe, "char-dual-wield", func(c *charscreen.State) bool { return c.Pair == 1 && c.Slot == 5 && !c.Picking })
	check(pipe, "char-two-handed-linked", func(c *charscreen.State) bool { return c.Pair == 2 && c.Slot == 11 })
	check(pipe, "char-ring-2", func(c *charscreen.State) bool {
		return c.Slot == 10 && c.Detail && c.Item(10) == "ring" && c.Title(10) == "Copper Ring"
	})
	check(pipe, "char-ring-1", func(c *charscreen.State) bool { return c.Slot == 9 && c.Detail && c.Item(9) == charscreen.Empty })
	check(pipe, "char-attr-applied", func(c *charscreen.State) bool { return c.Base[0] == 13 && c.Delta[0] == 0 && c.Left() == 2 })
	check(pipe, "char-attr-preview", func(c *charscreen.State) bool { return c.Base[0] == 13 && c.Delta[0] == 1 && c.Left() == 1 })
	check(pipe, "char-attr-cancelled", func(c *charscreen.State) bool { return c.Base[0] == 13 && c.Delta[0] == 0 && c.Left() == 2 })
	check("controls-walk-jump", "character-dirty-exit", func(c *charscreen.State) bool { return c.Dialog == charscreen.LeaveDialog && c.Choice == 0 })
	check("hud-contact", "character-failed-commit", func(c *charscreen.State) bool { return c.Failed && c.Base[0] == 12 && c.Delta[0] == 1 })
	check("hud-contact", "character-effect-expired", func(c *charscreen.State) bool {
		return c.Effects && len(c.Entries) == 6 && c.Entries[c.Focused].Name == "Steady hand"
	})
	check("hud-camera-limits", "character-effects-before-expiry", func(c *charscreen.State) bool { return c.Effects && c.Spent() == 1 })
	check("skill-sweep-spring", "character-staff-picker", func(c *charscreen.State) bool { return c.Picking && c.Pick == 2 && c.Pair == 0 })
	check("yard-training", "character-linked-detail-2x", func(c *charscreen.State) bool { return c.Pair == 2 && c.Slot == 11 && c.Detail })
	check("yard-training", "character-discard-2x", func(c *charscreen.State) bool { return c.Dialog == charscreen.CancelDialog })
	check("ui-menu-sizes", "character-3x", func(c *charscreen.State) bool { return c.Slot == 5 && !c.Detail })
}

func TestAttributeDialogKeepsDraftUntilChosen(t *testing.T) {
	m := openMenu(t)
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	if m.Modal == nil || len(m.Modal.Options) != 5 {
		t.Fatalf("modal %+v", m.Modal)
	}
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Cancel: true}) // closing the dialog keeps the draft
	if m.Modal != nil || !m.Sheet.Dirty() || m.Sheet.Base[0] != 12 {
		t.Errorf("draft %v base %v", m.Sheet.Draft, m.Sheet.Base)
	}
	if f := Layout(m); f.Rows[0].Text != "Strength 13 (was 12)" {
		t.Errorf("row %q", f.Rows[0].Text)
	}
}
