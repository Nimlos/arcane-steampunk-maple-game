package main

import (
	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

// journalShortcut remembers which seal opened the Journal. A contract can
// move to another slot while the Journal is open. Restart replaces the book.
type journalShortcut struct {
	book              *quest.Journal
	id                string
	number            int
	down, consumeDown bool
}

// focused returns the zero-based seal selected by Down, or -1 if none.
func (s *journalShortcut) focused(j *quest.Journal) int {
	if s.book == j {
		if i := j.Slot(s.id); i >= 0 {
			return i
		}
	}
	for i, id := range j.Tracker() {
		if id != "" {
			return i
		}
	}
	return -1
}

// Set in the offline build where the Help sheet can own keyboard focus.
var browserSealHeld func() bool

// A fresh press opens a seal. A held key also counts against the
// release required after help or a controller disconnect.
type sealKeys struct {
	pressed int
	held    bool
}

func readSealKeys() (keys sealKeys) {
	for i, key := range [...]ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if inpututil.IsKeyJustPressed(key) {
			return sealKeys{pressed: i + 1, held: true}
		}
		keys.held = keys.held || ebiten.IsKeyPressed(key)
	}
	return keys
}

// prepareJournal runs before routing. Number keys are local to the trip,
// so the menu router cannot see that one is still down when checking
// for neutral. Keep the pause until all controls have been released.
func (g *game) prepareJournal(c sim.Command, b *menu.Buttons, keys sealKeys) bool {
	if g.helpHeld || g.gate.Holding() {
		if keys.held || (browserSealHeld != nil && browserSealHeld()) {
			return false
		}
	}
	if g.helpHeld {
		if !menu.Neutral(c, *b) {
			return false
		}
		g.helpHeld = false
	}

	s := &g.shortcut
	s.number = keys.pressed
	if s.number != 0 {
		b.Device = settings.Keyboard
	}
	// The opening Down press must not auto-repeat into the Journal list.
	if s.consumeDown {
		s.consumeDown = b.Down
		b.Down = false
	}
	return true
}

// openTrackedQuest runs after menu routing, including on paused ticks so a
// held Down never opens an entry on resume. A successful open owns this tick.
func (g *game) openTrackedQuest(c sim.Command, b menu.Buttons, play bool) bool {
	s, m := &g.shortcut, g.gate.Menu
	down := b.Down && !s.down
	s.down = b.Down
	if g.gate.Holding() {
		s.consumeDown = false // reconnect needs to see every held control
	}
	if !play || (!down && s.number == 0) || !m.TrackerVisible() ||
		g.route.Dialogue != nil || g.route.World.Choice.Open {
		return false
	}
	// In particular, diagonal stick movement, jumping and travel win.
	other := b
	other.Down = false
	if !menu.Neutral(c, other) {
		return false
	}
	j := g.route.Quests
	slot := s.number - 1
	if s.number == 0 {
		slot = s.focused(j)
	}
	if slot < 0 {
		return false
	}
	id := j.Tracker()[slot]
	if id == "" || !m.OpenQuest(id) {
		return false
	}
	s.book, s.id, s.consumeDown = j, id, b.Down
	return true
}
