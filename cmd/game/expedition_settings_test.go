package main

import (
	"fmt"
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/licpad"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestTripSettingsPrompts(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewOrchard(tu)
	if err != nil {
		t.Fatal(err)
	}
	if err := s.World.Bind(sim.Sweep, sim.ChordSlot(true, true, sim.FaceRight)); err != nil {
		t.Fatal(err)
	}
	m := menu.New(menu.Fixture())
	m.UseLiveJournal(s.Quests)
	m.Open, m.Tab = true, 7
	m.Step(menu.Buttons{Device: settings.Keyboard})
	press := func(mask uint32) {
		b := menu.Buttons{}
		padApply(licpad.Sample{Buttons: mask, X: 2048, Y: 2048}, &sim.Command{}, &b, false)
		m.Step(b)
		m.Step(b)
		m.Step(menu.Buttons{})
	}
	check := func(effects int, minimap string) {
		t.Helper()
		for _, pad := range []bool{false, true} {
			mapKey, effectKey := "C", "Space"
			if pad {
				mapKey, effectKey = "ZL", "ZR"
			}
			rows := expeditionReference(s, m, pad).rows
			if !strings.Contains(rows[1].title, "Minimap "+minimap) || !strings.Contains(rows[2].title, fmt.Sprintf("Your effects %d%%", effects)) ||
				!strings.Contains(rows[1].detail, mapKey+" ") || !strings.Contains(rows[2].detail, effectKey+" ") {
				t.Fatalf("incorrect settings prompts for pad=%t: %+v", pad, rows)
			}
			for _, row := range rows {
				lines := referenceLines(row.detail)
				if !fonts.Fits(engineMetrics{}, row.title, 16, 374) || len(lines) > 2 {
					t.Fatalf("settings card overflow: %+v", row)
				}
				for _, line := range lines {
					if !fonts.Fits(engineMetrics{}, line, 14, 364) {
						t.Errorf("settings line too long: %q", line)
					}
				}
			}
		}
	}
	check(100, "On")
	press(licpad.ButtonZL)
	check(100, "Off")
	press(licpad.ButtonZR)
	check(50, "Off")
	press(licpad.ButtonZR)
	check(0, "Off")
	if _, device := m.Atlas(); device != settings.Controller {
		t.Fatal("native pad kept keyboard prompts")
	}
}
