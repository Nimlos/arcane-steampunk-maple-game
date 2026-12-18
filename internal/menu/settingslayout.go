package menu

// The scoped Settings layout. It turns a settings.Session and a fonts.Metrics
// into positioned text runs, pieces with states, clip rectangles and hit
// targets, all in 640 x 360 native pixels and all from one pass, so the
// drawing and the pointer always agree. It reads no device or clock and imports
// no Ebitengine. The Settings route stays inactive until #119 connects it.

import (
	"image"
	"math"

	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/fonts"
	uis "arcanesteampunk/internal/uiparts/settings"
)

// Native geometry from Technical 1 and the #114 study.
const (
	ScreenW, ScreenH = 640, 360

	ListX      = 150 // card left edge
	SetListTop = 86  // list clip top
	ListW      = 175 // card width
	CardGap    = settings.CardPitch - settings.CardHeight
	CardLabel  = 11 // label centre below the card top
	CardValue  = 27 // value line centre below the card top

	TrackX, TrackW = 331, 7
	ThumbX, ThumbW = 332, 5

	PlateX, PlateY0, PlateW, PlateH, PlatePitch = 15, 87, 107, 29, 35

	SliderX            = 159
	SliderY            = 25 // track top below the card top
	PercentRight       = 318
	ChoiceCentre       = 237
	ChevronL, ChevronR = 162, 313

	UndoX, ApplyX, ActionY = 372, 492, 264

	FooterX0, FooterPitch, FooterY = 18, 121, 340
	FooterSlots                    = 5

	WheelStep = settings.CardPitch
)

var (
	// ListClip clips every card run and piece.
	ListClip = image.Rect(ListX, SetListTop, ListX+ListW, SetListTop+settings.ListView)
	// PreviewRect is the rounded combat preview window; its corner radius is PreviewRadius.
	PreviewRect   = image.Rect(371, 80, 371+246, 80+122)
	PlaybackRect  = image.Rect(552, 46, 552+65, 46+21)
	FooterBar     = image.Rect(10, 326, 630, 354)
	topTabNames   = [8]string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"}
	topTabCentres = [8]int{83, 167, 241, 300, 357, 432, 511, 573}
	topTabDivs    = [7]int{126, 210, 270, 331, 385, 478, 541}
)

// PreviewRadius is the corner radius of PreviewRect.
const PreviewRadius = 5

// Align says which point of a run X is.
type Align int

// Alignments.
const (
	AlignLeft Align = iota
	AlignCentre
	AlignRight
)

// SettingsRun is one positioned line of text. X is the snapped left origin and
// Baseline the snapped baseline, both native pixels. Width is the measured
// advance. Clip, when not empty, is the rectangle the run must be drawn in.
type SettingsRun struct {
	Text     string
	Size     float64
	X        int
	Baseline int
	Width    float64
	Role     Role
	Clip     image.Rectangle
}

// SettingsRule is a brass rule with a centre diamond.
type SettingsRule struct{ X, Y, W int }

// SettingsHitKind says what a pointer press on a target does.
type SettingsHitKind int

// Hit kinds.
const (
	HitCategory    SettingsHitKind = iota // select the category plate (Index)
	HitCard                               // focus the row (ID)
	HitAdjust                             // step the row by Dir (choice, toggle)
	HitSlider                             // set the row from x; see SliderValueAt
	HitList                               // wheel region
	HitTrack                              // scrollbar track outside the thumb
	HitThumb                              // scrollbar thumb: begin a drag
	HitPlayback                           // pause or play
	HitUndo                               // Undo changes
	HitApply                              // Apply changes
	HitFooter                             // footer slot (Index)
	HitModalOption                        // dialog option (Index)
	HitTopTab                             // one of the eight tabs (Index); inactive until #119
)

// SettingsHit is one pointer target, in the same pixels as the drawing.
type SettingsHit struct {
	Kind  SettingsHitKind
	Rect  image.Rectangle
	ID    string
	Index int
	Dir   int
}

// SettingsPlate is one category plate on the left pane.
type SettingsPlate struct {
	ID      string
	Rect    image.Rectangle
	Label   SettingsRun
	State   uis.State
	Edited  bool        // the category has unapplied edits
	Diamond image.Point // centre of the stationary edit mark, when Edited
}

