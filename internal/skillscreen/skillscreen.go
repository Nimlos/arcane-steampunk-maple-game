// Package skillscreen lays out the Skills 03 screen: the job history, the
// job's four skills, the detail pane with its moving preview, and the upgrade
// and bindings dialogs. It draws the approved action strip, Reedbank setting,
// traveller poses, effects and brass trim with live text. It reads the skills
// state and changes nothing, takes no equipment or player data for the
// preview, and never imports Ebitengine.
package skillscreen

import (
	"bytes"
	_ "embed"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"math"
	"strings"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/travellerframes"
)

// Byte copies of docs/art/studies/skills-03-actions/actions.png and
// docs/art/studies/hud-06-reedbank/reedbank.png.
var (
	//go:embed art/actions.png
	actionsPNG []byte
	//go:embed art/reedbank.png
	reedbankPNG []byte
)

// The sheets the display list names, beside invscreen.Trim.
const (
	Actions   = "skills-actions"
	Reedbank  = "reedbank"
	Traveller = "traveller"
	PalmFX    = "fx-palm-wave"
	HeavyFX   = "fx-heavy-aether"
)

// Sheets decodes the sheets this screen adds to the shared ones.
func Sheets() (map[string]image.Image, error) {
	out := map[string]image.Image{}
	for name, raw := range map[string][]byte{Actions: actionsPNG, Reedbank: reedbankPNG} {
		img, err := png.Decode(bytes.NewReader(raw))
		if err != nil {
			return nil, fmt.Errorf("%s: %w", name, err)
		}
		out[name] = img
	}
	_, atlas, err := travellerframes.FieldAtlas()
	if err != nil {
		return nil, err
	}
	heavy, palm, err := travellerframes.LoadEffects()
	if err != nil {
		return nil, err
	}
	out[Traveller], out[HeavyFX], out[PalmFX] = atlas, heavy, palm
	return out, nil
}

// The layout's fixed places.
var (
	JobsPanel   = image.Rect(4, 34, 125, 314)
	ListPanel   = image.Rect(130, 34, 343, 314)
	DetailPanel = image.Rect(348, 34, 636, 314)
	// Stage is where the preview plays.
	Stage = image.Rect(362, 78, 621, 179)
	// Track is the job history's scrollbar.
	Track         = image.Rect(108, 122, 115, 227)
	UpgradeButton = image.Rect(363, 271, 514, 298)
	BindButton    = image.Rect(521, 271, 620, 298)
)

// JobRows is how many jobs the history shows at once.
const JobRows = 4

// JobButton is the visible job n of the history.
func JobButton(n int) image.Rectangle { return image.Rect(14, 122+n*27, 103, 146+n*27) }

// SkillRow is skill n of the list.
func SkillRow(n int) image.Rectangle { return image.Rect(142, 85+n*54, 331, 133+n*54) }

// BindRows is how many slots a column of the bindings dialog holds: one per
// face button.
const BindRows = 3

// Cell is slot i of the bindings dialog among n slots.
func Cell(i, n int) image.Rectangle {
	col := 516 / max(1, (n+BindRows-1)/BindRows)
	x, y := 67+i/BindRows*col, 111+i%BindRows*46
	return image.Rect(x, y, x+col-10, y+40)
}

// The preview loops every Period ticks, 1900 ms. Startup is where a preview
// paused before it played stands, 340 ms in.
const (
	Period  = 114
	Startup = 20
)

// Prompts are the glyphs of the device in use.
type Prompts struct{ A, B, X, Y, L, R, ZL, ZR string }

// Mode is which dialog is open.
type Mode int

// The screen's modes.
const (
	Browse Mode = iota
	Confirm
	Bind
)

// View is what the screen shows.
type View struct {
	Skills *skills.State
	// Lock says why the live binding can't change now, such as "swinging",
	// or is empty. It replaces the summary and dims the Bindings button.
	Lock string
	// Job is the selected job, Skill the selected skill within it and Scroll
	// the first visible job.
	Job, Skill, Scroll int
	Name, Level        string
	// Ticks is how long the preview has played, and Paused whether it stands.
	Ticks  int
	Paused bool
	Mode   Mode
	// Focus is the dialog's focus: 0 Cancel or 1 Confirm, or a slot.
	Focus   int
	Tabs    []string
	Prompts Prompts
	// Reconnect replaces every footer action while input is suspended.
	Reconnect string
}

