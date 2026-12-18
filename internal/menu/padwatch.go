package menu

// PadWatch infers from the pad count whether the controller a player was
// using is still there. It never holds a keyboard player: a key press after a
// drop gives up on the lost pad, so play resumes once the keys are released.
type PadWatch struct{ wanted int }

// Update takes this tick's pad count and whether any keyboard key is down. It
// returns whether the controller is connected.
func (w *PadWatch) Update(pads int, keyboard bool) bool {
	if pads >= w.wanted || keyboard {
		w.wanted = pads
		return true
	}
	return false
}