// SettingsCard is one setting row. Rect is in screen pixels and may reach outside
// ListClip; Visible is the part inside it, empty when scrolled out.
type SettingsCard struct {
	ID          string
	Kind        uis.Kind
	Rect        image.Rectangle
	Visible     image.Rectangle
	Labels      []SettingsRun
	Value       SettingsRun // value text, or the reason when Unavailable
	Reason      []SettingsRun
	Slider      uis.SliderRects // set for sliders
	Percent     int
	Chevron     [2]image.Rectangle // choice arrows, empty for sliders
	State       uis.State
	Unavailable bool
}

// SettingsScroll is the list scrollbar.
type SettingsScroll struct {
	Track, Thumb image.Rectangle
	Active       bool
	Offset       int
	MaxOffset    int
	Content      int // sum of card heights and gaps
}

// SettingsTopTab is one of the eight screen tabs.
type SettingsTopTab struct {
	Name   string
	Rect   image.Rectangle
	Label  SettingsRun
	Active bool
}

// SettingsPlayback is the 65 x 21 control beside the preview heading.
type SettingsPlayback struct {
	Rect      image.Rectangle
	Label     SettingsRun
	Keycap    image.Rectangle // empty when hidden under Still
	KeycapRun SettingsRun
	State     uis.State
}

// SettingsLane is one actor's slot in the combat preview.
type SettingsLane struct {
	Name    string
	CentreX int
	Percent int
	Plate   image.Rectangle
	Label   SettingsRun
}

// SettingsAction is Undo changes or Apply changes.
type SettingsAction struct {
	ID    string
	Rect  image.Rectangle
	Label SettingsRun
	State uis.State
}

// SettingsFooter is one fixed footer group.
type SettingsFooter struct {
	Slot    int
	Rect    image.Rectangle // the hit rectangle
	Glyph   SettingsRun
	Label   SettingsRun
	Enabled bool
}

// SettingsOption is one dialog button.
type SettingsOption struct {
	Rect  image.Rectangle
	Label SettingsRun
	State uis.State
}

// SettingsDialog is the open dialog; it blocks everything beneath it.
type SettingsDialog struct {
	Kind    settings.ModalKind
	Rect    image.Rectangle
	Title   SettingsRun
	Message []SettingsRun
	Options []SettingsOption
}

// SettingsFrame is everything to draw and hit-test for one Settings tick.
type SettingsFrame struct {
	Panes     [3]image.Rectangle
	Stars     []image.Point
	TopTabs   [8]SettingsTopTab
	TopDivs   []image.Point
	Underline image.Rectangle
	Glint     image.Point
	Title     SettingsRun
	Rules     []SettingsRule
	Plates    []SettingsPlate
	Heading   SettingsRun
	Status    SettingsRun
	Edited    bool // whole draft differs from the last Apply

	CategoryID string
	ListClip   image.Rectangle
	Cards      []SettingsCard
	Empty      bool
	EmptyText  []SettingsRun
	Scroll     SettingsScroll

	PreviewTitle SettingsRun
	Playback     SettingsPlayback
	Preview      settings.Preview
	PreviewRect  image.Rectangle
	Lanes        [3]SettingsLane
	Warning      SettingsRun
	Caption      SettingsRun
	Notice       SettingsRun // set after a failed Apply
	Undo, Apply  SettingsAction

	FooterBar image.Rectangle
	Footer    []SettingsFooter

	Dialog *SettingsDialog // nil when none
	Hits   []SettingsHit   // later entries win
}

// HitAt returns the topmost target at (x,y).
func (f *SettingsFrame) HitAt(x, y int) (SettingsHit, bool) {
	p := image.Pt(x, y)
	for i := len(f.Hits) - 1; i >= 0; i-- {
		if p.In(f.Hits[i].Rect) {
			return f.Hits[i], true
		}
	}
	return SettingsHit{}, false
}

