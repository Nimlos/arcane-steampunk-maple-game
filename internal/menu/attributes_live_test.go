package menu

import (
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// pumpMenu is the pumping station's menu on a live world at level 1.
func pumpMenu(t *testing.T) (*sim.World, *Menu) {
	t.Helper()
	tu, _ := tuning.Default()
	lv, _ := level.Default()
	w := sim.New(tu, lv)
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseExpedition(func() *sim.World { return w })
	reachLevel1(w)
	return w, m
}

func caelbridgeMenu(t *testing.T) (*expedition.Session, *Menu) {
	t.Helper()
	s, m := routeSkills(t, expedition.NewReedbank)
	reachLevel1(s.World)
	return s, m
}

// edit adds n points to row, applies, and leaves the editor.
func editAttributes(t *testing.T, m *Menu, row int, adds int) {
	t.Helper()
	tap(m, padX)
	if !m.Char.Editing {
		t.Fatal("X did not open the attribute editor")
	}
	for range row {
		tap(m, Buttons{Down: true})
	}
	for range adds {
		tap(m, Buttons{Right: true})
	}
}

func TestPumpAttributesSpendAgainstEachRowAndCommitOnce(t *testing.T) {
	w, m := pumpMenu(t)
	tap(m, Buttons{Toggle: true})
	if !m.CharacterActive() || m.Char.Left() != 5 || m.Char.Pool != 5 || m.Char.Base != [5]int{} {
		t.Fatalf("level 1 opens with pool %d base %v, want 5 points and no investment", m.Char.Pool, m.Char.Base)
	}
	for row, attr := range []sim.Attribute{sim.Strength, sim.Dexterity, sim.Intelligence, sim.Vitality, sim.Luck} {
		w, m = pumpMenu(t)
		tap(m, Buttons{Toggle: true})
		editAttributes(t, m, row, 1)
		if w.Build.Alloc != (sim.Allocation{}) {
			t.Fatalf("row %d: preview changed the world %+v", row, w.Build)
		}
		tap(m, Buttons{Confirm: true})
		var want sim.Allocation
		want[attr] = 1
		if w.Build.Alloc != want || w.Progress.AttributePoints != 4 || w.Progress.SkillPoints != 1 {
			t.Errorf("row %d spent %+v, points %+v", row, w.Build.Alloc, w.Progress)
		}
	}
}

func TestPumpPreviewCancelAndOverspend(t *testing.T) {
	w, m := pumpMenu(t)
	tap(m, Buttons{Toggle: true})
	hp0, _ := w.HP()
	editAttributes(t, m, 3, 7)
	if m.Char.Delta[3] != 5 || m.Char.Left() != 0 {
		t.Fatalf("overspend: draft %v, want 5 on Vitality and none left", m.Char.Delta)
	}
	rd, live := m.Char.Readout()
	if !live || rd.MaxHP != 125 || rd.HP != hp0 {
		t.Fatalf("preview %+v live %v, want 125 maximum and HP %d", rd, live, hp0)
	}
	if _, max := w.HP(); max != 100 {
		t.Fatalf("preview raised the world's maximum to %d", max)
	}
	tap(m, padX)
	if m.Char.Spent() != 0 || w.Build.Alloc != (sim.Allocation{}) || m.Char.Row != 3 || !m.Char.Editing {
		t.Fatalf("cancel left draft %v row %d editing %v", m.Char.Delta, m.Char.Row, m.Char.Editing)
	}
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Confirm: true})
	if cur, max := w.HP(); cur != hp0 || max != 105 || w.Progress.AttributePoints != 4 {
		t.Fatalf("committed HP %d/%d points %d, want %d/105 and 4 points, applied once", cur, max, w.Progress.AttributePoints, hp0)
	}
	// The world refuses what the screen would never send.
	if err := w.SpendAttributes(sim.Allocation{sim.Strength: 5}); err != sim.ErrOverspend {
		t.Fatalf("world spend of 5 with 4 left: %v", err)
	}
}

