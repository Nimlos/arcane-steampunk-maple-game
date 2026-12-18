package settings

import (
	"math/bits"
	"strings"
)

// Buttons is a set of semantic buttons held in one tick. cmd/game turns raw
// keyboard and gamepad state into this set through a Profile.
type Buttons uint16

// The semantic buttons. Up..Right are the d-pad and arrow keys.
const (
	Up Buttons = 1 << iota
	Down
	Left
	Right
	A  // enter a category, or Apply on a row
	B  // retreat one level
	X  // Undo
	Y  // category Defaults
	ZR // manual preview pause
	L  // previous tab request
	R  // next tab request
	Close
)

const (
	dirMask    = Up | Down | Left | Right
	actionMask = A | B | X | Y | ZR | L | R | Close
)

// Input is one tick of player input. The zero value is a connected device with
// nothing held.
type Input struct {
	Held         Buttons
	StickX       float64 // -1..1, right positive
	StickY       float64 // -1..1, down positive
	Disconnected bool
}

// Repeat timing in ticks held: act at 0, then at RepeatDelay, then every RepeatEvery.
const (
	RepeatDelay = 21
	RepeatEvery = 6
	// StickThreshold is the deflection that counts as a direction.
	StickThreshold = 0.5
	// PreviewLoop is the preview loop length and PreviewHold the phase held
	// while paused or reduced.
	PreviewLoop = 108
	PreviewHold = 21
	// List geometry in native pixels.
	CardPitch  = 43
	CardHeight = 39
	ListView   = 211
)

// Level is the focus level.
type Level int

const (
	LevelRow Level = iota
	LevelCategory
)

// Dest is a navigation request that leaves Settings.
type Dest int

const (
	DestNone Dest = iota
	DestBack
	DestPrevTab
	DestNextTab
	DestClose
)

// ModalKind names the open dialog.
type ModalKind int

const (
	ModalNone ModalKind = iota
	ModalDefaults
	ModalUndo
	ModalLeave
)

// Modal is the read-only view of the open dialog.
type Modal struct {
	Kind     ModalKind
	Options  []string
	Selected int
}

// Preview is the read-only input for the combat preview.
type Preview struct {
	Phase               int // 0..107, held at PreviewHold while Paused
	Paused              bool
	Still               bool
	Self, Party, Others int
}

type dir int

const (
	dirNone dir = iota
	dirUp
	dirDown
	dirLeft
	dirRight
)

type focus struct {
	level Level
	cat   int
}

// Session is one Settings visit: the Model plus focus levels, memory, input
// repeat, dialogs and pending navigation. It never reads devices or clocks.
type Session struct {
	M       *Model
	Profile *Profile

	level   Level
	cat     int
	rowMem  map[string]string
	offMem  map[string]int
	unavail map[string]string

	modal    Modal
	modalCat int
	pending  Dest
	invoker  focus
	err      error

	phase int

	started    bool
	prev       Buttons
	latch      Buttons
	axisLock   int // 0 none, 1 horizontal, 2 vertical
	dir        dir
	dirHeld    int
	dirLatched bool
}

// NewSession opens Settings on Interface, Your effects, at the row level.
func NewSession(p *Profile) *Session {
	return newSession(New(), p)
}

// NewSessionWith opens a session on a custom model.
func NewSessionWith(m *Model, p *Profile) *Session { return newSession(m, p) }

func newSession(m *Model, p *Profile) *Session {
	if p == nil {
		p = Controller
	}
	s := &Session{M: m, Profile: p}
	s.reset()
	return s
}

func (s *Session) reset() {
	s.rowMem = map[string]string{}
	s.offMem = map[string]int{}
	if s.unavail == nil {
		s.unavail = map[string]string{}
	}
	s.cat = 0
	for i, c := range s.M.cats {
		if c.ID == "interface" {
			s.cat = i
		}
	}
	s.level = LevelRow
	if len(s.M.cats) == 0 || len(s.M.cats[s.cat].Rows) == 0 {
		s.level = LevelCategory
	}
	s.modal, s.pending, s.err = Modal{}, DestNone, nil
	s.phase = 0
	s.started = false
	s.syncFocus()
}

