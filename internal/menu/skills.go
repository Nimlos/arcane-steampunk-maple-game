package menu

import (
	"fmt"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/skills"
)

// JobRows is how many jobs the job history shows at once.
const JobRows = 4

// The Skills dialogs' options.
const (
	OptionSpend       = "Spend points..."
	OptionLearn       = "Learn..."
	OptionBind        = "Bind to slot..."
	OptionCancelSpend = "Cancel"
	OptionConfirm2    = "Confirm spend"
)

// The Skills tab's dialog kinds, after the Journal's.
const (
	// ModalSkill offers spending points and binding for the selected skill.
	ModalSkill ModalKind = iota + 100
	// ModalSpend previews a point spend; Cancel is the default.
	ModalSpend
	// ModalBind picks the slot for the selected skill, previewing swaps.
	ModalBind
	// ModalSlots shows every slot so two can be swapped.
	ModalSlots
)

// SetSkills replaces the skills state, for example with a two-job sample, and
// rebuilds the tab.
func (m *Menu) SetSkills(s *skills.State) {
	if m.liveOn {
		return // the expedition's progress is not a sample to replace
	}
	m.Skills = s
	m.jobScroll = 0
	m.refreshSkills()
}

// onSkills reports whether the current tab is the Skills tab.
func (m *Menu) onSkills() bool { return m.Skills != nil && m.Tabs[m.Tab].Name == TabNames[2] }

// JobScroll is the first visible job in the job history.
func (m *Menu) JobScroll() int { return m.jobScroll }

func slotLabel(s *skills.State, i int) string {
	name := "Empty"
	if id := s.Slots[i]; id != "" {
		sk, _, _ := s.Find(id)
		name = sk.Name
	}
	return skills.SlotNames[i] + ": " + name
}

// SkillItems lists a job's skills with the detail pane's lines.
func SkillItems(s *skills.State, job int) []Item {
	var out []Item
	for _, sk := range s.Jobs[job].Skills {
		r := s.Rank(sk.ID)
		it := Item{Name: fmt.Sprintf("%s %d/%d", sk.Name, r, sk.MaxRank), Detail: SkillDetail(s, job, sk)}
		if sk.Kind == skills.Passive {
			it.Name += " (passive)"
		}
		if slot := s.SlotOf(sk.ID); slot >= 0 {
			it.Marked, it.MarkLabel = true, "Bound: "+skills.SlotNames[slot]
		}
		out = append(out, it)
	}
	return out
}

// SkillDetail is the detail pane for a skill: rank, cost, cooldown, next
// effect, points remaining and the job's demonstration. It reads only the
// skills state, never the player's equipment.
func SkillDetail(s *skills.State, job int, sk skills.Skill) []string {
	r := s.Rank(sk.ID)
	d := []string{fmt.Sprintf("%s - rank %d of %d", sk.Kind, r, sk.MaxRank)}
	if sk.Kind == skills.Passive {
		d = append(d, "Always active; cannot be bound.")
	} else {
		d = append(d, sk.UseCost(" - "))
	}
	d = append(d, sk.Summary)
	if r < sk.MaxRank {
		d = append(d, fmt.Sprintf("Next: %s %s -> %s", sk.Effect, sk.Value(r), sk.Value(r+1)), fmt.Sprintf("Cost: %d point(s)", sk.Cost))
	} else {
		d = append(d, fmt.Sprintf("%s %s (top rank)", sk.Effect, sk.Value(r)))
	}
	d = append(d, fmt.Sprintf("Points left: %d", s.Points))
	demo := s.Demo(job, sk.ID)
	anim := demo.Animation
	if demo.Reused {
		anim += " (shared sample)"
	}
	return append(d, "Demo: "+demo.Figure, "Outfit: "+demo.Outfit, "Place: "+demo.Environment, "Plays: "+anim)
}

