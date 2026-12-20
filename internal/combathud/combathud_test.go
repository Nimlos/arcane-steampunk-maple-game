package combathud_test

import (
	"bytes"
	"image"
	"image/color"
	"image/png"
	"os"
	"slices"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
)

func setup() (*menu.Menu, *combathud.State) {
	m := menu.New(menu.Fixture())
	combathud.Seed(m.Quests)
	return m, combathud.New(100)
}

func tap(m *menu.Menu, s *combathud.State, in combathud.Input) combathud.Result {
	r := s.Step(in, m.Quests.Tracker())
	s.Step(combathud.Input{}, m.Quests.Tracker())
	return r
}

// view is one composed study picture.
type view struct {
	pix *image.RGBA
	combathud.Frame
}

func compose(m *menu.Menu, s *combathud.State) view {
	pix := image.NewRGBA(combathud.Screen)
	return view{pix, combathud.Compose(pix, s, m.Quests, m.Skills)}
}

func (v view) texts(p combathud.Part) []string {
	var out []string
	for _, l := range v.Labels {
		if l.Part == p {
			out = append(out, l.Text)
		}
	}
	return out
}

// sheet reads an approved study strip from docs/art/studies.
func sheet(t *testing.T, path string) image.Image {
	t.Helper()
	f, err := os.Open("../../docs/art/studies/" + path)
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		t.Fatal(err)
	}
	return img
}

// matches counts the opaque pixels of src from at that v shows unchanged at
// to, and all of them.
func (v view) matches(src image.Image, at image.Point, to image.Rectangle) (same, all int) {
	for y := range to.Dy() {
		for x := range to.Dx() {
			want := color.RGBAModel.Convert(src.At(at.X+x, at.Y+y)).(color.RGBA)
			if want.A != 255 {
				continue
			}
			all++
			if v.pix.RGBAAt(to.Min.X+x, to.Min.Y+y) == want {
				same++
			}
		}
	}
	return same, all
}

func TestOpenEachNumberedObjectiveAndReturnToTheSameEntry(t *testing.T) {
	m, s := setup()
	tracker := m.Quests.Tracker()
	for i, id := range tracker {
		if id == "" {
			t.Fatalf("slot %d is empty", i+1)
		}
		r := tap(m, s, combathud.Input{Confirm: true})
		if r.Open != id || !m.OpenQuest(r.Open) {
			t.Fatalf("slot %d opened %q, want %q", i+1, r.Open, id)
		}
		q, _ := m.Quests.Quest(id)
		if !m.Open || m.Current().Name != "Active" || m.Focus != menu.List || m.Selected().Name != q.Region+" - "+q.Title {
			t.Fatalf("slot %d: journal shows %+v", i+1, m.Selected())
		}
		m.Step(menu.Buttons{Cancel: true})
		m.Step(menu.Buttons{})
		if m.Open || s.Focus != i {
			t.Fatalf("slot %d: open=%t focus=%d after B", i+1, m.Open, s.Focus)
		}
		tap(m, s, combathud.Input{Down: true})
	}
}

func TestBackFromAnOpenedEntryDoesNotAlsoCloseTheStudy(t *testing.T) {
	m, s := setup()
	s.Hold(combathud.Input{Cancel: true})
	if r := s.Step(combathud.Input{Cancel: true}, m.Quests.Tracker()); r.Close {
		t.Fatal("a held B closed the study")
	}
}

