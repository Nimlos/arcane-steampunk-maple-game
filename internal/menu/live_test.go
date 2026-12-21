package menu

import (
	"errors"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/tuning"
)

// liveWorld returns a fresh expedition world and a menu bound to it, closed.
func liveWorld(t *testing.T) (*sim.World, *Menu) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	lv, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tu, lv)
	m := New(Fixture())
	m.UseSkillsScreen()
	m.UseExpedition(func() *sim.World { return w })
	return w, m
}

// reachLevel1 gives the world what level 1 awards, as the XP threshold does.
func reachLevel1(w *sim.World) {
	w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP,
		SkillPoints: sim.Level1SkillPoints, AttributePoints: sim.Level1AttributePoints}
}

// openSkills opens the menu on the Skills screen.
func openLiveSkills(t *testing.T, m *Menu) {
	t.Helper()
	if !m.Open {
		tap(m, Buttons{Toggle: true})
	}
	for range len(m.Tabs) {
		if m.SkillsActive() {
			break
		}
		tap(m, Buttons{NextTab: true})
	}
	if !m.SkillsActive() {
		t.Fatal("not on the Skills screen")
	}
}

func closeMenu(m *Menu) { tap(m, Buttons{Toggle: true}) }

// learnFromTab selects the k-th skill and confirms the learn dialog.
func learnFromTab(t *testing.T, m *Menu, k int, confirm bool) {
	t.Helper()
	m.place().Selected = k
	tap(m, Buttons{Confirm: true})
	if m.Modal == nil || m.Modal.Kind != ModalSpend {
		t.Fatalf("A on skill %d opened %+v, want the learn dialog", k, m.Modal)
	}
	if m.Modal.Selected != 0 || m.Modal.Options[0] != OptionCancelSpend {
		t.Fatalf("dialog opens on %d of %q, want Cancel", m.Modal.Selected, m.Modal.Options)
	}
	if confirm {
		tap(m, Buttons{Down: true})
	}
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil {
		t.Fatal("the dialog stayed open")
	}
}

// Start at level zero with no learned skills or points; at level one show
// one skill point and keep the five attribute points.
func TestLiveSkillsStartEmptyThenShowTheFirstPoint(t *testing.T) {
	w, m := liveWorld(t)
	openLiveSkills(t, m)
	if !m.Live() || m.Skills.Points != 0 || m.Skills.Learned != "" || len(m.Skills.Jobs) != 1 || len(m.Skills.Jobs[0].Skills) != 2 {
		t.Fatalf("level 0: live %v points %d learned %q", m.Live(), m.Skills.Points, m.Skills.Learned)
	}
	for _, sk := range m.Skills.Jobs[0].Skills {
		if m.Skills.Rank(sk.ID) != 0 {
			t.Errorf("%s has rank %d at level 0", sk.Name, m.Skills.Rank(sk.ID))
		}
	}
	wantTexts(t, m, "Lv. 0   Beginner", "No points")
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil {
		t.Error("a level-0 player opened a learn dialog")
	}
	closeMenu(m)
	reachLevel1(w)
	openLiveSkills(t, m)
	if m.Skills.Points != 1 || w.Progress.AttributePoints != 5 {
		t.Errorf("level 1: %d skill points, %d attribute points, want 1 and 5", m.Skills.Points, w.Progress.AttributePoints)
	}
	wantTexts(t, m, "Lv. 1   Beginner", "Heavy Strike", "Palm Wave", "Learn   ·   1 point", "8 MP")
}

