// Package hud lays out the gray-box HUD and the attack feedback from the
// simulation's state: the player's health bar in the strip across the bottom
// of the picture, the health bars over wounded monsters, and the cues that
// show a swing and its result. It reads the world and never changes it, so
// everything it shows follows the game's ticks: drawing a frame again shows
// the same thing.
package hud

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// World is the part of the picture the world is drawn in. Every world drawing,
// monster bars and cues included, is clipped to it.
var World = image.Rect(0, 0, view.WorldWidth, view.WorldHeight)

// Strip is the HUD strip across the bottom of the picture.
var Strip = image.Rect(0, view.StripTop, view.Width, view.Height)

// GlyphW and GlyphH are the size of one character of the HUD's text: the
// debug font the game draws text with.
const (
	GlyphW = 6
	GlyphH = 16
)

// The strip's layout, in picture pixels. The player's health sits on the
// left: the label, the bar, and the current and maximum health as text. The
// basic attack's prompt sits in the center. The right third holds the skill
// slot: the level-1 choice's menu prompt, then the learned skill's prompt.
var (
	// HPLabelAt is the top-left corner of the "HP" label.
	HPLabelAt = image.Pt(12, stripTextY)
	// PlayerBarRect is the player's health bar, its border included.
	PlayerBarRect = image.Rect(32, 327, 172, 339)
	// HPTextAt is the top-left corner of the health text.
	HPTextAt = image.Pt(180, stripTextY)
	// PromptAt is the top-left corner of the attack prompt's text, and
	// PromptButton the box around the gamepad button inside it.
	PromptAt     = image.Pt(promptX, stripTextY)
	PromptButton = image.Rect(promptX+len(PromptLabel)*GlyphW+4, 325, promptX+len(PromptLabel)*GlyphW+18, 341)
)

// MPTextAt is the top-left corner of the MP text, between the attack prompt
// and the skill slot.
var MPTextAt = image.Pt(PromptKeyAt0+4, stripTextY)

// stripTextY puts a line of text in the middle of the strip.
const stripTextY = view.StripTop + (view.Height-view.StripTop-GlyphH)/2

// The attack prompt: the action's name, the gamepad button that swings it,
// the left face button (X on a standard layout), and the keyboard key.
const (
	PromptLabel       = "BASIC ATTACK"
	PromptButtonLabel = "X"
	PromptKeyLabel    = "/ J"
)

// promptX centers the whole prompt: the label, the boxed button, and the key.
const promptX = (view.Width - (len(PromptLabel)*GlyphW + 22 + len(PromptKeyLabel)*GlyphW)) / 2

// PromptKeyAt is the top-left corner of the keyboard key's text, after the
// button's box.
var PromptKeyAt = image.Pt(PromptButton.Max.X+4, stripTextY)

// PromptKeyAt0 is the right edge of the attack prompt.
const PromptKeyAt0 = promptX + len(PromptLabel)*GlyphW + 22 + len(PromptKeyLabel)*GlyphW

// MPText returns the player's MP as "MP n/max".
func MPText(mp, maxMP int) string {
	return "MP " + HPText(mp, maxMP)
}

// HPTextMaxLen is the most characters the health text takes, however large
// the health is: numbers past maxShown show as "99999+".
const HPTextMaxLen = 2*len("99999+") + 1

const maxShown = 99999

// Monster bars: as wide as the monster, but at least MonsterBarMinW, and
// MonsterBarH tall with the border, their bottom MonsterBarGap pixels above
// the monster's top.
const (
	MonsterBarMinW = 24
	MonsterBarH    = 5
	MonsterBarGap  = 4
)

// Bar is a health bar.
type Bar struct {
	// Rect is the whole bar in picture pixels, its one-pixel border included.
	Rect image.Rectangle
	// Fill is how many pixels of the inside, from its left, show health.
	Fill int
	// HP and MaxHP are the health it shows.
	HP, MaxHP int
}

// Inside returns the bar's inside, within its border.
func (b Bar) Inside() image.Rectangle { return b.Rect.Inset(1) }

// Filled returns the part of the inside that shows health.
func (b Bar) Filled() image.Rectangle {
	in := b.Inside()
	in.Max.X = in.Min.X + b.Fill
	return in
}

