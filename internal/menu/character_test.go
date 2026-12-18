package menu

import (
	"slices"
	"strings"
	"testing"
)

func rowText(f Frame, i int) string { return f.Rows[i].Text }

func hasLine(f Frame, prefix string) bool {
	return slices.ContainsFunc(f.Detail, func(s string) bool { return strings.HasPrefix(s, prefix) })
}

// Criterion 1 and 2, through scenarios/hud-pipe-1000x600.json: both hands with
// a shield, dual wield and a linked two-handed item; either ring on its own;
// a point draft that is cancelled and one that is applied.
func TestCharacterScenario(t *testing.T) {
	_, s := replayScenario(t, "hud-pipe-1000x600")
	const main, off, ring1, ring2 = 5, 11, 9, 10

	f := s["char-shield"].Frame
	if rowText(f, main) != "Main hand: Pipe Wrench" || rowText(f, off) != "Off hand: Brass Buckler" || !hasLine(f, "Shield") {
		t.Errorf("shield: %q / %q %v", rowText(f, main), rowText(f, off), f.Detail)
	}
	f = s["char-dual-wield"].Frame
	if rowText(f, main) != "Main hand: Pipe Wrench" || rowText(f, off) != "Off hand: Spanner" {
		t.Errorf("dual wield: %q / %q", rowText(f, main), rowText(f, off))
	}
	f = s["char-two-handed-linked"].Frame
	if rowText(f, main) != "Main hand: Quayside Greatwrench" || rowText(f, off) != "Off hand: (linked)" ||
		!hasLine(f, "Occupied") {
		t.Errorf("two-handed: %q / %q %v", rowText(f, main), rowText(f, off), f.Detail)
	}

	if p := s["char-ring-2"].Place.Selected; p != ring2 || !hasLine(s["char-ring-2"].Frame, "Copper Ring") {
		t.Errorf("ring 2: selected %d %v", p, s["char-ring-2"].Frame.Detail)
	}
	if p := s["char-ring-1"].Place.Selected; p != ring1 || !hasLine(s["char-ring-1"].Frame, "Empty") {
		t.Errorf("ring 1: selected %d %v", p, s["char-ring-1"].Frame.Detail)
	}

	// Two points into Strength: a draft, with the effects previewed.
	pv := s["char-attr-preview"]
	if pv.Menu.Modal == nil || !hasLine(pv.Frame, "Strength 12 -> 14") || !hasLine(pv.Frame, "Points left: 1 of 3") ||
		!hasLine(pv.Frame, "Draft: not applied yet") || !hasLine(pv.Frame, "Attack 32 -> 36") {
		t.Errorf("preview: %+v %v", pv.Menu.Modal, pv.Frame.Detail)
	}
	if rowText(pv.Frame, 0) != "Strength 14 (was 12)" {
		t.Errorf("preview row %q", rowText(pv.Frame, 0))
	}
	if CharModalRect.Overlaps(DetailPane) || !CharModalRect.In(ListPane) {
		t.Errorf("attribute dialog %v covers the effect lines in %v", CharModalRect, DetailPane)
	}
	c := s["char-attr-cancelled"]
	if c.Menu.Modal != nil || rowText(c.Frame, 0) != "Strength 12" || !hasLine(c.Frame, "Points left: 3 of 3") || !hasLine(c.Frame, "Applied") {
		t.Errorf("cancelled: %q %v", rowText(c.Frame, 0), c.Frame.Detail)
	}
	a := s["char-attr-applied"]
	if a.Menu.Modal != nil || rowText(a.Frame, 0) != "Strength 13" || !hasLine(a.Frame, "Points left: 2 of 2") || !hasLine(a.Frame, "Attack 34") {
		t.Errorf("applied: %q %v", rowText(a.Frame, 0), a.Frame.Detail)
	}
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
