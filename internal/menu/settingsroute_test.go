package menu

import (
	"arcanesteampunk/internal/menu/settings"
	"testing"
)

func TestSettingsPointerAndDirtyDestination(t *testing.T) {
	m := New(Fixture())
	tap := func(b Buttons) { m.Step(b); m.Step(Buttons{}) }
	tap(Buttons{Toggle: true})
	tap(Buttons{PrevTab: true, Device: settings.Keyboard})
	if !m.SettingsActive() || m.Settings.Profile != settings.Keyboard {
		t.Fatal("keyboard entry")
	}
	click := func(kind SettingsHitKind, idx int) {
		tap(Buttons{Pointer: &SettingsHit{Kind: kind, ID: "interface.self", Index: idx}, PointerX: SliderX})
	}
	click(HitSlider, 0)
	if m.Settings.M.Value("interface.self") != 0 {
		t.Fatal("slider did not reach zero")
	}
	click(HitTopTab, 3)
	if !m.SettingsActive() || m.Settings.Pending() != settings.DestNextTab {
		t.Fatal("dirty tab switch bypassed dialog")
	}
	click(HitModalOption, 0)
	if !m.SettingsActive() || !m.Settings.M.Dirty() {
		t.Fatal("Keep editing lost draft")
	}
	click(HitTopTab, 2)
	click(HitModalOption, 1)
	if m.Tab != 2 || m.Settings.M.Dirty() {
		t.Fatal("Apply and leave lost destination")
	}
}