// MonsterBar is the health bar over one monster.
type MonsterBar struct {
	// Index is the monster's index in sim.World.Monsters.
	Index int
	Bar
}

// CueKind is the kind of a swing's result cue.
type CueKind int

const (
	// NoCue means no swing result shows.
	NoCue CueKind = iota
	// HitCue marks a hit: a solid burst at the hit monster.
	HitCue
	// MissCue marks a miss: hollow dashes at the front of the attack box.
	MissCue
)

func (k CueKind) String() string {
	switch k {
	case HitCue:
		return "hit"
	case MissCue:
		return "miss"
	}
	return "none"
}

// Cue is the feedback for the current swing.
type Cue struct {
	// Phase is where the swing is.
	Phase sim.AttackPhase
	// Skill is the skill the swing uses, or sim.NoSkill for a basic swing.
	Skill sim.Skill
	// Box is the attack box in picture pixels while the swing winds up and on
	// its impact tick: the shape of the swing. It is empty otherwise.
	Box image.Rectangle
	// Result is the swing's result, from its impact tick to the end of its
	// recovery, and NoCue otherwise.
	Result CueKind
	// Killed reports whether the hit was a killing blow.
	Killed bool
	// At is where the swing landed, in picture pixels: the hit monster's
	// center, or the front of the attack box for a miss. It stays where the
	// monster was after a killing blow.
	At image.Point
	// Dir is the way the swing faces: -1 is left, 1 is right.
	Dir int
	// Age counts the ticks since the impact tick, which is 0.
	Age int
	// Targets has a mark for every monster the swing hit, closest first, so
	// a sweep's simultaneous hits each show. At and Killed repeat the first.
	Targets []CueTarget
}

// CueTarget is the mark of one monster a swing hit.
type CueTarget struct {
	// At is where the monster was when the hit landed, in picture pixels.
	At image.Point
	// Killed reports whether the hit defeated it.
	Killed bool
}

// Frame is everything the HUD and the feedback show on one tick.
type Frame struct {
	// CamX and CamY are the map pixel at the world viewport's top-left.
	CamX, CamY int
	// Player is the player's health bar in the strip, and HPText its health
	// as text.
	Player Bar
	HPText string
	// MPText is the player's current and maximum MP, as "MP n/max", drawn at
	// MPTextAt.
	MPText string
	// Monsters are the bars over wounded monsters that show in the world
	// viewport, in the order of sim.World.Monsters.
	Monsters []MonsterBar
	// Cue is the current swing's feedback.
	Cue Cue
	// Skill is the strip's skill slot, or nil when it is empty: before level
	// 1, and at level 1 without a point or a learned skill.
	Skill *Prompt
	// Choice is the open skill choice, or nil when it is closed.
	Choice *ChoicePanel
	// Restart is the restart hold's progress, or nil while the restart
	// button doesn't count toward a restart.
	Restart *RestartMeter
	// Spring is the first arrival's cue at the spring, or nil when it
	// doesn't show.
	Spring *Banner
}

// Pixels converts a simulation length to the nearest pixel.
func Pixels(n int) int {
	return (n + sim.Unit/2) / sim.Unit
}

// Camera returns the map pixel at the world viewport's top-left: the camera
// centers the player's middle in the viewport and stops at the map's edges.
func Camera(w *sim.World) (x, y int) {
	p, b := w.Player, w.Body
	return view.Camera(Pixels(p.X), Pixels(p.Y-b.Height/2), w.Map.PixelW(), w.Map.PixelH())
}

// Build lays out the HUD and the feedback for the world's current state.
func Build(w *sim.World) Frame {
	x, y := Camera(w)
	return BuildAt(w, x, y)
}

