package journalscreen

import (
	"image"
	"strings"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/quest"
)

// fixed measures every rune as half the size.
type fixed struct{}

func (fixed) Advance(s string, size float64) float64 { return float64(len([]rune(s))) * size / 2 }
func (fixed) Ascent(size float64) float64            { return size }
func (fixed) Descent(float64) float64                { return 0 }
func (fixed) LineHeight(size float64) float64        { return size }

var tabs = []string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"}

const long = "The Extraordinarily Long Errand of the Seventh Undercity Foundry Lamplighters' Guild"

func longJournal() *quest.Journal {
	q := func(id, region string) quest.Quest {
		return quest.Quest{ID: id, Title: long, Region: region, Giver: "Mistress Wren Ashcombe-Thistlewood of the Reeds",
			Location: "The farthest landing below the Glasswater pumping station", Story: "s", Objective: "o", Goal: 3, Reward: "r"}
	}
	j := quest.New([]quest.Quest{q("a", "Alder"), q("b", "Birch"), q("c", "Cedar"), q("d", "Cedar"), q("e", "Elm"), q("f", "Elm")})
	for _, r := range []string{"Alder", "Birch", "Cedar", "Elm"} {
		j.Discover(r)
	}
	return j
}

func texts(ops []charscreen.Op) []string {
	var out []string
	for _, o := range ops {
		if o.Kind == charscreen.Text {
			out = append(out, o.Text)
		}
	}
	return out
}

func has(ops []charscreen.Op, s string) bool {
	for _, x := range texts(ops) {
		if x == s {
			return true
		}
	}
	return false
}

// Criterion 1: rows stay inside the list and every selection is visible,
// even with a region heading above every few quests.
func TestListGroupsByRegionAndStaysInside(t *testing.T) {
	es := longJournal().Flat(quest.Available)
	scroll := 0
	for sel := range es {
		scroll = Scroll(es, sel, scroll)
		rows, seen := Rows(es, scroll), false
		for _, r := range rows {
			seen = seen || r.Index == sel
			if !r.Card.In(ListPanel) || r.Card.Max.Y > listBottom || r.Card.Overlaps(Track) {
				t.Errorf("row %+v leaves the list", r)
			}
		}
		if !seen || rows[0].Heading == 0 {
			t.Errorf("selection %d at scroll %d: %+v", sel, scroll, rows)
		}
		if th := Thumb(es, scroll); !th.In(Track) {
			t.Errorf("thumb %v", th)
		}
	}
	if scroll == 0 || Scroll(es, 0, scroll) != 0 {
		t.Error("the list does not scroll down and back")
	}
}

// Criterion 1: long names, givers and locations stay inside their panes.
func TestLongNamesStayInTheirPanes(t *testing.T) {
	j := longJournal()
	ops := Layout(View{Journal: j, Status: quest.Available, Tabs: tabs}, fixed{})
	whole := ""
	for _, o := range ops {
		if o.Kind != charscreen.Text || o.At.Min.Y < ListPanel.Min.Y || o.At.Min.Y > ListPanel.Max.Y {
			continue
		}
		x := o.At.Min.X
		if o.Align == charscreen.Left && x >= 151 && x < ListPanel.Max.X {
			if w := (fixed{}).Advance(o.Text, o.Size); x+int(w) > 327 {
				t.Errorf("list text %q ends at %d", o.Text, x+int(w))
			}
		}
		if x == 373 {
			whole += o.Text + " "
			if x+o.At.Dx() > DetailPanel.Max.X-8 {
				t.Errorf("detail text %q is %d wide", o.Text, o.At.Dx())
			}
		}
	}
	for _, want := range []string{"The Extraordinarily", "Mistress Wren", "The farthest landing"} {
		if !strings.Contains(whole, want) {
			t.Errorf("detail lacks %q: %s", want, whole)
		}
	}
}

// Criterion 3: Keep quest is focused when the dialog opens.
func TestAbandonDialogFocusesKeep(t *testing.T) {
	j := quest.ReviewSample()
	_ = j.Track("pump", 1)
	ops := Layout(View{Journal: j, Status: quest.Active, Mode: Abandon, Tabs: tabs}, fixed{})
	for _, want := range []string{"Keep quest", "Abandon quest", "Progress 1/3 will reset and HUD slot 2 will clear."} {
		if !has(ops, want) {
			t.Errorf("dialog lacks %q: %v", want, texts(ops))
		}
	}
	for _, o := range ops {
		if o.Kind == charscreen.Text && o.Text == "Keep quest" && o.Color != gold {
			t.Error("Keep quest is not focused")
		}
	}
}

// Criterion 4: the seals are the approved cells, drawn unscaled, and no
// sprite is a full-screen picture.
func TestSealsFollowTheirSlot(t *testing.T) {
	sheets, err := Sheets()
	if err != nil || sheets[Marks].Bounds().Size() != image.Pt(240, 20) {
		t.Fatal(err)
	}
	j := quest.ReviewSample()
	_ = j.Track("pump", 2)
	seals := map[image.Point]int{}
	for _, o := range Layout(View{Journal: j, Status: quest.Active, Tabs: tabs}, fixed{}) {
		if o.Kind != charscreen.Sprite {
			continue
		}
		if o.Scale != 1 || o.Src.Dx() >= 640 {
			t.Errorf("sprite %+v", o)
		}
		if o.Sheet == Marks {
			seals[o.At.Min] = o.Src.Min.X / 20
		}
	}
	for n, cell := range []int{MarkEmpty, MarkEmpty, 2} {
		at := HUDButton(n).Min.Add(image.Pt(4, 4))
		if seals[at] != cell {
			t.Errorf("slot %d shows cell %d, want %d", n+1, seals[at], cell)
		}
	}
	if seals[image.Pt(302, Rows(j.Flat(quest.Active), 0)[0].Card.Min.Y+8)] != 2 {
		t.Errorf("the row does not carry seal 3: %v", seals)
	}
}

// Criteria 1 and 3: the abandon dialog wraps a long giver and location inside
// itself, above its buttons.
func TestAbandonDialogWrapsLongNames(t *testing.T) {
	j := longJournal()
	_ = j.Accept("a")
	q, _ := j.Quest("a")
	ops := Layout(View{Journal: j, Status: quest.Active, Mode: Abandon, Tabs: tabs}, fixed{})
	said := ""
	for _, o := range ops {
		if o.Kind != charscreen.Text || o.Color != dim || o.Align != charscreen.Centre || o.At.Min.X != 320 {
			continue
		}
		said += o.Text + " "
		if w := (fixed{}).Advance(o.Text, o.Size); w > float64(AbandonBox.Dx()-20) || o.At.Min.Y+int(o.Size)/2 >= KeepButton.Min.Y {
			t.Errorf("%q is %v wide at y %d", o.Text, w, o.At.Min.Y)
		}
	}
	if want := "To start over, speak with " + q.Giver + " at " + q.Location + ". "; said != want {
		t.Errorf("dialog says %q, want %q", said, want)
	}
}