// Learn either starter from the Skills tab. Cancel spends nothing and
// confirm spends once.
func TestLearnEachStarterFromTheSkillsTab(t *testing.T) {
	for k, want := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		t.Run(want.String(), func(t *testing.T) {
			w, m := liveWorld(t)
			reachLevel1(w)
			openLiveSkills(t, m)
			learnFromTab(t, m, k, false)
			if w.Progress.Skill != sim.NoSkill || w.Progress.SkillPoints != 1 || m.Skills.Points != 1 {
				t.Fatalf("cancel changed %+v", w.Progress)
			}
			learnFromTab(t, m, k, true)
			p := w.Progress
			if p.Skill != want || p.SkillPoints != 0 || p.AttributePoints != 5 || p.Level != 1 {
				t.Fatalf("confirm left %+v, want %v learned, 0 skill and 5 attribute points", p, want)
			}
			if m.Skills.Points != 0 || m.Skills.Rank(idOf(want)) != 1 || m.Skills.Learned != idOf(want) {
				t.Errorf("the tab shows points %d rank %d", m.Skills.Points, m.Skills.Rank(idOf(want)))
			}
			// Reopen the tab, then the other view: the HUD choice is gone.
			closeMenu(m)
			openLiveSkills(t, m)
			if m.Skills.Rank(idOf(want)) != 1 || w.CanChoose() {
				t.Error("the reopened tab lost the skill, or the HUD still offers a choice")
			}
			for j := range m.Skills.Jobs[0].Skills {
				m.place().Selected = j
				tap(m, Buttons{Confirm: true})
				if m.Modal != nil {
					t.Errorf("skill %d opened a dialog after the purchase", j)
				}
			}
			// A second purchase through the world is rejected too.
			if err := w.Learn(sim.HeavyStrike); err == nil {
				t.Error("a second purchase was accepted")
			}
			if err := m.spend(heavyID); err == nil || w.Progress.SkillPoints != 0 {
				t.Errorf("a second spend gave %v", err)
			}
		})
	}
}

// Learn either starter from the HUD choice, then see it in the tab, and a
// skill learned in the tab removes the HUD choice.
func TestLearnEachStarterFromTheHUDChoice(t *testing.T) {
	for k, want := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		t.Run(want.String(), func(t *testing.T) {
			w, m := liveWorld(t)
			reachLevel1(w)
			side := -1
			if k == 1 {
				side = 1
			}
			for _, c := range []sim.Command{{Menu: true}, {}, {Move: side}, {}, {Confirm: true}, {}} {
				w.Step(c)
			}
			if w.Progress.Skill != want || w.Progress.SkillPoints != 0 || w.Progress.AttributePoints != 5 {
				t.Fatalf("choice left %+v", w.Progress)
			}
			openLiveSkills(t, m)
			if m.Skills.Learned != idOf(want) || m.Skills.Points != 0 || m.Skills.Rank(idOf(want)) != 1 {
				t.Errorf("tab shows learned %q points %d", m.Skills.Learned, m.Skills.Points)
			}
			wantTexts(t, m, "Active  ·  Top face / L")
		})
	}
}

// Learning in the tab while the HUD choice is open closes the choice.
func TestLearningInTheTabClosesAnOpenChoice(t *testing.T) {
	w, m := liveWorld(t)
	reachLevel1(w)
	w.Step(sim.Command{Menu: true})
	if !w.Choice.Open {
		t.Fatal("the choice did not open")
	}
	openLiveSkills(t, m)
	learnFromTab(t, m, 1, true)
	if w.Choice.Open || w.Progress.Skill != sim.Sweep {
		t.Errorf("choice open %v, skill %v", w.Choice.Open, w.Progress.Skill)
	}
}

// No upgrades, no sample-only skills, no bindings, and F7 leaves the live
// progress alone.
func TestLiveSkillsRejectUpgradesSampleSkillsAndF7(t *testing.T) {
	w, m := liveWorld(t)
	reachLevel1(w)
	openLiveSkills(t, m)
	before := *m.Skills
	tap(m, Buttons{CycleList: true})
	if m.Skills.Jobs[0].Name != "Beginner" || len(m.Skills.Jobs) != 1 || m.Skills.Points != 1 || !m.Skills.Live || len(before.Jobs) != 1 {
		t.Fatalf("F7 replaced the live state: %d jobs, %d points", len(m.Skills.Jobs), m.Skills.Points)
	}
	m.SetSkills(skills.Sample(2))
	if !m.Skills.Live || m.Skills.Points != 1 {
		t.Error("SetSkills overwrote the live state")
	}
	for _, id := range []string{"second-wind", "trail-sense", "vault-step", "aether-guard", "steady-heart"} {
		if err := m.spend(id); !errors.Is(err, skills.ErrNoSkill) || w.Progress.SkillPoints != 1 {
			t.Errorf("sample-only %s: %v, points %d", id, err, w.Progress.SkillPoints)
		}
	}
	learnFromTab(t, m, 0, true)
	// The only rank is the first: no upgrade, and the other starter is refused.
	if _, err := m.Skills.Preview(heavyID); !errors.Is(err, skills.ErrMaxRank) {
		t.Errorf("upgrade preview: %v", err)
	}
	if _, err := m.Skills.Preview(palmID); !errors.Is(err, skills.ErrAlreadyLearnt) {
		t.Errorf("second starter preview: %v", err)
	}
	// Even a stale point cannot buy a second skill.
	w.Progress.SkillPoints = 1
	if err := m.spend(palmID); err == nil || w.Progress.Skill != sim.HeavyStrike || w.Progress.SkillPoints != 1 {
		t.Errorf("second purchase: %v, %+v", err, w.Progress)
	}
	// The bindings open for the learned skill only, with no sample entries.
	m.place().Selected = 1
	tap(m, Buttons{SettingsInput: settings.Input{Held: settings.X}})
	if m.Modal != nil {
		t.Error("X opened the bindings of an unlearned skill")
	}
	m.place().Selected = 0
	tap(m, Buttons{SettingsInput: settings.Input{Held: settings.X}})
	if m.Modal == nil || m.Modal.Kind != ModalBind || m.Modal.Skill != heavyID {
		t.Fatalf("X opened %+v, want the learned skill's bindings", m.Modal)
	}
	for i, id := range m.Skills.Slots {
		if id != "" {
			t.Errorf("slot %d holds the sample's %q", i, id)
		}
	}
}

