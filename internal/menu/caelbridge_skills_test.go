package menu

import (
	"os"
	"slices"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func routeSkills(t *testing.T, start func(tuning.Tuning) (*expedition.Session, error)) (*expedition.Session, *Menu) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := start(tu)
	if err != nil {
		t.Fatal(err)
	}
	m := New(Fixture())
	m.UseCharacterScreen()
	m.UseInventoryGrid()
	m.UseSkillsScreen()
	m.UseLiveJournal(s.Quests)
	m.UseExpedition(func() *sim.World { return s.World })
	return s, m
}

func TestCaelbridgeSkillsBetweenInventoryAndJournal(t *testing.T) {
	s, m := routeSkills(t, func(tu tuning.Tuning) (*expedition.Session, error) {
		tu.Skills.HeavyStrike.Damage, tu.Skills.HeavyStrike.MPCost = 27, 16
		tu.Skills.Sweep.Damage, tu.Skills.Sweep.MPCost = 13, 11
		return expedition.NewReedbank(tu)
	})
	tap(m, Buttons{Toggle: true})
	tap(m, Buttons{NextTab: true})
	if !m.ReferenceActive() || m.Tab != 1 {
		t.Fatal("expected the travelling kit")
	}
	tap(m, Buttons{NextTab: true})
	if m.ReferenceActive() || !m.SkillsActive() || !m.Live() {
		t.Fatal("Skills did not take over from the reference pages")
	}
	tap(m, Buttons{CycleList: true})
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil || len(m.Skills.Jobs) != 1 || m.Skills.Points != 0 {
		t.Fatal("sample data or a purchase appeared before training")
	}
	wantTexts(t, m, "Traveller", "Lv. 0   Beginner", "16 MP", "-   →   27 HP", "No points")
	id, first, _ := m.Preview()
	m.Step(Buttons{})
	if _, next, _ := m.Preview(); id != heavyID || next != first+1 {
		t.Fatalf("preview %s did not advance from %d to %d", id, first, next)
	}
	tap(m, Buttons{Down: true})
	if id, ticks, _ := m.Preview(); id != palmID || ticks != 1 {
		t.Fatalf("expected Palm Wave to restart its preview, got %s tick %d", id, ticks)
	}
	wantTexts(t, m, "11 MP", "-   →   13 HP")
	tap(m, Buttons{NextTab: true})
	if !m.JournalActive() || m.Quests != s.Quests {
		t.Fatal("Skills did not lead to the trip journal")
	}
	tap(m, Buttons{PrevTab: true})
	if id, _, _ := m.Preview(); id != palmID {
		t.Fatal("switching tabs lost the browsed skill")
	}
	tap(m, Buttons{Cancel: true})
	if !m.CharacterActive() {
		t.Fatal("back from Skills did not return to the Traveller")
	}
}

func TestCaelbridgeSkillsReconnectFooter(t *testing.T) {
	s, m := routeSkills(t, expedition.NewReedbank)
	reachLevel1(s.World)
	openLiveSkills(t, m)
	r := NewRouter(m)
	footer := func() []string {
		t.Helper()
		ops, err := r.SkillsOps()
		if err != nil {
			t.Fatal(err)
		}
		var labels []string
		for _, op := range ops {
			if op.Kind == charscreen.Text && op.At.Min.Y >= 323 {
				labels = append(labels, op.Text)
			}
		}
		return labels
	}
	check := func(action string) {
		t.Helper()
		before := footer()
		if !slices.Contains(before, action) {
			t.Fatalf("missing %s in %q", action, before)
		}
		for _, connected := range []bool{false, true} {
			r.Route(sim.Command{}, Buttons{Confirm: true}, connected)
			if got := footer(); len(got) != 1 || got[0] != "Reconnect the controller and release every button" {
				t.Fatalf("%s while held (connected %v): %q", action, connected, got)
			}
		}
		r.Route(sim.Command{}, Buttons{}, true)
		if got := footer(); !slices.Equal(got, before) {
			t.Fatalf("after release got %q, want %q", got, before)
		}
	}
	check("Learn")
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Right: true})
	check("Choose")
	tap(m, Buttons{Confirm: true})
	tap(m, padX)
	check("Assign")
}

func TestCaelbridgeSkillsPauseDuringASwing(t *testing.T) {
	s, m := routeSkills(t, expedition.NewSluice)
	s.Step(sim.Command{Skill: true})
	w := s.World
	player, monsters := w.Player, slices.Clone(w.Monsters)
	r := NewRouter(m)
	paused := func(b Buttons) {
		t.Helper()
		if _, play := r.Route(sim.Command{}, b, true); play {
			t.Fatal("menu input reached the hunt")
		}
	}
	for _, b := range []Buttons{{Toggle: true}, {}, {NextTab: true}, {}, {NextTab: true}, {}, padX} {
		paused(b)
	}
	if !m.SkillsActive() || m.Modal != nil {
		t.Fatal("opened the bindings during a swing")
	}
	wantTexts(t, m, "Can't bind: swinging")
	for range sim.TicksPerSecond {
		paused(Buttons{})
	}
	if !w.Player.Swing.Active || w.Player.Swing.Tick != player.Swing.Tick || !slices.Equal(monsters, w.Monsters) ||
		w.Player.MP != player.MP || w.Player.ManaTicks != player.ManaTicks {
		t.Fatal("preview advanced combat, patrols or mana recovery")
	}
	paused(Buttons{Toggle: true})
	if m.Open {
		t.Fatal("close did not return to the hunt")
	}
}