// Reopen starts the next visit: unapplied edits drop, focus returns to
// interface.self and the manual pause is kept. Held buttons must be released.
func (s *Session) Reopen() {
	s.M.Reopen()
	s.reset()
}

// SetUnavailable marks a row as not editable, with the reason to show.
func (s *Session) SetUnavailable(id, reason string) {
	if reason == "" {
		delete(s.unavail, id)
		return
	}
	s.unavail[id] = reason
}

// Unavailable returns why a row cannot be edited, or "".
func (s *Session) Unavailable(id string) string { return s.unavail[id] }

// Level returns the focus level.
func (s *Session) Level() Level { return s.level }

// Category returns the focused category ID, or "" if there are none.
func (s *Session) Category() string {
	if s.cat >= len(s.M.cats) {
		return ""
	}
	return s.M.cats[s.cat].ID
}

// FocusID is the stable focused item: "category:<id>" at the category level,
// otherwise the row ID.
func (s *Session) FocusID() string {
	if s.level == LevelCategory {
		return "category:" + s.Category()
	}
	return s.M.Focus
}

// RememberedRow returns the row focus restored when a category is entered.
func (s *Session) RememberedRow(catID string) string {
	if id, ok := s.rowMem[catID]; ok {
		return id
	}
	for _, c := range s.M.cats {
		if c.ID == catID && len(c.Rows) > 0 {
			return c.Rows[0].ID
		}
	}
	return ""
}

// ListOffset is the remembered vertical offset of a category's list in native
// pixels, with every card at the standard pitch.
func (s *Session) ListOffset(catID string) int { return s.offMem[catID] }

// Pending is the destination held while a dialog is open, or DestNone.
func (s *Session) Pending() Dest { return s.pending }

// Err is the last Apply failure, kept until the next successful action or cancel.
func (s *Session) Err() error { return s.err }

// Modal returns the open dialog, or a zero Modal.
func (s *Session) Modal() Modal {
	m := s.modal
	m.Options = append([]string(nil), m.Options...)
	return m
}

// Preview returns the preview inputs. Intensity edits show immediately.
func (s *Session) Preview() Preview {
	return Preview{
		Phase:  s.phase,
		Paused: s.Paused(), Still: s.M.Still(),
		Self: s.M.Value("interface.self"), Party: s.M.Value("interface.party"), Others: s.M.Value("interface.others"),
	}
}

// Paused is true under manual pause or either reduction.
func (s *Session) Paused() bool { return s.M.ManualPause || s.M.Still() }

// Latched returns the buttons that must be released before they act again.
// The gameplay gate keeps suppressing them after close.
func (s *Session) Latched() Buttons { return s.latch }

func (s *Session) rows() []Row {
	if s.cat >= len(s.M.cats) {
		return nil
	}
	return s.M.cats[s.cat].Rows
}

func (s *Session) rowIndex() int {
	for i, r := range s.rows() {
		if r.ID == s.M.Focus {
			return i
		}
	}
	return 0
}

func (s *Session) syncFocus() {
	if id := s.RememberedRow(s.Category()); id != "" {
		s.M.Focus = id
	}
}

// ContentHeight is the list height of n standard cards.
func ContentHeight(n int) int {
	if n == 0 {
		return 0
	}
	return n*CardPitch - (CardPitch - CardHeight)
}

func (s *Session) remember() {
	rows := s.rows()
	if len(rows) == 0 {
		return
	}
	cat := s.Category()
	i := s.rowIndex()
	s.rowMem[cat] = rows[i].ID
	off := s.offMem[cat]
	top := i * CardPitch
	if top < off {
		off = top
	}
	if top+CardHeight > off+ListView {
		off = top + CardHeight - ListView
	}
	s.offMem[cat] = min(max(off, 0), max(ContentHeight(len(rows))-ListView, 0))
}

// boundary requires every held button and direction to be released.
func (s *Session) boundary(held Buttons) {
	s.latch |= held & actionMask
	s.dirLatched = s.dir != dirNone
	s.dirHeld = 0
}

