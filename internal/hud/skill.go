package hud

import (
	"fmt"
	"image"
	"strings"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// The skill slot's prompts: the level-1 choice's menu prompt, and the
// learned skill's, with the buttons cmd/game reads for them. The skill button
// is the top face button (Y on a standard layout) or L; the menu button is
// Start or Enter.
const (
	ChoosePromptLabel = "SKILL POINT"
	ChooseButtonLabel = "START"
	ChooseKeyLabel    = "/ ENTER"
	SkillButtonLabel  = "Y"
	SkillKeyLabel     = "/ L"
	// ReadyStatus shows when the learned skill can start on the next tick.
	ReadyStatus = "READY"
)

// SkillPromptX is the left edge of the skill slot, inside the strip's right
// third.
const SkillPromptX = view.Width*2/3 + 14

// Prompt is a prompt in the strip: an action's name, the gamepad button that
// does it in a box, the keyboard key, and its status.
type Prompt struct {
	Label   string
	LabelAt image.Point
	// Button is the gamepad button's name, inside the box ButtonBox.
	Button    string
	ButtonBox image.Rectangle
	ButtonAt  image.Point
	Key       string
	KeyAt     image.Point
	// Status says whether the action is available: ReadyStatus, or how long
	// until it is. It is empty for the menu prompt.
	Status   string
	StatusAt image.Point
	// Ready reports whether a press on the next tick does the action.
	Ready bool
}

// Rects returns the rectangle of each part of the prompt, by name, for
// layout checks.
func (p Prompt) Rects() map[string]image.Rectangle {
	return map[string]image.Rectangle{
		"label":  TextRect(p.LabelAt, p.Label),
		"button": p.ButtonBox,
		"key":    TextRect(p.KeyAt, p.Key),
		"status": TextRect(p.StatusAt, p.Status),
	}
}

// TextRect is the rectangle s takes when drawn with its top-left corner at at.
func TextRect(at image.Point, s string) image.Rectangle {
	return image.Rect(at.X, at.Y, at.X+1+len(s)*GlyphW, at.Y+GlyphH)
}

// layoutPrompt lays a prompt out from x along the strip's text line.
func layoutPrompt(x int, label, button, key, status string, ready bool) *Prompt {
	p := &Prompt{Label: label, Button: button, Key: key, Status: status, Ready: ready}
	p.LabelAt = image.Pt(x, stripTextY)
	bx := x + len(label)*GlyphW + 4
	p.ButtonBox = image.Rect(bx, PromptButton.Min.Y, bx+len(button)*GlyphW+8, PromptButton.Max.Y)
	p.ButtonAt = image.Pt(bx+4, stripTextY)
	p.KeyAt = image.Pt(p.ButtonBox.Max.X+4, stripTextY)
	p.StatusAt = image.Pt(p.KeyAt.X+len(key)*GlyphW+8, stripTextY)
	return p
}

// skillPrompt builds the skill slot: the menu prompt while the player can
// choose a skill, then the learned skill's prompt with its availability.
func skillPrompt(w *sim.World) *Prompt {
	sk := w.Progress.Skill
	if sk == sim.NoSkill {
		if !w.CanChoose() {
			return nil
		}
		return layoutPrompt(SkillPromptX, ChoosePromptLabel, ChooseButtonLabel, ChooseKeyLabel, "", true)
	}
	return layoutPrompt(SkillPromptX, strings.ToUpper(sk.String()), SkillButtonLabel, SkillKeyLabel, SkillStatus(w), w.SkillReady())
}

// SkillStatus says when the learned skill is available: ReadyStatus when a
// press on the next tick starts it, the cooldown left in seconds, rounded up
// to a tenth, while it cools down, and "WAIT" while a swing must end first.
func SkillStatus(w *sim.World) string {
	if w.SkillReady() {
		return ReadyStatus
	}
	if cd := w.Player.Cooldown - 1; cd > 0 {
		tenths := (cd*10 + sim.TicksPerSecond - 1) / sim.TicksPerSecond
		return fmt.Sprintf("WAIT %d.%ds", tenths/10, tenths%10)
	}
	return "WAIT"
}

// ChoicePanel is the open skill choice: a panel in the middle of the world
// viewport with a title, the two options side by side, and a hint with the
// buttons.
type ChoicePanel struct {
	Rect    image.Rectangle
	Title   string
	TitleAt image.Point
	Options []ChoiceOption
	Hint    string
	HintAt  image.Point
}

// ChoiceOption is one skill in the choice, with its effects.
type ChoiceOption struct {
	Skill sim.Skill
	// Rect is the option's box. The selected one is outlined brighter.
	Rect     image.Rectangle
	Selected bool
	// Lines are its name, then its effects, drawn from LinesAt down.
	Lines   []string
	LinesAt image.Point
}

// The choice panel's text.
const (
	ChoiceTitle = "LEARN A SKILL: SPEND 1 SKILL POINT"
	ChoiceHint  = "LEFT/RIGHT CHOOSE  ENTER/A LEARN  ESC/B CANCEL"
)

// The choice panel's size, in picture pixels.
const (
	choiceW, choiceH = 440, 170
	optionW          = 200
	choicePad        = 8
)

// choicePanel builds the choice while it is open, from the tuning in the
// world, so the effects it shows are the ones the skills have.
func choicePanel(w *sim.World) *ChoicePanel {
	if !w.Choice.Open {
		return nil
	}
	x0 := (view.WorldWidth - choiceW) / 2
	y0 := (view.WorldHeight - choiceH) / 2
	p := &ChoicePanel{
		Rect:  image.Rect(x0, y0, x0+choiceW, y0+choiceH),
		Title: ChoiceTitle, Hint: ChoiceHint,
	}
	p.TitleAt = image.Pt(x0+(choiceW-len(ChoiceTitle)*GlyphW)/2, y0+choicePad)
	top := p.TitleAt.Y + GlyphH + choicePad
	bottom := y0 + choiceH - choicePad - GlyphH - choicePad
	gap := choiceW - 2*optionW - 2*choicePad*2
	x := x0 + 2*choicePad
	for _, sk := range sim.Skills {
		o := ChoiceOption{Skill: sk, Selected: sk == w.Choice.Selected, Lines: Effects(w, sk)}
		o.Rect = image.Rect(x, top, x+optionW, bottom)
		o.LinesAt = image.Pt(x+choicePad, top+choicePad/2)
		p.Options = append(p.Options, o)
		x += optionW + gap
	}
	p.HintAt = image.Pt(x0+(choiceW-len(ChoiceHint)*GlyphW)/2, y0+choiceH-choicePad-GlyphH)
	return p
}

// Effects returns the lines the choice shows for the skill sk: its name, how
// many targets it hits, its damage beside the basic attack's, its reach, and
// its cooldown, from the world's tuning.
func Effects(w *sim.World, sk sim.Skill) []string {
	b, basic := w.SkillBody(sk), w.Attack
	targets, damage := "ONE TARGET", fmt.Sprintf("DAMAGE %d (BASIC %d)", b.Damage, basic.Damage)
	if sk.MultiTarget() {
		targets, damage = "EVERY TARGET IN REACH", fmt.Sprintf("DAMAGE %d EACH", b.Damage)
	}
	cd := (b.Cooldown*10 + sim.TicksPerSecond - 1) / sim.TicksPerSecond
	return []string{
		strings.ToUpper(sk.String()),
		targets,
		damage,
		fmt.Sprintf("REACH %d PX (BASIC %d)", Pixels(b.Reach), Pixels(basic.Reach)),
		fmt.Sprintf("COOLDOWN %d.%d S", cd/10, cd%10),
	}
}
