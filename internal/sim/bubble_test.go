package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

var bubbleTuning = MachinistTuning{Shield: 5, ShieldTicks: 120}

func TestBubbleOnlyOnFullKitPlateBlock(t *testing.T) {
	for _, test := range []struct {
		name         string
		full         bool
		distance     int
		charge, hits int
	}{
		{"starter", false, 6, 0, 0},
		{"empty guard", true, 60, 0, 0},
		{"rear", true, -6, 0, 1},
		{"frontal", true, 6, 5, 0},
	} {
		t.Run(test.name, func(t *testing.T) {
			w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
			w.Player.X = 250 * Unit
			k := Machinist{Full: test.full, Tuning: bubbleTuning}
			s := SnapTrial{Kit: &k}
			s.Step(w, Command{Skill: true})
			w.Monsters[0].X = w.Player.X + test.distance*Unit
			s.Step(w, Command{Guard: true})
			if k.Bubble.HP != test.charge || w.Hits != test.hits {
				t.Fatalf("unexpected bubble %+v after %d hits", k.Bubble, w.Hits)
			}
			if !s.Blocked {
				return
			}
			w.Monsters[1].X = w.Player.X + 8*Unit
			s.Step(w, Command{})
			if w.Player.HP != w.Body.MaxHP-10+test.charge || k.Bubble.Absorbed != test.charge || k.Bubble.HP != 0 || k.Bubble.Ticks != 0 {
				t.Fatalf("second hit left HP %d, bubble %+v", w.Player.HP, k.Bubble)
			}
			for w.Player.Protected > 1 {
				s.Step(w, Command{})
			}
			w.Monsters[1].X = w.Player.X + 8*Unit
			s.Step(w, Command{})
			if w.Player.HP != w.Body.MaxHP-20+test.charge || k.Bubble.Absorbed != 0 {
				t.Fatalf("spent bubble covered another hit, HP %d", w.Player.HP)
			}
		})
	}
}

func TestBubbleReplacementAndExpiry(t *testing.T) {
	var b Bubble
	b.block(bubbleTuning)
	if b.absorb(2) != 0 || b.HP != 3 || b.Absorbed != 2 {
		t.Fatalf("partial hit %+v", b)
	}
	b.tick()
	b.block(bubbleTuning)
	if b.HP != 5 || b.Ticks != 120 || b.Absorbed != 0 {
		t.Fatalf("replacement %+v", b)
	}
	for range 119 {
		b.tick()
	}
	if b.HP != 5 || b.Ticks != 1 {
		t.Fatalf("last protected tick %+v", b)
	}
	b.tick()
	if b.absorb(10) != 10 || b != (Bubble{}) {
		t.Fatalf("expired shield %+v", b)
	}
}

func TestBubbleIgnoresWheelCatch(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	k := Machinist{Full: true, Tuning: bubbleTuning, Wheel: Wheel{Shock: true}}
	k.defend(w, &SnapTrial{Kit: &k})
	if k.Bubble != (Bubble{}) {
		t.Fatal("wheel delivered a plate shield")
	}
}

// Use the same approach as Escape. A running throw at the start of the
// drill leaves time to guard before the right-hand shell reaches the player.
func TestBubbleMovingGuard(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary, level.KindOrdinary)
	w.Player.X = 264 * Unit
	w.Monsters[0].X, w.Monsters[1].X = 210*Unit, 318*Unit
	k := Machinist{Full: true, Tuning: bubbleTuning}
	s := SnapTrial{Kit: &k}
	for tick := 1; tick <= 12; tick++ {
		s.Step(w, Command{Skill: tick == 1, Move: 1, Guard: tick == 8})
		if s.Blocked != (tick == 12) || w.Hits != 0 {
			t.Fatalf("tick %d, block %v, hits %d", tick, s.Blocked, w.Hits)
		}
	}
	if k.Bubble.HP != 5 || k.Bubble.Ticks != 120 {
		t.Fatalf("missing bubble on contact %+v", k.Bubble)
	}
	for range 10 {
		s.Step(w, Command{})
	}
	if w.Player.HP != w.Body.MaxHP-5 || k.Bubble.Absorbed != 5 {
		t.Fatalf("follow-up left HP %d with bubble %+v", w.Player.HP, k.Bubble)
	}
}

func TestDefenceAppliesBeforeBubble(t *testing.T) {
	w := yardWorld(t, level.KindOrdinary)
	w.SetGear(Gear{Defence: 3}, Gear{})
	w.Monsters[0].X = w.Player.X
	b := Bubble{HP: 5, Ticks: 120}
	before := w.Player.HP
	w.contactWithShield(&b)
	if got, want := before-w.Player.HP, w.Touch(w.Monsters[0].Body.ContactDamage)-5; got != want || got != 2 || b.Absorbed != 5 || w.Hits != 1 || w.Player.Protected == 0 {
		t.Fatalf("defended contact cost %d HP, want %d after Bubble Glass %+v", got, want, b)
	}
}
