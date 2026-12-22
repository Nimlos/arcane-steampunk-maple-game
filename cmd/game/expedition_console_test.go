package main

import (
	"image"
	"strings"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestGlobeReadings(t *testing.T) {
	for _, tt := range []struct {
		got, cap int
		want     string
	}{
		{0, 100, "0/100"},
		{74, 80, "74/80"},
		{100, 100, "100/100"},
		{137, 137, "137/137"},
		{54321, 100000, "54321"},
		{100000, 100000, "99999+"},
	} {
		value, size := globeReading(tt.got, tt.cap)
		if strings.ReplaceAll(value, " ", "") != tt.want || !fonts.Fits(engineMetrics{}, value, float64(size), 51) {
			t.Errorf("%d/%d rendered %q at size %d", tt.got, tt.cap, value, size)
		}
	}
}

// A controller follows the two gated triggers. Releasing both triggers
// restores the main controls. J and L count even when the menu sees no key.
func TestFieldHUDDevice(t *testing.T) {
	var h fieldHUD
	for _, step := range []struct {
		cmd    sim.Command
		device *settings.Profile
		pad    bool
		layer  combathud.Layer
	}{
		{sim.Command{}, nil, false, combathud.Main},
		{sim.Command{Jump: true}, settings.Controller, true, combathud.Main},
		{sim.Command{ZL: true}, settings.Controller, true, combathud.ZL},
		{sim.Command{ZL: true, ZR: true}, settings.Controller, true, combathud.Both},
		{sim.Command{ZR: true}, settings.Controller, true, combathud.ZR},
		{sim.Command{}, nil, true, combathud.Main},
		{sim.Command{Attack: true}, nil, false, combathud.Main},
		{sim.Command{Skill: true}, settings.Controller, true, combathud.Main},
		{sim.Command{Skill: true}, nil, false, combathud.Main},
		{sim.Command{Move: 1}, settings.Controller, true, combathud.Main},
		{sim.Command{Move: -1}, settings.Keyboard, false, combathud.Main},
	} {
		h.controls(step.cmd, step.device)
		if h.pad != step.pad || h.layer != step.layer {
			t.Errorf("%+v showed pad=%v, layer=%s", step.cmd, h.pad, h.layer)
		}
	}
}

func TestFieldHUDSheets(t *testing.T) {
	gangway, err := decodeStudySheet("caelbridge-gangway/gangway", 80, 24)
	if err != nil {
		t.Fatal(err)
	}
	h, err := newFieldHUD(gangway)
	if err != nil {
		t.Fatal(err)
	}
	if h.console.Bounds() != combathud.Screen || h.xp.Bounds() != image.Rect(0, 0, 282, 15) ||
		h.liquids.Bounds() != combathud.LiquidSheet().Bounds() {
		t.Fatal("HUD sheet dimensions do not match meter crops")
	}
	for i, r := range []image.Rectangle{h.boots.Bounds(), h.wing.Bounds(), h.portal.Bounds(), h.menuGlyph.Bounds(), h.attackGlyph.Bounds()} {
		if r != image.Rect(0, 0, 18, 18) {
			t.Errorf("control %d has bounds %v", i, r)
		}
	}
}
