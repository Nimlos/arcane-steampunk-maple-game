package sim

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// shipped returns the shipped tuning and map.
func shipped(t *testing.T) (tuning.Tuning, *level.Map) {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	return tu, m
}

// trained returns the shipped expedition's player on the tick they reach
// level 1 by PROG-001's training.
func trained(t *testing.T) *World {
	t.Helper()
	tu, m := shipped(t)
	w, err := Train(tu, m)
	if err != nil {
		t.Fatalf("training failed: %v", err)
	}
	return w
}

// TestProg001UsesThePlayableXPAndSkillCode checks that PROG-001 runs the
// game's own Step: the training's last defeat is a basic-attack kill of a
// yard ordinary monster that earns XP and levels up on the same tick, as the
// game's XP code reports it, and the choice runs through Step's commands.
func TestProg001UsesThePlayableXPAndSkillCode(t *testing.T) {
	w := trained(t)
	if w.Killed < 0 || !w.LeveledUp || w.Earned <= 0 {
		t.Fatalf("the level-up tick shows killed %d, leveled %v, earned %d; want a kill that earned XP and leveled up", w.Killed, w.LeveledUp, w.Earned)
	}
	mo := w.Monsters[w.Killed]
	if mo.Kind() != level.KindOrdinary || mo.Marker.Area != TrainingArea {
		t.Errorf("the last defeat is a %s monster in the %s, want an ordinary one in the %s", mo.Kind(), mo.Marker.Area, TrainingArea)
	}
	if s := w.Player.Swing; s.Skill != NoSkill || !s.Killed {
		t.Errorf("the killing swing is %+v, want the basic attack's", s)
	}
}

// TestProg001Level0TrainingEarnsLevel1 checks that a fresh expedition starts
// at level 0 and that defeating the yard's ordinary monsters with the basic
// attack earns level 1 with its points, within the safety bound.
func TestProg001Level0TrainingEarnsLevel1(t *testing.T) {
	tu, m := shipped(t)
	if g := New(tu, m).Progress; g != fresh {
		t.Fatalf("a fresh expedition starts with %+v, want level 0", g)
	}
	w := trained(t)
	if w.Progress != level1(w) {
		t.Errorf("trained to %+v, want %+v", w.Progress, level1(w))
	}
}

// TestProg001EitherStartingSkillCanBeChosen checks that, from the trained
// level-1 state, CheckChoices finds both starting skills available, leaves
// the state as it was, and that the whole check passes on the shipped data.
func TestProg001EitherStartingSkillCanBeChosen(t *testing.T) {
	w := trained(t)
	before := w.Progress
	if errs := CheckChoices(w); errs != nil {
		t.Fatalf("choices failed: %v", errs)
	}
	if w.Progress != before || w.Choice.Open {
		t.Errorf("CheckChoices changed the state: %+v, open %v", w.Progress, w.Choice.Open)
	}
	tu, m := shipped(t)
	if errs := CheckProgression(tu, m); errs != nil {
		t.Errorf("PROG-001 fails on the shipped data: %v", errs)
	}
}

// TestProg001EachChoiceFromEquivalentLevel1States runs each choice on its
// own copy of the same level-1 state, as CheckChoices does, and checks each
// learns its skill, spends one skill point, keeps the attribute points, and
// swings the skill, while the other copy and the original stay unchanged.
func TestProg001EachChoiceFromEquivalentLevel1States(t *testing.T) {
	w := trained(t)
	start := w.Progress
	for k, sk := range Skills {
		c := w.clone()
		if c.Progress != start {
			t.Fatalf("the copy starts at %+v, want %+v", c.Progress, start)
		}
		if err := c.choose(k, sk); err != nil {
			t.Fatalf("%v: %v", sk, err)
		}
		want := start
		want.Skill, want.SkillPoints = sk, start.SkillPoints-1
		if c.Progress != want || c.Player.Swing.Skill != sk {
			t.Errorf("%v: ended with %+v swinging %v, want %+v swinging it", sk, c.Progress, c.Player.Swing.Skill, want)
		}
	}
	if w.Progress != start {
		t.Errorf("the original changed to %+v", w.Progress)
	}
}