// Pose is what the preview shows at one tick.
type Pose struct {
	// Frame is the traveller's atlas frame, and X its left edge.
	Frame, X int
	// Effect is the overlay's sheet, or "", and EffectPose its pose.
	Effect     string
	EffectPose int
	// Aura is set while a later or support skill's sparkles show, and Ring
	// when a later job's ward adds its ring.
	Aura, Ring bool
}

const stageY = 113

// Animate returns the preview of skill k of job j after ticks ticks. Palm
// Wave and Heavy Strike play their own poses and effects; every other skill
// shares movement: later jobs' second skill dashes, and support skills
// sparkle.
func Animate(job, k int, sk skills.Skill, ticks int) (Pose, error) {
	a, _, err := travellerframes.Load()
	if err != nil {
		return Pose{}, err
	}
	ticks %= Period
	t := ticks * 1000
	loop := func(name string, t int) int {
		tag, _ := a.Tag(name)
		f, _ := a.PoseAt(tag, t)
		return f
	}
	p := Pose{Frame: loop("Idle", t), X: 406}
	attack, fx := "", (*travellerframes.Effect)(nil)
	switch sk.ID {
	case "palm-wave":
		attack, fx, p.Effect, p.X = "PalmWave", &travellerframes.Palm, PalmFX, 423
	case "heavy-strike":
		attack, fx, p.Effect, p.X = "HeavyStrike", &travellerframes.Heavy, HeavyFX, 448
	}
	if attack != "" {
		tag, _ := a.Tag(attack)
		if f, done := a.PoseAt(tag, t); !done {
			p.Frame = f
			pose, over := fx.PoseAt(t)
			if over {
				p.Effect = ""
			}
			p.EffectPose = pose
		} else {
			p.Effect = ""
		}
		return p, nil
	}
	const dash = 700 * travellerframes.TicksPerMs
	if job > 0 && k == 1 {
		p.X += 85 * min(t, dash) / dash
		if t < dash {
			p.Frame = loop("Run", t)
		}
	}
	if (job > 0 || k >= 2) && sk.Kind != skills.Passive {
		p.Aura, p.Ring = true, job > 0 && k == 0
	}
	return p, nil
}

func rgb(v uint32) color.NRGBA { return color.NRGBA{uint8(v >> 16), uint8(v >> 8), uint8(v), 0xff} }

var (
	ink   = rgb(0x101029)
	gold  = rgb(0xffda87)
	cream = rgb(0xfff1d2)
	dim   = rgb(0xccbedf)
	mint  = rgb(0x84e7d0)
	blue  = rgb(0x9bdaff)
	brass = rgb(0x986239)
	grey  = rgb(0xa595b2)
	clear = color.NRGBA{}
)

type painter struct {
	ops []charscreen.Op
}

func (p *painter) add(ops []charscreen.Op) { p.ops = append(p.ops, ops...) }

func (p *painter) fill(x, y, w, h int, c color.NRGBA) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Fill, At: image.Rect(x, y, x+w, y+h), Color: c})
}

func (p *painter) box(r image.Rectangle, fill, stroke color.NRGBA) {
	p.add(invscreen.Box(r, fill, stroke))
}

func (p *painter) sprite(sheet string, src image.Rectangle, x, y int) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Sprite, Sheet: sheet, Src: src, Scale: 1,
		At: image.Rect(x, y, x+src.Dx(), y+src.Dy())})
}

// staged draws src at (x, y), cut to the preview's stage.
func (p *painter) staged(sheet string, src image.Rectangle, x, y int) {
	at := image.Rect(x, y, x+src.Dx(), y+src.Dy())
	in := at.Intersect(Stage)
	if !in.Empty() {
		p.sprite(sheet, in.Add(src.Min.Sub(at.Min)), in.Min.X, in.Min.Y)
	}
}

func (p *painter) text(s string, x, y, w int, size float64, c color.NRGBA, a charscreen.Align) {
	p.ops = append(p.ops, charscreen.Op{Kind: charscreen.Text, Text: s, At: image.Rect(x, y, x+w, y), Size: size, Color: c, Align: a})
}

