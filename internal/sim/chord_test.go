package sim

import (
	"errors"
	"testing"
)

// chordWorld is a level-1 world with sk learned, bound to slot, and full MP.
func chordWorld(t *testing.T, sk Skill, slot int) *World {
	t.Helper()
	w := level1World(t)
	learn(t, w, sk)
	if slot >= 0 {
		if err := w.Bind(sk, slot); err != nil {
			t.Fatal(err)
		}
	}
	w.Player.MP = w.Body.MaxMP
	return w
}

func chordCmd(slot int) Command {
	m, f := slot/3, Face(slot%3+1)
	return Command{ZL: m != 1, ZR: m != 0, Face: f}
}

// tapChord holds the modifiers for a tick, then the face, then lets go.
func tapChord(w *World, c Command) {
	m := c
	m.Face = FaceNone
	w.Step(m)
	w.Step(c)
	w.Step(Command{})
}

func idle(w *World) {
	for w.Player.Swing.Active {
		w.Step(Command{})
	}
}

func TestChordSlotNamesAndOrder(t *testing.T) {
	want := []string{"ZL + X", "ZL + Y", "ZL + A", "ZR + X", "ZR + Y", "ZR + A", "ZL + ZR + X", "ZL + ZR + Y", "ZL + ZR + A"}
	for i, n := range want {
		c := chordCmd(i)
		if got := ChordSlot(c.ZL, c.ZR, c.Face); got != i || ChordName(i) != n {
			t.Errorf("slot %d: %d %q, want %q", i, got, ChordName(i), n)
		}
	}
	for _, c := range []Command{{ZL: true}, {Face: FaceTop}, {ZL: true, Face: Face(9)}, {}} {
		if ChordSlot(c.ZL, c.ZR, c.Face) != -1 {
			t.Errorf("%+v names a slot", c)
		}
	}
}

func TestBindRejectsUnlearnedAndInvalidChoices(t *testing.T) {
	w := level1World(t)
	if err := w.Bind(HeavyStrike, 0); !errors.Is(err, ErrNotBindable) {
		t.Errorf("unlearned: %v", err)
	}
	learn(t, w, Sweep)
	for _, c := range []struct {
		sk   Skill
		slot int
		err  error
	}{{HeavyStrike, 0, ErrNotBindable}, {NoSkill, 0, ErrNotBindable}, {Skill(7), 0, ErrNotBindable}, {Sweep, -1, ErrBadSlot}, {Sweep, ChordSlots, ErrBadSlot}} {
		if err := w.Bind(c.sk, c.slot); !errors.Is(err, c.err) || w.Progress.Chord != 0 {
			t.Errorf("%+v: %v chord %d", c, err, w.Progress.Chord)
		}
	}
	if err := w.Bind(Sweep, 4); err != nil || w.ChordSkillSlot() != 4 {
		t.Fatalf("bind: %v slot %d", err, w.ChordSkillSlot())
	}
	if err := w.Bind(Sweep, 2); err != nil || w.ChordSkillSlot() != 2 {
		t.Fatalf("reassign: %v slot %d", err, w.ChordSkillSlot())
	}
}

func TestBindIsLockedDuringSwingHitRecoveryAndPursuit(t *testing.T) {
	w := chordWorld(t, HeavyStrike, -1)
	w.Step(Command{Attack: true})
	if err := w.Bind(HeavyStrike, 1); !errors.Is(err, ErrBindSwing) || w.Progress.Chord != 0 {
		t.Errorf("swing: %v", err)
	}
	idle(w)
	w.Player.Protected = 5
	if err := w.Bind(HeavyStrike, 1); !errors.Is(err, ErrBindHit) {
		t.Errorf("hit recovery: %v", err)
	}
	w.Player.Protected = 0
	id := stillMonster(t, w, "ordinary")
	w.Monsters[id].Chasing = true
	if err := w.Bind(HeavyStrike, 1); !errors.Is(err, ErrBindPursued) {
		t.Errorf("pursuit: %v", err)
	}
	w.Monsters[id].Removed = true
	if err := w.Bind(HeavyStrike, 1); err != nil {
		t.Errorf("a removed pursuer still locks: %v", err)
	}
}

