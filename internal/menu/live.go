package menu

import (
	"fmt"
	"slices"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skills"
)

// The expedition's two starting skills, as the Skills tab names them. Palm
// Wave is the sweep: the menu and the world name one skill.
const (
	heavyID = "heavy-strike"
	palmID  = "palm-wave"
)

// liveKey is what the live Skills state is built from. It changes only when
// the player's progress or the tuned skills change.
type liveKey struct {
	Progress     sim.Progress
	Heavy, Sweep sim.SkillBody
}

// UseExpedition makes the Skills tab show the expedition. world returns the
// world whose progress the tab reads and whose skill point it spends, or nil
// when the game is in a study or practice room, where the tab keeps the
// sample jobs and ranks. The sample state is kept, and comes back whenever
// world returns nil.
func (m *Menu) UseExpedition(world func() *sim.World) {
	m.world, m.refGear = world, gearOf(m.Sheet)
	m.syncLive()
}

// Live reports whether the Skills tab shows the expedition's progress.
func (m *Menu) Live() bool { return m.liveOn }

// syncLive rebuilds the Skills state from the world when its progress
// changed, and swaps the sample state back in when there is no world.
func (m *Menu) syncLive() {
	if m.world == nil {
		return
	}
	w := m.world()
	if w == nil {
		m.leaveBuild()
		if m.liveOn {
			m.liveOn, m.Skills = false, m.study
			m.skillsChanged(false)
		}
		return
	}
	m.pushBuild(w)
	key := liveKey{w.Progress, w.SkillBody(sim.HeavyStrike), w.SkillBody(sim.Sweep)}
	if m.liveOn && key == m.liveKey {
		return
	}
	if !m.liveOn {
		m.study = m.Skills
	}
	// Focus a new field choice or practice loadout on the route. Otherwise
	// keep the player's selection when progress or a binding changes.
	focusSkill := m.liveJournal && (!m.liveOn || key.Progress.Skill != m.liveKey.Progress.Skill)
	m.liveOn, m.liveKey = true, key
	m.Skills = liveSkills(w)
	m.skillsChanged(focusSkill)
}

// skillsChanged rebuilds the Skills tab after its state was replaced, keeping
// every selection inside its job's skills.
func (m *Menu) skillsChanged(focusLearned bool) {
	m.refreshSkills()
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[2] {
			continue
		}
		for c := range m.places[t] {
			p := &m.places[t][c]
			list := m.Skills.Jobs[c].Skills
			if focusLearned {
				p.Selected = slices.IndexFunc(list, func(sk skills.Skill) bool { return sk.ID == m.Skills.Learned })
			}
			p.Selected = max(0, min(p.Selected, len(list)-1))
		}
	}
}

// liveSkills is the expedition's Skills state: one job with the two starting
// skills in the order of the choice, the player's unspent skill point, and
// the skill the player learned, if any, at its only rank.
func liveSkills(w *sim.World) *skills.State {
	mk := func(id, name string, sk sim.Skill, summary string) skills.Skill {
		b := w.SkillBody(sk)
		return skills.Skill{ID: id, Name: name, Kind: skills.Active, MP: b.MPCost, Cost: 1, MaxRank: 1,
			Effect: "Damage", Base: b.Damage, Unit: " HP", Summary: summary}
	}
	s := &skills.State{
		Jobs: []skills.Job{{Name: "Beginner", Outfit: "Plain travelling coat", Skills: []skills.Skill{
			mk(heavyID, "Heavy Strike", sim.HeavyStrike, "One target, more than a basic hit."),
			mk(palmID, "Palm Wave", sim.Sweep, "Every target in reach; survivors chase."),
		}}},
		Points: w.Progress.SkillPoints,
		Ranks:  map[string]int{},
		Slots:  make([]string, len(skills.SlotNames)),
		Live:   true,
	}
	if learned := w.Progress.Skill; learned != sim.NoSkill {
		s.Learned = idOf(learned)
		s.Ranks[s.Learned] = 1
		if slot := w.ChordSkillSlot(); slot >= 0 {
			s.Slots[slot] = s.Learned
		}
	}
	return s
}

// idOf is the Skills tab's ID of a starting skill.
func idOf(s sim.Skill) string {
	if s == sim.Sweep {
		return palmID
	}
	return heavyID
}

// skillOf is the starting skill a Skills tab ID names.
func skillOf(id string) (sim.Skill, bool) {
	switch id {
	case heavyID:
		return sim.HeavyStrike, true
	case palmID:
		return sim.Sweep, true
	}
	return sim.NoSkill, false
}

// spend raises the skill id by one rank. On the expedition it learns the
// starting skill in the world, which spends the one skill point, and on the
// sample it spends the sample's points.
func (m *Menu) spend(id string) error {
	if !m.liveOn {
		return m.Skills.Spend(id)
	}
	if _, err := m.Skills.Preview(id); err != nil {
		return err
	}
	sk, ok := skillOf(id)
	w := m.world()
	if !ok || w == nil {
		return skills.ErrNoSkill
	}
	if err := w.Learn(sk); err != nil {
		return err
	}
	m.syncLive()
	return nil
}

// levelLabel is the character level the Skills tab shows.
func (m *Menu) levelLabel() string {
	if m.liveOn {
		return fmt.Sprintf("Lv. %d", m.liveKey.Progress.Level)
	}
	return heroLevel
}

// bind binds the learned skill id to slot. On the expedition the world
// decides, and refuses while a swing, a hit's recovery or a pursuit locks the
// binding; on the sample the skills state does.
func (m *Menu) bind(id string, slot int) error {
	if !m.liveOn {
		return m.Skills.Bind(id, slot)
	}
	if _, err := m.Skills.PreviewBind(id, slot); err != nil {
		return err
	}
	sk, ok := skillOf(id)
	w := m.world()
	if !ok || w == nil {
		return skills.ErrNoSkill
	}
	if err := w.Bind(sk, slot); err != nil {
		return err
	}
	m.syncLive()
	return nil
}

// bindLock says why the expedition's binding can't change now, or "".
func (m *Menu) bindLock() string {
	if !m.liveOn {
		return ""
	}
	if w := m.world(); w != nil {
		if err := w.BindLocked(); err != nil {
			return err.Error()
		}
	}
	return ""
}

// clearSlot empties a slot. On the expedition it unbinds the learned skill
// when it holds that slot, which leaves the top face button and L.
func (m *Menu) clearSlot(slot int) error {
	if !m.liveOn {
		return m.Skills.Clear(slot)
	}
	w := m.world()
	if w == nil || slot < 0 || slot >= len(m.Skills.Slots) || m.Skills.Slots[slot] == "" {
		return skills.ErrNoSlot
	}
	if err := w.Unbind(); err != nil {
		return err
	}
	m.syncLive()
	return nil
}
