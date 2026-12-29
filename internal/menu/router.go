package menu

import (
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

// OwnerKind names the one screen or modal that receives device actions.
type OwnerKind int

// The owners, from the world up to a reconnect hold.
const (
	// OwnerGame is the world: the menu is closed.
	OwnerGame OwnerKind = iota
	// OwnerTab is a tab's category or list column.
	OwnerTab
	// OwnerModal is a tab entry's dialog.
	OwnerModal
	// OwnerSettings is the Settings tab, below any dialog.
	OwnerSettings
	// OwnerSettingsModal is a Settings dialog, such as the dirty-exit one.
	OwnerSettingsModal
	// OwnerReconnect holds every action until the controller is back and
	// every button is released.
	OwnerReconnect
)

// Owner is the contract every screen and modal exposes: who is active, what
// the prompts say, and where the focus returns when it closes.
type Owner struct {
	Kind OwnerKind
	// Tab is the menu tab, meaningful while the menu is open.
	Tab int
	// Return names the control that regains focus when this owner closes,
	// or "" when nothing is waiting (the world, a tab, a reconnect hold).
	Return string
	// Prompts are the footer and inline prompts for the active device.
	Prompts []settings.Prompt
}

// Router sends each tick's device actions to exactly one owner. It wraps Gate,
// so the world is paused while the menu is open, and adds the reconnect hold:
// after the controller drops out, no action reaches any owner until it is back
// and every button, stick and key is released.
type Router struct {
	*Gate
	hold    bool
	profile *settings.Profile
}

// NewRouter returns a router over a closed menu.
func NewRouter(m *Menu) *Router { return &Router{Gate: NewGate(m), profile: settings.Controller} }

// Holding reports whether a reconnect hold is in force.
func (r *Router) Holding() bool { return r.hold }

// Neutral reports that nothing is pressed or tilted. The pointer is ignored:
// a mouse hover is not a held button.
func Neutral(c sim.Command, b Buttons) bool {
	s := b.SettingsInput
	tilt := func(v float64) bool { return v >= settings.StickThreshold || v <= -settings.StickThreshold }
	return c == sim.Command{} && s.Held == 0 && !tilt(s.StickX) && !tilt(s.StickY) &&
		(Buttons{
			Toggle: b.Toggle, ZL: b.ZL, Up: b.Up, Down: b.Down, Left: b.Left, Right: b.Right,
			PrevTab: b.PrevTab, NextTab: b.NextTab, Confirm: b.Confirm, Cancel: b.Cancel,
		}) == Buttons{}
}

// Route takes one tick's command and buttons and whether the controller is
// connected. It returns the command for the world and whether the world
// steps. Nothing but the active owner sees an action, and nothing at all
// sees one during a reconnect hold.
func (r *Router) Route(c sim.Command, b Buttons, connected bool) (sim.Command, bool) {
	if b.Device != nil {
		r.profile = b.Device
	}
	if !connected {
		r.hold = true
		if r.Menu.SettingsActive() {
			r.Menu.Step(Buttons{SettingsInput: settings.Input{Disconnected: true}})
		}
		return sim.Command{}, false
	}
	if r.hold {
		if !Neutral(c, b) {
			if r.Menu.SettingsActive() {
				r.Menu.Step(Buttons{SettingsInput: settings.Input{Disconnected: true}})
			}
			return sim.Command{}, false
		}
		r.hold = false
	}
	return r.Gate.Route(c, b)
}

// Owner returns the active owner with its prompts for the active device.
func (r *Router) Owner() Owner {
	m := r.Menu
	o := Owner{Tab: m.Tab}
	g := func(b settings.Buttons) string { return r.profile.Glyph[b] }
	toggle := "Tab"
	if r.profile == settings.Controller {
		toggle = "Back"
	}
	pr := func(slot int, glyph, label string, on bool) settings.Prompt {
		return settings.Prompt{Slot: slot, Glyph: glyph, Label: label, Enabled: on}
	}
	on := func(glyph, label string) settings.Prompt { return pr(0, glyph, label, true) }
	switch {
	case r.hold:
		o.Kind = OwnerReconnect
		o.Prompts = []settings.Prompt{on("", "Reconnect the controller and release every button")}
	case !m.Open:
		o.Kind = OwnerGame
		o.Prompts = []settings.Prompt{on(toggle, "Menu")}
	case m.SettingsActive():
		s := m.Settings
		o.Kind = OwnerSettings
		if s.Modal().Kind != settings.ModalNone {
			o.Kind = OwnerSettingsModal
			o.Return = s.FocusID()
		}
		o.Prompts = s.Footer()
	case m.Modal != nil:
		o.Kind = OwnerModal
		o.Return = returnName(m.Modal.Return)
		o.Prompts = []settings.Prompt{pr(0, g(settings.B), OptionClose, true), pr(1, g(settings.A), "Choose", true)}
	case m.liveJournal && m.CharacterActive() && !m.charDeep:
		o.Kind = OwnerTab
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.A), "Journal", true),
			pr(1, g(settings.X), "Map", true),
			pr(2, g(settings.Y), "Attributes", m.charLive),
			pr(3, g(settings.L)+"/"+g(settings.R), "Tabs", true),
			pr(4, toggle, "Close", true),
		}
	case m.ReferenceActive():
		o.Kind = OwnerTab
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.B), "Character", true),
			pr(1, g(settings.L)+"/"+g(settings.R), "Tabs", true),
			pr(2, toggle, "Close", true),
		}
		if m.Tab == 7 {
			o.Prompts = append(o.Prompts,
				pr(3, g(settings.A), "Tracker", true),
				pr(4, g(settings.X), "Map motion", true),
				pr(5, g(settings.Y), "Station", true),
				pr(6, zlGlyph(r.profile), "Minimap", true),
				pr(7, g(settings.ZR), "Your effects", true),
				pr(8, "Left/Right", "Music", true),
				pr(9, "Down/Up", "SFX", true),
			)
		}
	case m.skillsScreen():
		o.Kind = OwnerTab
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.B), "Character", true),
			pr(1, g(settings.A), "Upgrade", true),
			pr(2, zlGlyph(r.profile)+"/"+g(settings.ZR), "Job", true),
		}
	case m.journalScreen():
		o.Kind = OwnerTab
		back := "Character"
		if m.direct {
			back = "HUD"
		}
		st, _ := m.journalStatus()
		a, on := "Track", st == quest.Active && m.Selected() != nil
		if on && m.Quests.Slot(m.selectedQuest()) >= 0 {
			a = "Untrack"
		}
		if st == quest.Active && m.Selected() == nil {
			a, on = "Available", true
		}
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.B), back, true),
			pr(1, g(settings.A), a, on),
			pr(2, zlGlyph(r.profile)+"/"+g(settings.ZR), "Category", true),
		}
	case m.MapActive():
		o.Kind = OwnerTab
		add := func(key, label string) { o.Prompts = append(o.Prompts, pr(len(o.Prompts), key, label, true)) }
		back := "World"
		switch a := m.atlas; {
		case a.Local != nil:
			add("← →", "Point")
			if _, _, ok := a.Local.Portal(a.Point); ok {
				add(g(settings.A), "Far side")
			}
			add(g(settings.X), "Find me")
			back = "Region"
		case a.World == nil && m.localMap != nil:
			add("← →", "Browse")
			if a.ready != nil {
				add(g(settings.A), "Local")
			}
			add(g(settings.X), "Find me")
		case a.World == nil:
			add("← →", "Browse")
			add(g(settings.A)+" / "+g(settings.X), "Find me")
			if m.continent == nil {
				back = "Character"
			}
		case !a.Inspect:
			add("← ↑ ↓ →", "Region")
			add(g(settings.A), "Inspect")
			add(g(settings.X), "Find me")
			back = "Character"
		default:
			if len(a.World.Regions[a.Region].Sites) > 1 {
				add("← →", "Site")
			}
			if a.opensRoute() {
				add(g(settings.A), "Route map")
			}
			add(g(settings.X), "Find me")
		}
		add(g(settings.B), back)
		add(g(settings.L)+"/"+g(settings.R), "Tabs")
		add(toggle, "Close")
	case m.gridTab():
		o.Kind = OwnerTab
		a := "Favourite"
		if s, i := m.Bag.Stacks(inventory.Category(m.Category())), m.place().Selected; i < len(s) && s[i].Favourite {
			a = "Unmark"
		}
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.B), "Character", true),
			pr(1, g(settings.A), a, m.Selected() != nil),
			pr(2, zlGlyph(r.profile)+"/"+g(settings.ZR), "Category", true),
		}
	default:
		o.Kind = OwnerTab
		sel := m.Focus == List
		back := "Close"
		if sel {
			back = "Categories"
			if m.direct {
				back = "HUD"
			}
		}
		o.Prompts = []settings.Prompt{
			pr(0, g(settings.B), back, true),
			pr(1, g(settings.A), "Select", len(m.Current().Items) > 0),
			pr(2, g(settings.L)+"/"+g(settings.R), "Tab", true),
		}
	}
	return o
}

func returnName(f Focus) string {
	if f.Column == Categories {
		return "categories"
	}
	return "list row " + itoa(f.Row)
}
