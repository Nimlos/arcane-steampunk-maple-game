package skills

import (
	"errors"
	"os/exec"
	"strings"
	"testing"
)

func TestSixJobsOldestFirst(t *testing.T) {
	s := Sample(6)
	want := []string{"Beginner", "Vanguard", "Lancer", "Holy Knight", "Dawnwarden", "Sun Marshal"}
	if len(s.Jobs) != len(want) {
		t.Fatalf("%d jobs", len(s.Jobs))
	}
	for i, w := range want {
		if s.Jobs[i].Name != w {
			t.Errorf("job %d = %q, want %q", i, s.Jobs[i].Name, w)
		}
	}
	if len(Sample(2).Jobs) != 2 {
		t.Error("Sample(2) must have two jobs")
	}
}

func TestPreviewChangesNothingAndCancelLeavesState(t *testing.T) {
	s := Sample(2)
	p, err := s.Preview("palm-wave")
	if err != nil {
		t.Fatal(err)
	}
	if p.From != 2 || p.To != 3 || p.PointsBefore != 3 || p.PointsAfter != 2 || p.Before != "125%" || p.After != "140%" {
		t.Errorf("preview %+v", p)
	}
	if s.Points != 3 || s.Rank("palm-wave") != 2 {
		t.Error("a preview changed the state")
	}
	// Second attempt confirms.
	if err := s.Spend("palm-wave"); err != nil {
		t.Fatal(err)
	}
	if s.Points != 2 || s.Rank("palm-wave") != 3 {
		t.Errorf("points %d rank %d", s.Points, s.Rank("palm-wave"))
	}
}

func TestSpendFailuresChangeNothing(t *testing.T) {
	s := Sample(2)
	s.Points = 0
	if err := s.Spend("palm-wave"); !errors.Is(err, ErrNoPoints) || s.Rank("palm-wave") != 2 {
		t.Errorf("no points: %v", err)
	}
	s.Points, s.Ranks["palm-wave"] = 5, 5
	if err := s.Spend("palm-wave"); !errors.Is(err, ErrMaxRank) || s.Points != 5 {
		t.Errorf("max rank: %v", err)
	}
	if err := s.Spend("nope"); !errors.Is(err, ErrNoSkill) {
		t.Errorf("unknown: %v", err)
	}
}

func TestPassivesCannotBeBound(t *testing.T) {
	s := Sample(2)
	before := append([]string(nil), s.Slots...)
	if err := s.Bind("trail-sense", 2); !errors.Is(err, ErrPassive) {
		t.Errorf("bind passive: %v", err)
	}
	if _, err := s.PreviewBind("steady-heart", 2); !errors.Is(err, ErrPassive) {
		t.Errorf("preview passive: %v", err)
	}
	if strings.Join(before, ",") != strings.Join(s.Slots, ",") {
		t.Error("slots changed")
	}
	if err := s.Bind("vault-step", 2); !errors.Is(err, ErrNotLearnt) {
		t.Errorf("unlearnt: %v", err)
	}
}

func count(s *State) map[string]int {
	m := map[string]int{}
	for _, id := range s.Slots {
		if id != "" {
			m[id]++
		}
	}
	return m
}

func TestBindingOccupiedSlotSwapsWithoutLosingASkill(t *testing.T) {
	s := Sample(2)
	// Palm Wave is in slot 0, Heavy Strike in slot 1.
	p, _ := s.PreviewBind("palm-wave", 1)
	if !p.Swaps() || p.Displaced != "heavy-strike" || p.From != 0 {
		t.Errorf("preview %+v", p)
	}
	if err := s.Bind("palm-wave", 1); err != nil {
		t.Fatal(err)
	}
	if s.Slots[0] != "heavy-strike" || s.Slots[1] != "palm-wave" {
		t.Errorf("slots %v", s.Slots)
	}
	for id, n := range count(s) {
		if n != 1 {
			t.Errorf("%s in %d slots", id, n)
		}
	}
	if len(count(s)) != 4 {
		t.Errorf("bound skills %v", count(s))
	}
	// Binding an unbound skill over an occupied slot unbinds the old one
	// but keeps its rank.
	if err := s.Bind("rally", 1); err != nil {
		t.Fatal(err)
	}
	if s.SlotOf("palm-wave") != -1 || s.Rank("palm-wave") != 2 {
		t.Errorf("displaced skill lost: slot %d rank %d", s.SlotOf("palm-wave"), s.Rank("palm-wave"))
	}
}

func TestSwapAndClearKeepSkills(t *testing.T) {
	s := Sample(2)
	if err := s.Swap(0, 8); err != nil { // slot 8 is empty
		t.Fatal(err)
	}
	if s.Slots[8] != "palm-wave" || s.Slots[0] != "" {
		t.Errorf("slots %v", s.Slots)
	}
	if err := s.Swap(0, 99); !errors.Is(err, ErrNoSlot) {
		t.Error(err)
	}
	_ = s.Clear(8)
	if s.Rank("palm-wave") != 2 || s.SlotOf("palm-wave") != -1 {
		t.Error("clear lost the skill")
	}
}

func TestDemoIsIndependentOfThePlayer(t *testing.T) {
	s := Sample(6)
	a, b := s.Demo(1, "aether-guard"), s.Demo(1, "aether-guard")
	if a != b {
		t.Error("demo changed between calls")
	}
	if a.Figure != "Vanguard example" || a.Outfit != s.Jobs[1].Outfit || a.Environment != DemoEnvironment {
		t.Errorf("demo %+v", a)
	}
	if !s.Demo(4, "dawn-guard").Reused || s.Demo(0, "palm-wave").Reused {
		t.Error("later jobs reuse sample animations, the first does not")
	}
}

func TestLogicDoesNotImportEbitengine(t *testing.T) {
	out, err := exec.Command("go", "list", "-deps", ".").Output()
	if err != nil {
		t.Skip(err)
	}
	if strings.Contains(string(out), "hajimehoshi/ebiten") {
		t.Error("imports Ebitengine")
	}
}
