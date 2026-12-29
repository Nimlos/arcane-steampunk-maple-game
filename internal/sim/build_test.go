package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

var loanRing = Gear{Attack: 2, Defence: 1}

func levelOne(w *World) {
	w.Progress = Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: Level1SkillPoints, AttributePoints: Level1AttributePoints}
}

func buildWorld(t *testing.T, kind string) *World {
	t.Helper()
	m := duelMap(t, []level.Monster{{Kind: kind, At: level.Point{X: 300}}})
	w := New(defaultTuning(t), m)
	w.standBeside(0, 1)
	return w
}

func TestAttributePointsStartAtZeroAndComeOnceAtLevelOne(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	if w.Progress.Level != 0 || w.Progress.AttributePoints != 0 {
		t.Fatalf("level 0 has %+v", w.Progress)
	}
	if err := w.SpendAttributes(Allocation{Strength: 1}); err != ErrOverspend {
		t.Fatalf("level 0 spend: %v, want ErrOverspend", err)
	}
	w.earn(w.Progression.Level1XP)
	w.earn(w.Progression.Level1XP)
	if w.Progress.AttributePoints != 5 || w.Progress.SkillPoints != 1 {
		t.Fatalf("level 1 gave %+v, want 5 attribute points and 1 skill point once", w.Progress)
	}
}

func TestSpendCommitsOnceRejectsOverspendAndKeepsTheSkillPoint(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	levelOne(w)
	for _, bad := range []Allocation{{Strength: 6}, {Strength: 3, Vitality: 3}, {Strength: -1, Vitality: 2}} {
		if err := w.SpendAttributes(bad); err != ErrOverspend {
			t.Errorf("spend %v: %v, want ErrOverspend", bad, err)
		}
	}
	if w.Build.Alloc != (Allocation{}) || w.Progress.AttributePoints != 5 {
		t.Fatalf("a rejected spend changed %+v %+v", w.Build, w.Progress)
	}
	if err := w.SpendAttributes(Allocation{Strength: 2, Dexterity: 1, Intelligence: 1, Luck: 1}); err != nil {
		t.Fatal(err)
	}
	if w.Build.Alloc != (Allocation{Strength: 2, Dexterity: 1, Intelligence: 1, Luck: 1}) || w.Progress.AttributePoints != 0 || w.Progress.SkillPoints != 1 {
		t.Fatalf("after spend %+v %+v", w.Build, w.Progress)
	}
	if err := w.SpendAttributes(Allocation{Vitality: 1}); err != ErrOverspend || w.Build.Alloc[Vitality] != 0 {
		t.Fatalf("a second spend: %v %+v", err, w.Build)
	}
}

func TestStrengthAddsOneDamagePerPointToEveryAttack(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	levelOne(w)
	before := [3]int{w.SkillBody(NoSkill).Damage, w.SkillBody(HeavyStrike).Damage, w.SkillBody(Sweep).Damage}
	_ = w.SpendAttributes(Allocation{Strength: 3})
	for i, s := range []Skill{NoSkill, HeavyStrike, Sweep} {
		if got := w.SkillBody(s).Damage; got != before[i]+3 {
			t.Errorf("%v damage %d, want %d", s, got, before[i]+3)
		}
	}
	if w.SkillBody(HeavyStrike).MPCost != w.Skills.HeavyStrike.MPCost || w.SkillBody(Sweep).MPCost != w.Skills.Sweep.MPCost {
		t.Error("Strength changed a skill cost")
	}
}

func TestVitalityRaisesMaximumHPAndLeavesCurrentHP(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	levelOne(w)
	w.Player.HP = 60
	_ = w.SpendAttributes(Allocation{Vitality: 2})
	if cur, max := w.HP(); cur != 60 || max != 110 {
		t.Fatalf("HP %d/%d, want 60/110", cur, max)
	}
	w.Player.HP = 110
	w.Build.Alloc[Vitality] = 0
	w.clampHP()
	if cur, max := w.HP(); cur != 100 || max != 100 {
		t.Fatalf("HP %d/%d after the cap fell, want 100/100", cur, max)
	}
}

