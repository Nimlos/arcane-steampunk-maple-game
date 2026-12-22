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
	hidden   sim.Command
	resuming bool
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
			g.resuming = true
		}
		return sim.Command{}, false
	}
	if g.resuming {
		// The world's previous triggers predate the pause. A chord needs
		// one tick of stable triggers in play before a fresh face press.
		g.hidden.Face = c.Face
		g.resuming = false
	}
	return g.hidden.FilterHeld(c), true
}
