package menu

import "testing"

func TestPadWatchKeyboardPlayerIsNotLockedOutAfterDrop(t *testing.T) {
	var w PadWatch
	if !w.Update(1, false) {
		t.Fatal("pad present must be connected")
	}
	if w.Update(0, false) {
		t.Fatal("a dropped pad must read as disconnected")
	}
	if w.Update(0, false) {
		t.Fatal("still disconnected while nothing is pressed")
	}
	if !w.Update(0, true) {
		t.Fatal("a key press must end the hold on a lost pad")
	}
	if !w.Update(0, false) {
		t.Fatal("the keyboard player must stay connected afterwards")
	}
}

func TestPadWatchReconnect(t *testing.T) {
	var w PadWatch
	w.Update(1, false)
	w.Update(0, false)
	if !w.Update(1, false) {
		t.Fatal("pad back must be connected")
	}
}
