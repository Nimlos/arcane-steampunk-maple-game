package menu

import "testing"

// A journal without the spring quest, as after a practice-room restart, must
// not crash ObserveExpedition.
func TestObserveExpeditionWithoutSpringQuest(t *testing.T) {
	m := New(Fixture())
	m.ObserveExpedition(false, false)
	m.ObserveExpedition(false, true)
}