func TestOnlyTheBoundChordUsesTheSkillOnce(t *testing.T) {
	for _, sk := range Skills {
		for bound := range ChordSlots {
			for press := range ChordSlots {
				w := chordWorld(t, sk, bound)
				cost := w.SkillBody(sk).MPCost
				tapChord(w, chordCmd(press))
				used := w.Player.Swing.Active && w.Player.Swing.Skill == sk
				if used != (press == bound) {
					t.Fatalf("%v bound %d pressed %d: used %v", sk, bound, press, used)
				}
				if press == bound && w.Player.MP != w.Body.MaxMP-cost {
					t.Errorf("%v slot %d: MP %d, want one charge of %d", sk, bound, w.Player.MP, cost)
				}
				if press != bound && (w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP) {
					t.Errorf("%v bound %d pressed %d: swing %+v MP %d, want nothing", sk, bound, press, w.Player.Swing, w.Player.MP)
				}
			}
		}
	}
}

func TestChordHeldChargesOnceAndNeedsAFreshPress(t *testing.T) {
	w := chordWorld(t, Sweep, 6)
	cost := w.SkillBody(Sweep).MPCost
	c := chordCmd(6)
	m := c
	m.Face = FaceNone
	w.Step(m)
	for range 200 {
		w.Step(c)
	}
	spent := w.Body.MaxMP - cost
	if w.Player.MP < spent || w.Player.MP > spent+200/w.Body.MPRecoveryTicks+1 {
		t.Fatalf("a held chord spent more than once: MP %d, one charge leaves %d", w.Player.MP, spent)
	}
	w.Step(Command{})
	w.Player.MP = w.Body.MaxMP
	idle(w)
	w.Step(m)
	w.Step(c)
	if !w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP-cost {
		t.Fatalf("a fresh press: swing %+v MP %d", w.Player.Swing, w.Player.MP)
	}
}

func TestChordNeedsStableModifiersAndNoFaceBefore(t *testing.T) {
	for name, steps := range map[string][]Command{
		"modifier arrives with the face": {{}, {ZL: true, Face: FaceTop}},
		"face before modifier":           {{Face: FaceTop}, {ZL: true, Face: FaceTop}},
		"modifier changes under face":    {{ZL: true}, {ZL: true, ZR: true, Face: FaceTop}},
		"another face held":              {{ZL: true, Face: FaceLeft}, {ZL: true, Face: FaceTop}},
	} {
		w := chordWorld(t, Sweep, 0)
		for _, c := range steps {
			w.Step(c)
		}
		if w.Player.Swing.Active {
			t.Errorf("%s: the skill started", name)
		}
	}
}

func TestChordNeverSwingsTheBasicAttackWithoutMP(t *testing.T) {
	w := chordWorld(t, HeavyStrike, 0)
	w.Player.MP = w.SkillBody(HeavyStrike).MPCost - 1
	before := w.Player.MP
	tapChord(w, chordCmd(0))
	if w.Player.Swing.Active || w.Player.MP != before {
		t.Fatalf("insufficient MP: swing %+v MP %d", w.Player.Swing, w.Player.MP)
	}
}

func TestChordKeepsTheOldShortcutsAndUnmodifiedActions(t *testing.T) {
	w := chordWorld(t, Sweep, 0)
	cost := w.SkillBody(Sweep).MPCost
	w.Step(Command{Skill: true})
	if !w.Player.Swing.Active || w.Player.MP != w.Body.MaxMP-cost {
		t.Fatalf("keyboard L or the top face: %+v MP %d", w.Player.Swing, w.Player.MP)
	}
	idle(w)
	w.Step(Command{})
	w.Player.MP = w.Body.MaxMP
	w.Step(Command{Attack: true})
	if w.Player.Swing.Skill != NoSkill || w.Player.MP != w.Body.MaxMP {
		t.Fatalf("basic attack: %+v MP %d", w.Player.Swing, w.Player.MP)
	}
}

func TestBindingSurvivesAFallAndClearsOnRestart(t *testing.T) {
	w := chordWorld(t, HeavyStrike, 5)
	w.Player.Y = 100000
	for range 600 {
		w.Step(Command{})
	}
	if w.Player.Y >= 100000 {
		t.Fatal("the player did not respawn")
	}
	if w.Progress.Chord != 6 || w.Progress.Skill != HeavyStrike {
		t.Fatalf("after a fall: %+v", w.Progress)
	}
	for range RestartHoldTicks {
		w.Step(Command{Restart: true})
	}
	if w.Progress.Chord != 0 || w.Progress.Skill != NoSkill || w.ChordSkillSlot() != -1 {
		t.Fatalf("after a restart: %+v", w.Progress)
	}
}