func TestGearReachesTheWorldWithTheModesOwnReference(t *testing.T) {
	w, m := pumpMenu(t)
	m.Step(Buttons{})
	if w.Build.Worn != sim.StartingGear || w.Build.Reference != sim.StartingGear {
		t.Fatalf("pump gear %+v, want the Wrench and Buckler as both worn and reference", w.Build)
	}
	if w.Touch(10) != 10 || w.SkillBody(sim.NoSkill).Damage != w.Attack.Damage {
		t.Fatal("the starting loadout changed combat")
	}
	s, c := caelbridgeMenu(t)
	c.Step(Buttons{})
	if s.World.Build.Worn != (sim.Gear{}) || s.World.Build.Reference != (sim.Gear{}) {
		t.Fatalf("Caelbridge gear %+v, want bare hands", s.World.Build)
	}
}

func TestCaelbridgeRingAndAttributesThenRemoval(t *testing.T) {
	s, m := caelbridgeMenu(t)
	w := s.World
	base, hp0 := w.SkillBody(sim.NoSkill).Damage, w.MaxHP()
	// The profile page comes first; Y opens the Character screen.
	tap(m, Buttons{Toggle: true})
	if !m.CharacterActive() || m.CharacterDeep() {
		t.Fatal("the expedition did not open on its profile page")
	}
	tap(m, padY)
	if !m.CharacterDeep() || m.Char.Pool != 5 {
		t.Fatal("Y did not open the live Character screen with five points")
	}
	editAttributes(t, m, 0, 2)
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Down: true})
	for range 3 {
		tap(m, Buttons{Right: true})
	}
	tap(m, Buttons{Confirm: true})
	if w.Build.Alloc != (sim.Allocation{sim.Strength: 2, sim.Vitality: 3}) {
		t.Fatalf("committed %+v", w.Build.Alloc)
	}
	// Wear the loan ring through the Inventory path the screen uses.
	if err := m.Bag.Equip(m.Sheet, 0, 9); err != nil {
		t.Fatal(err)
	}
	m.Step(Buttons{})
	if got := w.SkillBody(sim.NoSkill).Damage - base; got != 4 || w.MaxHP()-hp0 != 15 || w.Touch(10) != 9 {
		t.Fatalf("hit +%d, maximum HP +%d, touch %d, want +4, +15 and 9", got, w.MaxHP()-hp0, w.Touch(10))
	}
	rd, _ := m.Char.Readout()
	if rd.Hit != w.SkillBody(sim.NoSkill).Damage || rd.MaxHP != w.MaxHP() || rd.Guard != 1 || rd.Level != 1 {
		t.Fatalf("Character readout %+v differs from combat", rd)
	}
	if err := m.Bag.Unequip(m.Sheet, 9); err != nil {
		t.Fatal(err)
	}
	m.Step(Buttons{})
	if w.SkillBody(sim.NoSkill).Damage-base != 2 || w.Touch(10) != 10 {
		t.Fatalf("removing the ring left +%d damage, touch %d", w.SkillBody(sim.NoSkill).Damage-base, w.Touch(10))
	}
	// Back leaves the screen for the profile page, not the game.
	tap(m, Buttons{Cancel: true})
	if m.Char.Editing || !m.CharacterDeep() {
		t.Fatal("the first Back left the screen instead of the editor")
	}
	tap(m, Buttons{Cancel: true})
	if !m.Open || m.CharacterDeep() {
		t.Fatalf("Back left open=%v deep=%v, want the profile page", m.Open, m.CharacterDeep())
	}
}