// Focused lists the IDs of every control drawn with the bright outline. It has
// one entry at most; the dialog's selected option counts while a dialog is open.
func (f *SettingsFrame) Focused() []string {
	var out []string
	for _, p := range f.Plates {
		if p.State.Focused {
			out = append(out, "category:"+p.ID)
		}
	}
	for _, c := range f.Cards {
		if c.State.Focused {
			out = append(out, c.ID)
		}
	}
	if f.Playback.State.Focused {
		out = append(out, "playback")
	}
	for _, a := range []SettingsAction{f.Undo, f.Apply} {
		if a.State.Focused {
			out = append(out, a.ID)
		}
	}
	if f.Dialog != nil {
		for i, o := range f.Dialog.Options {
			if o.State.Focused {
				out = append(out, "modal:"+itoa(i))
			}
		}
	}
	return out
}

// SliderValueAt maps a pointer x to a slider value the way the study does: the
// nearest five points, clamped to 0 through 100.
func SliderValueAt(x int) int {
	v := int(math.Floor(float64(x-SliderX)/float64(uis.TrackW)*20+0.5)) * settings.SliderStep
	return min(max(v, 0), 100)
}

func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	s := ""
	for ; n > 0; n /= 10 {
		s = string(rune('0'+n%10)) + s
	}
	return s
}

func round(f float64) int { return int(math.Floor(f + 0.5)) }

// SettingsView holds what the layout remembers between ticks: the metrics, the
// scroll offset of each category in native pixels and the last drag. Values and
// focus stay in the Session, so changing the metrics loses neither.
type SettingsView struct {
	m    fonts.Metrics
	off  map[string]int
	seen map[string]string // category -> focus last brought into view
	last *SettingsFrame
	grab int // pointer offset inside the thumb while dragging
	drag bool
}

// NewSettingsView returns a view that measures with m.
func NewSettingsView(m fonts.Metrics) *SettingsView {
	return &SettingsView{m: m, off: map[string]int{}, seen: map[string]string{}}
}

// SetMetrics swaps the measuring face, for a resize or a language change. The
// next Layout re-wraps every card, recomputes the thumb and keeps the focused
// card in view.
func (v *SettingsView) SetMetrics(m fonts.Metrics) {
	v.m = m
	v.seen = map[string]string{}
	v.drag = false
}

// Offset returns the scroll offset of a category.
func (v *SettingsView) Offset(cat string) int { return v.off[cat] }

// Last returns the frame from the latest Layout, or nil.
func (v *SettingsView) Last() *SettingsFrame { return v.last }

func (v *SettingsView) lineH(size float64) int { return int(math.Ceil(v.m.LineHeight(size))) }

// run positions text so that its anchor point and vertical centre land on
// (x, cy). Origins are snapped once.
func (v *SettingsView) run(s string, size float64, x, cy int, a Align, r Role) SettingsRun {
	adv := v.m.Advance(s, size)
	left := float64(x)
	switch a {
	case AlignCentre:
		left -= adv / 2
	case AlignRight:
		left -= adv
	}
	base := float64(cy) + (v.m.Ascent(size)-v.m.Descent(size))/2
	return SettingsRun{Text: s, Size: size, X: round(left), Baseline: round(base), Width: adv, Role: r}
}

// Layout builds the frame for the session. It changes only the view's scroll
// memory, never the session.
func (v *SettingsView) Layout(s *settings.Session) *SettingsFrame {
	f := &SettingsFrame{ListClip: ListClip, FooterBar: FooterBar, PreviewRect: PreviewRect}
	f.Panes = [3]image.Rectangle(uis.Panels())
	modal := s.Modal()
	blocked := modal.Kind != settings.ModalNone
	rowLevel := s.Level() == settings.LevelRow

	for _, p := range f.Panes {
		for _, x := range []int{p.Min.X + 9, p.Max.X - 9} {
			for _, y := range []int{44, 304} {
				f.Stars = append(f.Stars, image.Pt(x, y))
			}
		}
	}
	v.topTabs(f)

	f.Title = v.run("Settings", 17, 68, 58, AlignCentre, RoleGold)
	f.Rules = []SettingsRule{{18, 76, 101}, {153, 76, 182}}
	f.Edited = s.M.Dirty()
	f.Plates = v.plates(s, blocked, rowLevel, f)

	cats := s.M.Categories()
	var cat settings.Category
	for _, c := range cats {
		if c.ID == s.Category() {
			cat = c
		}
	}
	f.CategoryID = cat.ID
	f.Heading = v.run(cat.Label, 16, 154, 57, AlignLeft, RoleGold)
	st, role := "Applied", RoleMint
	if f.Edited {
		st, role = "Edited", RoleGold
	}
	f.Status = v.run(st, 11, 336, 57, AlignRight, role)

	v.list(s, f, cat, blocked, rowLevel)
	v.preview(s, f, blocked)
	v.footer(s, f)
	if blocked {
		v.dialog(s, f, modal)
	}
	v.hits(f, blocked)
	v.last = f
	return f
}

