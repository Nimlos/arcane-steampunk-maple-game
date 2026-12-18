package menu

import (
	"image"
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/fonts"
	uis "arcanesteampunk/internal/uiparts/settings"
)

// perRune is a fixture face: every rune advances half the size.
type perRune struct{ scale float64 }

func (p perRune) Advance(s string, size float64) float64 {
	return float64(len([]rune(s))) * size * 0.5 * p.scale
}
func (perRune) Ascent(size float64) float64     { return size * 0.9 }
func (perRune) Descent(size float64) float64    { return size * 0.25 }
func (perRune) LineHeight(size float64) float64 { return size * 1.25 }

// recordedOr measures with the recorded Liberation table where it has the run
// and with perRune elsewhere.
type recordedOr struct{}

func try(f func() float64, fb float64) (v float64) {
	defer func() {
		if recover() != nil {
			v = fb
		}
	}()
	return f()
}

func (recordedOr) Advance(s string, size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Advance(s, size) }, perRune{1}.Advance(s, size))
}
func (recordedOr) Ascent(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Ascent(size) }, perRune{1}.Ascent(size))
}
func (recordedOr) Descent(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Descent(size) }, perRune{1}.Descent(size))
}
func (recordedOr) LineHeight(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.LineHeight(size) }, perRune{1}.LineHeight(size))
}

func newSettings(p *settings.Profile) (*settings.Session, *SettingsView) {
	s := settings.NewSession(p)
	s.Step(settings.Input{}) // start: nothing held
	return s, NewSettingsView(perRune{1})
}

func stap(s *settings.Session, b settings.Buttons) settings.Dest {
	d := s.Step(settings.Input{Held: b})
	if d2 := s.Step(settings.Input{}); d == settings.DestNone {
		return d2
	}
	return d
}

func cardByID(f *SettingsFrame, id string) SettingsCard {
	for _, c := range f.Cards {
		if c.ID == id {
			return c
		}
	}
	return SettingsCard{}
}

func TestSettingsTechnical1Coordinates(t *testing.T) {
	for _, p := range []*settings.Profile{settings.Controller, settings.Keyboard} {
		s, v := newSettings(p)
		f := v.Layout(s)
		wantPanes := [3]image.Rectangle{image.Rect(4, 34, 133, 314), image.Rect(138, 34, 352, 314), image.Rect(357, 34, 636, 314)}
		if f.Panes != wantPanes {
			t.Fatalf("%s panes %v", p.Name, f.Panes)
		}
		// Five visible cards at x 150, y 86 on a 43 pitch, 175 x 39.
		vis := 0
		for k, c := range f.Cards {
			if want := image.Rect(150, 86+43*k, 325, 86+43*k+39); c.Rect != want {
				t.Fatalf("card %d rect %v want %v", k, c.Rect, want)
			}
			if !c.Visible.Empty() {
				vis++
			}
		}
		if vis != 5 || len(f.Cards) != 6 {
			t.Fatalf("%d visible of %d cards", vis, len(f.Cards))
		}
		if f.Heading.Text != "Interface" || f.Heading.X != 154 || f.Status.Text != "Applied" {
			t.Fatalf("heading %+v status %+v", f.Heading, f.Status)
		}
		if d := f.Status.X + round(f.Status.Width) - 336; d < -1 || d > 1 {
			t.Fatalf("status right edge %d", f.Status.X+round(f.Status.Width))
		}
		wantTabs := []int{83, 167, 241, 300, 357, 432, 511, 573}
		for i, tab := range f.TopTabs {
			c := tab.Label.X + round(tab.Label.Width/2)
			if c < wantTabs[i]-1 || c > wantTabs[i]+1 {
				t.Fatalf("tab %d centre %d want %d", i, c, wantTabs[i])
			}
		}
		if !f.TopTabs[7].Active || f.Underline != image.Rect(546, 23, 600, 24) || f.Glint != image.Pt(573, 24) {
			t.Fatal("Settings tab underline or glint moved")
		}
		for j, pl := range f.Plates {
			if pl.Rect != image.Rect(15, 87+35*j, 122, 87+35*j+29) {
				t.Fatalf("plate %d %v", j, pl.Rect)
			}
		}
		if f.Playback.Rect.Dx() != 65 || f.Playback.Rect.Dy() != 21 || f.Playback.Rect.Min != image.Pt(552, 46) {
			t.Fatalf("playback %v", f.Playback.Rect)
		}
		if f.Undo.Rect.Min != image.Pt(372, 264) || f.Apply.Rect.Min != image.Pt(492, 264) {
			t.Fatal("Undo or Apply moved")
		}
		if len(f.Footer) != 5 {
			t.Fatalf("%d footer groups", len(f.Footer))
		}
		for k, g := range f.Footer {
			x := 18 + 121*k
			if g.Slot != k || g.Rect.Min.X != x || g.Glyph.Baseline != g.Label.Baseline {
				t.Fatalf("footer %d %+v", k, g)
			}
			if c := g.Glyph.X + round(g.Glyph.Width/2); c != x+19 {
				t.Fatalf("%s glyph %q centred at %d want %d", p.Name, g.Glyph.Text, c, x+19)
			}
			if g.Glyph.Width > 38 || g.Label.X != x+41 || g.Label.X+round(g.Label.Width) > x+120 {
				t.Fatalf("%s footer %d overflows: %+v %+v", p.Name, k, g.Glyph, g.Label)
			}
		}
		// The playback control fits with the ZR keycap in both profiles.
		pb := f.Playback
		if pb.Keycap.Empty() || pb.Keycap.Min.X < pb.Rect.Min.X+2 || pb.Keycap.Dy() > 17 ||
			pb.Label.X+round(pb.Label.Width) > pb.Rect.Max.X-2 {
			t.Fatalf("%s playback does not fit: %+v", p.Name, pb)
		}
		if pb.Label.Text != "Pause" || pb.KeycapRun.Text == "" {
			t.Fatalf("playback %+v", pb)
		}
	}
}

