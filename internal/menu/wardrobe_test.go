package menu

import (
	"testing"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

func TestWardrobeDraft(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(quest.New(nil))
	gate := NewRouter(m)
	w := &m.Wardrobe
	tap := func(b Buttons) {
		t.Helper()
		for _, in := range []Buttons{b, b, {}} {
			if _, play := gate.Route(sim.Command{Jump: true}, in, true); play {
				t.Fatal("a menu press stepped the expedition")
			}
		}
	}
	tap(Buttons{Toggle: true})
	tap(Buttons{Down: true})
	if !w.Editing || w.Focus != appearance.Body {
		t.Fatal("held opener moved past Body")
	}
	tap(Buttons{Right: true})
	tap(Buttons{Down: true})
	tap(Buttons{Left: true})
	tap(Buttons{PrevTab: true})
	if !m.CharacterActive() || w.Preview != len(OutfitViews)-1 || w.Look != (appearance.Look{}) || w.Draft != (appearance.Look{1, 2}) {
		t.Fatalf("draft %+v", w)
	}
	// The two trial keys must never commit a draft or trigger a loan here.
	tap(Buttons{ZL: true})
	tap(Buttons{SettingsInput: settings.Input{Held: settings.ZR}})
	if m.TakeMachinistRequest() || m.TakeVanguardRequest() || !w.Editing {
		t.Fatal("opened a trial over the editor")
	}
	tap(Buttons{Cancel: true})
	if !m.CharacterActive() || w.TakeApply() || w.Editing || w.Draft != w.Look {
		t.Fatal("cancel applied a draft or closed Character")
	}
	tap(Buttons{Click: true, ClickX: 60, ClickY: 130})
	for f := range appearance.Count {
		tap(Buttons{Click: true, ClickX: 242, ClickY: FeatureRow(f).Min.Y + 15})
	}
	tap(Buttons{Confirm: true})
	if w.Editing || !w.TakeApply() || w.TakeApply() || w.Look != (appearance.Look{1, 1, 1, 1, 1, 1}) || !m.CharacterActive() {
		t.Fatalf("apply %+v", w)
	}
	tap(Buttons{Down: true})
	tap(Buttons{SettingsInput: settings.Input{Held: settings.X}})
	if w.Draft != (appearance.Look{}) || w.Look == (appearance.Look{}) {
		t.Fatal("Reset should change only the draft")
	}
	tap(Buttons{Toggle: true})
	if w.Editing || !m.CharacterActive() || w.Draft != w.Look || w.TakeApply() {
		t.Fatal("Tab failed to discard Reset")
	}
}

func TestVanguardRequestNeedsANewPress(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	gate := NewRouter(m)
	read := func(b Buttons, connected bool) bool {
		gate.Route(sim.Command{}, b, connected)
		return m.TakeVanguardRequest()
	}
	enter := Buttons{Device: settings.Controller, SettingsInput: settings.Input{Held: settings.ZR}}
	read(Buttons{Toggle: true}, true)
	if read(enter, true) {
		t.Fatal("Vanguard is only available on the live profile")
	}
	m.UseLiveJournal(quest.New(nil))
	if read(enter, true) || read(enter, false) || read(enter, true) || read(Buttons{}, true) {
		t.Fatal("launched a trial on a held trigger, disconnect or reconnect")
	}
	if !read(enter, true) || read(enter, true) || !m.CharacterActive() || m.TakeMachinistRequest() {
		t.Fatal("one ZR press should start one Vanguard trial")
	}
	read(Buttons{}, true)
	if !read(Buttons{Click: true, ClickX: 475, ClickY: 340}, true) {
		t.Fatal("click did not open Vanguard")
	}
}
