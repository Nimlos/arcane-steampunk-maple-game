package sim

import (
	"testing"

	"arcanesteampunk/internal/tuning"
)

func manaWorld(t *testing.T) *World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	return New(tu, expedition(t))
}

func wantMana(t *testing.T, w *World, mp, ticks int) {
	t.Helper()
	if w.Player.MP != mp || w.Player.ManaTicks != ticks {
		t.Fatalf("MP %d and %d ticks, want %d and %d", w.Player.MP, w.Player.ManaTicks, mp, ticks)
	}
}

func steps(w *World, c Command, n int) {
	for range n {
		w.Step(c)
	}
}

func TestDefaultManaLoadsIntoTheWorld(t *testing.T) {
	w := manaWorld(t)
	if mp, maximum := w.MP(); mp != 80 || maximum != 80 || w.Body.MPRecoveryTicks != 15 {
		t.Fatalf("MP %d of %d, recovery %d", mp, maximum, w.Body.MPRecoveryTicks)
	}
	if h, s := w.SkillBody(HeavyStrike).MPCost, w.SkillBody(Sweep).MPCost; h != 8 || s != 6 {
		t.Fatalf("costs %d and %d, want 8 and 6", h, s)
	}
}

func TestDepletedPlayerRecoversOnTick15(t *testing.T) {
	w := manaWorld(t)
	w.Player.MP = 0
	steps(w, Command{}, 14)
	wantMana(t, w, 0, 14)
	w.Step(Command{})
	wantMana(t, w, 1, 0)
	steps(w, Command{}, 15)
	wantMana(t, w, 2, 0)
}

func TestManaRecoveryCapsAtMaximum(t *testing.T) {
	w := manaWorld(t)
	steps(w, Command{}, 40)
	wantMana(t, w, 80, 0)
	w.Player.MP = 79
	steps(w, Command{}, 45)
	wantMana(t, w, 80, 0)
}

func TestRepositioningPreservesMana(t *testing.T) {
	for name, move := range map[string]func(*World){
		"respawn": (*World).spawn,
		"defeat":  (*World).defeat,
		"fall":    func(w *World) { w.Player.Y = (w.Map.PixelH()+100)*Unit + w.Body.Height; w.Player.Grounded = false },
	} {
		t.Run(name, func(t *testing.T) {
			w := manaWorld(t)
			w.Player.MP = 3
			steps(w, Command{}, 7)
			move(w)
			want := 7
			if name == "fall" {
				// The tick that finds the player below the map counts too.
				w.Step(Command{})
				want = 8
				if w.Respawns != 1 {
					t.Fatal("did not fall")
				}
			}
			wantMana(t, w, 3, want)
		})
	}
}

func TestRestartRefillsManaAndClearsTheCounter(t *testing.T) {
	w := manaWorld(t)
	w.Player.MP = 0
	steps(w, Command{Restart: true}, RestartHoldTicks)
	if !w.Restarted {
		t.Fatal("no restart")
	}
	wantMana(t, w, 80, 0)
}

func TestSkillChoiceStopsManaRecovery(t *testing.T) {
	w := manaWorld(t)
	w.Progress = Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: Level1SkillPoints}
	w.Player.MP = 0
	steps(w, Command{}, 5)
	w.Step(Command{Menu: true})
	if !w.Choice.Open {
		t.Fatal("choice did not open")
	}
	steps(w, Command{}, 60)
	wantMana(t, w, 0, 5)
	w.Step(Command{Cancel: true})
	wantMana(t, w, 0, 5)
	w.Step(Command{})
	wantMana(t, w, 0, 6)
}