func TestSettingsFooterInactiveSlotsStayPut(t *testing.T) {
	s, v := newSettings(settings.Controller)
	row := v.Layout(s).Footer
	stap(s, settings.B) // category level
	cat := v.Layout(s).Footer
	if len(cat) != 5 || len(row) != 5 {
		t.Fatal("five groups on both levels")
	}
	for k := range cat {
		if cat[k].Rect != row[k].Rect {
			t.Fatalf("slot %d moved", k)
		}
	}
	// Clean: Apply and Undo are inactive on both levels; the duplicate Apply stays muted.
	for _, k := range []int{3, 4} {
		if row[k].Enabled || cat[k].Enabled {
			t.Fatalf("slot %d active while clean", k)
		}
	}
	if cat[0].Label.Text != "Back" || cat[1].Label.Text != "Select" || cat[3].Enabled {
		t.Fatalf("category prompts %+v", cat)
	}
	// An edit enables Undo and Apply on a row.
	stap(s, settings.A)
	stap(s, settings.Left)
	f := v.Layout(s)
	if !f.Footer[3].Enabled || !f.Footer[4].Enabled || f.Footer[1].Label.Text != "Adjust" {
		t.Fatalf("after edit %+v", f.Footer)
	}
	if _, ok := f.HitAt(f.Footer[3].Rect.Min.X+5, 340); !ok {
		t.Fatal("enabled slot has no hit target")
	}
	stap(s, settings.B)
	if h, ok := v.Layout(s).HitAt(18+121*3+5, 340); ok && h.Kind == HitFooter {
		t.Fatal("muted slot is hittable")
	}
}

func TestSettingsStillHidesZR(t *testing.T) {
	for _, p := range []*settings.Profile{settings.Controller, settings.Keyboard} {
		s, v := newSettings(p)
		if f := v.Layout(s); f.Playback.Keycap.Empty() {
			t.Fatal("ZR cue missing while animating")
		}
		stap(s, settings.ZR)
		f := v.Layout(s)
		if f.Playback.Label.Text != "Play" || f.Playback.Keycap.Empty() {
			t.Fatalf("manual pause %+v", f.Playback)
		}
		s.M.Set("accessibility.reduce_flashing", 1)
		f = v.Layout(s)
		if f.Playback.Label.Text != "Still" || !f.Playback.Keycap.Empty() || f.Playback.KeycapRun.Text != "" ||
			!f.Playback.State.Disabled || !f.Preview.Still {
			t.Fatalf("still %+v", f.Playback)
		}
		for _, h := range f.Hits {
			if h.Kind == HitPlayback {
				t.Fatal("playback is hittable under Still")
			}
		}
		if f.Playback.Rect.Dx() != 65 || f.Playback.Rect.Dy() != 21 {
			t.Fatal("control resized")
		}
	}
}