func (s *Session) direction(in Input) dir {
	x, y := 0, 0
	if in.Held&Left != 0 {
		x--
	}
	if in.Held&Right != 0 {
		x++
	}
	if in.Held&Up != 0 {
		y--
	}
	if in.Held&Down != 0 {
		y++
	}
	fx, fy := float64(x), float64(y)
	if x == 0 && in.StickX >= StickThreshold || in.StickX <= -StickThreshold && x == 0 {
		fx = in.StickX
	}
	if y == 0 && in.StickY >= StickThreshold || in.StickY <= -StickThreshold && y == 0 {
		fy = in.StickY
	}
	ax, ay := abs(fx), abs(fy)
	hx, hy := ax >= StickThreshold, ay >= StickThreshold
	if !hx && !hy {
		s.axisLock = 0
		return dirNone
	}
	if s.axisLock == 0 {
		switch {
		case hx && (!hy || ax > ay):
			s.axisLock = 1
		default:
			s.axisLock = 2
		}
	}
	if s.axisLock == 1 {
		switch {
		case hx && fx < 0:
			return dirLeft
		case hx:
			return dirRight
		}
		return dirNone
	}
	switch {
	case hy && fy < 0:
		return dirUp
	case hy:
		return dirDown
	}
	return dirNone
}

func abs(f float64) float64 {
	if f < 0 {
		return -f
	}
	return f
}

func fires(h int) bool {
	return h == 0 || h == RepeatDelay || (h > RepeatDelay && (h-RepeatDelay)%RepeatEvery == 0)
}

// Step advances one tick with the player's input and returns a navigation
// request when Settings should be left. It returns DestNone otherwise, and
// returns each destination exactly once.
func (s *Session) Step(in Input) Dest {
	if s.Paused() {
		s.phase = PreviewHold
	} else {
		s.phase = (s.phase + 1) % PreviewLoop
	}
	if in.Disconnected {
		s.started = false
		s.prev, s.dir, s.dirHeld = 0, dirNone, 0
		s.axisLock = 0
		return DestNone
	}
	held := in.Held & actionMask
	d := s.direction(in)
	if !s.started {
		s.started = true
		s.latch = held
		s.prev = held
		s.dir = d
		s.dirLatched = d != dirNone
		s.dirHeld = 0
		return DestNone
	}
	s.latch &= held
	edges := held &^ s.prev &^ s.latch
	s.prev = held

	if d != s.dir {
		s.dir, s.dirHeld = d, 0
		if d == dirNone {
			s.dirLatched = false
		}
	} else if d != dirNone {
		s.dirHeld++
	}
	fresh := d != dirNone && s.dirHeld == 0 && !s.dirLatched
	act := d != dirNone && !s.dirLatched && fires(s.dirHeld)

	n := bits.OnesCount16(uint16(edges))
	if fresh {
		n++
	}
	if n > 1 {
		s.latch |= held
		s.dirLatched = d != dirNone
		return DestNone
	}
	if edges != 0 {
		return s.action(edges, held)
	}
	if act {
		return s.move(d, held, fresh)
	}
	return DestNone
}

func (s *Session) leave(dest Dest, held Buttons) Dest {
	s.boundary(held)
	if s.M.Dirty() {
		s.pending = dest
		s.invoker = focus{s.level, s.cat}
		s.modal = Modal{Kind: ModalLeave, Options: []string{"Keep editing", "Apply and leave", "Discard and leave"}}
		s.err = nil
		return DestNone
	}
	return dest
}

