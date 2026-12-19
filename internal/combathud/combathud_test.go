package combathud_test

import (
	"image"
	"slices"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/quest"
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

func ops(m *menu.Menu, s *combathud.State) []combathud.Op {
	return combathud.Layout(s, m.Quests, m.Skills)
}

func of(all []combathud.Op, p combathud.Part) []combathud.Op {
	var out []combathud.Op
	for _, o := range all {
		if o.Part == p {
			out = append(out, o)
		}
	}
	return out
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

func TestPortalDotsAreIdentical(t *testing.T) {
	m, s := setup()
	dots := of(ops(m, s), combathud.Portal)
	if len(dots) < 2 {
		t.Fatalf("%d portals", len(dots))
	}
	for _, d := range dots {
		if d.Kind != dots[0].Kind || d.Color != dots[0].Color || d.Rect.Size() != dots[0].Rect.Size() {
			t.Fatalf("dot %+v differs from %+v", d, dots[0])
		}
	}
}

func TestBusyBuffsDebuffsAndModifierChanges(t *testing.T) {
	m, s := setup()
	quiet := len(s.Running())
	tap(m, s, combathud.Input{Busy: true})
	var debuffs int
	for _, e := range s.Running() {
		if e.Debuff {
			debuffs++
		}
	}
	if len(s.Running()) <= quiet || debuffs < 2 {
		t.Fatalf("busy case: %d effects, %d debuffs", len(s.Running()), debuffs)
	}
	seen := [][4]combathud.Icon{}
	for _, c := range []struct {
		in   combathud.Input
		want combathud.Layer
	}{{combathud.Input{}, combathud.Main}, {combathud.Input{ZL: true}, combathud.ZL}, {combathud.Input{ZR: true}, combathud.ZR}, {combathud.Input{ZL: true, ZR: true}, combathud.Both}} {
		s.Step(c.in, m.Quests.Tracker())
		icons := combathud.LayerIcons(s.Layer, m.Skills)
		if s.Layer != c.want || slices.Contains(seen, icons) {
			t.Fatalf("layer %v icons %v", s.Layer, icons)
		}
		seen = append(seen, icons)
		for _, o := range ops(m, s) {
			if !o.Rect.In(combathud.Screen) {
				t.Fatalf("off screen: %+v", o)
			}
			if (o.Part == combathud.Effect || o.Part == combathud.Quest || o.Part == combathud.Action || o.Part == combathud.Meter || o.Part == combathud.Map) && o.Rect.Overlaps(combathud.Combat) {
				t.Fatalf("overlay in the combat area: %+v", o)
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

func TestEnemyWarningsRemainWithPlayerEffectsAtZero(t *testing.T) {
	m, s := setup()
	full := ops(m, s)
	tap(m, s, combathud.Input{Effects: true})
	tap(m, s, combathud.Input{Effects: true})
	zero := ops(m, s)
	if s.Effects != 0 || len(of(full, combathud.PlayerEffect)) == 0 || len(of(zero, combathud.PlayerEffect)) != 0 {
		t.Fatalf("effects %d%%", s.Effects)
	}
	if len(of(zero, combathud.Warning)) == 0 || !slices.Equal(of(full, combathud.Warning), of(zero, combathud.Warning)) {
		t.Fatal("warning changed with player effects")
	}
}

func TestQuestRowsKeepNumbersAndStackVertically(t *testing.T) {
	m, s := setup()
	_ = m.Quests.Untrack(1)
	s.Step(combathud.Input{}, m.Quests.Tracker())
	tap(m, s, combathud.Input{Down: true})
	if s.Focus != 2 {
		t.Fatalf("focus %d, want the third position", s.Focus)
	}
	var numbers []string
	var at []image.Point
	for _, o := range of(ops(m, s), combathud.Quest) {
		if o.Kind == combathud.OpText && len(o.Text) == 2 {
			numbers, at = append(numbers, o.Text), append(at, o.Rect.Min)
		}
	}
	if !slices.Equal(numbers, []string{"1.", "3."}) || at[0].X != at[1].X || at[1].Y-at[0].Y < quest.Slots {
		t.Fatalf("rows %v at %v", numbers, at)
	}
}