// refreshSkills rebuilds the Skills tab: one category per job, oldest first.
func (m *Menu) refreshSkills() {
	if m.Skills == nil {
		return
	}
	for t := range m.Tabs {
		if m.Tabs[t].Name != TabNames[2] {
			continue
		}
		cats := make([]Category, len(m.Skills.Jobs))
		for j := range cats {
			cats[j] = Category{Name: m.Skills.Jobs[j].Name, Items: SkillItems(m.Skills, j)}
		}
		m.Tabs[t].Categories = cats
		old := m.places[t]
		m.places[t] = make([]Place, len(cats))
		copy(m.places[t], old)
		m.category[t] = max(0, min(m.category[t], len(cats)-1))
		if t == m.Tab {
			m.jobScroll = ScrollFor(m.category[t], m.jobScroll, len(cats), JobRows)
		}
	}
}

// syncJobScroll keeps the current job visible in the job history.
func (m *Menu) syncJobScroll() {
	if m.onSkills() {
		m.jobScroll = ScrollFor(m.Category(), m.jobScroll, len(m.Tabs[m.Tab].Categories), JobRows)
	}
}

// selectedSkill returns the selected skill's ID and job.
func (m *Menu) selectedSkill() (skills.Skill, int) {
	j := m.Category()
	return m.Skills.Jobs[j].Skills[m.place().Selected], j
}

// openSkills opens the dialog of the selected skill.
func (m *Menu) openSkills() bool {
	if !m.onSkills() || m.Selected() == nil {
		return false
	}
	sk, _ := m.selectedSkill()
	r := m.Skills.Rank(sk.ID)
	var opts, lines []string
	p, err := m.Skills.Preview(sk.ID)
	switch {
	case err == nil && r == 0:
		opts = append(opts, OptionLearn)
	case err == nil:
		opts = append(opts, OptionSpend)
	case p.From >= sk.MaxRank:
		lines = append(lines, "Top rank reached.")
	default:
		lines = append(lines, fmt.Sprintf("Needs %d point(s); %d left.", sk.Cost, m.Skills.Points))
	}
	if sk.Kind == skills.Passive {
		lines = append(lines, "Passives cannot be bound.")
	} else if lock := m.bindLock(); r > 0 && lock != "" {
		lines = append(lines, "Can't rebind now: "+lock+".")
	} else if r > 0 {
		opts = append(opts, OptionBind)
	}
	opts = append(opts, OptionClose)
	m.Modal = &Modal{Title: sk.Name, Options: opts, Kind: ModalSkill, Lines: lines, Return: m.FocusNow(), Pick: -1}
	return true
}

// stepSkills handles X on the Skills tab: it opens the bindings dialog.
func (m *Menu) stepSkills(b, prev Buttons) {
	if !m.onSkills() || m.Focus != List || m.Modal != nil || m.Skills.Live {
		return
	}
	if b.SettingsInput.Held&settings.X != 0 && prev.SettingsInput.Held&settings.X == 0 {
		m.Modal = &Modal{Title: "Bindings", Kind: ModalSlots, Return: m.FocusNow(), Pick: -1}
		m.refreshSlots()
	}
}

// refreshSlots rebuilds the slot dialog's options and lines.
func (m *Menu) refreshSlots() {
	d := m.Modal
	d.Options = d.Options[:0]
	for i := range m.Skills.Slots {
		l := slotLabel(m.Skills, i)
		if i == d.Pick {
			l = "* " + l
		}
		d.Options = append(d.Options, l)
	}
	d.Options = append(d.Options, OptionClose)
	d.Lines = d.Lines[:0]
	if d.Pick < 0 {
		d.Lines = append(d.Lines, "Pick an occupied slot to move.", "B stays on Jump.")
		return
	}
	d.Lines = append(d.Lines, "Moving: "+slotLabel(m.Skills, d.Pick))
	if t := d.Selected; t < len(m.Skills.Slots) && t != d.Pick {
		if id := m.Skills.Slots[t]; id != "" {
			sk, _, _ := m.Skills.Find(id)
			d.Lines = append(d.Lines, "Swaps with "+sk.Name)
		} else {
			d.Lines = append(d.Lines, "Moves to the empty slot.")
		}
	} else {
		d.Lines = append(d.Lines, "Choose the slot to swap with.")
	}
}

