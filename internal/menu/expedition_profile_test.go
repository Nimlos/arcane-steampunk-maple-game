package menu

import (
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
)

func TestLiveProfileShortcuts(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	j := quest.New([]quest.Quest{
		{ID: "first", Region: "Town", Goal: 1},
		{ID: "second", Region: "Town", Goal: 1},
		{ID: "third", Region: "Town", Goal: 1, ReportTo: "Pier"},
	})
	m.UseLiveJournal(j)
	j.Discover("Town")
	toggle, confirm, cancel := Buttons{Toggle: true}, Buttons{Confirm: true}, Buttons{Cancel: true}
	tap := func(b Buttons) { m.Step(b); m.Step(Buttons{}) }
	tap(toggle)
	journal := func(want quest.Status, id string) {
		t.Helper()
		m.Step(confirm)
		m.Step(confirm)
		m.Step(Buttons{})
		if st, ok := m.journalStatus(); !ok || st != want || m.selectedQuest() != id || m.Modal != nil || m.direct {
			t.Fatalf("profile shortcut opened %v %q, wanted %v %q", st, m.selectedQuest(), want, id)
		}
		tap(cancel)
		if !m.CharacterActive() {
			t.Fatal("cancel should return to profile")
		}
	}
	journal(quest.Available, "first")
	for _, id := range []string{"first", "second", "third"} {
		if err := j.Accept(id); err != nil {
			t.Fatal(err)
		}
		journal(quest.Active, id)
		if err := j.Advance(id, 1); err != nil {
			t.Fatal(err)
		}
	}
	journal(quest.Active, "third")
	if err := j.Report("third"); err != nil {
		t.Fatal(err)
	}
	journal(quest.Completed, "third")
	tap(Buttons{NextTab: true})
	if m.Tab != 1 {
		t.Fatal("next shoulder failed")
	}
	tap(Buttons{PrevTab: true})
	tap(cancel)
	if m.Open {
		t.Fatal("cancel left profile open")
	}
	tap(toggle)
	tap(toggle)
	if m.Open {
		t.Fatal("toggle left profile open")
	}
	x := Buttons{SettingsInput: settings.Input{Held: settings.X}}
	m.Step(Buttons{Toggle: true, SettingsInput: x.SettingsInput})
	m.Step(x)
	if !m.CharacterActive() {
		t.Fatal("held X opened the map")
	}
	m.Step(Buttons{})
	tap(x)
	if !m.MapActive() || m.Char.Editing {
		t.Fatal("X must open the map without editing attributes")
	}
}

func TestExpeditionSettings(t *testing.T) {
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseLiveJournal(quest.New(nil))
	tap := func(b Buttons) { m.Step(b); m.Step(b); m.Step(Buttons{}) }
	tap(Buttons{Toggle: true})
	tap(Buttons{PrevTab: true})
	if !m.ReferenceActive() || m.Tab != 7 || m.SettingsActive() || !m.TrackerVisible() || !m.MapMotion() {
		t.Fatal("expected live trip settings with tracker and map motion")
	}
	if m.StationSound() {
		t.Fatal("station should start silent")
	}
	tap(Buttons{SettingsInput: settings.Input{Held: settings.Y}})
	if !m.StationSound() || !m.TrackerVisible() || !m.MapMotion() {
		t.Fatal("station sound toggle repeated or toggled another preference")
	}
	tap(Buttons{Confirm: true})
	tap(Buttons{SettingsInput: settings.Input{Held: settings.X}})
	tap(Buttons{Cancel: true})
	tap(Buttons{SettingsInput: settings.Input{Held: settings.X}})
	if a, _ := m.Atlas(); m.TrackerVisible() || m.MapMotion() || !m.MapActive() || a.Tick != 0 {
		t.Fatal("held button repeated or map kept moving")
	}
	tap(Buttons{Cancel: true})
	tap(Buttons{PrevTab: true})
	tap(Buttons{Confirm: true})
	if !m.TrackerVisible() || m.MapMotion() || !m.StationSound() {
		t.Fatal("independent tracker toggle failed")
	}
	tap(Buttons{SettingsInput: settings.Input{Held: settings.Y}})
	if m.StationSound() {
		t.Fatal("second press should silence station sound")
	}
}