// Restarting the expedition clears the learned skill from the tab.
func TestLiveSkillsFollowARestart(t *testing.T) {
	w, m := liveWorld(t)
	reachLevel1(w)
	openLiveSkills(t, m)
	learnFromTab(t, m, 1, true)
	closeMenu(m)
	for range sim.RestartHoldTicks {
		w.Step(sim.Command{Restart: true})
	}
	openLiveSkills(t, m)
	if m.Skills.Learned != "" || m.Skills.Points != 0 || w.Progress != (sim.Progress{}) {
		t.Errorf("after the restart: learned %q points %d progress %+v", m.Skills.Learned, m.Skills.Points, w.Progress)
	}
	wantTexts(t, m, "Lv. 0   Beginner")
}

// Practice rooms keep the sample skills, and the expedition's progress
// comes back when the player returns.
func TestPracticeRoomsKeepTheSampleSkills(t *testing.T) {
	w, m := liveWorld(t)
	room := w
	reachLevel1(w)
	practice := false
	m.UseExpedition(func() *sim.World {
		if practice {
			return nil
		}
		return room
	})
	openLiveSkills(t, m)
	learnFromTab(t, m, 1, true)
	closeMenu(m)
	practice = true
	openLiveSkills(t, m)
	if m.Live() || len(m.Skills.Jobs) != 6 || m.Skills.Points != 3 {
		t.Fatalf("practice shows live %v, %d jobs, %d points", m.Live(), len(m.Skills.Jobs), m.Skills.Points)
	}
	tap(m, Buttons{CycleList: true}) // F7 is the study's again
	if len(m.Skills.Jobs) != 2 {
		t.Errorf("F7 in study left %d jobs", len(m.Skills.Jobs))
	}
	closeMenu(m)
	practice = false
	openLiveSkills(t, m)
	if !m.Live() || m.Skills.Learned != palmID || w.Progress.Skill != sim.Sweep {
		t.Errorf("back on the expedition: live %v learned %q", m.Live(), m.Skills.Learned)
	}
}

// The preview animates, and restarts when the selected skill changes.
func TestLivePreviewAnimatesAndFollowsTheSelection(t *testing.T) {
	w, m := liveWorld(t)
	reachLevel1(w)
	openLiveSkills(t, m)
	id, a, _ := m.Preview()
	for range 10 {
		m.Step(Buttons{})
	}
	_, b, _ := m.Preview()
	if id != heavyID || b <= a {
		t.Errorf("preview %q at %d then %d", id, a, b)
	}
	tap(m, Buttons{Down: true})
	id, c, _ := m.Preview()
	if id != palmID || c >= b {
		t.Errorf("after Down: %q at %d", id, c)
	}
}