func TestPracticeKeepsTheSampleCharacterAndTheExpeditionItsOwn(t *testing.T) {
	w, m := pumpMenu(t)
	tu, _ := tuning.Default()
	lv, _ := level.Default()
	practice := sim.New(tu, lv)
	room := w
	m.world = func() *sim.World { return room }
	tap(m, Buttons{Toggle: true})
	editAttributes(t, m, 0, 3)
	tap(m, Buttons{Confirm: true})
	closeMenu(m)
	room = nil
	m.Step(Buttons{})
	if m.Char.Read != nil || m.Char.Base != [5]int{12, 10, 8, 14, 6} || m.Char.Pool != charscreen.StartPoints {
		t.Fatalf("practice shows base %v pool %d, want the sample", m.Char.Base, m.Char.Pool)
	}
	if practice.Build != (sim.Build{}) {
		t.Fatal("the practice world has a build")
	}
	room = w
	m.Step(Buttons{})
	if m.Char.Read == nil || m.Char.Base[0] != 3 || m.Char.Pool != 2 {
		t.Fatalf("the expedition's screen shows base %v pool %d, want 3 Strength and 2 left", m.Char.Base, m.Char.Pool)
	}
}

// Card 322's captures at 640x360, 2x and 3x: each file restarts the pumping
// station, takes yard-training's route to level 1 and spends on the live
// Character screen, the keyboard at 1x and 2x and the gamepad at 3x. The
// draft leaves the world alone, the commit spends it once, and raising
// maximum HP keeps current HP.
func TestLiveAttributeCapturesAtEachScale(t *testing.T) {
	replayLive = true
	defer func() { replayLive = false }()
	for _, c := range []struct {
		name, suffix string
		screen       [2]int
	}{{"melee-moving", "", [2]int{640, 360}}, {"ui-menu-lists", "-2x", [2]int{1280, 720}}, {"ui-menu-sizes", "-3x", [2]int{1920, 1080}}} {
		screen, s := replayScenario(t, c.name)
		if screen != c.screen {
			t.Errorf("%s: screen %v", c.name, screen)
		}
		pre, app := s["attributes-preview"+c.suffix], s["attributes-applied"+c.suffix]
		for _, sh := range []shot{pre, app} {
			if !sh.Menu.Open || sh.Frame.Tab != "Character" || sh.Char == nil || sh.Char.Read == nil || sh.World.Progress.Level != 1 {
				t.Fatalf("%s: not the live Character screen at level 1: %+v", c.name, sh.Menu)
			}
		}
		hp, maxHP := pre.World.HP()
		if pre.Char.Delta != [5]int{2, 0, 0, 3, 0} || pre.Char.Pool != 5 || pre.World.Build.Alloc != (sim.Allocation{}) || maxHP != 100 {
			t.Errorf("%s preview: draft %v pool %d world %v max %d", c.name, pre.Char.Delta, pre.Char.Pool, pre.World.Build.Alloc, maxHP)
		}
		if rd, _ := pre.Char.Readout(); rd.MaxHP != 115 || rd.HP != hp {
			t.Errorf("%s preview readout %+v, want HP %d of 115", c.name, rd, hp)
		}
		ahp, amax := app.World.HP()
		if app.World.Build.Alloc != (sim.Allocation{2, 0, 0, 3, 0}) || app.World.Progress.AttributePoints != 0 || amax != 115 || ahp != hp {
			t.Errorf("%s applied: %v points %d HP %d/%d, want HP %d/115", c.name, app.World.Build.Alloc, app.World.Progress.AttributePoints, ahp, amax, hp)
		}
	}
	_, s := replayScenario(t, "melee-moving")
	if l1 := s["attributes-level-1"]; l1.Char.Pool != 5 || l1.Char.Editing {
		t.Errorf("attributes-level-1: pool %d", l1.Char.Pool)
	}
	if c := s["attributes-cancelled"]; !c.Char.Editing || c.Char.Delta != [5]int{} || c.Char.Pool != 5 || c.World.Build.Alloc != (sim.Allocation{}) {
		t.Errorf("attributes-cancelled: %+v", c.Char)
	}
}