func TestSettingsScrollMetricsAndChatAfterFiveDowns(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	if f.ListClip.Dy() != 211 {
		t.Fatalf("clip %d", f.ListClip.Dy())
	}
	sc := f.Scroll
	if sc.Content != 254 || sc.MaxOffset != 43 || !sc.Active {
		t.Fatalf("scroll %+v", sc)
	}
	if sc.Thumb.Dy() != 176 || ThumbLength(254) != 176 {
		t.Fatalf("thumb %d", sc.Thumb.Dy())
	}
	if r := float64(sc.Thumb.Dy()) / 211; r < 0.832 || r > 0.835 {
		t.Fatalf("thumb ratio %v is not 5/6", r)
	}
	if sc.Thumb.Min.Y != 86 || sc.Track.Dy() != 211 {
		t.Fatalf("thumb %v track %v", sc.Thumb, sc.Track)
	}
	for i := 0; i < 5; i++ {
		stap(s, settings.Down)
	}
	f = v.Layout(s)
	chat := cardByID(f, "interface.chat")
	if s.M.Focus != "interface.chat" || f.Scroll.Offset != 43 {
		t.Fatalf("focus %s offset %d", s.M.Focus, f.Scroll.Offset)
	}
	if chat.Rect != image.Rect(150, 258, 325, 297) || chat.Visible != chat.Rect || !chat.State.Focused {
		t.Fatalf("chat %+v", chat)
	}
	if f.Scroll.Thumb.Max.Y != 297 {
		t.Fatalf("thumb bottom %d", f.Scroll.Thumb.Max.Y)
	}
	if got := cardByID(f, "interface.self"); !got.Visible.Empty() {
		t.Fatalf("first card still visible: %+v", got.Visible)
	}
	stap(s, settings.Down) // stops at the end
	if v.Layout(s).Scroll.Offset != 43 || s.M.Focus != "interface.chat" {
		t.Fatal("moved past the end")
	}
	for i := 0; i < 5; i++ {
		stap(s, settings.Up)
	}
	if f = v.Layout(s); f.Scroll.Offset != 0 || s.M.Focus != "interface.self" {
		t.Fatalf("back at top: offset %d focus %s", f.Scroll.Offset, s.M.Focus)
	}
}

func TestSettingsWheelTrackClickAndDragShareBounds(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	v.Wheel(-1)
	if v.Layout(s).Scroll.Offset != 0 {
		t.Fatal("wheel went above the top")
	}
	v.Wheel(1)
	f = v.Layout(s)
	if f.Scroll.Offset != 43 {
		t.Fatalf("one notch %d", f.Scroll.Offset)
	}
	v.Wheel(1)
	if v.Layout(s).Scroll.Offset != 43 {
		t.Fatal("wheel went past the end")
	}
	// Track click below the thumb at the end does nothing more; above it pages up.
	if h, _ := f.HitAt(334, 120); h.Kind != HitTrack && h.Kind != HitThumb {
		t.Fatalf("hit %v", h.Kind)
	}
	f = v.Layout(s)
	if !v.Press(334, 90) || v.Layout(s).Scroll.Offset != 0 {
		t.Fatal("track click above the thumb")
	}
	f = v.Layout(s)
	if !v.Press(334, 295) || v.Layout(s).Scroll.Offset != 43 {
		t.Fatal("track click below the thumb")
	}
	// Drag from the thumb to far above, then far below: bounds are 0 and 43.
	f = v.Layout(s)
	y := f.Scroll.Thumb.Min.Y + 10
	if !v.Press(334, y) || !v.Dragging() {
		t.Fatal("thumb press did not start a drag")
	}
	v.DragTo(-500)
	if v.Layout(s).Scroll.Offset != 0 {
		t.Fatal("drag above")
	}
	v.DragTo(900)
	f = v.Layout(s)
	if f.Scroll.Offset != 43 || f.Scroll.Thumb.Max.Y != 297 {
		t.Fatalf("drag below %+v", f.Scroll)
	}
	v.Release()
	if v.Dragging() {
		t.Fatal("release")
	}
	// The thumb position and offset are inverse at every offset.
	for off := 0; off <= 43; off++ {
		sc := scrollbar(254, off, 43)
		got := sc.OffsetForThumbTop(sc.Thumb.Min.Y)
		if again := scrollbar(254, got, 43); again.Thumb != sc.Thumb {
			t.Fatalf("offset %d maps to %d with a different thumb", off, got)
		}
		if (off == 0 || off == 43) && got != off {
			t.Fatalf("end offset %d round-trips to %d", off, got)
		}
	}
	// Content that fits shows a full muted thumb.
	sc := scrollbar(200, 0, 0)
	if sc.Active || sc.Thumb.Dy() != 211 {
		t.Fatalf("fits %+v", sc)
	}
}