// Heavy Strike costs 8 MP and Palm Wave 6 MP once per swing when learned from
// the Skills tab; a held button never repeats, a fresh press after recovery
// does, a fall keeps the skill, and a restart clears it.
func TestLearnedFromTheTabSpendsItsMPOncePerFreshPress(t *testing.T) {
	for k, c := range []struct {
		skill sim.Skill
		cost  int
	}{{sim.HeavyStrike, 8}, {sim.Sweep, 6}} {
		t.Run(c.skill.String(), func(t *testing.T) {
			w, m := liveWorld(t)
			reachLevel1(w)
			openLiveSkills(t, m)
			learnFromTab(t, m, k, true)
			closeMenu(m)
			if got := w.SkillBody(c.skill).MPCost; got != c.cost {
				t.Fatalf("%v costs %d MP, want %d", c.skill, got, c.cost)
			}
			// The menu's close tick and the button state it hides are the
			// gate's business; the world sees fresh commands from here.
			w.Step(sim.Command{})
			max := w.Player.MP
			w.Step(sim.Command{Skill: true})
			if s := w.Player.Swing; !s.Active || s.Skill != c.skill || w.Player.MP != max-c.cost {
				t.Fatalf("first press: swing %+v, MP %d, want %v and %d", s, w.Player.MP, c.skill, max-c.cost)
			}
			for range 200 {
				w.Step(sim.Command{Skill: true}) // held through the recovery
				if w.Player.MP < max-c.cost {
					t.Fatalf("a held button spent again: MP %d", w.Player.MP)
				}
			}
			if !w.SkillReady() {
				w.Step(sim.Command{})
			}
			w.Step(sim.Command{})
			before := w.Player.MP
			w.Step(sim.Command{Skill: true})
			if s := w.Player.Swing; !s.Active || s.Tick > 1 || w.Player.MP > before-c.cost+1 {
				t.Errorf("fresh press: swing %+v, MP %d from %d", s, w.Player.MP, before)
			}
			w.Player.Y = w.Map.PixelH()*sim.Unit + w.Body.Height + 1
			w.Step(sim.Command{})
			if w.Progress.Skill != c.skill || w.Respawns != 1 {
				t.Errorf("after the fall: skill %v, respawns %d", w.Progress.Skill, w.Respawns)
			}
			for range sim.RestartHoldTicks {
				w.Step(sim.Command{Restart: true})
			}
			w.Step(sim.Command{})
			w.Step(sim.Command{Skill: true})
			if w.Progress.Skill != sim.NoSkill || w.Player.Swing.Active {
				t.Errorf("after the restart: skill %v, swing %+v", w.Progress.Skill, w.Player.Swing)
			}
		})
	}
}

// Card 298's capture, through scenarios/skill-sweep-spring.json: Sweep is
// learned through the HUD choice and shows in the tab; after a restart and a
// fresh level 1 the keyboard learns Heavy Strike from the tab.
func TestLiveSkillsScenario(t *testing.T) {
	replayLive = true
	defer func() { replayLive = false }()
	screen, s := replayScenario(t, "skill-sweep-spring")
	if screen != [2]int{640, 360} {
		t.Errorf("screen %v", screen)
	}
	if p := s["sweep-learned"].World.Progress; p.Skill != sim.Sweep || p.SkillPoints != 0 || p.AttributePoints != 5 {
		t.Fatalf("sweep-learned: %+v", p)
	}
	pl := s["skills-live-palm-learned"].Skills
	if pl == nil || pl.Skill != palmID || pl.Rank != 1 || pl.Points != 0 || pl.Jobs != 1 {
		t.Fatalf("skills-live-palm-learned: %+v", pl)
	}
	hc := s["skills-live-heavy-confirm"]
	if hc.Skills == nil || hc.Skills.Skill != heavyID || hc.Skills.Rank != 0 || hc.Skills.Points != 1 {
		t.Fatalf("skills-live-heavy-confirm: %+v", hc.Skills)
	}
	if d := hc.Menu.Modal; d == nil || d.Kind != ModalSpend || d.Selected != 1 {
		t.Errorf("skills-live-heavy-confirm: dialog %+v, want Confirm focused", d)
	}
	if p := hc.World.Progress; p.Level != 1 || p.Skill != sim.NoSkill || p.SkillPoints != 1 || p.AttributePoints != 5 {
		t.Errorf("skills-live-heavy-confirm: %+v, want a fresh level 1", p)
	}
	hl := s["skills-live-heavy-learned"]
	if hl.Skills == nil || hl.Skills.Rank != 1 || hl.Skills.Points != 0 || hl.Menu.Modal != nil {
		t.Fatalf("skills-live-heavy-learned: %+v", hl.Skills)
	}
	if p := hl.World.Progress; p.Skill != sim.HeavyStrike || p.SkillPoints != 0 || p.AttributePoints != 5 {
		t.Errorf("skills-live-heavy-learned: %+v", p)
	}
}
