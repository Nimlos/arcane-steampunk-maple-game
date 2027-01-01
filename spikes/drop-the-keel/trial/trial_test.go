package trial

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/sim"
)

func setup(t *testing.T, mode Mode) *Trial {
	t.Helper()
	r, err := New()
	if err != nil {
		t.Fatal(err)
	}
	r.Reset(mode)
	return r
}

// All demonstrations play back through Step. Keep both versions usable
// without borrowing the passives or the ultimate in the opening kit.
func TestDemonstrations(t *testing.T) {
	for _, opening := range []bool{false, true} {
		for i, mode := range []Mode{Catch, Flank, Wall, Banks, Hunt, Flank} {
			late := i == 5
			r := setup(t, mode)
			r.Kit.Opening, r.Late = opening, late
			r.Reset(mode)
			for i := 0; i < r.DemoTicks(); i++ {
				in := r.Demo()
				r.Step(in)
				if r.Kit.Events.Denied != 0 || r.Stats.Damage != 0 || r.Stats.Defeats != 0 {
					t.Fatalf("%s opening=%t tick %d: %+v, %+v", mode.Name(), opening, i+1, r.Kit.Events, r.Stats)
				}
			}
			s := r.Stats
			if mode <= Wall && (s.Catches != 1 || opening && s.Refunds != 0 || !opening && s.Refunds != 2) {
				t.Fatalf("opening=%t wrong guard or refund in %s: %+v", opening, mode.Name(), s)
			}
			switch mode {
			case Catch:
				if s.Doubles != 1 || s.Kills != 1 {
					t.Fatalf("first return: %+v", s)
				}
			case Flank:
				if late {
					if s.Doubles != 1 || r.World.Monsters[1].HP != 15 {
						t.Fatalf("late arrival: %+v", s)
					}
					break
				}
				if opening && s.Waves != 0 || !opening && (s.Waves != 1 || s.Kills != 1) {
					t.Fatalf("flank: %+v", s)
				}
			case Wall:
				if s.Blocks != 3 || r.Kit.Slab != 0 {
					t.Fatalf("ward: %+v", s)
				}
			case Banks:
				p := r.World.Player
				if !p.Grounded || p.Feet().Y != r.Map.Shelves[0][2] || s.Kills != 1 || r.World.Monsters[0].Removed {
					t.Fatalf("bank: %+v, feet %v", s, p.Feet())
				}
			case Hunt:
				if s.Kills != 3 || (s.Turns == 1) == opening {
					t.Fatalf("hunt: %+v", s)
				}
			}
		}
	}
}

// A prompt drawn on a given tick must describe the next possible input,
// including the first and last catch frames. A missed tap keeps no weight.
func TestCatchCueMatchesButtons(t *testing.T) {
	for tap := 85; tap <= 108; tap++ {
		r := setup(t, Catch)
		shown := false
		for i := 1; i <= 108; i++ {
			if i == tap {
				shown = r.GuardCue(0)
			}
			r.Step(sim.VanguardInput{Guard: i == tap})
		}
		if shown != (r.Stats.Catches == 1) || shown != (r.World.Hits == 0) || shown != (tap >= 93 && tap <= 106) {
			t.Fatalf("tap %d cue %t, %+v", tap, shown, r.Stats)
		}
	}
}

func TestGuardPromptRespectsPlayerState(t *testing.T) {
	for _, action := range []sim.VanguardInput{
		{Guard: true}, {Move: -1}, {Skill: sim.KeelCut}, {Jump: true}, {Skill: sim.Breakwater},
	} {
		r := setup(t, Catch)
		press := 92
		if action.Jump {
			press = 86
		}
		for i := 1; i <= 98; i++ {
			in := sim.VanguardInput{}
			if i == press {
				in = action
			}
			r.Step(in)
		}
		if !r.Claws[0].Catchable() || r.GuardCue(0) {
			t.Fatalf("invalid button prompt after %+v", action)
		}
	}
}

func TestFlankDecision(t *testing.T) {
	// Same facing, press and timing. Change only the rear starting distance.
	// End before the follow-up so the cost of the first choice is visible.
	for _, late := range []bool{false, true} {
		for _, a := range []sim.VanguardMove{sim.KeelCut, sim.Deadweight, 0} {
			r := setup(t, Flank)
			r.Late = late
			r.Reset(Flank)
			for i := 1; i <= 140; i++ {
				in := sim.VanguardInput{Guard: i == 80}
				if a == 0 {
					in = sim.VanguardInput{Attack: true}
				} else if i == 102 {
					in.Down, in.Skill = true, a
				}
				r.Step(in)
			}
			w, s := r.World, r.Stats
			t.Logf("late %t move %d hp %d mp %d front %d rear %d", late, a, w.Player.HP, w.Player.MP, w.Monsters[0].HP, w.Monsters[1].HP)
			if a == 0 {
				if s.Catches != 0 || s.Damage == 0 && !late || w.Monsters[0].HP >= 80 {
					t.Fatalf("free attack: %+v", s)
				}
				continue
			}
			if s.Catches != 1 || s.Denials != 0 || s.Defeats != 0 || (s.Damage == 10) != (!late && a == sim.KeelCut) {
				t.Fatalf("late %t move %d: %+v", late, a, s)
			}
			if a == sim.KeelCut && (w.Player.MP != 52 || w.Monsters[0].HP != 50 || s.Doubles != 1 || w.Monsters[1].HP != 30) {
				t.Fatal("double cut changed price or victim")
			}
			if a == sim.Deadweight && (w.Player.MP != 42 || w.Monsters[0].HP != 54 || (s.Waves == 1) == late || (w.Monsters[1].HP == 4) == late) {
				t.Fatal("slam changed price or failed to respect distance")
			}
		}
	}
}

func TestRetryAndDefeatLeaveReedbankAlone(t *testing.T) {
	r := setup(t, Wall)
	r.Kit.Opening, r.Late = true, true
	level := r.Map.Level
	before := *level
	before.Monsters = append(before.Monsters[:0:0], level.Monsters...)
	before.Areas = append(before.Areas[:0:0], level.Areas...)
	for range 2000 {
		r.Step(sim.VanguardInput{})
		if r.Stats.Defeats != 0 {
			break
		}
	}
	if r.Stats.Defeats != 1 || r.Stats.Damage != 100 || r.Tick != 0 || r.World.Player.HP != 100 || r.Kit.Weight != 0 || r.World.Hits != 0 {
		t.Fatalf("defeat: %+v, tick %d", r.Stats, r.Tick)
	}
	for m := range Modes {
		r.Reset(m)
		if r.World.Map == level || r.Stats != (Tally{}) || !r.Kit.Opening || !r.Late || !reflect.DeepEqual(before, *level) {
			t.Fatalf("retry in %s changed shared map, settings or tally", m.Name())
		}
	}
}