// BuildAt projects world-space feedback through an explicit camera. The
// Caelbridge blockout scrolls horizontally while keeping the deck at fixed Y.
func BuildAt(w *sim.World, camX, camY int) Frame {
	f := Frame{CamX: camX, CamY: camY}
	hp, maxHP := w.HP()
	f.Player = Bar{Rect: PlayerBarRect, HP: hp, MaxHP: maxHP, Fill: Fill(hp, maxHP, PlayerBarRect.Dx()-2)}
	f.HPText = HPText(hp, maxHP)
	f.MPText = MPText(w.Player.MP, w.Body.MaxMP)

	for i := range w.Monsters {
		m := &w.Monsters[i]
		if !Wounded(m) {
			continue
		}
		bar := monsterBar(m, f.CamX, f.CamY)
		if !bar.Rect.Overlaps(World) {
			continue
		}
		// Patrol edges or simultaneous stuns can leave too little room.
		// Keep bars horizontally attached and move only conflicting ones up.
		for {
			occupied := false
			for _, other := range f.Monsters {
				if bar.Rect.Overlaps(other.Rect) {
					occupied = true
					break
				}
			}
			if !occupied || bar.Rect.Min.Y < MonsterBarH+1 {
				break
			}
			bar.Rect = bar.Rect.Sub(image.Pt(0, MonsterBarH+1))
		}
		f.Monsters = append(f.Monsters, MonsterBar{Index: i, Bar: bar})
	}

	f.Cue = cue(w, f.CamX, f.CamY)
	f.Skill = skillPrompt(w)
	f.Choice = choicePanel(w)
	f.Restart = restartMeter(w)
	f.Spring = springBanner(w)
	return f
}

// Wounded reports whether a monster shows a health bar: it is present and an
// attack took some of its health. A fresh spawn has full health, so it shows
// none until it is hit, and a miss never reveals one.
func Wounded(m *sim.Monster) bool {
	return !m.Removed && m.HP < m.Body.MaxHP
}

// monsterBar places the bar over monster m, centered on it, for a camera at
// (camX, camY).
func monsterBar(m *sim.Monster, camX, camY int) Bar {
	l, t, r, _ := m.Bounds()
	width := max(MonsterBarMinW, Pixels(r)-Pixels(l))
	cx := Pixels(m.X) - camX
	bottom := Pixels(t) - camY - MonsterBarGap
	rect := image.Rect(cx-width/2, bottom-MonsterBarH, cx-width/2+width, bottom)
	return Bar{Rect: rect, HP: m.HP, MaxHP: m.Body.MaxHP, Fill: Fill(m.HP, m.Body.MaxHP, width-2)}
}

// cue builds the feedback of the player's swing for a camera at (camX, camY).
func cue(w *sim.World, camX, camY int) Cue {
	s := w.Player.Swing
	c := Cue{Phase: w.AttackPhase(), Dir: s.Dir, Skill: s.Skill}
	if c.Phase == sim.AttackReady {
		return c
	}
	if c.Phase != sim.AttackRecovery {
		l, t, r, b := w.SwingBox(s.Skill, s.Dir)
		c.Box = image.Rect(Pixels(l)-camX, Pixels(t)-camY, Pixels(r)-camX, Pixels(b)-camY)
	}
	if !s.Resolved {
		return c
	}
	c.Result = MissCue
	if s.Hit {
		c.Result, c.Killed = HitCue, s.Killed
	}
	c.At = image.Pt(Pixels(s.ImpactX)-camX, Pixels(s.ImpactY)-camY)
	c.Age = s.Tick - s.ResolvedAt
	for _, h := range s.Hits {
		c.Targets = append(c.Targets, CueTarget{At: image.Pt(Pixels(h.X)-camX, Pixels(h.Y)-camY), Killed: h.Killed})
	}
	return c
}

// Fill returns how many of width pixels show hp of maxHP health. Some health
// always shows at least a pixel, and health short of full never fills the
// whole width, so a nearly empty or nearly full bar still reads as such.
func Fill(hp, maxHP, width int) int {
	if maxHP <= 0 || width <= 0 || hp <= 0 {
		return 0
	}
	if hp >= maxHP {
		return width
	}
	f := int(int64(hp) * int64(width) / int64(maxHP))
	return max(1, min(f, width-1))
}

// HPText returns hp and maxHP as "hp/max". A number past 99999 shows as
// "99999+", so the text never takes more than HPTextMaxLen characters.
func HPText(hp, maxHP int) string {
	return shown(hp) + "/" + shown(maxHP)
}

func shown(n int) string {
	if n > maxShown {
		return fmt.Sprintf("%d+", maxShown)
	}
	return fmt.Sprint(max(n, 0))
}
