// Package settings is the pure Settings draft model: a draft compared against
// the latest successful Apply. It never imports Ebitengine and reads no clock.
package settings

import (
	"errors"
	"fmt"
	"strings"
)

// Kind is how a row is edited.
type Kind int

const (
	Slider Kind = iota
	Choice
	Toggle
)

// SliderStep is the change of one left/right step on a slider.
const SliderStep = 5

// The full audio page and Trip settings start with the same mix.
const (
	DefaultMaster  = 90
	DefaultMusic   = 70
	DefaultEffects = 80
)

// Row is one fixture setting. Its ID is qualified as category.row.
type Row struct {
	ID      string
	Label   string
	Kind    Kind
	Options []string // Choice and Toggle labels
	Default int
}

// Category is an ordered group of rows.
type Category struct {
	ID    string
	Label string
	Rows  []Row
}

var onOff = []string{"Off", "On"}

// Fixture returns the six categories in study order. Simulated options are
// fixtures only; both reductions start Off.
func Fixture() []Category {
	return []Category{
		{"display", "Display", []Row{
			{"display.resolution", "Resolution", Choice, []string{"1280 × 720", "1920 × 1080", "2560 × 1440"}, 1},
			{"display.window_mode", "Window mode", Choice, []string{"Fullscreen", "Windowed"}, 0},
			{"display.ui_scale", "UI scale", Choice, []string{"90%", "100%", "110%", "125%"}, 1},
			{"display.brightness", "Brightness", Slider, nil, 80},
		}},
		{"audio", "Audio", []Row{
			{"audio.master", "Master volume", Slider, nil, DefaultMaster},
			{"audio.music", "Music", Slider, nil, DefaultMusic},
			{"audio.effects", "Sound effects", Slider, nil, DefaultEffects},
			{"audio.ambience", "Ambience", Slider, nil, 65},
		}},
		{"controls", "Controls", []Row{
			{"controls.prompts", "Button prompts", Choice, []string{"Auto", "Controller", "Keyboard"}, 0},
			{"controls.vibration", "Vibration", Slider, nil, 70},
			{"controls.jump", "Jump", Choice, []string{"B", "A", "X", "Y"}, 0},
			{"controls.interact", "Interact", Choice, []string{"B", "A", "X", "Y"}, 1},
			{"controls.dead_zone", "Stick dead zone", Slider, nil, 15},
		}},
		{"gameplay", "Gameplay", []Row{
			{"gameplay.damage_numbers", "Damage numbers", Toggle, onOff, 1},
			{"gameplay.auto_pickup", "Auto pickup", Toggle, onOff, 1},
			{"gameplay.loot_filter", "Loot filter", Choice, []string{"All items", "Uncommon and up", "Rare and up"}, 0},
			{"gameplay.interactions", "Interactions", Choice, []string{"Press", "Hold"}, 0},
		}},
		{"interface", "Interface", []Row{
			{"interface.self", "Your effects", Slider, nil, 100},
			{"interface.party", "Party effects", Slider, nil, 70},
			{"interface.others", "Other players’ effects", Slider, nil, 30},
			{"interface.minimap", "Minimap", Toggle, onOff, 1},
			{"interface.quest_tracker", "Quest tracker", Toggle, onOff, 1},
			{"interface.chat", "Chat", Toggle, onOff, 1},
		}},
		{"accessibility", "Accessibility", []Row{
			{"accessibility.colour_cues", "Colour cues", Choice, []string{"Standard", "High contrast", "Symbols"}, 0},
			{"accessibility.reduce_flashing", "Reduce flashing", Toggle, onOff, 0},
			{"accessibility.text_size", "Text size", Choice, []string{"Small", "Standard", "Large"}, 1},
			{"accessibility.screen_shake", "Screen shake", Slider, nil, 50},
			{"accessibility.reduce_motion", "Reduce motion", Toggle, onOff, 0},
		}},
	}
}

// Model is one Settings session's state: the draft, the baseline from the
// latest successful Apply, focus and the independent manual pause.
type Model struct {
	cats     []Category
	index    map[string]int // row ID -> flat index
	rows     []Row
	draft    []int
	baseline []int

	// Focus is the focused row ID. It starts at interface.self.
	Focus string
	// ManualPause is the player's pause preference. It is not part of the draft.
	ManualPause bool
	// ApplyHook, when set, is called with the draft on Apply. A non-nil error
	// fails the Apply and leaves the baseline untouched.
	ApplyHook func(values map[string]int) error
}

// ErrUnknownRow is returned for an ID that is not in the fixture.
var ErrUnknownRow = errors.New("settings: unknown row")

// New starts a fresh session at the fixture defaults, applied and clean.
func New() *Model { return NewWith(Fixture()) }