func TestCaelbridgeLearnRequiresAFreshDirection(t *testing.T) {
	s, m := routeSkills(t, expedition.NewReedbank)
	reachLevel1(s.World)
	openLiveSkills(t, m)

	// Select Palm Wave and open Learn one tick before Down would repeat.
	for range RepeatDelay - 1 {
		m.Step(Buttons{Down: true})
	}
	m.Step(Buttons{Down: true, Confirm: true})
	m.Step(Buttons{Down: true})
	if d := m.Modal; d == nil || d.Skill != palmID || d.Options[d.Selected] != OptionCancelSpend {
		t.Fatalf("held Down moved the learn prompt off Cancel: %+v", d)
	}
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil || s.World.Progress.SkillPoints != 1 || s.World.Progress.Skill != sim.NoSkill {
		t.Fatalf("second confirm spent the point: %+v", s.World.Progress)
	}

	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Confirm: true})
	if s.World.Progress.Skill != sim.Sweep || s.World.Progress.SkillPoints != 0 {
		t.Fatalf("fresh Down failed to select Learn: %+v", s.World.Progress)
	}
}

func TestCaelbridgeBindingRowsStillRepeat(t *testing.T) {
	_, m := routeSkills(t, expedition.NewOrchard)
	openLiveSkills(t, m)
	tap(m, padX)
	for range RepeatDelay + 1 {
		m.Step(Buttons{Down: true})
	}
	if d := m.Modal; d == nil || d.Kind != ModalBind || d.Selected != 2 {
		t.Fatalf("expected the third row after one repeat, got %+v", d)
	}
}

func TestCaelbridgeSkillsShareTheFieldChoice(t *testing.T) {
	training, err := replay.Load(os.DirFS("../expedition/testdata"), "training.json")
	if err != nil {
		t.Fatal(err)
	}
	for _, field := range []bool{false, true} {
		s, m := routeSkills(t, expedition.NewReedbank)
		// Fight three Dewclaws and open the field prompt with Sweep selected.
		for _, c := range training.Commands[training.Snapshots["reedbank"]:training.Snapshots["choice"]] {
			s.Step(c)
		}
		w := s.World
		before := w.Progress
		if !w.Choice.Open || w.Choice.Selected != sim.Sweep || before.XP != 30 || before.SkillPoints != 1 {
			t.Fatalf("expected the first choice on Reedbank, got %+v and %+v", w.Choice, before)
		}
		openLiveSkills(t, m)
		learnFromTab(t, m, 0, false)
		if w.Progress != before || !w.Choice.Open || w.Choice.Selected != sim.Sweep {
			t.Fatal("cancel in Skills changed the pending field choice")
		}
		want := sim.HeavyStrike
		if field {
			closeMenu(m)
			s.Step(sim.Command{Confirm: true})
			want = sim.Sweep
			openLiveSkills(t, m)
		} else {
			learnFromTab(t, m, 0, true)
		}
		if w.Choice.Open || w.Progress.Skill != want || w.Progress.AttributePoints != 5 ||
			w.Progress.SkillPoints != 0 || m.Skills.Points != 0 || m.Skills.Learned != idOf(want) {
			t.Fatalf("learning %s left %+v, tab shows %s", want, w.Progress, m.Skills.Learned)
		}
		if id, _, _ := m.Preview(); id != idOf(want) {
			t.Fatalf("learned %s but preview still shows %s", want, id)
		}
		tap(m, Buttons{Down: true})
		tap(m, Buttons{Confirm: true})
		if m.Modal != nil || w.CanChoose() {
			t.Fatal("another skill could be purchased")
		}
	}
}

func TestCaelbridgeSkillsEditTheCurrentMap(t *testing.T) {
	s, m := routeSkills(t, expedition.NewOrchard)
	openLiveSkills(t, m)
	if id, _, _ := m.Preview(); id != palmID || m.Skills.Rank(id) != 1 {
		t.Fatal("orchard practice did not focus the learned Palm Wave")
	}
	bindFromTab(t, m, 1, 4, true)
	closeMenu(m)
	orchard := s.World
	for range 19 {
		s.Step(sim.Command{Move: -1})
	}
	s.Step(sim.Command{Up: true})
	if s.Map.ID != "reedbank" || s.World == orchard || s.World.ChordSkillSlot() != 4 {
		t.Fatal("binding did not cross the orchard wall")
	}
	openLiveSkills(t, m)
	tap(m, padX)
	if m.Modal == nil || m.Modal.Selected != 4 {
		t.Fatalf("reopened on %+v, want the bound slot", m.Modal)
	}
	tap(m, padY)
	tap(m, Buttons{Cancel: true})
	if m.Skills.SlotOf(palmID) != -1 || s.World.ChordSkillSlot() != -1 || orchard.ChordSkillSlot() != 4 {
		t.Fatal("clear must edit the active map alone")
	}
	bindFromTab(t, m, 1, 8, true)
	closeMenu(m)
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	m.UseLiveJournal(s.Quests)
	openLiveSkills(t, m)
	if s.Map.ID != "orchard" || s.World == orchard || m.Skills.Learned != palmID || m.Skills.SlotOf(palmID) != -1 {
		t.Fatal("restart did not restore the orchard practice loadout")
	}
	bindFromTab(t, m, 1, 2, true)
	if s.World.ChordSkillSlot() != 2 {
		t.Fatal("binding after restart missed the new world")
	}
}