// diamond is the trim's small four-point ornament, centred on (x, y).
func (p *painter) diamond(x, y int) {
	p.sprite(invscreen.Trim, image.Rect(16, 32, 23, 39), x-3, y-3)
}

func (p *painter) rule(x, y, w int) {
	p.fill(x, y, w, 1, brass)
	p.diamond(x+w/2, y)
}

// badge is a skill's approved icon in its circular rim.
func (p *painter) badge(cell, x, y, r int) {
	for dy := -r; dy < r; dy++ {
		c := float64(dy) + .5
		half := int(math.Sqrt(float64(r*r)-c*c) + .5)
		in := int(math.Sqrt(max(0, float64((r-1)*(r-1))-c*c)) + .5)
		p.fill(x-half, y+dy, 2*half, 1, rgb(0xf0ba67))
		if in > 0 {
			p.fill(x-in, y+dy, 2*in, 1, ink)
		}
	}
	p.sprite(Actions, image.Rect(cell*24, 0, cell*24+24, 24), x-12, y-12)
}

func (p *painter) button(r image.Rectangle, label string, on, enabled bool, size float64) {
	fill, edge, c := rgb(0x17152e), rgb(0x916141), cream
	if !enabled {
		edge, c = rgb(0x494159), grey
	}
	if on {
		fill, edge = rgb(0x56314a), gold
		if enabled {
			c = gold
		}
	}
	p.box(r, fill, edge)
	p.text(label, (r.Min.X+r.Max.X)/2, (r.Min.Y+r.Max.Y)/2+1, r.Dx()-6, size, c, charscreen.Centre)
}

// The live starter list reverses the action strip's first two skills.
// The other skills follow the four cells per job in the study.
func iconCell(s *skills.State, j, k int) int {
	switch s.Jobs[j].Skills[k].ID {
	case "palm-wave":
		return 0
	case "heavy-strike":
		return 1
	}
	return 4*j + k
}

// cellOf is the action strip's cell of the skill with that ID.
func cellOf(s *skills.State, id string) (int, skills.Skill) {
	sk, j, err := s.Find(id)
	if err != nil {
		return 0, sk
	}
	for k, o := range s.Jobs[j].Skills {
		if o.ID == id {
			return iconCell(s, j, k), sk
		}
	}
	return 0, sk
}

// SlotLabel names the slot a skill is bound to, or "Unbound".
func SlotLabel(s *skills.State, id string) string {
	if i := s.SlotOf(id); i >= 0 {
		return skills.SlotNames[i]
	}
	if s.Live {
		return "Top face / L"
	}
	return "Unbound"
}

func (p *painter) jobs(v View) {
	s := v.Skills
	p.text(v.Name, 64, 58, 104, 18, gold, charscreen.Centre)
	p.text(v.Level+"   "+s.Jobs[len(s.Jobs)-1].Name, 64, 79, 112, 11, dim, charscreen.Centre)
	p.rule(17, 94, 95)
	p.text("JOB HISTORY", 64, 108, 100, 10, gold, charscreen.Centre)
	for n := 0; n < JobRows && v.Scroll+n < len(s.Jobs); n++ {
		j := v.Scroll + n
		p.button(JobButton(n), s.Jobs[j].Name, j == v.Job, true, 12)
	}
	scrolls := len(s.Jobs) > JobRows
	edge, thumb, grip := rgb(0x494759), rgb(0x595769), rgb(0x373543)
	if scrolls {
		edge, thumb, grip = rgb(0x99693c), rgb(0xedb75d), rgb(0x835434)
	}
	p.box(Track, rgb(0x0c0b1c), edge)
	r := Thumb(len(s.Jobs), v.Scroll)
	p.box(r, thumb, thumb)
	for i := -1; i <= 1; i++ {
		p.fill(110, (r.Min.Y+r.Max.Y)/2+3*i, 3, 1, grip)
	}
	p.rule(17, 238, 95)
	p.text("Skill points", 64, 257, 100, 12, dim, charscreen.Centre)
	p.diamond(52, 281)
	p.text(fmt.Sprint(s.Points), 72, 282, 40, 20, gold, charscreen.Centre)
}

// Thumb is the scrollbar's thumb for n jobs scrolled to the row scroll. With
// nothing to scroll it fills the track.
func Thumb(n, scroll int) image.Rectangle {
	rows := max(JobRows, n)
	h := Track.Dy() * JobRows / rows
	y := Track.Min.Y + Track.Dy()*scroll/rows
	return image.Rect(Track.Min.X+1, y+1, Track.Max.X-1, y+h-1)
}