func TestSettingsResizeRecomputesWrapThumbAndKeepsValuesAndFocus(t *testing.T) {
	s, v := newSettings(settings.Controller)
	stap(s, settings.Left) // self 95
	for i := 0; i < 5; i++ {
		stap(s, settings.Down)
	}
	f := v.Layout(s)
	before := f.Scroll
	// A wider face wraps "Other players’ effects" (22 runes * 8 = 176 > 159).
	v.SetMetrics(perRune{1.34})
	f = v.Layout(s)
	others := cardByID(f, "interface.others")
	if len(others.Labels) != 2 {
		t.Fatalf("others has %d label lines", len(others.Labels))
	}
	lh := v.lineH(fonts.SizeLabel)
	if others.Rect.Dy() != 39+lh {
		t.Fatalf("height %d want %d", others.Rect.Dy(), 39+lh)
	}
	if want := others.Rect.Min.Y + 27 + lh; others.Value.Baseline < want-2 || others.Slider.Track.Min.Y != others.Rect.Min.Y+25+lh {
		t.Fatalf("value line did not move: baseline %d, track %v", others.Value.Baseline, others.Slider.Track)
	}
	if f.Scroll.Content != 254+lh || f.Scroll.MaxOffset != 43+lh {
		t.Fatalf("content %d max %d", f.Scroll.Content, f.Scroll.MaxOffset)
	}
	if f.Scroll.Thumb.Dy() >= before.Thumb.Dy() || f.Scroll.Thumb.Dy() != ThumbLength(254+lh) {
		t.Fatalf("thumb %d did not shrink from %d", f.Scroll.Thumb.Dy(), before.Thumb.Dy())
	}
	if s.M.Value("interface.self") != 95 || s.M.Focus != "interface.chat" {
		t.Fatal("resize changed values or focus")
	}
	chat := cardByID(f, "interface.chat")
	if chat.Visible != chat.Rect || f.Scroll.Offset != f.Scroll.MaxOffset {
		t.Fatalf("focused card not kept in view: %+v offset %d", chat, f.Scroll.Offset)
	}
	if f.Scroll.Thumb.Max.Y != 297 {
		t.Fatalf("thumb travel ends at %d", f.Scroll.Thumb.Max.Y)
	}
	// Back to the narrow face restores the standard geometry.
	v.SetMetrics(perRune{1})
	if g := v.Layout(s); g.Scroll.Content != 254 || g.Scroll.Offset != 43 || s.M.Focus != "interface.chat" {
		t.Fatalf("restore %+v", g.Scroll)
	}
}

func TestSettingsLongRecordedLabelWrapsAndKeepsValueLine(t *testing.T) {
	long := "Other players’ skill effect intensity"
	m := settings.NewWith([]settings.Category{{ID: "interface", Label: "Interface", Rows: []settings.Row{
		{ID: "interface.self", Label: "Your effects", Kind: settings.Slider, Default: 100},
		{ID: "interface.long", Label: long, Kind: settings.Slider, Default: 30},
		{ID: "interface.tail", Label: "Chat", Kind: settings.Toggle, Options: []string{"Off", "On"}, Default: 1},
	}}})
	s := settings.NewSessionWith(m, settings.Controller)
	s.Step(settings.Input{})
	v := NewSettingsView(recordedOr{})
	f := v.Layout(s)
	c := cardByID(f, "interface.long")
	if len(c.Labels) != 2 {
		t.Fatalf("lines %d", len(c.Labels))
	}
	lh := v.lineH(fonts.SizeLabel)
	if c.Rect.Dy() != 39+lh || c.Rect.Min.Y != 86+43 {
		t.Fatalf("rect %v", c.Rect)
	}
	if c.Labels[1].Baseline-c.Labels[0].Baseline != lh {
		t.Fatal("line spacing")
	}
	for _, l := range c.Labels {
		if l.Width > fonts.LabelWidth {
			t.Fatalf("line %q overflows: %v", l.Text, l.Width)
		}
	}
	tail := cardByID(f, "interface.tail")
	if tail.Rect.Min.Y != c.Rect.Max.Y+4 {
		t.Fatal("next card does not follow the taller one with a 4 px gap")
	}
	// 3 cards: 39 + (39+lh) + 39 + 8 fits the clip, so the thumb is full and muted.
	if f.Scroll.Active || f.Scroll.Thumb.Dy() != 211 {
		t.Fatalf("scroll %+v", f.Scroll)
	}
}

