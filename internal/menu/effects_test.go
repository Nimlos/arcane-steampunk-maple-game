package menu

import (
	"testing"

	"arcanesteampunk/internal/menu/settings"
)

// openSelfEffects opens the menu on the Settings tab, on Your effects.
func openSelfEffects(t *testing.T, m *Menu) {
	t.Helper()
	tap(m, Buttons{Toggle: true})
	for range len(m.Tabs) {
		if m.SettingsActive() {
			return
		}
		tap(m, Buttons{PrevTab: true})
	}
	t.Fatal("Settings did not open")
}

func repeat(m *Menu, b Buttons, n int) {
	for range n {
		tap(m, b)
	}
}

var (
	left    = Buttons{Left: true}
	apply   = Buttons{Confirm: true}
	undo    = Buttons{SettingsInput: settings.Input{Held: settings.X}}
	closeIt = Buttons{Toggle: true}
)

func wantSelf(t *testing.T, m *Menu, when string, live, draft int) {
	t.Helper()
	if got := m.SelfEffects(); got != live {
		t.Fatalf("%s: live intensity %d, want %d", when, got, live)
	}
	if m.Settings != nil {
		if got := m.Settings.M.Value("interface.self"); got != draft {
			t.Fatalf("%s: draft %d, want %d", when, got, draft)
		}
	}
}

func TestSelfEffectsDefaultBeforeSettingsOpens(t *testing.T) {
	m := New(Fixture())
	wantSelf(t, m, "new menu", 100, 100)
	tap(m, Buttons{Toggle: true})
	wantSelf(t, m, "menu open on another tab", 100, 100)
}

// Change the draft, undo and discard without changing live output. Apply,
// close and reopen and verify the most recent committed value.
func TestSelfEffectsFollowOnlyCommittedValue(t *testing.T) {
	m := New(Fixture())
	openSelfEffects(t, m)

	repeat(m, left, 14)
	wantSelf(t, m, "draft 30", 100, 30)
	tap(m, undo)
	wantSelf(t, m, "undone", 100, 100)

	// Discard and leave through the dirty-exit dialog.
	repeat(m, left, 20)
	tap(m, closeIt)
	if m.Settings.Modal().Kind != settings.ModalLeave {
		t.Fatal("dirty close did not ask")
	}
	wantSelf(t, m, "dialog open", 100, 0)
	tap(m, Buttons{Pointer: &SettingsHit{Kind: HitModalOption, Index: 2}})
	if m.Open {
		t.Fatal("Discard and leave did not close")
	}
	wantSelf(t, m, "discarded", 100, 100)

	for _, want := range []int{30, 0} {
		openSelfEffects(t, m)
		from := m.SelfEffects()
		repeat(m, left, (from-want)/settings.SliderStep)
		wantSelf(t, m, "drafted", from, want)
		tap(m, apply)
		wantSelf(t, m, "applied", want, want)
		tap(m, closeIt)
		if m.Open {
			t.Fatal("did not close")
		}
		wantSelf(t, m, "closed", want, want)
		openSelfEffects(t, m)
		wantSelf(t, m, "reopened", want, want)
		tap(m, closeIt)
	}

	// A later draft over a committed value leaves that value live.
	openSelfEffects(t, m)
	repeat(m, Buttons{Right: true}, 3)
	wantSelf(t, m, "draft over 0", 0, 15)
	tap(m, undo)
	wantSelf(t, m, "undone to 0", 0, 0)

	// Apply and leave commits.
	repeat(m, Buttons{Right: true}, 10)
	tap(m, closeIt)
	tap(m, Buttons{Pointer: &SettingsHit{Kind: HitModalOption, Index: 1}})
	wantSelf(t, m, "apply and leave", 50, 50)
}

// Party and other-player controls stay in their preview lanes.
func TestPartyAndOthersDoNotChangeLiveEffects(t *testing.T) {
	m := New(Fixture())
	openSelfEffects(t, m)
	for _, id := range []string{"interface.party", "interface.others"} {
		tap(m, Buttons{Down: true})
		if m.Settings.M.Focus != id {
			t.Fatalf("focus %q, want %q", m.Settings.M.Focus, id)
		}
		repeat(m, left, 20)
		p := m.Settings.Preview()
		if p.Self != 100 {
			t.Fatalf("%s: preview self %d", id, p.Self)
		}
		wantSelf(t, m, id+" draft", 100, 100)
	}
	tap(m, apply)
	if p := m.Settings.Preview(); p.Party != 0 || p.Others != 0 {
		t.Fatalf("preview lanes %d, %d, want 0", p.Party, p.Others)
	}
	wantSelf(t, m, "applied", 100, 100)
}

