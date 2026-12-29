package menu

import (
	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/sim"
)

// charLiveKey is what the Character screen's live attributes follow.
type charLiveKey struct {
	base [5]int
	pool int
}

// gearOf is the numeric total of what the sheet wears. A two-handed weapon is
// stored in the main hand only, so it counts once.
func gearOf(s *character.Sheet) sim.Gear {
	var g sim.Gear
	if s == nil {
		return g
	}
	for _, it := range s.Worn {
		g.Attack += it.Attack
		g.Defence += it.Defence
	}
	return g
}

// pushBuild gives the expedition world the worn gear, with the mode's own
// starting loadout as its reference, and makes the Character screen show and
// spend that world's attributes. It never touches a practice room: the screen
// keeps its sample values there.
func (m *Menu) pushBuild(w *sim.World) {
	if worn := gearOf(m.Sheet); w.Build.Worn != worn || w.Build.Reference != m.refGear {
		w.SetGear(worn, m.refGear)
	}
	if m.Char == nil {
		return
	}
	if !m.charLive {
		m.charStudy, m.charLive = m.Char.Study(), true
		m.Char.Read, m.Char.Commit = m.readout, m.commitAttributes
		m.charKey = charLiveKey{base: [5]int{-1}}
	}
	key := charLiveKey{[5]int(w.Build.Alloc), w.Progress.AttributePoints}
	if key != m.charKey {
		m.charKey = key
		m.Char.SetLive(key.base, key.pool)
	}
}

// leaveBuild brings the Character screen's sample values back in a practice
// room or a study.
func (m *Menu) leaveBuild() {
	if !m.charLive {
		return
	}
	m.charLive, m.charDeep = false, false
	if m.Char != nil {
		m.Char.Read, m.Char.Commit = nil, nil
		m.Char.RestoreStudy(m.charStudy)
	}
}

// readout is the live numbers for a draft allocation.
func (m *Menu) readout(alloc [5]int) charscreen.Readout {
	w := m.world()
	if w == nil {
		return charscreen.Readout{}
	}
	e := w.Preview(sim.Allocation(alloc))
	hp, _ := w.HP()
	mp, maxMP := w.MP()
	return charscreen.Readout{Level: w.Progress.Level, HP: min(hp, e.MaxHP), MaxHP: e.MaxHP, MP: mp, MaxMP: maxMP,
		Hit: e.AttackDamage, Guard: w.Build.Worn.Defence - w.Build.Reference.Defence}
}

// commitAttributes spends the draft in the world once.
func (m *Menu) commitAttributes(delta [5]int) bool {
	w := m.world()
	return w != nil && w.SpendAttributes(sim.Allocation(delta)) == nil
}

// CharacterDeep reports whether the expedition shows the Character screen
// instead of the profile page.
func (m *Menu) CharacterDeep() bool { return m.liveJournal && m.charDeep }
