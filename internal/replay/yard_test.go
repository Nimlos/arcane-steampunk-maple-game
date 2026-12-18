package replay

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// yardTraining is the scenario that trains a level-0 player to level 1 in
// the yard. #12's check can replay it with Load and sim.World.Step.
const yardTraining = "scenarios/yard-training.json"

// TestYardTrainingReachesLevel1 replays scenarios/yard-training.json on the
// shipped map with the shipped tuning: the player defeats the yard's ordinary
// monsters with the basic attack alone and reaches level 1 on the tick the
// "level-1" snapshot follows, without hitting the tough monster, without the
// debug removal, and without leaving the yard.
func TestYardTrainingReachesLevel1(t *testing.T) {
	s, err := Load(root, yardTraining)
	if err != nil {
		t.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	yard, ok := m.Area("yard")
	if !ok {
		t.Fatal("the map has no yard")
	}
	w := sim.New(tu, m)
	at := map[int]sim.Progress{0: w.Progress}
	levelTick := 0
	// The scenario goes on after "after-level-1" with the traveller view's
	// Heavy Strike and jump anticipation snapshots (card 226). The training
	// ends there.
	training := s.Commands[:s.Snapshots["after-level-1"]]
	for tick, c := range training {
		if c.RemoveNearest {
			t.Fatalf("tick %d uses the debug removal", tick+1)
		}
		w.Step(c)
		at[tick+1] = w.Progress
		if !yard.Rect.Contains(w.Player.Feet()) {
			t.Fatalf("tick %d: the player's feet left the yard", tick+1)
		}
		if sw := w.Player.Swing; sw.Hit && w.Monsters[sw.Target].Kind() != level.KindOrdinary {
			t.Fatalf("tick %d: the swing hit a %s monster", tick+1, w.Monsters[sw.Target].Kind())
		}
		if k := w.Killed; k >= 0 {
			if mo := w.Monsters[k]; mo.Kind() != level.KindOrdinary || mo.Marker.Area != "yard" {
				t.Fatalf("tick %d: defeated a %s monster in the %s", tick+1, mo.Kind(), mo.Marker.Area)
			}
		}
		if w.LeveledUp {
			if levelTick != 0 {
				t.Fatalf("tick %d: leveled up again", tick+1)
			}
			levelTick = tick + 1
		}
	}
	if w.Defeats != 0 || w.Respawns != 0 {
		t.Errorf("the player was defeated %d times and fell %d times, want neither", w.Defeats, w.Respawns)
	}
	for i := range w.Monsters {
		if mo := &w.Monsters[i]; mo.Kind() == level.KindTough && mo.HP != mo.Body.MaxHP {
			t.Errorf("the tough monster has %d of %d HP, want untouched", mo.HP, mo.Body.MaxHP)
		}
	}
	level1 := sim.Progress{Level: 1, XP: tu.Progression.Level1XP, SkillPoints: sim.Level1SkillPoints, AttributePoints: sim.Level1AttributePoints}
	if w.Progress != level1 || w.Kills != tu.Progression.Level1XP/tu.Monsters.Ordinary.XP {
		t.Errorf("finished with %+v after %d kills, want %+v", w.Progress, w.Kills, level1)
	}
	// The snapshots show the progress the scenario names them for.
	ord := tu.Monsters.Ordinary.XP
	for name, want := range map[string]sim.Progress{
		"start-level-0":  {},
		"first-defeat":   {XP: ord},
		"second-defeat":  {XP: 2 * ord},
		"before-level-1": {XP: 2 * ord},
		"level-1":        level1,
		"after-level-1":  level1,
	} {
		n, ok := s.Snapshots[name]
		if !ok {
			t.Errorf("no snapshot %q", name)
			continue
		}
		if at[n] != want {
			t.Errorf("snapshot %q after %d ticks shows %+v, want %+v", name, n, at[n], want)
		}
	}
	if levelTick != s.Snapshots["level-1"] {
		t.Errorf("reached level 1 on tick %d, want %d, the level-1 snapshot's", levelTick, s.Snapshots["level-1"])
	}
}
