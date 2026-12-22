package sim

import "testing"

func TestFilterHeldRejectsFaceOnTriggerReleaseTick(t *testing.T) {
	hidden := Command{ZL: true, Up: true}
	// A new trigger and movement still reach the game while Up and ZL are hidden.
	if got := hidden.FilterHeld(Command{Up: true, Move: 1, ZL: true, ZR: true}); got != (Command{Move: 1, ZR: true}) {
		t.Fatalf("independent controls: %+v", got)
	}
	// Dropping ZL and pressing the face together must not make ZR look stable.
	chord := Command{ZR: true, Face: FaceTop}
	for range 2 {
		if got := hidden.FilterHeld(chord); got != (Command{ZR: true}) {
			t.Fatalf("face leaked during a modifier change: %+v", got)
		}
	}
	hidden.FilterHeld(Command{ZR: true})
	chord.Up = true
	if got := hidden.FilterHeld(chord); got != chord {
		t.Fatalf("lost fresh controls: %+v", got)
	}
}