// NewWith starts a session on custom categories, such as an empty one. Focus
// is interface.self when it exists, otherwise the first row.
func NewWith(cats []Category) *Model {
	m := &Model{cats: cats, index: map[string]int{}}
	for _, c := range m.cats {
		for _, r := range c.Rows {
			m.index[r.ID] = len(m.rows)
			m.rows = append(m.rows, r)
			m.draft = append(m.draft, r.Default)
		}
	}
	m.baseline = append([]int(nil), m.draft...)
	if _, ok := m.index["interface.self"]; ok {
		m.Focus = "interface.self"
	} else if len(m.rows) > 0 {
		m.Focus = m.rows[0].ID
	}
	return m
}

// AtDefaults reports whether every draft row of a category is at its default.
func (m *Model) AtDefaults(catID string) bool {
	for _, c := range m.cats {
		if c.ID == catID {
			for _, r := range c.Rows {
				if m.draft[m.index[r.ID]] != r.Default {
					return false
				}
			}
		}
	}
	return true
}

// Categories returns the fixture categories in order.
func (m *Model) Categories() []Category { return m.cats }

func (m *Model) at(id string) (int, error) {
	i, ok := m.index[id]
	if !ok {
		return 0, fmt.Errorf("%w: %q", ErrUnknownRow, id)
	}
	return i, nil
}

func (m *Model) bounds(r Row) (lo, hi int) {
	switch r.Kind {
	case Slider:
		return 0, 100
	default:
		return 0, len(r.Options) - 1
	}
}

// Value returns the draft value of a row, or 0 for an unknown ID.
func (m *Model) Value(id string) int {
	if i, err := m.at(id); err == nil {
		return m.draft[i]
	}
	return 0
}

// AppliedValue returns the baseline value of a row.
func (m *Model) AppliedValue(id string) int {
	if i, err := m.at(id); err == nil {
		return m.baseline[i]
	}
	return 0
}

// Set clamps and stores a draft value.
func (m *Model) Set(id string, v int) error {
	i, err := m.at(id)
	if err != nil {
		return err
	}
	lo, hi := m.bounds(m.rows[i])
	m.draft[i] = min(max(v, lo), hi)
	return nil
}

// Step moves a row by dir (-1 or +1): sliders by SliderStep, clamped; choices
// and toggles wrap.
func (m *Model) Step(id string, dir int) error {
	i, err := m.at(id)
	if err != nil {
		return err
	}
	r := m.rows[i]
	if r.Kind == Slider {
		return m.Set(id, m.draft[i]+dir*SliderStep)
	}
	n := len(r.Options)
	m.draft[i] = ((m.draft[i]+dir)%n + n) % n
	return nil
}

// Dirty reports whether the entire draft differs from the baseline.
func (m *Model) Dirty() bool {
	for i := range m.draft {
		if m.draft[i] != m.baseline[i] {
			return true
		}
	}
	return false
}

// DirtyCategory reports whether any row of one category differs.
func (m *Model) DirtyCategory(catID string) bool {
	for i, r := range m.rows {
		if strings.HasPrefix(r.ID, catID+".") && m.draft[i] != m.baseline[i] {
			return true
		}
	}
	return false
}

// CanUndo is true only while the draft differs from the baseline.
func (m *Model) CanUndo() bool { return m.Dirty() }

// Undo copies the baseline into the draft. It does nothing when clean and
// returns whether it changed anything. Focus is unchanged.
func (m *Model) Undo() bool {
	if !m.Dirty() {
		return false
	}
	copy(m.draft, m.baseline)
	return true
}

// Apply makes the draft the new baseline. If ApplyHook fails, the draft and
// baseline are left as they were and the error is returned.
func (m *Model) Apply() error {
	if m.ApplyHook != nil {
		if err := m.ApplyHook(m.draftMap()); err != nil {
			return err
		}
	}
	copy(m.baseline, m.draft)
	return nil
}

func (m *Model) draftMap() map[string]int {
	out := make(map[string]int, len(m.draft))
	for i, r := range m.rows {
		out[r.ID] = m.draft[i]
	}
	return out
}

// DefaultsCategory resets only one category's draft rows to their defaults.
func (m *Model) DefaultsCategory(catID string) error {
	found := false
	for _, c := range m.cats {
		if c.ID != catID {
			continue
		}
		found = true
		for _, r := range c.Rows {
			m.draft[m.index[r.ID]] = r.Default
		}
	}
	if !found {
		return fmt.Errorf("%w: category %q", ErrUnknownRow, catID)
	}
	return nil
}

// Reopen ends the session and starts the next one from the applied values.
// Unapplied draft edits are dropped, focus returns to interface.self, and the
// manual pause preference is kept.
func (m *Model) Reopen() {
	copy(m.draft, m.baseline)
	m.Focus = "interface.self"
}

// TogglePause flips the manual pause. It never touches the draft.
func (m *Model) TogglePause() { m.ManualPause = !m.ManualPause }

// Still reports whether either reduction forces the preview still.
func (m *Model) Still() bool {
	return m.Value("accessibility.reduce_flashing") == 1 || m.Value("accessibility.reduce_motion") == 1
}
