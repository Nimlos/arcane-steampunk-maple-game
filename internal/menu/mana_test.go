package menu

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func TestPausedMenuStopsManaRecovery(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tu, m)
	w.Player.MP = 0
	r := NewRouter(New(Fixture()))
	tick := func(b Buttons) {
		if c, play := r.Route(sim.Command{}, b, true); play {
			w.Step(c)
		}
	}
	for range 5 {
		tick(Buttons{})
	}
	tick(Buttons{Toggle: true})
	if !r.Menu.Open {
		t.Fatal("menu did not open")
	}
	for range 60 {
		tick(Buttons{})
	}
	if w.Player.MP != 0 || w.Player.ManaTicks != 5 {
		t.Fatalf("paused: %d MP and %d ticks, want 0 and 5", w.Player.MP, w.Player.ManaTicks)
	}
}
