package menu

import (
	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/skillscreen"
)

// heroName and heroLevel are the sample character's, as Character shows them.
const (
	heroName  = "Liora"
	heroLevel = "Lv. 8"
)

// skillPreview is the moving preview's clock. It counts menu ticks, restarts
// when the selected skill changes and stands while paused or under a dialog.
type skillPreview struct {
	skill  string
	ticks  int
	paused bool
}

// UseSkillsScreen replaces the Skills tab's lists with the Skills 03 screen.
// The game turns it on. The jobs, ranks, bindings and each job's selection
// stay the menu's own.
func (m *Menu) UseSkillsScreen() { m.Screen = true }

// skillsScreen reports whether the current tab is shown as Skills 03.
func (m *Menu) skillsScreen() bool { return m.Screen && m.onSkills() }

// SkillsActive reports whether the Skills 03 screen has the menu.
func (m *Menu) SkillsActive() bool { return m.Open && m.skillsScreen() }

// Preview returns the preview's skill, how many ticks it has played and
// whether it is paused.
func (m *Menu) Preview() (skill string, ticks int, paused bool) {
	return m.preview.skill, m.preview.ticks, m.preview.paused
}

// stepPreview runs the preview's clock after a tick's actions.
func (m *Menu) stepPreview() {
	if !m.SkillsActive() {
		m.preview.skill = ""
		return
	}
	sk, _ := m.selectedSkill()
	switch {
	case sk.ID != m.preview.skill:
		m.preview.skill, m.preview.ticks = sk.ID, 0
		if m.preview.paused {
			m.preview.ticks = skillscreen.Startup
		}
	case !m.preview.paused && m.Modal == nil:
		m.preview.ticks = (m.preview.ticks + 1) % skillscreen.Period
	}
}

// stepScreen runs one tick of Skills 03. The skill list has the focus: Up and
// Down choose a skill, ZL and ZR the job, A upgrades, X opens the bindings, Y
// pauses the preview, B returns to the Character screen and L and R change
// tab.
func (m *Menu) stepScreen(b, prev Buttons, dir int) {
	pressed := func(now, before bool) bool { return now && !before }
	held := func(x Buttons, k settings.Buttons) bool { return x.SettingsInput.Held&k != 0 }
	edge := func(k settings.Buttons) bool { return held(b, k) && !held(prev, k) }
	m.Focus = List
	if m.Modal != nil {
		m.stepScreenModal(b, prev, dir, edge(settings.Y))
		return
	}
	// F7 swaps between the six-job and two-job samples for review.
	if b.CycleList && !prev.CycleList && !m.liveOn {
		n := 2
		if len(m.Skills.Jobs) == 2 {
			n = 6
		}
		m.category[m.Tab] = 0
		m.places[m.Tab] = nil
		m.SetSkills(skills.Sample(n))
		return
	}
	sk, _ := m.selectedSkill()
	switch {
	case pressed(b.Cancel, prev.Cancel):
		m.switchTab(-m.Tab)
	case pressed(b.PrevTab, prev.PrevTab):
		m.switchTab(-1)
	case pressed(b.NextTab, prev.NextTab):
		m.switchTab(1)
	case pressed(b.ZL, prev.ZL):
		m.switchJob(-1)
	case edge(settings.ZR):
		m.switchJob(1)
	case pressed(b.Confirm, prev.Confirm):
		if _, err := m.Skills.Preview(sk.ID); err == nil {
			m.Modal = &Modal{Title: sk.Name, Kind: ModalSpend, Skill: sk.ID, Options: []string{OptionCancelSpend, OptionConfirm2}, Return: m.FocusNow(), Pick: -1}
		}
	case edge(settings.X):
		if skillscreen.CanBind(m.Skills, sk) && m.bindLock() == "" {
			m.Modal = &Modal{Title: sk.Name, Kind: ModalBind, Skill: sk.ID, Selected: max(0, m.Skills.SlotOf(sk.ID)), Options: skills.SlotNames, Return: m.FocusNow(), Pick: -1}
		}
	case edge(settings.Y):
		m.preview.paused = !m.preview.paused
	case dir != 0:
		n := len(m.Current().Items)
		m.place().Selected = (m.place().Selected + dir + n) % n
	}
}

// switchJob moves to the next job in direction dir, wrapping.
func (m *Menu) switchJob(dir int) {
	n := len(m.Skills.Jobs)
	m.category[m.Tab] = (m.Category() + dir + n) % n
	m.syncJobScroll()
}

// stepScreenModal runs one tick of the upgrade or bindings dialog. In the
// bindings dialog Up and Down move within a modifier layer, Left and Right
// between layers, A assigns the skill, swapping when both are bound, and Y
// empties the focused slot.
func (m *Menu) stepScreenModal(b, prev Buttons, dir int, clearSlot bool) {
	pressed := func(now, before bool) bool { return now && !before }
	d := m.Modal
	side := 0
	switch {
	case pressed(b.Left, prev.Left):
		side = -1
	case pressed(b.Right, prev.Right):
		side = 1
	}
	switch {
	case pressed(b.Cancel, prev.Cancel):
		m.closeModal()
	case pressed(b.Confirm, prev.Confirm):
		switch {
		case d.Kind == ModalBind:
			_ = m.bind(d.Skill, d.Selected)
		case d.Options[d.Selected] == OptionConfirm2:
			_ = m.spend(d.Skill)
		}
		m.closeModal()
		m.refreshSkills()
	case d.Kind == ModalSpend:
		// A repeat from the skill list must never move focus off Cancel.
		if !pressed(b.Up, prev.Up) && !pressed(b.Down, prev.Down) {
			dir = 0
		}
		if move := dir + side; move != 0 {
			d.Selected = max(0, min(d.Selected+move, 1))
		}
	case clearSlot:
		_ = m.clearSlot(d.Selected)
		m.refreshSkills()
	default:
		n, rows := len(m.Skills.Slots), skillscreen.BindRows
		if side != 0 {
			cols := (n + rows - 1) / rows
			col := (d.Selected/rows + side + cols) % cols
			d.Selected = min(n-1, col*rows+d.Selected%rows)
		} else if dir != 0 {
			top := d.Selected - d.Selected%rows
			size := min(rows, n-top)
			d.Selected = top + (d.Selected%rows+dir+size)%size
		}
	}
}

// SkillsOps draws the last device's prompts, replacing them on the
// expedition with the reconnect message while the router blocks input.
func (r *Router) SkillsOps() ([]charscreen.Op, error) {
	m := r.Menu
	profile := m.profile
	if profile == nil {
		profile = settings.Controller
	}
	g := profile.Glyph
	name := heroName
	if m.liveJournal {
		name = "Traveller"
	}
	v := skillscreen.View{
		Skills: m.Skills, Job: m.Category(), Skill: m.place().Selected, Scroll: m.jobScroll,
		Lock: m.bindLock(), Name: name, Level: m.levelLabel(), Ticks: m.preview.ticks, Paused: m.preview.paused, Tabs: TabNames,
		Prompts: skillscreen.Prompts{
			A: g[settings.A], B: g[settings.B], X: g[settings.X], Y: g[settings.Y], L: g[settings.L], R: g[settings.R],
			ZL: zlGlyph(profile), ZR: g[settings.ZR],
		},
	}
	if d := m.Modal; d != nil {
		v.Focus = d.Selected
		v.Mode = skillscreen.Confirm
		if d.Kind == ModalBind {
			v.Mode = skillscreen.Bind
		}
	}
	if m.liveJournal && r.Holding() {
		v.Reconnect = r.Owner().Prompts[0].Label
	}
	return skillscreen.Layout(v)
}
