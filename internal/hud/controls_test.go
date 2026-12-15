package hud

import "testing"

// TestControlsScenarioWalksAndJumps replays scenarios/controls-walk-jump.json,
// which holds card 25's walk and jump checks in one run: the arrow keys and
// the left stick each walk right and then left, and gamepad A and Space each
// jump from the ground to a peak and land again.
func TestControlsScenarioWalksAndJumps(t *testing.T) {
	sc, shots := replay(t, "controls-walk-jump")
	if sc.Screen != [2]int{640, 360} {
		t.Errorf("screen %v, want 640x360", sc.Screen)
	}
	x := func(name string) int { return shots[name].World.Player.X }
	if s := shots["start"]; !s.World.Player.Grounded {
		t.Error("start: the player is not on the ground")
	}
	for _, walk := range [][3]string{
		{"start", "arrows-right", "arrows-left"},
		{"arrows-left", "stick-right", "stick-left"},
	} {
		from, right, left := walk[0], walk[1], walk[2]
		if x(right) <= x(from) {
			t.Errorf("%s: x %d, want right of %s at %d", right, Pixels(x(right)), from, Pixels(x(from)))
		}
		if x(left) >= x(right) {
			t.Errorf("%s: x %d, want left of %s at %d", left, Pixels(x(left)), right, Pixels(x(right)))
		}
	}
	ground := shots["pad-on-ground"].World.Player
	if !ground.Grounded {
		t.Fatal("pad-on-ground: the player is not on the ground")
	}
	for _, j := range []string{"pad", "space"} {
		peak := shots[j+"-jump-peak"].World
		if p := peak.Player; p.Grounded || abs(p.VY) > peak.Body.Gravity || p.Y >= ground.Y {
			t.Errorf("%s-jump-peak: grounded %v, speed %d, y %d; want the top of a jump above y %d", j, p.Grounded, p.VY, Pixels(p.Y), Pixels(ground.Y))
		}
		if l := shots[j+"-landed"].World.Player; !l.Grounded || l.Y != ground.Y {
			t.Errorf("%s-landed: grounded %v at y %d, want back on the ground at y %d", j, l.Grounded, Pixels(l.Y), Pixels(ground.Y))
		}
	}
	if a, b := shots["pad-jump-peak"].World.Player.Y, shots["space-jump-peak"].World.Player.Y; a != b {
		t.Errorf("the gamepad A jump peaks at y %d and the Space jump at y %d, want the same", Pixels(a), Pixels(b))
	}
}