func (v *SettingsView) topTabs(f *SettingsFrame) {
	edges := []int{36}
	edges = append(edges, topTabDivs[:]...)
	edges = append(edges, 604)
	for i, n := range topTabNames {
		active := i == 7
		r := RoleText
		if active {
			r = RoleGold
		}
		f.TopTabs[i] = SettingsTopTab{
			Name: n, Active: active,
			Rect:  image.Rect(edges[i], 1, edges[i+1], 30),
			Label: v.run(n, fonts.SizeTab, topTabCentres[i], 12, AlignCentre, r),
		}
	}
	for _, x := range topTabDivs {
		f.TopDivs = append(f.TopDivs, image.Pt(x, 12))
	}
	f.Underline = image.Rect(546, 23, 600, 24)
	f.Glint = image.Pt(573, 24)
}

func (v *SettingsView) plates(s *settings.Session, blocked, rowLevel bool, f *SettingsFrame) []SettingsPlate {
	var out []SettingsPlate
	for j, c := range s.M.Categories() {
		r := image.Rect(PlateX, PlateY0+PlatePitch*j, PlateX+PlateW, PlateY0+PlatePitch*j+PlateH)
		cur := c.ID == s.Category()
		p := SettingsPlate{
			ID: c.ID, Rect: r, Edited: s.M.DirtyCategory(c.ID),
			Label: v.run(c.Label, fonts.SizeTab, r.Min.X+PlateW/2, r.Min.Y+PlateH/2-1, AlignCentre, RoleText),
		}
		p.State = uis.State{
			Focused:  cur && !rowLevel && !blocked,
			Retained: cur && (rowLevel || blocked),
		}
		if cur {
			p.Label.Role = RoleGold
		}
		if p.Edited {
			p.State.Draft = uis.Edited
			p.Diamond = image.Pt(r.Max.X-11, r.Min.Y+PlateH/2-1)
		}
		out = append(out, p)
	}
	return out
}

