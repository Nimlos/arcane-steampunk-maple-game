package menu

import (
	"image"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
)

// UseCharacterScreen replaces the Character tab's lists with the Character 03
// screen. The game turns it on; its state lasts as long as the menu.
func (m *Menu) UseCharacterScreen() {
	m.Char = charscreen.New()
	m.Char.Attach(m.Sheet, m.Bag)
	m.profile = settings.Controller
}

// CharacterActive reports whether the Character 03 screen has the menu.
func (m *Menu) CharacterActive() bool { return m.Open && m.Char != nil && m.Tab == 0 }

// CharacterOps is the Character screen's display list, with the prompts of
// the device last used.
func (m *Menu) CharacterOps() []charscreen.Op {
	g := m.profile.Glyph
	return charscreen.Layout(m.Char, TabNames[:], charscreen.Prompts{
		A: g[settings.A], B: g[settings.B], X: g[settings.X], Y: g[settings.Y], L: g[settings.L], R: g[settings.R],
	})
}

// TakeMachinistRequest consumes one request to borrow the Machinist kit.
// The profile remains the active page for when the trial ends.
func (m *Menu) TakeMachinistRequest() bool {
	request := m.machinistRequest
	m.machinistRequest = false
	return request
}

// TakeVanguardRequest consumes one request to borrow the Vanguard kit.
func (m *Menu) TakeVanguardRequest() bool {
	request := m.vanguardRequest
	m.vanguardRequest = false
	return request
}

// stepCharacter passes the tick's fresh presses to the Character screen and
// leaves it as the screen says.
func (m *Menu) stepCharacter(b, prev Buttons) {
	now := func(n, p bool) bool { return n && !p }
	held := func(x settings.Buttons) bool {
		return b.SettingsInput.Held&x != 0 && prev.SettingsInput.Held&x == 0
	}
	if m.liveJournal && !m.charDeep {
		if m.Wardrobe.Editing {
			m.Wardrobe.step(b, prev)
			return
		}
		click := image.Pt(-1, -1)
		if b.Click && !prev.Click {
			click = image.Pt(b.ClickX, b.ClickY)
		}
		// The expedition opens on its profile page. Y goes on to the
		// Character screen, where attributes are spent.
		switch {
		case held(settings.Y):
			m.charDeep = m.charLive
			m.Char.Reopen()
		case now(b.Toggle, prev.Toggle), now(b.Cancel, prev.Cancel):
			m.Open, m.direct, m.held = false, false, 0
		case now(b.PrevTab, prev.PrevTab):
			m.switchTab(-1)
		case now(b.NextTab, prev.NextTab):
			m.switchTab(1)
		case now(b.Confirm, prev.Confirm):
			m.profileJournal()
		case held(settings.X):
			m.switchTab(4)
		case now(b.ZL, prev.ZL), click.In(image.Rect(285, 320, 399, 360)):
			m.machinistRequest = true
		case held(settings.ZR), click.In(image.Rect(399, 320, 542, 360)):
			m.vanguardRequest = true
		case now(b.Down, prev.Down), now(b.Up, prev.Up), click.In(image.Rect(14, 70, 217, 254)):
			m.Wardrobe.Edit()
		}
		return
	}
	in := charscreen.Input{
		Up: now(b.Up, prev.Up), Down: now(b.Down, prev.Down),
		Left: now(b.Left, prev.Left), Right: now(b.Right, prev.Right),
		A: now(b.Confirm, prev.Confirm), B: now(b.Cancel, prev.Cancel),
		X: held(settings.X), Y: held(settings.Y),
		PrevTab: now(b.PrevTab, prev.PrevTab), NextTab: now(b.NextTab, prev.NextTab),
		Toggle:   now(b.Toggle, prev.Toggle),
		FailNext: now(b.FailNext, prev.FailNext), Skip: now(b.SkipTime, prev.SkipTime),
		CycleList: now(b.CycleList, prev.CycleList),
	}
	if m.liveJournal {
		// The expedition has no review fixtures: no armed failures, no sample
		// effect clock, no sample lists.
		in.FailNext, in.Skip, in.CycleList = false, false, false
	}
	if now(b.Click, prev.Click) {
		in.Click = &image.Point{X: b.ClickX, Y: b.ClickY}
	}
	exit := m.Char.Step(in)
	if in != (charscreen.Input{}) {
		// A press may have equipped or removed gear: the Inventory tab's
		// lists follow the shared bag at once.
		m.refreshInventory()
	}
	if m.liveJournal && exit != charscreen.Stay {
		// Leaving the screen goes back to the profile page, never to a menu
		// that closes under a draft.
		m.charDeep = false
		if exit == charscreen.Close {
			exit = charscreen.Stay
		}
	}
	switch exit {
	case charscreen.Close:
		m.Open, m.direct, m.held = false, false, 0
	case charscreen.PrevTab:
		m.switchTab(-1)
	case charscreen.NextTab:
		m.switchTab(1)
	}
}

// profileJournal jumps to the first relevant category. A normal shoulder
// tab change keeps the player's previous Journal selection instead.
func (m *Menu) profileJournal() {
	m.switchTab(3)
	m.category[m.Tab] = int(quest.Available)
	for _, st := range []quest.Status{quest.Active, quest.Available, quest.Completed} {
		if len(m.Tabs[m.Tab].Categories[st].Items) > 0 {
			m.category[m.Tab] = int(st)
			if st == quest.Completed {
				m.place().Selected = len(m.Current().Items) - 1
			}
			break
		}
	}
	m.journalScroll()
}