// Reduced flashing and motion hold the Settings preview still. They have no
// live coverage: the live intensity is the same with them on.
func TestReductionsHoldThePreviewAndLeaveLiveIntensity(t *testing.T) {
	for _, id := range []string{"accessibility.reduce_flashing", "accessibility.reduce_motion"} {
		m := New(Fixture())
		openSelfEffects(t, m)
		repeat(m, left, 14)
		if err := m.Settings.M.Set(id, 1); err != nil {
			t.Fatal(err)
		}
		repeat(m, Buttons{}, 3)
		if p := m.Settings.Preview(); !p.Paused || !p.Still || p.Phase != settings.PreviewHold || p.Self != 30 {
			t.Fatalf("%s: preview %+v", id, p)
		}
		tap(m, apply)
		wantSelf(t, m, id, 30, 30)
	}
}

func TestSoundVolumeUsesAppliedSliders(t *testing.T) {
	m := New(Fixture())
	if m.SoundVolume() != 0.72 {
		t.Fatal("unexpected startup volume")
	}
	m.Settings = settings.NewSession(settings.Controller)
	model := m.Settings.M
	for _, tc := range []struct {
		master, effects int
		gain            float64
	}{{90, 80, 0.72}, {50, 60, 0.30}, {0, 100, 0}, {100, 0, 0}, {100, 100, 1}} {
		before := m.SoundVolume()
		if err := model.Set("audio.master", tc.master); err != nil {
			t.Fatal(err)
		}
		if err := model.Set("audio.effects", tc.effects); err != nil {
			t.Fatal(err)
		}
		if m.SoundVolume() != before {
			t.Fatal("draft changed live volume")
		}
		if err := model.Apply(); err != nil {
			t.Fatal(err)
		}
		if got := m.SoundVolume(); got != tc.gain {
			t.Fatalf("gain %v, want %v", got, tc.gain)
		}
	}
}

func TestMusicVolumeTracksAppliedSettings(t *testing.T) {
	m := New(Fixture())
	if m.MusicVolume() != .63 {
		t.Fatal("music default", m.MusicVolume())
	}
	m.Settings = settings.NewSession(settings.Controller)
	model := m.Settings.M
	if err := model.Set("audio.music", 0); err != nil {
		t.Fatal(err)
	}
	if m.MusicVolume() != .63 {
		t.Fatal("uncommitted volume leaked through")
	}
	if err := model.Apply(); err != nil {
		t.Fatal(err)
	}
	if m.MusicVolume() != 0 || m.SoundVolume() != .72 {
		t.Fatal("music slider did not isolate music")
	}
}

func TestTripVolumes(t *testing.T) {
	m := New(Fixture())
	m.UseLiveJournal(m.Quests)
	m.Open, m.Tab = true, 7
	check := func(music, sfx int) {
		t.Helper()
		a, b := m.TripVolumes()
		if a != music || b != sfx || m.MusicVolume() != float64(90*music)/10000 || m.SoundVolume() != float64(90*sfx)/10000 {
			t.Fatalf("displayed %d/%d, gains %v/%v, want %d/%d", a, b, m.MusicVolume(), m.SoundVolume(), music, sfx)
		}
		if m.SelfEffects() != 100 || m.StationSound() || m.Settings != nil {
			t.Fatal("changing the mix disturbed a different preference")
		}
	}
	left, right := Buttons{Left: true}, Buttons{Right: true}
	up, down := Buttons{Up: true}, Buttons{Down: true}
	check(70, 80)
	m.Step(left)
	tap(m, left)
	check(60, 80)
	tap(m, down)
	check(60, 70)
	for range 12 {
		tap(m, left)
		tap(m, up)
	}
	check(0, 100)
	for range 12 {
		tap(m, right)
		tap(m, down)
	}
	check(100, 0)
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{Toggle: true})
	m.Tab = 6
	tap(m, left)
	tap(m, up)
	check(100, 0)
}
