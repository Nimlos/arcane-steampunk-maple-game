package main

import (
	"image"
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/view"
)

func TestFieldChoiceCards(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	tu.Attack.Damage, tu.Attack.ReachPx = 12, 35
	tu.Skills.HeavyStrike.Damage, tu.Skills.HeavyStrike.ReachPx, tu.Skills.HeavyStrike.MPCost = 27, 37, 16
	tu.Skills.Sweep.Damage, tu.Skills.Sweep.ReachPx, tu.Skills.Sweep.MPCost = 13, 69, 11
	s, err := expedition.NewReedbank(tu)
	if err != nil {
		t.Fatal(err)
	}
	w := s.World
	w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: 1}
	s.Step(sim.Command{Menu: true, Restart: true})
	f := hud.BuildAt(w, s.CameraX(), 0)
	if f.Choice == nil || len(f.Choice.Options) != 2 || f.Restart == nil {
		t.Fatal("Start should open both field choices with the restart meter visible")
	}
	if top, _ := fieldChoicePosition(w); top+5 < f.Restart.Rect().Inset(-2).Max.Y {
		t.Fatal("held Start covers the choice frame")
	}
	want := []fieldOption{
		{"Heavy Strike", "27 damage to one foe", "37 px reach · 16 MP per use", image.Rect(24, 0, 48, 24)},
		{"Palm Wave (Sweep)", "13 damage to each foe", "69 px reach · 11 MP per use", image.Rect(0, 0, 24, 24)},
	}
	m := engineMetrics{}
	for i, o := range f.Choice.Options {
		card := fieldSkill(w, o.Skill)
		// Allow space for the focus arrow, icon and frame.
		if !fonts.Fits(m, card.name, 17, 170) || !fonts.Fits(m, card.damage, 14, 224) || !fonts.Fits(m, card.cost, 13, 224) {
			t.Errorf("card text overflows: %+v", card)
		}
		card.cost = strings.Join(strings.Fields(card.cost), " ")
		if card != want[i] {
			t.Errorf("field option %d = %+v, want %+v", i, card, want[i])
		}
	}
	basic := basicComparison(w)
	if strings.Join(strings.Fields(basic), " ") != "Basic attack · 12 damage · 35 px reach · Free" {
		t.Errorf("basic comparison lost tuning: %q", basic)
	}
	if !fonts.Fits(m, fieldChoiceTitle, 19, 192) || !fonts.Fits(m, basic, 14, speechWidth) || !fonts.Fits(m, fieldChoiceHint, 14, speechWidth) {
		t.Fatal("field choice caption, comparison or controls overflow the dispatch frame")
	}
}

func TestFieldChoicePlacement(t *testing.T) {
	var w sim.World
	w.Body.Height = 48 * sim.Unit
	// The panel can reach the boots on the middle shelf. Keep the
	// Traveller's face and body clear at every shelf and floor height.
	for _, feet := range []int{128, 160, 176, 208, 224, 256, 272, 288} {
		w.Player.Y = feet * sim.Unit
		top, inset := fieldChoicePosition(&w)
		bottom := top + exchangeHeight + inset
		if top < 0 || bottom > view.StripTop || top+10 < feet && bottom > feet-hud.Pixels(w.Body.Height) {
			t.Errorf("panel at %d..%d obscures the HUD or Traveller at y=%d", top, bottom, feet)
		}
	}
}
