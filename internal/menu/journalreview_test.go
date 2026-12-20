package menu

import (
	"fmt"
	"image"
	"image/draw"
	"maps"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/journalscreen"
	"arcanesteampunk/internal/quest"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/math/fixed"
)

// Separate review tests for card 274. journal-completed in melee-moving is
// the game capture of Completed; these tests add cases it does not hold by
// painting the display list the game draws, with the game's font and art.

// gameFont measures and draws with the game's bundled face.
type gameFont struct {
	f     *opentype.Font
	faces map[float64]font.Face
}

func newGameFont(t *testing.T) *gameFont {
	t.Helper()
	raw, err := os.ReadFile(filepath.Join("..", "uiparts", "fonts", "LiberationSerif-Bold.ttf"))
	if err != nil {
		t.Fatal(err)
	}
	f, err := opentype.Parse(raw)
	if err != nil {
		t.Fatal(err)
	}
	return &gameFont{f, map[float64]font.Face{}}
}

func (g *gameFont) face(size float64) font.Face {
	if g.faces[size] == nil {
		fc, err := opentype.NewFace(g.f, &opentype.FaceOptions{Size: size, DPI: 72, Hinting: font.HintingNone})
		if err != nil {
			panic(err)
		}
		g.faces[size] = fc
	}
	return g.faces[size]
}

func (g *gameFont) Advance(s string, size float64) float64 {
	w := fixed.Int26_6(0)
	for _, r := range s {
		a, _ := g.face(size).GlyphAdvance(r)
		w += a
	}
	return float64(w) / 64
}
func (g *gameFont) Ascent(size float64) float64 {
	return float64(g.face(size).Metrics().Ascent) / 64
}
func (g *gameFont) Descent(size float64) float64 {
	return float64(g.face(size).Metrics().Descent) / 64
}
func (g *gameFont) LineHeight(size float64) float64 { return g.Ascent(size) + g.Descent(size) }

// paintOps draws a display list at 640x360 as cmd/game's drawOps does. It
// fails on the parts of an Op that Journal 03 does not use.
func paintOps(t *testing.T, g *gameFont, ops []charscreen.Op) *image.RGBA {
	t.Helper()
	sheets := map[string]image.Image{}
	for _, load := range []func() (map[string]image.Image, error){charscreen.Sheets, invscreen.Sheets, journalscreen.Sheets} {
		s, err := load()
		if err != nil {
			t.Fatal(err)
		}
		maps.Copy(sheets, s)
	}
	dst := image.NewRGBA(image.Rect(0, 0, 640, 360))
	draw.Draw(dst, dst.Bounds(), image.Black, image.Point{}, draw.Src)
	for _, o := range ops {
		switch o.Kind {
		case charscreen.Fill:
			draw.Draw(dst, o.At, image.NewUniform(o.Color), image.Point{}, draw.Over)
		case charscreen.Sprite:
			img := sheets[o.Sheet]
			if img == nil || o.Scale > 1 || o.Color.A != 0 {
				t.Fatalf("cannot paint %+v", o)
			}
			at := image.Rectangle{Min: o.At.Min, Max: o.At.Min.Add(o.Src.Size())}
			draw.Draw(dst, at, img, o.Src.Min.Add(img.Bounds().Min), draw.Over)
		case charscreen.Text:
			w := g.Advance(o.Text, o.Size)
			if w > float64(o.At.Dx())+.5 {
				t.Errorf("%q is %.1f wide in a box of %d: the game would squeeze it", o.Text, w, o.At.Dx())
			}
			x := float64(o.At.Min.X)
			switch o.Align {
			case charscreen.Centre:
				x -= w / 2
			case charscreen.Right:
				x -= w
			}
			base := float64(o.At.Min.Y) + (g.Ascent(o.Size)-g.Descent(o.Size))/2
			d := font.Drawer{Dst: dst, Src: image.NewUniform(o.Color), Face: g.face(o.Size),
				Dot: fixed.Point26_6{X: fixed.I(int(x + .5)), Y: fixed.I(int(base))}}
			for _, r := range o.Text { // one by one, so without kerning
				d.DrawString(string(r))
			}
		}
	}
	return dst
}