// list lays out the cards and the scrollbar of the current category.
func (v *SettingsView) list(s *settings.Session, f *SettingsFrame, cat settings.Category, blocked, rowLevel bool) {
	lh12, lh11 := v.lineH(fonts.SizeLabel), v.lineH(fonts.SizeValue)
	type pos struct{ top, h int }
	var ps []pos
	y := 0
	f.Cards = make([]SettingsCard, len(cat.Rows))
	labels := make([][]string, len(cat.Rows))
	reasons := make([][]string, len(cat.Rows))
	for i, r := range cat.Rows {
		labels[i] = fonts.Wrap(v.m, r.Label, fonts.SizeLabel, fonts.LabelWidth)
		if len(labels[i]) == 0 {
			labels[i] = []string{""}
		}
		h := settings.CardHeight + (len(labels[i])-1)*lh12
		if why := s.Unavailable(r.ID); why != "" {
			reasons[i] = fonts.Wrap(v.m, why, fonts.SizeValue, fonts.LabelWidth)
			h += (len(reasons[i]) - 1) * lh11
		}
		ps = append(ps, pos{y, h})
		y += h + CardGap
	}
	content := 0
	if len(ps) > 0 {
		content = y - CardGap
	}
	maxOff := max(content-settings.ListView, 0)

	off := v.off[cat.ID]
	if rowLevel && !blocked || v.seen[cat.ID] == "" && len(ps) > 0 {
		if fid := s.M.Focus; fid != v.seen[cat.ID] {
			for i, r := range cat.Rows {
				if r.ID == fid {
					if ps[i].top < off {
						off = ps[i].top
					}
					if ps[i].top+ps[i].h > off+settings.ListView {
						off = ps[i].top + ps[i].h - settings.ListView
					}
				}
			}
			v.seen[cat.ID] = fid
		}
	}
	off = min(max(off, 0), maxOff)
	v.off[cat.ID] = off

	for i, r := range cat.Rows {
		top := SetListTop + ps[i].top - off
		c := &f.Cards[i]
		c.ID = r.ID
		c.Rect = image.Rect(ListX, top, ListX+ListW, top+ps[i].h)
		c.Visible = c.Rect.Intersect(ListClip)
		extra := (len(labels[i]) - 1) * lh12
		for k, l := range labels[i] {
			run := v.run(l, fonts.SizeLabel, 158, top+CardLabel+k*lh12, AlignLeft, RoleText)
			run.Clip = ListClip
			c.Labels = append(c.Labels, run)
		}
		vy := top + CardValue + extra
		val := s.M.Value(r.ID)
		focus := rowLevel && !blocked && s.M.Focus == r.ID
		c.State = uis.State{Focused: focus, Retained: blocked && rowLevel && s.M.Focus == r.ID}
		if val != s.M.AppliedValue(r.ID) {
			c.State.Draft = uis.Edited
		}
		if focus || c.State.Retained {
			for k := range c.Labels {
				c.Labels[k].Role = RoleGold
			}
		}
		switch {
		case r.Kind == settings.Slider:
			c.Kind, c.Percent = uis.Card, val
			c.Slider = uis.SliderAt(SliderX, top+SliderY+extra, val)
			c.Value = v.run(itoa(val)+"%", fonts.SizeValue, PercentRight, vy, AlignRight, RoleText)
		case r.Kind == settings.Toggle:
			c.Kind, c.State.On = uis.Toggle, val == 1
			c.Value = v.run(r.Options[val], fonts.SizeValue, ChoiceCentre, vy, AlignCentre, RoleMint)
			c.Chevron = chevrons(vy)
		default:
			c.Kind = uis.Choice
			c.Value = v.run(r.Options[val], fonts.SizeValue, ChoiceCentre, vy, AlignCentre, RoleMint)
			c.Chevron = chevrons(vy)
		}
		if why := s.Unavailable(r.ID); why != "" {
			c.Unavailable, c.State.Disabled = true, true
			c.Slider, c.Chevron, c.Percent = uis.SliderRects{}, [2]image.Rectangle{}, 0
			c.Value = SettingsRun{}
			for k, l := range reasons[i] {
				run := v.run(l, fonts.SizeValue, 158, vy+k*lh11, AlignLeft, RoleSecondary)
				run.Clip = ListClip
				c.Reason = append(c.Reason, run)
			}
		}
		if !c.Value.Clipped() {
			c.Value.Clip = ListClip
		}
	}

	f.Scroll = scrollbar(content, off, maxOff)
	if len(cat.Rows) == 0 {
		f.Empty = true
		for k, l := range fonts.Wrap(v.m, "Nothing to adjust here.", fonts.SizeLabel, fonts.LabelWidth) {
			f.EmptyText = append(f.EmptyText,
				v.run(l, fonts.SizeLabel, ChoiceCentre, SetListTop+settings.ListView/2+k*lh12, AlignCentre, RoleSecondary))
		}
	}
}

// Clipped reports whether the run already carries a clip.
func (r SettingsRun) Clipped() bool { return !r.Clip.Empty() }

func chevrons(cy int) [2]image.Rectangle {
	return [2]image.Rectangle{
		image.Rect(ChevronL-4, cy-5, ChevronL+5, cy+6),
		image.Rect(ChevronR-4, cy-5, ChevronR+5, cy+6),
	}
}

// ThumbLength is the grip height for a list of the given content height: the
// visible share counted with one gap on each side, so six standard cards give
// 5/6 of the rail. It is clamped between the minimum grip and the rail, and the
// full rail when the content fits.
func ThumbLength(content int) int {
	rail := settings.ListView
	if content <= rail {
		return rail
	}
	n := round(float64(rail) * float64(rail+CardGap) / float64(content+CardGap))
	return min(max(n, uiMinThumb), rail)
}