func TestSettingsEditedStatesAndDiamond(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	if f.Edited || f.Status.Text != "Applied" || f.Status.Role != RoleMint {
		t.Fatal("clean frame")
	}
	for _, p := range f.Plates {
		if p.Edited || p.State.Draft != uis.Clean {
			t.Fatalf("%s edited while clean", p.ID)
		}
	}
	// Edit elsewhere: Accessibility goes dirty while Interface stays clean and current.
	s.M.Set("accessibility.screen_shake", 20)
	f = v.Layout(s)
	if !f.Edited || f.Status.Text != "Edited" || f.Status.Role != RoleGold {
		t.Fatalf("status %+v", f.Status)
	}
	var acc, cur SettingsPlate
	for _, p := range f.Plates {
		switch p.ID {
		case "accessibility":
			acc = p
		case "interface":
			cur = p
		}
	}
	if cur.Edited || cur.State.Draft != uis.Clean || !cur.State.Retained {
		t.Fatalf("current clean category %+v", cur)
	}
	if !acc.Edited || acc.State.Draft != uis.Edited || acc.Diamond == (image.Point{}) {
		t.Fatalf("accessibility %+v", acc)
	}
	for _, c := range f.Cards {
		if c.State.Draft != uis.Clean {
			t.Fatalf("card %s marked edited in a clean category", c.ID)
		}
	}
	// The diamond clears the label with real Liberation widths, and sits clear of rule diamonds.
	vr := NewSettingsView(recordedOr{})
	g := vr.Layout(s)
	for _, p := range g.Plates {
		if p.ID != "accessibility" {
			continue
		}
		right := p.Label.X + round(p.Label.Width)
		if p.Diamond.X-3 < right+2 || p.Diamond.X+3 > p.Rect.Max.X-2 {
			t.Fatalf("diamond %v vs label right %d plate %v", p.Diamond, right, p.Rect)
		}
	}
	// Accessibility focused with and without the diamond.
	for _, edited := range []bool{true, false} {
		s2, v2 := newSettings(settings.Controller)
		if edited {
			s2.M.Set("accessibility.screen_shake", 20)
		}
		stap(s2, settings.B)
		stap(s2, settings.Down)
		f := v2.Layout(s2)
		if f.CategoryID != "accessibility" {
			t.Fatalf("category %s", f.CategoryID)
		}
		for _, p := range f.Plates {
			if p.ID == "accessibility" && (p.Edited != edited || !p.State.Focused) {
				t.Fatalf("edited=%v plate %+v", edited, p)
			}
		}
		if got := f.Focused(); len(got) != 1 || got[0] != "category:accessibility" {
			t.Fatalf("focus outlines %v", got)
		}
	}
	// A row edit marks the card and, once it returns to baseline, clears it.
	s.M.Set("interface.self", 90)
	if c := cardByID(v.Layout(s), "interface.self"); c.State.Draft != uis.Edited {
		t.Fatal("edited card")
	}
	s.M.Set("interface.self", 100)
	if c := cardByID(v.Layout(s), "interface.self"); c.State.Draft != uis.Clean {
		t.Fatal("returned card")
	}
}