// Criterion 1: the embedded sheets are the approved studies, unchanged.
func TestEmbeddedArtMatchesApprovedStudies(t *testing.T) {
	for name, study := range map[string]string{
		"reedbank": "hud-06-reedbank/reedbank", "console": "hud-06-console/console",
		"warning": "settings-01-warning/warning", "dewclaw": "glasswater-ordinary-Dewclaw/dewclaw",
		"traveller": "first-crossing-motion/traveller", "palm-wave": "first-crossing-motion/palm-wave",
		"actions": "skills-03-actions/actions", "goods": "inventory-02-goods/goods", "marks": "journal-03-marks/marks",
	} {
		got, err := os.ReadFile("assets/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		want, err := os.ReadFile("../../docs/art/studies/" + study + ".png")
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(got, want) {
			t.Errorf("%s differs from %s", name, study)
		}
	}
}

// Criterion 1: the console and seals are on screen.
func TestShowsTheApprovedConsoleAndSeals(t *testing.T) {
	m, s := setup()
	v := compose(m, s)
	// The two globes, clear of their labels.
	console := sheet(t, "hud-06-console/console.png")
	for _, r := range []image.Rectangle{image.Rect(20, 322, 76, 336), image.Rect(564, 322, 620, 336)} {
		if same, all := v.matches(console, r.Min, r); all == 0 || same != all {
			t.Errorf("console %v: %d of %d pixels", r, same, all)
		}
	}
	marks := sheet(t, "journal-03-marks/marks.png")
	for i := range 3 {
		r := combathud.QuestRow(i)
		to := image.Rect(0, 0, 20, 20).Add(r.Min.Add(image.Pt(-1, -1)))
		if same, all := v.matches(marks, image.Pt(20*i, 0), to); all == 0 || same != all {
			t.Errorf("seal %d: %d of %d pixels", i+1, same, all)
		}
	}
	if got := v.texts(combathud.Quest); len(got) != 3 {
		t.Errorf("tracker counts %v", got)
	} else {
		t.Log("tracker counts", got)
	}
	if got := v.texts(combathud.Meter); !slices.Equal(got, []string{"HP", "94 / 120", "MP", "52 / 80", "Lv. 5", "67%"}) {
		t.Errorf("meters %v", got)
	}
}

// Criterion 1: the portals are identical map dots.
func TestPortalDotsAreIdentical(t *testing.T) {
	m, s := setup()
	v := compose(m, s)
	a, b := combathud.Portals[0], combathud.Portals[1]
	for y := -1; y <= 0; y++ {
		for x := -1; x <= 0; x++ {
			if p, q := v.pix.RGBAAt(a.X+x, a.Y+y), v.pix.RGBAAt(b.X+x, b.Y+y); p != q || p != (color.RGBA{0x7b, 0xf9, 0xff, 255}) {
				t.Fatalf("dots differ: %v %v", p, q)
			}
		}
	}
}

// Criterion 2: four layers, each with its own cells, and busy buffs and
// debuffs that keep clear of the combat area.
func TestBusyBuffsDebuffsAndModifierChanges(t *testing.T) {
	m, s := setup()
	tap(m, s, combathud.Input{Busy: true})
	var buffs, debuffs int
	for _, e := range s.Running() {
		if e.Debuff {
			debuffs++
		} else {
			buffs++
		}
	}
	if buffs != 7 || debuffs != 2 {
		t.Fatalf("busy case: %d buffs, %d debuffs", buffs, debuffs)
	}
	var seen [][]byte
	for _, c := range []struct {
		in   combathud.Input
		name string
	}{{combathud.Input{}, "MAIN"}, {combathud.Input{ZL: true}, "ZL"}, {combathud.Input{ZR: true}, "ZR"}, {combathud.Input{ZL: true, ZR: true}, "ZL + ZR"}} {
		s.Step(c.in, m.Quests.Tracker())
		v := compose(m, s)
		var sockets []byte
		for _, at := range combathud.SocketAt {
			for y := -6; y < 6; y++ {
				i := v.pix.PixOffset(at.X-6, at.Y+y)
				sockets = append(sockets, v.pix.Pix[i:i+12*4]...)
			}
		}
		if s.Layer.String() != c.name || !slices.Contains(v.texts(combathud.Action), c.name) {
			t.Fatalf("layer %v, want %s", s.Layer, c.name)
		}
		for _, other := range seen {
			if bytes.Equal(other, sockets) {
				t.Fatalf("layer %s repeats another layer's cells", c.name)
			}
		}
		seen = append(seen, sockets)
		for _, e := range v.Elements {
			if !e.Rect.In(combathud.Screen) {
				t.Fatalf("off screen: %+v", e)
			}
			switch e.Part {
			case combathud.Effect, combathud.Quest, combathud.Action, combathud.Map:
				if e.Rect.Overlaps(combathud.Combat) {
					t.Fatalf("overlay in the combat area: %+v", e)
				}
			}
		}
	}
}

func TestTimedEffectsCountDownAndExpire(t *testing.T) {
	m, s := setup()
	for range 8 * 60 {
		s.Step(combathud.Input{}, m.Quests.Tracker())
	}
	for _, e := range s.Running() {
		if e.Name == "Quickstep" {
			t.Fatal("Quickstep did not expire")
		}
	}
	for ticks, want := range map[int]string{1: "1s", 3600: "60s", 3601: "2m", 14 * 3600: "14m"} {
		if got := combathud.TimeLeft(ticks); got != want {
			t.Errorf("TimeLeft(%d) = %q, want %q", ticks, got, want)
		}
	}
}

// Criterion 2: the warning sits where the assembly puts it, and its opaque
// pixels are the same with player effects at full and at zero.
func TestEnemyWarningsRemainWithPlayerEffectsAtZero(t *testing.T) {
	m, s := setup()
	full := compose(m, s)
	tap(m, s, combathud.Input{Effects: true})
	tap(m, s, combathud.Input{Effects: true})
	if s.Effects != 0 {
		t.Fatalf("effects %d%%", s.Effects)
	}
	s.Elapsed = 0
	zero := compose(m, s)
	if combathud.WarningAt != image.Pt(0, 148) {
		t.Fatalf("warning at %v", combathud.WarningAt)
	}
	warning, palm := sheet(t, "settings-01-warning/warning.png"), sheet(t, "first-crossing-motion/palm-wave.png")
	var opaque, shown, under int
	for y := range warning.Bounds().Dy() {
		for x := range warning.Bounds().Dx() {
			want := color.RGBAModel.Convert(warning.At(x, y)).(color.RGBA)
			if want.A != 255 {
				continue
			}
			at := image.Pt(x, y).Add(combathud.WarningAt)
			opaque++
			if a, b := full.pix.RGBAAt(at.X, at.Y), zero.pix.RGBAAt(at.X, at.Y); a != b {
				t.Fatalf("warning pixel %v changes with effects: %v %v", at, a, b)
			}
			if zero.pix.RGBAAt(at.X, at.Y) == want {
				shown++
			}
			if p := at.Sub(combathud.PalmAt.Min); at.In(combathud.PalmAt) {
				if _, _, _, a := palm.At(8*128+p.X, p.Y).RGBA(); a > 0 {
					under++
				}
			}
		}
	}
	// The enemy stands in front of part of the warning, as in the assembly.
	if opaque == 0 || shown*2 < opaque || under == 0 {
		t.Fatalf("%d opaque, %d shown, %d under the player effect", opaque, shown, under)
	}
	if bytes.Equal(full.pix.Pix, zero.pix.Pix) {
		t.Fatal("player effects changed nothing")
	}
}

// Criterion 3: the tracker rows keep their numbers and a focus frame.
func TestQuestRowsKeepNumbersAndStackVertically(t *testing.T) {
	m, s := setup()
	_ = m.Quests.Untrack(1)
	s.Step(combathud.Input{}, m.Quests.Tracker())
	tap(m, s, combathud.Input{Down: true})
	if s.Focus != 2 {
		t.Fatalf("focus %d, want the third position", s.Focus)
	}
	v := compose(m, s)
	if n := len(v.texts(combathud.Quest)); n != 2 {
		t.Fatalf("%d rows", n)
	}
	a, b := combathud.QuestRow(0), combathud.QuestRow(2)
	if a.Min.X != b.Min.X || b.Min.Y <= a.Max.Y {
		t.Fatalf("rows %v %v", a, b)
	}
	if !slices.Contains(v.Elements, combathud.Element{Part: combathud.Quest, Rect: b.Inset(-2)}) {
		t.Fatal("no focus frame on the third row")
	}
}

// Criterion 5: after a controller drop, buttons held through the reconnect
// hold act only once released and pressed again, and ZL and ZR let go.
func TestReconnectAndHeldButtonRelease(t *testing.T) {
	m, s := setup()
	r := menu.NewRouter(m)
	tracker := m.Quests.Tracker()
	s.Step(combathud.Input{Down: true, ZL: true}, tracker)
	if s.Focus != 1 || s.Layer != combathud.ZL {
		t.Fatalf("focus %d layer %v", s.Focus, s.Layer)
	}
	held := combathud.Input{Confirm: true, Cancel: true, Down: true}
	buttons := menu.Buttons{Confirm: true, Cancel: true, Down: true}
	for _, connected := range []bool{false, true, true} {
		if _, play := r.Route(sim.Command{}, buttons, connected); play {
			t.Fatal("play resumed with buttons held")
		}
		s.Hold(held)
	}
	if _, play := r.Route(sim.Command{}, menu.Buttons{}, true); !play {
		t.Fatal("play did not resume after release")
	}
	if got := s.Step(combathud.Input{}, tracker); got != (combathud.Result{}) || s.Focus != 1 || s.Layer != combathud.Main {
		t.Fatalf("after release %+v focus %d layer %v", got, s.Focus, s.Layer)
	}
	// Held as the study opens, nothing acts until pressed again.
	s = combathud.New(100)
	s.Hold(held)
	if got := s.Step(held, tracker); got != (combathud.Result{}) || s.Focus != 0 {
		t.Fatalf("held buttons acted: %+v focus %d", got, s.Focus)
	}
	s.Step(combathud.Input{}, tracker)
	if got := s.Step(combathud.Input{Confirm: true}, tracker); got.Open != tracker[0] {
		t.Fatalf("a new press opened %q", got.Open)
	}
}

// socket compares socket i with cell n of the approved action strip, scaled
// from 24 to 18 pixels, over the middle of the cell. It reports how many of
// the cell's opaque pixels match, and how many there are.
func (v view) socket(strip image.Image, i, n int) (same, all int) {
	corner := combathud.SocketAt[i].Sub(image.Pt(9, 9))
	for y := 3; y < 15; y++ {
		for x := 3; x < 15; x++ {
			want := color.RGBAModel.Convert(strip.At(n*24+((2*x+1)*24-1)/36, ((2*y+1)*24-1)/36)).(color.RGBA)
			if want.A != 255 {
				continue
			}
			all++
			if v.pix.RGBAAt(corner.X+x, corner.Y+y) == want {
				same++
			}
		}
	}
	return same, all
}

// Criteria 1 and 2: the main layer keeps the assembly's cells, and a modifier
// layer shows the skills bound in the Skills tab, following a rebind. An
// unbound socket is empty.
func TestSocketsShowTheBoundSkillsCells(t *testing.T) {
	m, s := setup()
	strip := sheet(t, "skills-03-actions/actions.png")
	check := func(v view, socket, cell int) {
		t.Helper()
		if same, all := v.socket(strip, socket, cell); all == 0 || same != all {
			t.Errorf("layer %v socket %d, cell %d: %d of %d pixels", s.Layer, socket, cell, same, all)
		}
	}
	main := compose(m, s)
	for i, cell := range []int{0, 4, 2} {
		check(main, i, cell)
	}
	s.Step(combathud.Input{ZL: true}, m.Quests.Tracker())
	bound := compose(m, s)
	check(bound, 0, 0) // Palm Wave
	check(bound, 1, 1) // Heavy Strike
	// The goods also use 18 pixel cells, so count only those centred on a
	// socket.
	socketCells := func(v view) (n int) {
		for _, e := range v.Elements {
			for _, at := range combathud.SocketAt {
				if e.Part == combathud.Action && e.Rect == image.Rect(at.X-9, at.Y-9, at.X+9, at.Y+9) {
					n++
				}
			}
		}
		return n
	}
	if n := socketCells(bound); n != 2 {
		t.Fatalf("ZL shows %d cells, want 2 and an empty socket", n)
	}
	if err := m.Skills.Bind("rally", 2); err != nil {
		t.Fatal(err)
	}
	rebound := compose(m, s)
	check(rebound, 2, 6) // Rally
	if n := socketCells(rebound); n != 3 {
		t.Fatalf("ZL shows %d cells after the rebind", n)
	}
}
