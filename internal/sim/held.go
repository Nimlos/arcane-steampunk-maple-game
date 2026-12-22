package sim

// FilterHeld suppresses controls that were held when an overlay closed.
// Initialise h with the closing command. Release each control independently,
// including a return to neutral for the horizontal axis.
func (h *Command) FilterHeld(c Command) Command {
	hide := func(now *bool, hidden *bool) {
		if !*now {
			*hidden = false
		}
		if *hidden {
			*now = false
		}
	}
	hide(&c.Up, &h.Up)
	hide(&c.Jump, &h.Jump)
	hide(&c.Attack, &h.Attack)
	hide(&c.Skill, &h.Skill)
	hide(&c.Menu, &h.Menu)
	hide(&c.Confirm, &h.Confirm)
	hide(&c.Cancel, &h.Cancel)
	hide(&c.RemoveNearest, &h.RemoveNearest)
	hide(&c.Restart, &h.Restart)
	hide(&c.ZL, &h.ZL)
	hide(&c.ZR, &h.ZR)
	if c.Face != h.Face {
		h.Face = FaceNone
	}
	if h.Face != FaceNone {
		c.Face = FaceNone
	}
	if c.Move == 0 {
		h.Move = 0
	}
	if h.Move != 0 {
		c.Move = 0
	}
	return c
}