func TestLoanRingWithTwoStrengthAndThreeVitality(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	levelOne(w)
	hit0, hp0 := w.SkillBody(NoSkill).Damage, w.MaxHP()
	touch0 := w.Touch(w.Monsters[0].Body.ContactDamage)
	_ = w.SpendAttributes(Allocation{Strength: 2, Vitality: 3})
	w.SetGear(loanRing, Gear{})
	if got := w.SkillBody(NoSkill).Damage - hit0; got != 4 {
		t.Errorf("hit damage +%d, want +4", got)
	}
	if got := w.MaxHP() - hp0; got != 15 {
		t.Errorf("maximum HP +%d, want +15", got)
	}
	if got := touch0 - w.Touch(w.Monsters[0].Body.ContactDamage); got != 1 {
		t.Errorf("contact damage %d lower, want 1", got)
	}
	// Equipment applies once: the preview and the combat number agree.
	e := Calculate(Base{MaxHP: w.Body.MaxHP, AttackDamage: w.Attack.Damage, ReferenceGear: Gear{}}, w.Build.Alloc, w.Build.Worn)
	if e.AttackDamage != w.SkillBody(NoSkill).Damage || e.MaxHP != w.MaxHP() {
		t.Errorf("preview %+v differs from combat %d/%d", e, w.SkillBody(NoSkill).Damage, w.MaxHP())
	}
	// Removing the ring restores the numbers.
	w.SetGear(Gear{}, Gear{})
	if got := w.SkillBody(NoSkill).Damage - hit0; got != 2 || w.Touch(w.Monsters[0].Body.ContactDamage) != touch0 {
		t.Errorf("ring removal left +%d damage", got)
	}
}

func TestEquipmentFloorsDamageAtOne(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	w.SetGear(Gear{Attack: -500, Defence: 500}, Gear{})
	if w.SkillBody(NoSkill).Damage != 1 || w.Touch(10) != 1 {
		t.Fatalf("floors: hit %d touch %d, want 1 and 1", w.SkillBody(NoSkill).Damage, w.Touch(10))
	}
}

func TestRealCombatUsesTheBuild(t *testing.T) {
	for _, kind := range []string{level.KindOrdinary, level.KindTough} {
		w := buildWorld(t, kind)
		levelOne(w)
		_ = w.SpendAttributes(Allocation{Strength: 2, Vitality: 3})
		w.SetGear(loanRing, Gear{})
		m := &w.Monsters[0]
		touch := w.Touch(m.Body.ContactDamage)
		// A swing that connects takes exactly the build's damage.
		hp, want := m.HP, w.SkillBody(NoSkill).Damage
		for i := 0; i < 20 && m.HP == hp; i++ {
			w.Step(Command{Attack: true})
		}
		if hp-m.HP != want {
			t.Errorf("%s: swing took %d, want %d", kind, hp-m.HP, want)
		}
		// A contact hit costs the build's contact damage from the larger cap.
		w = buildWorld(t, kind)
		levelOne(w)
		_ = w.SpendAttributes(Allocation{Strength: 2, Vitality: 3})
		w.SetGear(loanRing, Gear{})
		w.Player.HP = 90
		for i := 0; i < 60 && w.Hits == 0; i++ {
			w.Step(Command{Move: 1})
		}
		if w.Hits == 0 || w.Player.HP != 90-touch {
			t.Errorf("%s: hits %d HP %d, want one hit costing %d", kind, w.Hits, w.Player.HP, touch)
		}
	}
}

func TestBuildSurvivesTravelFallAndDefeatButNotRestart(t *testing.T) {
	w := buildWorld(t, level.KindOrdinary)
	levelOne(w)
	_ = w.SpendAttributes(Allocation{Strength: 1, Vitality: 4})
	w.SetGear(loanRing, Gear{})
	w.Player.HP = 50
	next := New(w.Tuning(), w.Map)
	next.Arrive(w, 10, 100, Command{})
	if next.Build != w.Build || next.Progress != w.Progress || next.Player.HP != 50 || next.MaxHP() != 120 {
		t.Errorf("travel: %+v HP %d", next.Build, next.Player.HP)
	}
	w.Player.HP = 1
	w.defeat()
	if w.Player.HP != 120 || w.Build.Alloc[Vitality] != 4 {
		t.Errorf("defeat: HP %d build %+v, want 120 and the build kept", w.Player.HP, w.Build)
	}
	w.Respawns++
	w.spawn()
	if w.Build.Alloc[Strength] != 1 {
		t.Error("a fall dropped the build")
	}
	w.restart(Command{})
	if w.Build != (Build{}) || w.MaxHP() != 100 || w.Progress.AttributePoints != 0 {
		t.Errorf("restart kept %+v", w.Build)
	}
}