func (p *painter) list(v View) {
	s := v.Skills
	job := s.Jobs[v.Job]
	p.text(job.Name, 148, 58, 140, 18, gold, charscreen.Left)
	p.text("Rank", 326, 58, 40, 12, dim, charscreen.Right)
	p.rule(144, 75, 184)
	for k, sk := range job.Skills {
		r := SkillRow(k)
		fill, edge, c := rgb(0x100f27), rgb(0x50415e), cream
		if k == v.Skill {
			fill, edge, c = rgb(0x48304a), gold, gold
		}
		p.box(r, fill, edge)
		y, rank := r.Min.Y, s.Rank(sk.ID)
		p.badge(iconCell(s, v.Job, k), 166, y+24, 16)
		p.text(sk.Name, 189, y+15, 108, 13, c, charscreen.Left)
		rc := mint
		if rank == 0 {
			rc = dim
		}
		p.text(fmt.Sprintf("%d/%d", rank, sk.MaxRank), 324, y+15, 30, 11, rc, charscreen.Right)
		sub := sk.Kind.String()
		switch {
		case rank == 0:
			sub += "  ·  Learn"
		case sk.Bindable():
			sub += "  ·  " + SlotLabel(s, sk.ID)
		}
		p.text(sub, 189, y+34, 138, 11, dim, charscreen.Left)
	}
}

func (p *painter) stage(v View) error {
	sk := v.Skills.Jobs[v.Job].Skills[v.Skill]
	pose, err := Animate(v.Job, v.Skill, sk, v.Ticks)
	if err != nil {
		return err
	}
	a, _, err := travellerframes.Load()
	if err != nil {
		return err
	}
	p.sprite(Reedbank, Stage.Sub(Stage.Min).Add(image.Pt(180, 166)), Stage.Min.X, Stage.Min.Y)
	p.fill(Stage.Min.X, Stage.Min.Y, Stage.Dx(), Stage.Dy(), color.NRGBA{0x16, 0x0b, 0x36, 0x50})
	p.staged(Traveller, a.Rect(pose.Frame), pose.X, stageY)
	switch pose.Effect {
	case PalmFX:
		p.staged(PalmFX, travellerframes.Palm.Rect(pose.EffectPose), pose.X-24, stageY-16)
	case HeavyFX:
		p.staged(HeavyFX, travellerframes.Heavy.Rect(pose.EffectPose), pose.X-16, stageY-16)
	}
	if pose.Aura {
		p.aura(v, pose)
	}
	p.box(Stage, clear, rgb(0xb78551))
	p.box(image.Rect(594, 83, 616, 100), color.NRGBA{0x10, 0x0d, 0x28, 0xde}, rgb(0xdeb256))
	if v.Paused {
		for i := range 4 {
			p.fill(602+2*i, 87+i, 2, 9-2*i, gold)
		}
	} else {
		p.fill(601, 87, 3, 9, gold)
		p.fill(607, 87, 3, 9, gold)
	}
	return nil
}

// aura is the shared support effect: rising sparkles, and a ward's ring.
func (p *painter) aura(v View, pose Pose) {
	ticks := v.Ticks % Period
	f := float64(ticks) / Period
	alpha := uint8(255 * math.Sin(f*math.Pi))
	if alpha == 0 {
		return
	}
	if pose.Ring {
		c := color.NRGBA{0x8c, 0xff, 0xff, alpha}
		for i := range 48 {
			a := float64(i) * math.Pi / 24
			p.fill(pose.X+33+int(32*math.Cos(a)), 138+int(34*math.Sin(a)), 2, 2, c)
		}
	}
	c := mint
	if v.Job == 1 && v.Skill == 2 {
		c = gold
	}
	c.A = alpha
	for j := range 12 {
		a := float64(j)*2.4 + f*3
		x := pose.X + 31 + int(math.Sin(a)*26)
		y := 165 - (j*17+ticks*1000/960)%60
		p.fill(x-2, y, 5, 1, c)
		p.fill(x, y-2, 1, 5, c)
	}
}

