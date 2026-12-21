package menu

import "arcanesteampunk/internal/sim"

// Gate routes each tick's input to the menu or to the game, so that menu input
// never reaches gameplay. While the menu is open, on the tick it opens, and
// on the tick it closes, the world does not step: it stays paused. After the
// menu closes, every gameplay button that is still down stays hidden from the
// world until it goes up, and a tilted stick or held arrow until it centres,
// so a button that confirmed or cancelled in the menu never jumps, swings or
// opens anything in the game.
type Gate struct {
	Menu *Menu
	// hidden is the gameplay buttons held when the menu closed that have not
	// gone up since. Move is nonzero while the walk is hidden.
	hidden sim.Command
}

// NewGate returns a gate over a closed menu.
func NewGate(m *Menu) *Gate { return &Gate{Menu: m} }

// Route takes one tick's gameplay command and menu buttons, steps the menu,
// and returns the command for the world and whether the world steps this
// tick.
func (g *Gate) Route(c sim.Command, b Buttons) (sim.Command, bool) {
	was := g.Menu.Open
	g.Menu.Step(b)
	if was || g.Menu.Open {
		if was && !g.Menu.Open {
			g.hidden = c
		}
		return sim.Command{}, false
	}
	return g.filter(c), true
}

// filter hides each button of c that was down when the menu closed, until it
// goes up.
func (g *Gate) filter(c sim.Command) sim.Command {
	h := &g.hidden
	hide := func(now *bool, hidden *bool) {
		if !*now {
			*hidden = false
		}
		if *hidden {
			*now = false
		}
	}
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
		h.Face = sim.FaceNone
	}
	if h.Face != sim.FaceNone {
		c.Face = sim.FaceNone
	}
	if c.Move == 0 {
		h.Move = 0
	}
	if h.Move != 0 {
		c.Move = 0
	}
	return c
}