func TestSettingsUnavailableAndEmptyStates(t *testing.T) {
	s, v := newSettings(settings.Controller)
	s.SetUnavailable("interface.minimap", "Minimap needs a larger window than this one provides today.")
	f := v.Layout(s)
	c := cardByID(f, "interface.minimap")
	if !c.Unavailable || !c.State.Disabled || len(c.Reason) < 2 || c.Value.Text != "" || c.Chevron[0] != (image.Rectangle{}) {
		t.Fatalf("unavailable %+v", c)
	}
	if c.Rect.Dy() != 39+(len(c.Reason)-1)*v.lineH(fonts.SizeValue) {
		t.Fatalf("reason height %d", c.Rect.Dy())
	}
	for _, h := range f.Hits {
		if h.ID == "interface.minimap" && h.Kind != HitCard {
			t.Fatalf("unavailable row has %v target", h.Kind)
		}
	}
	// Focus it: no Adjust prompt.
	stap(s, settings.Down)
	stap(s, settings.Down)
	stap(s, settings.Down)
	f = v.Layout(s)
	if s.M.Focus != "interface.minimap" || f.Footer[1].Enabled {
		t.Fatalf("focus %s adjust enabled %v", s.M.Focus, f.Footer[1].Enabled)
	}
	// Empty category keeps focus on its plate and explains why.
	m := settings.NewWith([]settings.Category{
		{ID: "interface", Label: "Interface", Rows: nil},
		{ID: "display", Label: "Display", Rows: nil},
	})
	e := settings.NewSessionWith(m, settings.Controller)
	e.Step(settings.Input{})
	ev := NewSettingsView(perRune{1})
	f = ev.Layout(e)
	if !f.Empty || len(f.EmptyText) == 0 || len(f.Cards) != 0 || f.Scroll.Active || f.Scroll.Thumb.Dy() != 211 {
		t.Fatalf("empty %+v", f)
	}
	if got := f.Focused(); len(got) != 1 || got[0] != "category:interface" {
		t.Fatalf("focus %v", got)
	}
}

func TestSettingsEveryDialogRestoresFocus(t *testing.T) {
	type setup struct {
		name string
		kind settings.ModalKind
		open func(*settings.Session)
		opts int
	}
	cases := []setup{
		{"defaults", settings.ModalDefaults, func(s *settings.Session) { stap(s, settings.Left); stap(s, settings.Y) }, 2},
		{"undo", settings.ModalUndo, func(s *settings.Session) {
			stap(s, settings.Left)
			s.M.Set("accessibility.screen_shake", 20)
			stap(s, settings.X)
		}, 2},
		{"leave", settings.ModalLeave, func(s *settings.Session) { stap(s, settings.Left); stap(s, settings.R) }, 3},
	}
	for _, tc := range cases {
		s, v := newSettings(settings.Controller)
		stap(s, settings.Down)
		stap(s, settings.Down)
		tc.open(s)
		focusBefore := s.FocusID()
		f := v.Layout(s)
		d := f.Dialog
		if d == nil || d.Kind != tc.kind || len(d.Options) != tc.opts {
			t.Fatalf("%s: dialog %+v", tc.name, d)
		}
		if d.Options[0].State.Focused != true || !d.Rect.In(image.Rect(0, 0, ScreenW, ScreenH)) {
			t.Fatalf("%s: cancel not first or dialog off screen", tc.name)
		}
		if got := f.Focused(); len(got) != 1 || got[0] != "modal:0" {
			t.Fatalf("%s: outlines %v", tc.name, got)
		}
		if d.Title.Text == "" || len(d.Message) == 0 {
			t.Fatalf("%s: text", tc.name)
		}
		// Everything underneath is blocked: only dialog options are hittable.
		for _, h := range f.Hits {
			if h.Kind != HitModalOption {
				t.Fatalf("%s: %v target under a dialog", tc.name, h.Kind)
			}
		}
		if _, ok := f.HitAt(20, 100); ok {
			t.Fatalf("%s: plate reachable", tc.name)
		}
		for _, p := range f.Plates {
			if p.State.Focused {
				t.Fatalf("%s: plate outline under a dialog", tc.name)
			}
		}
		// The invoking control stays retained.
		retained := 0
		for _, c := range f.Cards {
			if c.State.Retained {
				retained++
			}
		}
		for _, p := range f.Plates {
			if p.State.Retained {
				retained++
			}
		}
		if retained == 0 {
			t.Fatalf("%s: no retained invoker", tc.name)
		}
		// Moving the selection moves the one outline.
		stap(s, settings.Down)
		f = v.Layout(s)
		if got := f.Focused(); len(got) != 1 || got[0] != "modal:1" {
			t.Fatalf("%s: after Down %v", tc.name, got)
		}
		// Cancel restores the invoking focus and the draft.
		stap(s, settings.B)
		f = v.Layout(s)
		if f.Dialog != nil || s.FocusID() != focusBefore && tc.name != "leave" {
			t.Fatalf("%s: focus %s want %s", tc.name, s.FocusID(), focusBefore)
		}
		if got := f.Focused(); len(got) != 1 {
			t.Fatalf("%s: outlines after close %v", tc.name, got)
		}
		if !s.M.Dirty() {
			t.Fatalf("%s: cancel lost the draft", tc.name)
		}
	}
}