// value is the effect at rank r with its next step, as the detail shows it.
func value(sk skills.Skill, r int) string {
	if r >= sk.MaxRank {
		return sk.Value(r) + "  MAX"
	}
	return sk.Value(r) + "   →   " + sk.Value(r+1)
}

// SpendLabel is the upgrade button's label, and whether it can be pressed.
func SpendLabel(s *skills.State, sk skills.Skill) (string, bool) {
	r := s.Rank(sk.ID)
	switch {
	case r >= sk.MaxRank:
		return "Max rank", false
	case s.Points < sk.Cost:
		return "No points", false
	}
	verb := "Upgrade"
	if r == 0 {
		verb = "Learn"
	}
	unit := "points"
	if sk.Cost == 1 {
		unit = "point"
	}
	return fmt.Sprintf("%s   ·   %d %s", verb, sk.Cost, unit), true
}

// CanBind reports whether the skill can be given a slot now.
func CanBind(s *skills.State, sk skills.Skill) bool {
	return sk.Bindable() && s.Rank(sk.ID) > 0
}

func (p *painter) detail(v View) error {
	s := v.Skills
	sk := s.Jobs[v.Job].Skills[v.Skill]
	p.text(sk.Name, 363, 56, 190, 18, gold, charscreen.Left)
	p.text(sk.Kind.String(), 618, 56, 60, 12, dim, charscreen.Right)
	if err := p.stage(v); err != nil {
		return err
	}
	if v.Lock != "" && CanBind(s, sk) {
		p.text("Can't bind: "+v.Lock, 363, 196, 257, 12, dim, charscreen.Left)
	} else {
		p.text(sk.Summary, 363, 196, 257, 12, cream, charscreen.Left)
	}
	cost := "Passive  ·  No binding"
	if sk.Bindable() {
		cost = sk.UseCost("     ·     ")
	}
	p.text(cost, 363, 217, 257, 12, blue, charscreen.Left)
	p.rule(363, 232, 256)
	p.text(sk.Effect, 363, 251, 100, 13, cream, charscreen.Left)
	p.text(value(sk, s.Rank(sk.ID)), 618, 251, 150, 14, mint, charscreen.Right)
	label, on := SpendLabel(s, sk)
	p.button(UpgradeButton, label, true, on, 12)
	p.button(BindButton, "Bindings", false, CanBind(s, sk) && v.Lock == "", 12)
	return nil
}

func (p *painter) footer(v View) {
	p.add(invscreen.FooterFrame())
	if v.Reconnect != "" {
		p.text(v.Reconnect, 320, 340, 592, 13, gold, charscreen.Centre)
		return
	}
	g := v.Prompts
	s := v.Skills
	sk := s.Jobs[v.Job].Skills[v.Skill]
	type prompt struct {
		key, label string
		on         bool
	}
	var list []prompt
	switch v.Mode {
	case Confirm:
		list = []prompt{{g.A, "Choose", true}, {g.B, "Cancel", true}}
	case Bind:
		list = []prompt{{g.A, "Assign", true}, {g.Y, "Clear slot", true}, {g.B, "Cancel", true}}
	default:
		verb := "Upgrade"
		if s.Rank(sk.ID) == 0 {
			verb = "Learn"
		}
		play := "Pause"
		if v.Paused {
			play = "Play"
		}
		_, spend := SpendLabel(s, sk)
		if s.Rank(sk.ID) >= sk.MaxRank {
			verb = "Max rank"
		}
		list = []prompt{{g.ZL + " / " + g.ZR, "Job", true}, {g.A, verb, spend}, {g.X, "Bindings", CanBind(s, sk) && v.Lock == ""}, {g.Y, play, true}}
	}
	w := 600 / len(list)
	for i, f := range list {
		x := 20 + i*w + w/2
		c := cream
		if !f.on {
			c = dim
		}
		// A long glyph, such as "C / Space", moves its label right.
		shift := max(-9, 3*len(f.key)-26)
		p.text(f.key, x-35, 340, 70, 12, gold, charscreen.Centre)
		p.text(f.label, x+shift, 340, 90, 13, c, charscreen.Left)
	}
}

func (p *painter) shade() { p.fill(0, 32, 640, 290, color.NRGBA{0x09, 0x07, 0x19, 0xad}) }