const uiMinThumb = MinThumb

func scrollbar(content, off, maxOff int) SettingsScroll {
	rail := settings.ListView
	sc := SettingsScroll{
		Track:  image.Rect(TrackX, SetListTop, TrackX+TrackW, SetListTop+rail),
		Offset: off, MaxOffset: maxOff, Content: content, Active: maxOff > 0,
	}
	n := ThumbLength(content)
	top := 0
	if maxOff > 0 {
		travel := rail - n
		top = (2*off*travel + maxOff) / (2 * maxOff)
	}
	sc.Thumb = image.Rect(ThumbX, SetListTop+top, ThumbX+ThumbW, SetListTop+top+n)
	return sc
}

// OffsetForThumbTop is the inverse of the thumb position: the scroll offset
// whose thumb top sits at y. It is clamped to 0 through MaxOffset and rounded
// once, so a drag, a click and the wheel share bounds.
func (sc SettingsScroll) OffsetForThumbTop(y int) int {
	travel := sc.Track.Dy() - sc.Thumb.Dy()
	if travel <= 0 || sc.MaxOffset == 0 {
		return 0
	}
	d := min(max(y-sc.Track.Min.Y, 0), travel)
	return (2*d*sc.MaxOffset + travel) / (2 * travel)
}

// ScrollBy moves the current list by px, clamped to its bounds. It is the
// wheel and the track click. The caller calls Layout again.
func (v *SettingsView) ScrollBy(px int) {
	f := v.last
	if f == nil || !f.Scroll.Active {
		return
	}
	v.off[f.CategoryID] = min(max(f.Scroll.Offset+px, 0), f.Scroll.MaxOffset)
}

// Wheel scrolls one card for each notch, positive dy down.
func (v *SettingsView) Wheel(dy int) {
	switch {
	case dy > 0:
		v.ScrollBy(WheelStep)
	case dy < 0:
		v.ScrollBy(-WheelStep)
	}
}

// Press handles a pointer press on the scrollbar. A press on the thumb begins a
// drag; a press on the track outside it scrolls one card toward the pointer.
// It reports whether the scrollbar took the press.
func (v *SettingsView) Press(x, y int) bool {
	f := v.last
	if f == nil || !f.Scroll.Active {
		return false
	}
	h, ok := f.HitAt(x, y)
	if !ok {
		return false
	}
	switch h.Kind {
	case HitThumb:
		v.drag, v.grab = true, y-f.Scroll.Thumb.Min.Y
		return true
	case HitTrack:
		if y < f.Scroll.Thumb.Min.Y {
			v.ScrollBy(-WheelStep)
		} else {
			v.ScrollBy(WheelStep)
		}
		return true
	}
	return false
}

// DragTo moves the thumb while a drag is on.
func (v *SettingsView) DragTo(y int) {
	f := v.last
	if !v.drag || f == nil {
		return
	}
	v.off[f.CategoryID] = f.Scroll.OffsetForThumbTop(y - v.grab)
}

// Release ends a drag.
func (v *SettingsView) Release() { v.drag = false }

// Dragging reports whether a thumb drag is on.
func (v *SettingsView) Dragging() bool { return v.drag }

