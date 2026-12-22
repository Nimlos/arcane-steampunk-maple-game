package menu

import (
	"arcanesteampunk/internal/sim"
	"testing"
)

func TestUpRequiresReleaseAfterMenuOrReconnect(t *testing.T) {
	r := NewRouter(New(Fixture()))
	up := sim.Command{Up: true}
	tick := func(c sim.Command, buttons Buttons, connected, play, travel bool) {
		t.Helper()
		got, ok := r.Route(c, buttons, connected)
		if ok != play || got.Up != travel {
			t.Fatalf("play=%v up=%v, want %v %v", ok, got.Up, play, travel)
		}
	}
	tick(up, Buttons{Toggle: true}, true, false, false)
	tick(up, Buttons{}, true, false, false)
	tick(up, Buttons{Toggle: true}, true, false, false)
	tick(up, Buttons{}, true, true, false)
	tick(sim.Command{}, Buttons{}, true, true, false)
	tick(up, Buttons{}, true, true, true)
	tick(up, Buttons{}, false, false, false)
	tick(up, Buttons{}, true, false, false)
	tick(sim.Command{}, Buttons{}, true, true, false)
	tick(up, Buttons{}, true, true, true)
}