func (s *Session) action(b, held Buttons) Dest {
	if s.modal.Kind != ModalNone {
		return s.modalAction(b, held)
	}
	switch b {
	case B:
		if s.level == LevelRow {
			s.level = LevelCategory
			s.boundary(held)
			return DestNone
		}
		return s.leave(DestBack, held)
	case L:
		return s.leave(DestPrevTab, held)
	case R:
		return s.leave(DestNextTab, held)
	case Close:
		return s.leave(DestClose, held)
	case A:
		if s.level == LevelCategory {
			s.enter(held)
			return DestNone
		}
		if s.M.Dirty() {
			if err := s.M.Apply(); err != nil {
				s.err = err
			} else {
				s.err = nil
			}
		}
	case X:
		if !s.M.CanUndo() {
			return DestNone
		}
		if s.dirtyCategories() > 1 {
			s.open(ModalUndo, held, []string{"Cancel", "Undo all"})
		} else {
			s.M.Undo()
			s.err = nil
		}
	case Y:
		cat := s.Category()
		if cat == "" || s.M.AtDefaults(cat) {
			return DestNone
		}
		if s.M.DirtyCategory(cat) {
			s.modalCat = s.cat
			s.open(ModalDefaults, held, []string{"Cancel", "Reset category"})
		} else {
			s.M.DefaultsCategory(cat)
		}
	case ZR:
		if !s.M.Still() {
			s.M.TogglePause()
		}
	}
	return DestNone
}

func (s *Session) open(k ModalKind, held Buttons, opts []string) {
	s.invoker = focus{s.level, s.cat}
	s.modal = Modal{Kind: k, Options: opts}
	s.boundary(held)
}

func (s *Session) dirtyCategories() int {
	n := 0
	for _, c := range s.M.cats {
		if s.M.DirtyCategory(c.ID) {
			n++
		}
	}
	return n
}

func (s *Session) enter(held Buttons) {
	if len(s.rows()) == 0 {
		return
	}
	s.level = LevelRow
	s.syncFocus()
	s.boundary(held)
}

func (s *Session) closeModal(held Buttons) {
	s.modal = Modal{}
	s.level, s.cat = s.invoker.level, s.invoker.cat
	s.syncFocus()
	s.boundary(held)
}

func (s *Session) modalAction(b, held Buttons) Dest {
	k := s.modal.Kind
	switch b {
	case B:
		s.pending, s.err = DestNone, nil
		s.closeModal(held)
	case A:
		sel := s.modal.Selected
		switch {
		case sel == 0:
			s.pending, s.err = DestNone, nil
			s.closeModal(held)
		case k == ModalDefaults:
			s.M.DefaultsCategory(s.M.cats[s.modalCat].ID)
			s.closeModal(held)
		case k == ModalUndo:
			s.M.Undo()
			s.closeModal(held)
		case k == ModalLeave:
			if sel == 1 {
				if err := s.M.Apply(); err != nil {
					s.err = err
					s.boundary(held)
					return DestNone
				}
			} else {
				s.M.Undo()
			}
			dest := s.pending
			s.pending, s.err = DestNone, nil
			s.closeModal(held)
			return dest
		}
	}
	return DestNone
}

func (s *Session) move(d dir, held Buttons, fresh bool) Dest {
	if s.modal.Kind != ModalNone {
		if !fresh {
			return DestNone
		}
		n := len(s.modal.Options)
		switch d {
		case dirLeft, dirUp:
			s.modal.Selected = max(s.modal.Selected-1, 0)
		default:
			s.modal.Selected = min(s.modal.Selected+1, n-1)
		}
		return DestNone
	}
	if s.level == LevelCategory {
		return s.moveCategory(d, held, fresh)
	}
	rows := s.rows()
	i := s.rowIndex()
	switch d {
	case dirUp:
		s.M.Focus = rows[max(i-1, 0)].ID
		s.remember()
	case dirDown:
		s.M.Focus = rows[min(i+1, len(rows)-1)].ID
		s.remember()
	default:
		s.adjust(rows[i], d, fresh)
	}
	return DestNone
}

func (s *Session) moveCategory(d dir, held Buttons, fresh bool) Dest {
	switch d {
	case dirUp:
		s.cat = max(s.cat-1, 0)
		s.syncFocus()
	case dirDown:
		s.cat = min(s.cat+1, len(s.M.cats)-1)
		s.syncFocus()
	case dirRight:
		if fresh {
			s.enter(held)
		}
	}
	return DestNone
}