func (p *painter) confirm(v View) {
	s := v.Skills
	sk := s.Jobs[v.Job].Skills[v.Skill]
	r := s.Rank(sk.ID)
	verb := "Upgrade "
	if r == 0 {
		verb = "Learn "
	}
	p.shade()
	p.box(image.Rect(146, 103, 494, 252), ink, gold)
	p.text(verb+sk.Name+"?", 320, 130, 320, 18, gold, charscreen.Centre)
	p.text(fmt.Sprintf("%s   %s   →   %s", sk.Effect, sk.Value(r), sk.Value(r+1)), 320, 159, 320, 15, mint, charscreen.Centre)
	p.text(fmt.Sprintf("Skill points   %d   →   %d", s.Points, s.Points-sk.Cost), 320, 182, 320, 12, dim, charscreen.Centre)
	p.button(image.Rect(165, 204, 308, 233), "Cancel", v.Focus == 0, true, 12)
	p.button(image.Rect(330, 204, 473, 233), "Confirm", v.Focus == 1, true, 12)
}

// BindNote says what assigning skill id to the slot would do.
func BindNote(s *skills.State, id string, slot int) string {
	b, err := s.PreviewBind(id, slot)
	if err != nil {
		return err.Error()
	}
	other, _, _ := s.Find(b.Displaced)
	switch {
	case b.From == b.Slot:
		return "Already bound here."
	case b.Swaps():
		return fmt.Sprintf("Swaps with %s, which moves to %s.", other.Name, skills.SlotNames[b.From])
	case b.Displaced != "":
		return fmt.Sprintf("Replaces %s, which stays learnt.", other.Name)
	}
	return "Empty slot."
}

func (p *painter) bind(v View) {
	s := v.Skills
	sk := s.Jobs[v.Job].Skills[v.Skill]
	p.shade()
	p.box(image.Rect(48, 40, 592, 307), ink, gold)
	p.text("Skill bindings", 69, 64, 250, 18, gold, charscreen.Left)
	p.text("Assign  ·  "+sk.Name, 570, 64, 240, 14, mint, charscreen.Right)
	n := len(s.Slots)
	for i, id := range s.Slots {
		r := Cell(i, n)
		layer, face := splitSlot(skills.SlotNames[i])
		if i%BindRows == 0 {
			p.text(layer, (r.Min.X+r.Max.X)/2, 96, r.Dx(), 13, gold, charscreen.Centre)
		}
		fill, edge := rgb(0x211b39), rgb(0x68526b)
		if i == v.Focus {
			fill, edge = rgb(0x513149), gold
		}
		p.box(r, fill, edge)
		y := r.Min.Y + 20
		p.text(face, r.Min.X+14, y, 20, 13, gold, charscreen.Centre)
		name, c := "Empty", cream
		if id != "" {
			cell, other := cellOf(s, id)
			name = other.Name
			p.badge(cell, r.Min.X+40, y, 12)
		}
		if id == sk.ID {
			c = mint
		}
		p.text(name, r.Min.X+59, y, r.Dx()-63, 12, c, charscreen.Left)
	}
	p.text(BindNote(s, sk.ID, v.Focus), 320, 266, 500, 13, cream, charscreen.Centre)
	help := "B stays on Jump."
	if s.Live {
		help = "Hold ZL, ZR or both, then tap X (top), Y (left) or A (right). Bottom jumps."
	}
	p.text(help, 320, 288, 500, 12, dim, charscreen.Centre)
}

// splitSlot splits a slot's name into its modifier layer and face button.
func splitSlot(name string) (layer, face string) {
	i := strings.LastIndex(name, " + ")
	if i < 0 {
		return "", name
	}
	return name[:i], name[i+3:]
}

// Layout is the screen's display list, drawn in order over the whole picture.
func Layout(v View) ([]charscreen.Op, error) {
	p := &painter{}
	p.add(invscreen.Bar(v.Tabs, 2, v.Prompts.L, v.Prompts.R))
	for _, r := range []image.Rectangle{JobsPanel, ListPanel, DetailPanel} {
		p.add(invscreen.Panel(r))
	}
	p.jobs(v)
	p.list(v)
	if err := p.detail(v); err != nil {
		return nil, err
	}
	p.footer(v)
	switch v.Mode {
	case Confirm:
		p.confirm(v)
	case Bind:
		p.bind(v)
	}
	return p.ops, nil
}