func TestSettingsApplyFailureNotice(t *testing.T) {
	s, v := newSettings(settings.Controller)
	s.M.ApplyHook = func(map[string]int) error { return errFail }
	stap(s, settings.Left)
	stap(s, settings.A)
	f := v.Layout(s)
	if f.Notice.Text == "" || !f.Edited || !f.Apply.State.Primary {
		t.Fatalf("notice %+v", f.Notice)
	}
}

type failErr string

func (e failErr) Error() string { return string(e) }

const errFail = failErr("disk full")

func TestSettingsHitTargetsMatchDrawing(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	c := cardByID(f, "interface.self")
	h, ok := f.HitAt(200, c.Slider.Track.Min.Y+2)
	if !ok || h.Kind != HitSlider || h.ID != "interface.self" {
		t.Fatalf("slider hit %+v", h)
	}
	if SliderValueAt(159) != 0 || SliderValueAt(159+115) != 100 || SliderValueAt(0) != 0 || SliderValueAt(999) != 100 {
		t.Fatal("slider bounds")
	}
	if SliderValueAt(159+58) != 50 {
		t.Fatalf("mid %d", SliderValueAt(159+58))
	}
	// The grip is centred on the end of the fill.
	if g := c.Slider.Grip; g.Min.X+g.Dx()/2 != c.Slider.Fill.Max.X {
		t.Fatalf("grip %v fill %v", g, c.Slider.Fill)
	}
	// A card sixth row is below the clip and has no target there.
	if h, ok := f.HitAt(200, 301); ok && h.Kind == HitCard {
		t.Fatalf("hidden card is hittable: %+v", h)
	}
	// Choice cards step with the left and right halves.
	s2, v2 := newSettings(settings.Controller)
	stap(s2, settings.B)
	stap(s2, settings.Up)
	stap(s2, settings.A)
	g := v2.Layout(s2)
	if g.CategoryID != "gameplay" {
		t.Fatalf("category %s", g.CategoryID)
	}
	y := cardByID(g, "gameplay.loot_filter").Rect.Min.Y + 30
	l, _ := g.HitAt(160, y)
	r, _ := g.HitAt(310, y)
	if l.Kind != HitAdjust || l.Dir != -1 || r.Kind != HitAdjust || r.Dir != 1 {
		t.Fatalf("adjust hits %+v %+v", l, r)
	}
	if p, _ := g.HitAt(30, 100); p.Kind != HitCategory {
		t.Fatalf("plate hit %+v", p)
	}
	if u, ok := g.HitAt(400, 270); ok && u.Kind == HitUndo {
		t.Fatal("clean Undo is hittable")
	}
}

func TestSettingsRunsSnapOnceAndClipToList(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	for _, c := range f.Cards {
		for _, l := range c.Labels {
			if l.Clip != ListClip {
				t.Fatalf("label %q unclipped", l.Text)
			}
		}
		if c.Value.Clip != ListClip {
			t.Fatalf("value %q unclipped", c.Value.Text)
		}
	}
	if f.Cards[0].Value.Text != "100%" || f.Cards[0].Value.X+round(f.Cards[0].Value.Width) != 318 {
		t.Fatalf("percent %+v", f.Cards[0].Value)
	}
}

func TestSettingsPreviewInputsAndLanes(t *testing.T) {
	s, v := newSettings(settings.Controller)
	f := v.Layout(s)
	if f.PreviewRect != image.Rect(371, 80, 617, 202) {
		t.Fatal(f.PreviewRect)
	}
	want := [3]int{100, 70, 30}
	for j, l := range f.Lanes {
		if l.CentreX != 411+81*j || l.Percent != want[j] || l.Plate.Dx() != 58 || l.Plate.Dy() != 18 || l.Plate.Min.Y != 87 {
			t.Fatalf("lane %d %+v", j, l)
		}
	}
	if f.Warning.Text != "Enemy warnings stay visible" {
		t.Fatal("warning caption")
	}
}