func (v *SettingsView) preview(s *settings.Session, f *SettingsFrame, blocked bool) {
	f.PreviewTitle = v.run("Combat preview", 16, 372, 57, AlignLeft, RoleGold)
	f.Preview = s.Preview()

	pb := SettingsPlayback{Rect: PlaybackRect}
	label := "Pause"
	if f.Preview.Paused {
		label = "Play"
	}
	still := f.Preview.Still
	if still {
		label = "Still"
		pb.State.Disabled = true
	}
	cy := PlaybackRect.Min.Y + PlaybackRect.Dy()/2
	if still {
		pb.Label = v.run(label, fonts.SizeValue, PlaybackRect.Min.X+PlaybackRect.Dx()/2, cy, AlignCentre, RoleSecondary)
	} else {
		glyph := s.Profile.Glyph[settings.ZR]
		keyW := max(22, int(math.Ceil(v.m.Advance(glyph, fonts.SizeValue)))+8)
		total := func() float64 { return float64(keyW) + 4 + v.m.Advance(label, fonts.SizeValue) }
		if total() > float64(PlaybackRect.Dx()-6) {
			if short, ok := shortGlyph[glyph]; ok {
				glyph = short
				keyW = max(22, int(math.Ceil(v.m.Advance(glyph, fonts.SizeValue)))+8)
			}
		}
		x0 := PlaybackRect.Min.X + round((float64(PlaybackRect.Dx())-total())/2)
		pb.Keycap = image.Rect(x0, cy-7, x0+keyW, cy-7+15)
		pb.KeycapRun = v.run(glyph, fonts.SizeValue, x0+keyW/2, cy, AlignCentre, RoleGold)
		pb.Label = v.run(label, fonts.SizeValue, x0+keyW+4, cy, AlignLeft, RoleText)
	}
	f.Playback = pb

	names := [3]string{"You", "Party", "Others"}
	vals := [3]int{f.Preview.Self, f.Preview.Party, f.Preview.Others}
	roles := [3]Role{RoleGold, RoleMint, RoleSecondary}
	for j := range f.Lanes {
		mid := 411 + 81*j
		f.Lanes[j] = SettingsLane{
			Name: names[j], CentreX: mid, Percent: vals[j],
			Plate: image.Rect(mid-29, 87, mid+29, 105),
			Label: v.run(names[j], fonts.SizeValue, mid, 96, AlignCentre, roles[j]),
		}
	}
	f.Warning = v.run("Enemy warnings stay visible", fonts.SizeTab, 494, 221, AlignCentre, RoleGold)
	f.Caption = v.run("Your sliders only affect player skills.", fonts.SizeLabel, 494, 241, AlignCentre, RoleSecondary)
	if s.Err() != nil {
		f.Notice = v.run("Applying failed. Your edits are kept.", fonts.SizeValue, 494, 302, AlignCentre, RoleGold)
	}

	act := func(id string, x, w int, text string, on, primary bool) SettingsAction {
		r := image.Rect(x, ActionY, x+w, ActionY+30)
		a := SettingsAction{ID: id, Rect: r, State: uis.State{Disabled: !on, Primary: primary && on}}
		role := RoleSecondary
		if on {
			role = RoleText
			if primary {
				role = RoleGold
			}
		}
		a.Label = v.run(text, fonts.SizeLabel, x+w/2, ActionY+15, AlignCentre, role)
		return a
	}
	f.Undo = act("action:undo", UndoX, 111, "Undo changes", s.M.CanUndo(), false)
	f.Apply = act("action:apply", ApplyX, 125, "Apply changes", s.M.Dirty(), true)
}

// shortGlyph shortens a keycap legend that would not fit the 65 px control.
var shortGlyph = map[string]string{"Space": "Spc", "Enter": "Ent"}

func (v *SettingsView) footer(s *settings.Session, f *SettingsFrame) {
	for _, p := range s.Footer() {
		x := FooterX0 + FooterPitch*p.Slot
		gr, lr := RoleGold, RoleText
		if !p.Enabled {
			gr, lr = RoleSecondary, RoleSecondary
		}
		f.Footer = append(f.Footer, SettingsFooter{
			Slot: p.Slot, Rect: image.Rect(x, 323, x+120, 357), Enabled: p.Enabled,
			Glyph: v.run(p.Glyph, fonts.SizePrompt, x+19, FooterY, AlignCentre, gr),
			Label: v.run(p.Label, fonts.SizePrompt, x+41, FooterY, AlignLeft, lr),
		})
	}
}