// differing counts the pixels where a channel differs by more than tolerance,
// outside the skipped places.
func differing(a, b *image.RGBA, tolerance int, skip []image.Rectangle) int {
	n := 0
	for y := range 360 {
		for x := range 640 {
			if slices.ContainsFunc(skip, func(r image.Rectangle) bool { return image.Pt(x, y).In(r) }) {
				continue
			}
			p, q := a.RGBAAt(x, y), b.RGBAAt(x, y)
			for _, d := range []int{int(p.R) - int(q.R), int(p.G) - int(q.G), int(p.B) - int(q.B)} {
				if max(d, -d) > tolerance {
					n++
					break
				}
			}
		}
	}
	return n
}

// textPlaces are the lines the display list's text may touch.
func textPlaces(g *gameFont, ops []charscreen.Op) []image.Rectangle {
	var out []image.Rectangle
	for _, o := range ops {
		if o.Kind != charscreen.Text {
			continue
		}
		w, x := int(g.Advance(o.Text, o.Size))+1, o.At.Min.X
		switch o.Align {
		case charscreen.Centre:
			x -= w / 2
		case charscreen.Right:
			x -= w
		}
		out = append(out, image.Rect(x-3, o.At.Min.Y-int(o.Size), x+w+3, o.At.Min.Y+int(o.Size)))
	}
	return out
}

// completedMenu is the menu on Completed with quests in two regions, long
// names, and quests that must stay hidden.
func completedMenu(t *testing.T) *Menu {
	t.Helper()
	q := func(id, title, region, giver, place string, secret bool) quest.Quest {
		return quest.Quest{ID: id, Title: title, Region: region, Giver: giver, Location: place, Story: "The reeds are charted and the ferry runs again.",
			Objective: "o", Goal: 1, Reward: "Survey lens and 40 coin", Secret: secret}
	}
	const long = "The Extraordinarily Long Errand of the Undercity Foundry Lamplighters"
	j := quest.New([]quest.Quest{
		q("g1", "Reedbank Survey", "Glasswater", "Surveyor Mira", "Reedbank Trail", false),
		q("c1", "The Pumping Station", "Caelbridge", "Foreman Odel", "Lower yard", false),
		q("g2", long, "Glasswater", "Mistress Wren Ashcombe-Thistlewood", "The farthest landing below the pumping station", false),
		q("c2", "Lantern Keeper's Request", "Caelbridge", "Keeper Ansel", "Market square", false),
		q("secret", "Hidden Story", "Caelbridge", "Nobody", "Nowhere", true),
		q("far", "Undiscovered Errand", "Undercity", "Digger Pell", "Foundry stair", false),
	})
	j.Discover("Caelbridge")
	j.Discover("Glasswater")
	for _, id := range []string{"g1", "c1", "g2", "c2"} {
		if err := j.Accept(id); err != nil {
			t.Fatal(err)
		}
		if err := j.Advance(id, 1); err != nil {
			t.Fatal(err)
		}
	}
	m := journalMenu(t)
	m.Quests = j
	m.syncJournal()
	taps(m, jR, jR)
	if st, _ := m.journalStatus(); st != quest.Completed {
		t.Fatalf("on %v", st)
	}
	return m
}

// Criterion 1: journal-completed captures Completed under both region
// headings, with a long name shortened in the list and whole in the details.
func TestJournalReviewCompletedSnapshot(t *testing.T) {
	_, shots := replayScenario(t, "melee-moving")
	j := shots["journal-completed"].Journal
	if j == nil || j.Status != quest.Completed || j.Selected != "lamps" {
		t.Fatalf("journal-completed: %+v", j)
	}
	var all []string
	for _, o := range j.Ops {
		all = append(all, o.Text)
	}
	text := strings.Join(all, " ")
	for _, want := range []string{"Caelbridge", "Completed errand 18", "Glasswater", "Long-Delayed La…",
		"The far landing below the pumps", "Delivery Errand"} {
		if !strings.Contains(text, want) {
			t.Errorf("journal-completed lacks %q: %s", want, text)
		}
	}
}

