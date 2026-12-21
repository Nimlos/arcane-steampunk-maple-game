package menu

import (
	"errors"
	"strings"
	"testing"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skills"
)

var padX = Buttons{SettingsInput: settings.Input{Held: settings.X}}
var padY = Buttons{SettingsInput: settings.Input{Held: settings.Y}}

// openBindings presses X on skill k, which opens the bindings dialog or not.
func openBindings(m *Menu, k int) *Modal {
	m.place().Selected = k
	tap(m, padX)
	return m.Modal
}

// bindFromTab opens the learned skill's bindings, moves to slot with the
// stick and layer buttons the way the dialog reads them, and assigns or
// cancels.
func bindFromTab(t *testing.T, m *Menu, k, slot int, confirm bool) {
	t.Helper()
	d := openBindings(m, k)
	if d == nil || d.Kind != ModalBind {
		t.Fatalf("X opened %+v", d)
	}
	for d.Selected != slot {
		if d.Selected/3 < slot/3 {
			tap(m, Buttons{Right: true})
		} else if d.Selected/3 > slot/3 {
			tap(m, Buttons{Left: true})
		} else if d.Selected < slot {
			tap(m, Buttons{Down: true})
		} else {
			tap(m, Buttons{Up: true})
		}
	}
	if confirm {
		tap(m, Buttons{Confirm: true})
	} else {
		tap(m, Buttons{Cancel: true})
	}
	if m.Modal != nil {
		t.Fatalf("the dialog stayed open: %+v", m.Modal)
	}
}

func TestBindEachLearnedStarterFromTheLiveSkillsTab(t *testing.T) {
	for k, want := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		t.Run(want.String(), func(t *testing.T) {
			w, m := liveWorld(t)
			reachLevel1(w)
			openLiveSkills(t, m)
			// Nothing is learned, so neither skill can be bound.
			for j := range 2 {
				if d := openBindings(m, j); d != nil {
					t.Fatalf("unlearned skill %d opened %+v", j, d)
				}
			}
			learnFromTab(t, m, k, true)
			if d := openBindings(m, 1-k); d != nil {
				t.Fatalf("the unlearned starter opened %+v", d)
			}
			if err := m.bind(idOf(sim.Skill(2-k)), 0); err == nil || w.Progress.Chord != 0 {
				t.Fatalf("binding the unlearned starter gave %v, chord %d", err, w.Progress.Chord)
			}
			if err := m.bind(idOf(want), len(skills.SlotNames)); !errors.Is(err, skills.ErrNoSlot) {
				t.Fatalf("an invalid slot gave %v", err)
			}
			// Cancel keeps it unbound; confirm binds, and the list says so.
			bindFromTab(t, m, k, 4, false)
			if w.Progress.Chord != 0 {
				t.Fatalf("cancel bound %+v", w.Progress)
			}
			wantTexts(t, m, "Active  ·  Top face / L")
			bindFromTab(t, m, k, 4, true)
			if w.ChordSkillSlot() != 4 || w.Progress.Skill != want {
				t.Fatalf("confirm left %+v", w.Progress)
			}
			wantTexts(t, m, "Active  ·  ZR + Y")
			// Reopen: the dialog starts on the held slot. Reassign.
			if d := openBindings(m, k); d == nil || d.Selected != 4 {
				t.Fatalf("reopened on %+v", d)
			}
			tap(m, Buttons{Cancel: true})
			bindFromTab(t, m, k, 8, true)
			if w.ChordSkillSlot() != 8 || m.Skills.SlotOf(idOf(want)) != 8 {
				t.Fatalf("reassign left %d", w.ChordSkillSlot())
			}
			// Y empties the focused slot, which leaves the top face and L.
			openBindings(m, k)
			tap(m, padY)
			tap(m, Buttons{Cancel: true})
			if w.Progress.Chord != 0 || m.Skills.SlotOf(idOf(want)) != -1 {
				t.Fatalf("clear left %+v", w.Progress)
			}
			bindFromTab(t, m, k, 1, true)
			// A restart clears it.
			closeMenu(m)
			for range sim.RestartHoldTicks {
				w.Step(sim.Command{Restart: true})
			}
			openLiveSkills(t, m)
			if w.Progress.Chord != 0 || m.Skills.SlotOf(idOf(want)) != -1 {
				t.Fatalf("restart left %+v", w.Progress)
			}
		})
	}
}

func TestLiveBindingIsRefusedWhileLocked(t *testing.T) {
	w, m := liveWorld(t)
	reachLevel1(w)
	if err := w.Learn(sim.Sweep); err != nil {
		t.Fatal(err)
	}
	w.Step(sim.Command{Attack: true})
	openLiveSkills(t, m)
	if d := openBindings(m, 1); d != nil {
		t.Fatalf("a swing left the bindings open: %+v", d)
	}
	if got := m.bindLock(); !strings.Contains(got, "swinging") {
		t.Errorf("lock %q", got)
	}
	if err := m.bind(palmID, 0); err == nil || w.Progress.Chord != 0 {
		t.Fatalf("a locked bind gave %v", err)
	}
	wantTexts(t, m, "Can't bind: swinging")
	if _, err := m.Skills.PreviewBind(heavyID, 0); !errors.Is(err, skills.ErrNotLearnt) {
		t.Errorf("unlearned preview: %v", err)
	}
	// After the swing, the same screen binds.
	closeMenu(m)
	for w.BindLocked() != nil {
		w.Step(sim.Command{})
	}
	openLiveSkills(t, m)
	if d := openBindings(m, 1); d == nil {
		t.Fatal("still locked after the swing")
	}
}

// The keyboard reaches the dialog as X, the arrows, Enter and Escape: the
// same Buttons the game builds from keys. Confirm, cancel, reopen and reassign
// with them alone.
func TestKeyboardBindConfirmCancelReopenReassign(t *testing.T) {
	keyX := Buttons{SettingsInput: settings.Input{Held: settings.X}}
	for k, want := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		w, m := liveWorld(t)
		reachLevel1(w)
		openLiveSkills(t, m)
		learnFromTab(t, m, k, true)
		tap(m, keyX)
		if m.Modal == nil || m.Modal.Kind != ModalBind {
			t.Fatalf("%v: X opened %+v", want, m.Modal)
		}
		tap(m, Buttons{Right: true}) // ZR column, top row: ZR + X
		tap(m, Buttons{Cancel: true})
		if w.Progress.Chord != 0 || m.Modal != nil {
			t.Fatalf("%v: Escape bound %+v", want, w.Progress)
		}
		tap(m, keyX)
		tap(m, Buttons{Right: true})
		tap(m, Buttons{Confirm: true})
		first := w.ChordSkillSlot()
		if first != 3 || w.Progress.Skill != want {
			t.Fatalf("%v: Enter left slot %d, %+v", want, first, w.Progress)
		}
		tap(m, keyX)
		if m.Modal == nil || m.Modal.Selected != first {
			t.Fatalf("%v: reopened on %+v", want, m.Modal)
		}
		tap(m, Buttons{Down: true})
		tap(m, Buttons{Confirm: true})
		if got := w.ChordSkillSlot(); got != 4 || m.Skills.SlotOf(idOf(want)) != 4 {
			t.Fatalf("%v: reassign left slot %d", want, got)
		}
		wantTexts(t, m, "Active  ·  ZR + Y")
	}
}