// TestProg001IdentifiesUnavailableChoices checks that CheckChoices names
// every unavailable choice, and only those, with a reason.
func TestProg001IdentifiesUnavailableChoices(t *testing.T) {
	type want struct {
		sk     Skill
		reason string
	}
	cases := []struct {
		name   string
		setup  func(w *World)
		skills []Skill
		want   []want
	}{
		{"no skill point", func(w *World) { w.Progress.SkillPoints = 0 }, nil, []want{
			{HeavyStrike, "the menu press didn't open the skill choice at level 1 with 0 skill points: " + ErrNoSkillPoint.Error()},
			{Sweep, "the menu press didn't open the skill choice at level 1 with 0 skill points: " + ErrNoSkillPoint.Error()},
		}},
		{"level 0", func(w *World) { w.Progress = Progress{} }, nil, []want{
			{HeavyStrike, "the menu press didn't open the skill choice at level 0 with 0 skill points: " + ErrNotLevel1.Error()},
			{Sweep, "the menu press didn't open the skill choice at level 0 with 0 skill points: " + ErrNotLevel1.Error()},
		}},
		{"one choice unreachable", nil, []Skill{HeavyStrike, Sweep, Skill(9)}, []want{
			{Sweep, "a move right in the choice selects unknown skill, so Sweep can't be selected"},
			{Skill(9), "confirming unknown skill learned nothing (" + ErrUnknownSkill.Error() + ")"},
		}},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			if c.skills != nil {
				saved := Skills
				Skills = c.skills
				t.Cleanup(func() { Skills = saved })
			}
			w := trained(t)
			if c.setup != nil {
				c.setup(w)
			}
			errs := CheckChoices(w)
			if len(errs) != len(c.want) {
				t.Fatalf("errors %v, want %d", errs, len(c.want))
			}
			for i, e := range errs {
				if e.Cause != ChoiceUnavailable || e.Skill != c.want[i].sk || e.Reason != c.want[i].reason {
					t.Errorf("error %d is %v %v %q, want %v %q", i, e.Cause, e.Skill, e.Reason, c.want[i].sk, c.want[i].reason)
				}
			}
		})
	}
}

// TestProg001TrainingFailures checks the training's failures: no ordinary
// monster in the yard, a monster the basic attack can't defeat in time, and a
// threshold out of the safety bound's reach.
func TestProg001TrainingFailures(t *testing.T) {
	tu, m := shipped(t)

	noYard := *m
	noYard.Monsters = slices.Clone(m.Monsters)
	for i := range noYard.Monsters {
		if noYard.Monsters[i].Area == TrainingArea {
			noYard.Monsters[i].Kind = level.KindTough
		}
	}
	if _, err := Train(tu, &noYard); err == nil || err.Cause != NoTrainingMonster {
		t.Errorf("no yard ordinary monster: %v, want NoTrainingMonster", err)
	}

	tough := tu
	tough.Monsters.Ordinary.HP = 1 << 20
	// Hit and not defeated, the monster chases the player and its touches
	// defeat them first.
	if _, err := Train(tough, m); err == nil || err.Cause != NoTrainingDefeat || err.Marker.ID != 5 ||
		err.Tick <= 0 || !strings.Contains(err.Reason, "defeated the player before the basic attack defeated it") {
		t.Errorf("ordinary monster too tough: %+v, want NoTrainingDefeat at monster 5", err)
	}

	far := tu
	far.Progression.Level1XP = 1 << 20
	_, err := Train(far, m)
	if err == nil || err.Cause != NoLevel1 || err.Defeats != TrainingMaxDefeats ||
		err.Progress.Level != 0 || err.Progress.XP != TrainingMaxDefeats*tu.Monsters.Ordinary.XP {
		t.Errorf("threshold out of reach: %+v, want NoLevel1 after %d defeats", err, TrainingMaxDefeats)
	}
	if errs := CheckProgression(far, m); len(errs) != 1 || errs[0] != err && errs[0].Reason != err.Reason {
		t.Errorf("CheckProgression gives %v, want the training's failure alone", errs)
	}
}