// Criterion 1: Completed lists two regions, each heading above its own
// quests, and shows no hidden quest. JOURNAL_REVIEW_DIR writes the picture at
// 1x, 2x and 3x.
func TestJournalReviewCompletedByRegion(t *testing.T) {
	m, g := completedMenu(t), newGameFont(t)
	taps(m, jD, jD, jD) // the long-named Glasswater quest
	if m.selectedQuest() != "g2" {
		t.Fatalf("selected %q", m.selectedQuest())
	}
	ops := m.JournalOps(g)
	type line struct {
		y int
		s string
	}
	var list []line
	for _, o := range ops {
		if o.Kind != charscreen.Text {
			continue
		}
		for _, hidden := range []string{"Hidden Story", "Undiscovered", "Nobody", "Digger"} {
			if strings.Contains(o.Text, hidden) {
				t.Errorf("shows %q", o.Text)
			}
		}
		if o.Align == charscreen.Left && o.At.Min.In(journalscreen.ListPanel) {
			list = append(list, line{o.At.Min.Y, o.Text})
		}
	}
	slices.SortFunc(list, func(a, b line) int { return a.y - b.y })
	var got []string
	for _, l := range list {
		got = append(got, l.s)
	}
	want := []string{"Caelbridge", "The Pumping Station", "Lower yard", "Lantern Keeper's Request", "Market square",
		"Glasswater", "Reedbank Survey", "Reedbank Trail", "The Extraordinarily", "The farthest landing"}
	if len(got) != len(want) {
		t.Fatalf("list %q, want %q", got, want)
	}
	for i := range want {
		if !strings.HasPrefix(got[i], want[i]) {
			t.Errorf("line %d is %q, want %q", i, got[i], want[i])
		}
	}
	pic := paintOps(t, g, ops)
	if dir := os.Getenv("JOURNAL_REVIEW_DIR"); dir != "" {
		for n := 1; n <= 3; n++ {
			writePNG(t, filepath.Join(dir, fmt.Sprintf("journal-completed-%dx.png", n)), enlarge(pic, n))
		}
	}
}

// Criteria 1 and 4: the painter draws what the game draws. With JOURNAL_FRAMES
// it paints the states of three game captures. Panels, seals, marks and focus
// must match; the text may differ only in glyph edges, on under 1.5% of pixels.
func TestJournalReviewPainterMatchesGame(t *testing.T) {
	frames := os.Getenv("JOURNAL_FRAMES")
	if frames == "" {
		t.Skip("set JOURNAL_FRAMES to the round's frames")
	}
	g := newGameFont(t)
	_, shots := replayScenario(t, "melee-moving")
	for _, name := range []string{"journal-active", "journal-available", "journal-abandoned"} {
		game := nativeFrame(t, filepath.Join(frames, "melee-moving", name+".png"), 1)
		mine := paintOps(t, g, shots[name].Journal.Ops)
		ops := shots[name].Journal.Ops
		art, all := differing(game, mine, 2, textPlaces(g, ops)), differing(game, mine, 48, nil)
		t.Logf("%s: outside text %d pixels differ; with text %.2f%%", name, art, float64(all)/(640*360)*100)
		if art > 0 || all > 640*360*3/200 {
			t.Errorf("%s: the painter does not match the game", name)
		}
		if dir := os.Getenv("JOURNAL_REVIEW_DIR"); dir != "" {
			writePNG(t, filepath.Join(dir, name+"-painted-1x.png"), mine)
		}
	}
}

// Criterion 5, the #76 baseline: at every snapshot of card 76's scenarios the
// expedition is the same with Journal 03 as with the lists it replaces, so the
// playtest and its HUD, drawn from that state, are too.
func TestJournalReviewKeepsBaseline76(t *testing.T) {
	for _, name := range []string{"hud-attack-ordinary", "hud-attack-tough", "hud-contact", "hud-pipe-1000x600", "hud-pipe-640x360"} {
		_, before := replayWith(t, name, func(*Menu) {})
		_, after := replayScenario(t, name)
		if len(before) != 16 || len(after) != 16 {
			t.Errorf("%s: %d and %d snapshots, want 16", name, len(before), len(after))
		}
		for snap, b := range before {
			if a := after[snap]; !reflect.DeepEqual(a.World, b.World) || a.Menu.Open != b.Menu.Open {
				t.Errorf("%s %s: the expedition differs from the baseline", name, snap)
			}
		}
	}
}