func (s *Session) adjust(r Row, d dir, fresh bool) {
	if s.unavail[r.ID] != "" {
		return
	}
	step := 1
	if d == dirLeft {
		step = -1
	}
	switch r.Kind {
	case Slider:
		s.M.Step(r.ID, step)
	case Toggle:
		if fresh {
			s.M.Set(r.ID, (step+1)/2)
		}
	case Choice:
		if fresh {
			s.M.Step(r.ID, step)
		}
	}
	s.err = nil
}

// Profile maps raw device names to semantic buttons and names the glyphs the
// prompts show. The same Footer comes from both profiles; only glyphs differ.
type Profile struct {
	Name   string
	Bind   map[string]Buttons // lower-case "key:..." or "gamepad:..." names
	Glyph  map[Buttons]string
	Adjust string // glyph for left/right adjustment
	Move   string
}

// Mask converts raw held input names to semantic buttons. Unknown names are ignored.
func (p *Profile) Mask(raw []string) Buttons {
	var m Buttons
	for _, n := range raw {
		m |= p.Bind[strings.ToLower(n)]
	}
	return m
}

// Controller uses the standard layout: bottom confirm, right cancel. Nintendo
// face positions are not certified here.
var Controller = &Profile{
	Name: "controller",
	Bind: map[string]Buttons{
		"gamepad:up": Up, "gamepad:down": Down, "gamepad:left": Left, "gamepad:right": Right,
		"gamepad:a": A, "gamepad:b": B, "gamepad:x": X, "gamepad:y": Y,
		"gamepad:rt": ZR, "gamepad:lb": L, "gamepad:rb": R, "gamepad:start": Close,
	},
	Glyph:  map[Buttons]string{A: "A", B: "B", X: "X", Y: "Y", ZR: "ZR", L: "L", R: "R", Close: "Start"},
	Adjust: "◀▶", Move: "▲▼",
}

// Keyboard keeps arrows, Enter, Escape/Backspace, Q/E and Tab, with X/Y/Space
// as trial Undo, Defaults and pause keys.
var Keyboard = &Profile{
	Name: "keyboard",
	Bind: map[string]Buttons{
		"key:arrowup": Up, "key:arrowdown": Down, "key:arrowleft": Left, "key:arrowright": Right,
		"key:enter": A, "key:escape": B, "key:backspace": B, "key:x": X, "key:y": Y,
		"key:space": ZR, "key:q": L, "key:e": R, "key:tab": R, "key:f1": Close,
	},
	Glyph:  map[Buttons]string{A: "Enter", B: "Esc", X: "X", Y: "Y", ZR: "Space", L: "Q", R: "E", Close: "F1"},
	Adjust: "◀▶", Move: "▲▼",
}

// Prompt is one fixed footer slot (x = 18 + 121*Slot, y = 340).
type Prompt struct {
	Slot    int
	Glyph   string
	Label   string
	Enabled bool
}

// Footer returns the five footer slots for the current focus, or the dialog's
// two prompts while one is open. Unavailable actions stay in place, disabled.
func (s *Session) Footer() []Prompt {
	g := func(b Buttons) string { return s.Profile.Glyph[b] }
	if s.modal.Kind != ModalNone {
		return []Prompt{
			{0, g(B), s.modal.Options[0], true},
			{1, g(A), "Choose", true},
		}
	}
	cat := s.Category()
	row := s.level == LevelRow
	defaults := cat != "" && !s.M.AtDefaults(cat)
	if row {
		r := s.rows()[s.rowIndex()]
		return []Prompt{
			{0, g(B), "Category", true},
			{1, s.Profile.Adjust, "Adjust", s.unavail[r.ID] == ""},
			{2, g(Y), "Defaults", defaults},
			{3, g(A), "Apply", s.M.Dirty()},
			{4, g(X), "Undo", s.M.CanUndo()},
		}
	}
	return []Prompt{
		{0, g(B), "Back", true},
		{1, g(A), "Select", len(s.rows()) > 0},
		{2, g(Y), "Defaults", defaults},
		{3, g(A), "Apply", false},
		{4, g(X), "Undo", s.M.CanUndo()},
	}
}
