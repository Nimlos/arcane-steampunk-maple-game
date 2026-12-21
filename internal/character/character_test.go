package character

import "testing"

func TestHandSets(t *testing.T) {
	s := New()
	for i, want := range []string{"Off hand: Lantern", "Off hand: Brass Buckler", "Off hand: Spanner", "Off hand: (linked)"} {
		s.SetPreset(i)
		if got := s.Label(OffHand); got != want {
			t.Errorf("preset %d off hand = %q, want %q", i, got, want)
		}
	}
	if !s.Linked() {
		t.Error("two-handed item must link the off hand")
	}
	if _, l := s.Occupant(OffHand); !l {
		t.Error("off hand must be occupied by the link")
	}
	s.SetPreset(1)
	if s.Linked() {
		t.Error("shield preset must not link")
	}
	if d := s.Detail(OffHand); d[1] != "Brass Buckler" {
		t.Errorf("detail %v", d)
	}
}

func TestLinkedDetailExplainsOccupation(t *testing.T) {
	s := New()
	s.SetPreset(3)
	if d := s.Detail(OffHand); d[2][:8] != "Occupied" {
		t.Errorf("detail %v", d)
	}
}

func TestSlotsLabelled(t *testing.T) {
	s := New()
	if SlotCount != 12 {
		t.Fatal(SlotCount)
	}
	if s.Label(Ring1) != "Ring 1: (empty)" || s.Label(Ring2) != "Ring 2: Copper Ring" {
		t.Error("rings must be labelled and independent")
	}
	s.Worn[Ring1] = Item{Name: "Brass Band"}
	if s.Label(Ring1) != "Ring 1: Brass Band" || s.Label(Ring2) != "Ring 2: Copper Ring" {
		t.Error("ring 1 changed ring 2")
	}
	if d := s.Detail(Ring2); d[1] != "Copper Ring" {
		t.Errorf("ring 2 detail %v", d)
	}
}

func TestPreviewApplyCancel(t *testing.T) {
	s := New()
	base := s.Effects()
	if !s.Add(Strength) || !s.Add(Strength) || !s.Add(Luck) {
		t.Fatal("add")
	}
	if s.Add(Vitality) {
		t.Error("no points left")
	}
	if s.Effects()[0] != base[0] {
		t.Error("preview must not change applied effects")
	}
	if s.Preview()[0].Value != base[0].Value+4 || s.Points != 0 || !s.Dirty() {
		t.Errorf("preview %v points %d", s.Preview(), s.Points)
	}
	s.Cancel()
	if s.Draft != s.Base || s.Points != SamplePoints || s.Dirty() {
		t.Error("cancel must restore")
	}
	s.Add(Strength)
	s.Apply()
	if s.Base[Strength] != 13 || s.Points != 2 || s.Dirty() || s.Effects()[0].Value != base[0].Value+2 {
		t.Errorf("apply: %v %d", s.Base, s.Points)
	}
	s.Cancel()
	if s.Base[Strength] != 13 {
		t.Error("cancel after apply must keep applied points")
	}
	if s.Remove(Strength) {
		t.Error("cannot take back an applied point")
	}
}

func TestGearChangesEffects(t *testing.T) {
	s := New()
	s.SetPreset(0)
	a := s.Effects()
	s.SetPreset(1)
	if s.Effects()[1].Value != a[1].Value+3 {
		t.Error("shield defence")
	}
}
