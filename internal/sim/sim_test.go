package sim

import "testing"

// Scenario timing: a jump peaks on jumpPeakTick, counted from the tick that
// starts it, and lands on jumpLandTick. scenarios/ use these ticks.
const (
	jumpPeakTick = 20
	jumpLandTick = 41
)

// jump holds the jump button for hold ticks from a standing start and returns
// the peak height, the tick it is first reached, and the tick of landing.
func jump(t *testing.T, w *World, hold, move int) (peak, peakTick, landTick int) {
	t.Helper()
	if !w.Player.Grounded {
		t.Fatal("the player must start on the ground")
	}
	for tick := 1; tick <= 300; tick++ {
		w.Step(Command{Move: move, Jump: tick <= hold})
		if h := GroundY - w.Player.Y; h > peak {
			peak, peakTick = h, tick
		}
		if w.Player.Grounded {
			if tick == 1 {
				t.Fatal("the jump did not leave the ground")
			}
			return peak, peakTick, tick
		}
	}
	t.Fatal("the player never landed")
	return
}

func TestTappedAndHeldJumpsMatch(t *testing.T) {
	for _, move := range []int{-1, 0, 1} {
		tapPeak, tapPeakTick, tapLand := jump(t, New(), 1, move)
		for _, hold := range []int{2, 10, jumpPeakTick, 30, 300} {
			peak, peakTick, land := jump(t, New(), hold, move)
			if peak != tapPeak || peakTick != tapPeakTick || land != tapLand {
				t.Errorf("move %d: holding %d ticks gives peak %d at tick %d, landing at %d; a tap gives %d, %d, %d",
					move, hold, peak, peakTick, land, tapPeak, tapPeakTick, tapLand)
			}
		}
	}
}

func TestJumpTiming(t *testing.T) {
	_, peakTick, landTick := jump(t, New(), 1, 0)
	if peakTick != jumpPeakTick || landTick != jumpLandTick {
		t.Errorf("peak at tick %d and landing at %d, want %d and %d", peakTick, landTick, jumpPeakTick, jumpLandTick)
	}
}

func TestHoldingJumpDoesNotJumpAgain(t *testing.T) {
	w := New()
	jump(t, w, 300, 0)
	for range 60 {
		w.Step(Command{Jump: true})
		if !w.Player.Grounded {
			t.Fatal("a held button started a second jump")
		}
	}
	w.Step(Command{})
	w.Step(Command{Jump: true})
	if w.Player.Grounded {
		t.Error("a new press did not jump")
	}
}

func TestNoJumpInMidair(t *testing.T) {
	w := New()
	landed := 0
	for tick := 1; landed == 0 && tick <= 300; tick++ {
		// Press on every other tick until just before landing.
		w.Step(Command{Jump: tick%2 == 1 && tick < jumpLandTick})
		if w.Player.Grounded {
			landed = tick
		}
	}
	if landed != jumpLandTick {
		t.Errorf("mashing jump landed at tick %d, want %d", landed, jumpLandTick)
	}
}

func TestPlayerWalksBothWays(t *testing.T) {
	for _, move := range []int{-1, 1} {
		w := New()
		start := w.Player
		for range 10 {
			w.Step(Command{Move: move})
		}
		if got, want := w.Player.X-start.X, 10*move*WalkSpeed; got != want {
			t.Errorf("move %d: walked %d, want %d", move, got, want)
		}
		w.Step(Command{})
		if got, want := w.Player.X-start.X, 10*move*WalkSpeed; got != want {
			t.Errorf("move %d: at %d after stopping, want %d", move, got, want)
		}
		if w.Player.Y != start.Y || !w.Player.Grounded {
			t.Errorf("move %d: walking left the ground", move)
		}
	}
}

func TestPlayerStaysOnTheGround(t *testing.T) {
	for move, want := range map[int]int{-1: PlayerWidth / 2, 1: GroundWidth - PlayerWidth/2} {
		w := New()
		for range 1000 {
			w.Step(Command{Move: move})
		}
		if w.Player.X != want {
			t.Errorf("move %d: stopped at %d, want %d", move, w.Player.X, want)
		}
	}
}