func (v *SettingsView) dialog(s *settings.Session, f *SettingsFrame, m settings.Modal) {
	var title, msg string
	switch m.Kind {
	case settings.ModalDefaults:
		title = "Reset category?"
		msg = "Restore " + f.Heading.Text + " to its default values. Your other categories keep their edits."
	case settings.ModalUndo:
		title = "Undo all edits?"
		msg = "Every category returns to your last applied settings."
	default:
		title = "Leave with unapplied edits?"
		msg = "Keep editing, apply the edits and leave, or discard them and leave."
		if s.Err() != nil {
			msg = "Applying failed. Your edits are kept. Try again, keep editing or discard them."
		}
	}
	const w, bw, bh, pad = 260, 228, 26, 16
	lines := fonts.Wrap(v.m, msg, fonts.SizeLabel, bw)
	lh16, lh12 := v.lineH(16), v.lineH(fonts.SizeLabel)
	h := pad + lh16 + 8 + len(lines)*lh12 + 12 + len(m.Options)*(bh+4) - 4 + pad
	r := image.Rect((ScreenW-w)/2, (ScreenH-h)/2, (ScreenW+w)/2, (ScreenH+h)/2)
	d := &SettingsDialog{Kind: m.Kind, Rect: r}
	y := r.Min.Y + pad
	d.Title = v.run(title, 16, 320, y+lh16/2, AlignCentre, RoleGold)
	y += lh16 + 8
	for _, l := range lines {
		d.Message = append(d.Message, v.run(l, fonts.SizeLabel, 320, y+lh12/2, AlignCentre, RoleText))
		y += lh12
	}
	y += 12
	for i, o := range m.Options {
		br := image.Rect(320-bw/2, y, 320+bw/2, y+bh)
		sel := i == m.Selected
		role := RoleText
		if sel {
			role = RoleGold
		}
		d.Options = append(d.Options, SettingsOption{
			Rect: br, State: uis.State{Focused: sel},
			Label: v.run(o, fonts.SizeLabel, 320, y+bh/2, AlignCentre, role),
		})
		y += bh + 4
	}
	f.Dialog = d
}

func (v *SettingsView) hits(f *SettingsFrame, blocked bool) {
	add := func(h SettingsHit) { f.Hits = append(f.Hits, h) }
	if blocked {
		for i, o := range f.Dialog.Options {
			add(SettingsHit{Kind: HitModalOption, Rect: o.Rect, Index: i})
		}
		return
	}
	for i, t := range f.TopTabs {
		add(SettingsHit{Kind: HitTopTab, Rect: t.Rect, ID: t.Name, Index: i})
	}
	for i, p := range f.Plates {
		add(SettingsHit{Kind: HitCategory, Rect: p.Rect, ID: p.ID, Index: i})
	}
	add(SettingsHit{Kind: HitList, Rect: image.Rect(140, 80, 351, 311)})
	for _, c := range f.Cards {
		if c.Visible.Empty() {
			continue
		}
		add(SettingsHit{Kind: HitCard, Rect: c.Visible, ID: c.ID})
		if c.Unavailable {
			continue
		}
		switch {
		case c.Kind == uis.Card:
			// The slider region starts below the label line, as in the study.
			r := image.Rect(151, c.Rect.Max.Y-settings.CardHeight+17, 283, c.Rect.Max.Y-1).Intersect(ListClip)
			add(SettingsHit{Kind: HitSlider, Rect: r, ID: c.ID})
		default:
			vy := c.Rect.Max.Y - settings.CardHeight + 19
			add(SettingsHit{Kind: HitAdjust, Rect: image.Rect(ListX, vy, 237, vy+20).Intersect(ListClip), ID: c.ID, Dir: -1})
			add(SettingsHit{Kind: HitAdjust, Rect: image.Rect(237, vy, ListX+ListW, vy+20).Intersect(ListClip), ID: c.ID, Dir: 1})
		}
	}
	if f.Scroll.Active {
		add(SettingsHit{Kind: HitTrack, Rect: image.Rect(327, SetListTop, 342, SetListTop+settings.ListView)})
		add(SettingsHit{Kind: HitThumb, Rect: image.Rect(327, f.Scroll.Thumb.Min.Y, 342, f.Scroll.Thumb.Max.Y)})
	}
	if !f.Playback.State.Disabled {
		add(SettingsHit{Kind: HitPlayback, Rect: f.Playback.Rect})
	}
	if !f.Undo.State.Disabled {
		add(SettingsHit{Kind: HitUndo, Rect: f.Undo.Rect})
	}
	if !f.Apply.State.Disabled {
		add(SettingsHit{Kind: HitApply, Rect: f.Apply.Rect})
	}
	for _, g := range f.Footer {
		if g.Enabled {
			add(SettingsHit{Kind: HitFooter, Rect: g.Rect, Index: g.Slot})
		}
	}
}