// refreshBind rebuilds the bind dialog's lines for the focused slot.
func (m *Menu) refreshBind() {
	d := m.Modal
	d.Lines = d.Lines[:0]
	if d.Selected >= len(m.Skills.Slots) {
		return
	}
	p, err := m.Skills.PreviewBind(d.Skill, d.Selected)
	if err != nil {
		d.Lines = append(d.Lines, err.Error())
		return
	}
	switch {
	case p.From == p.Slot:
		d.Lines = append(d.Lines, "Already bound here.")
	case p.Swaps():
		sk, _, _ := m.Skills.Find(p.Displaced)
		d.Lines = append(d.Lines, fmt.Sprintf("Swaps with %s (to %s)", sk.Name, skills.SlotNames[p.From]))
	case p.Displaced != "":
		sk, _, _ := m.Skills.Find(p.Displaced)
		d.Lines = append(d.Lines, "Replaces "+sk.Name+"; stays learnt")
	default:
		d.Lines = append(d.Lines, "Empty slot.")
	}
	d.Lines = append(d.Lines, "B stays on Jump.")
}

// spendLines are the before and after values of a point spend.
func spendLines(p skills.Spend) []string {
	return []string{
		fmt.Sprintf("Rank %d -> %d", p.From, p.To),
		fmt.Sprintf("%s %s -> %s", p.Skill.Effect, p.Before, p.After),
		fmt.Sprintf("Points %d -> %d (cost %d)", p.PointsBefore, p.PointsAfter, p.Cost),
	}
}

// stepSkillModal runs one tick of a Skills dialog: dir moves the focus,
// confirm picks the focused option, cancel backs out.
func (m *Menu) stepSkillModal(dir int, confirm, cancel bool) {
	d := m.Modal
	switch {
	case cancel:
		if d.Kind == ModalSlots && d.Pick >= 0 {
			d.Pick = -1
			m.refreshSlots()
			return
		}
		m.closeModal()
		return
	case !confirm:
		old := d.Selected
		d.Selected = max(0, min(d.Selected+dir, len(d.Options)-1))
		if d.Selected != old {
			switch d.Kind {
			case ModalBind:
				m.refreshBind()
			case ModalSlots:
				m.refreshSlots()
			}
		}
		return
	}
	o := d.Options[d.Selected]
	switch d.Kind {
	case ModalSkill:
		sk, _ := m.selectedSkill()
		switch o {
		case OptionSpend, OptionLearn:
			p, _ := m.Skills.Preview(sk.ID)
			d.Kind, d.Skill, d.Options, d.Selected, d.Lines = ModalSpend, sk.ID, []string{OptionCancelSpend, OptionConfirm2}, 0, spendLines(p)
			return
		case OptionBind:
			d.Kind, d.Skill, d.Options, d.Selected = ModalBind, sk.ID, d.Options[:0], 0
			for i := range m.Skills.Slots {
				d.Options = append(d.Options, slotLabel(m.Skills, i))
			}
			d.Options = append(d.Options, OptionClose)
			if s := m.Skills.SlotOf(sk.ID); s >= 0 {
				d.Selected = s
			}
			m.refreshBind()
			return
		}
	case ModalSpend:
		if o == OptionConfirm2 {
			_ = m.spend(d.Skill)
			m.afterSkillsChange()
		}
	case ModalBind:
		if d.Selected < len(m.Skills.Slots) {
			if err := m.bind(d.Skill, d.Selected); err != nil {
				d.Lines = append(d.Lines[:0], "Not bound: "+err.Error()+".")
				return
			}
			m.afterSkillsChange()
		}
	case ModalSlots:
		if d.Selected >= len(m.Skills.Slots) {
			break
		}
		switch {
		case d.Pick < 0:
			if m.Skills.Slots[d.Selected] != "" {
				d.Pick = d.Selected
			}
		case d.Pick == d.Selected:
			d.Pick = -1
		default:
			_ = m.Skills.Swap(d.Pick, d.Selected)
			d.Pick = -1
			m.afterSkillsChange()
		}
		m.refreshSlots()
		return
	}
	m.closeModal()
}

// afterSkillsChange rebuilds the lists after a spend or a binding change.
func (m *Menu) afterSkillsChange() {
	m.refreshSkills()
	if m.Modal != nil && m.Modal.Kind == ModalSlots {
		m.refreshSlots()
	}
}
