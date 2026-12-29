package sim

import (
	"errors"

	"arcanesteampunk/internal/tuning"
)

// Skill is a job skill the player can learn with a skill point, or NoSkill
// for the basic attack, which every player has and which has no ranks.
type Skill int

const (
	// NoSkill is the basic attack: no skill learned, or a swing of the basic
	// attack.
	NoSkill Skill = iota
	// HeavyStrike hits one target for more than a basic hit.
	HeavyStrike
	// Sweep hits every target in its wider box, once each, on one impact
	// tick.
	Sweep
)

// Skills lists the skills a level-1 player chooses between, in the order the
// choice shows them, from left to right.
var Skills = []Skill{HeavyStrike, Sweep}

func (s Skill) String() string {
	switch s {
	case NoSkill:
		return "basic attack"
	case HeavyStrike:
		return "Heavy Strike"
	case Sweep:
		return "Sweep"
	}
	return "unknown skill"
}

// MultiTarget reports whether a swing of the skill hits every target in its
// box, rather than the closest one.
func (s Skill) MultiTarget() bool { return s == Sweep }

// SkillBody is a skill's swing and MP cost in simulation units and ticks, made
// from the tuning data.
type SkillBody struct {
	AttackBody
	// MPCost is how much mana one use costs.
	MPCost int
}

// NewSkillBody converts a skill's tuning to simulation units.
func NewSkillBody(s tuning.Skill) SkillBody {
	return SkillBody{AttackBody: NewAttackBody(s.Attack), MPCost: s.MPCost}
}

// SkillBodies are the tuned bodies of the skills a player can learn.
type SkillBodies struct {
	HeavyStrike, Sweep SkillBody
}

// NewSkillBodies converts the skills' tuning.
func NewSkillBodies(t tuning.Skills) SkillBodies {
	return SkillBodies{HeavyStrike: NewSkillBody(t.HeavyStrike), Sweep: NewSkillBody(t.Sweep)}
}

// SkillBody returns the tuned body of the skill s. NoSkill gives the basic
// attack with no MP cost.
func (w *World) SkillBody(s Skill) SkillBody {
	b := SkillBody{AttackBody: w.Attack}
	switch s {
	case HeavyStrike:
		b = w.Skills.HeavyStrike
	case Sweep:
		b = w.Skills.Sweep
	}
	b.Damage = w.Hit(b.Damage)
	return b
}

// Move returns the swing of the skill s: the basic attack for NoSkill.
func (w *World) Move(s Skill) AttackBody { return w.SkillBody(s).AttackBody }

// Why a choice is rejected.
var (
	// ErrNotLevel1 rejects a choice before the player reaches level 1.
	ErrNotLevel1 = errors.New("the player has not reached level 1")
	// ErrAlreadyChosen rejects a second choice on the same expedition.
	ErrAlreadyChosen = errors.New("the player already learned a skill on this expedition")
	// ErrNoSkillPoint rejects a choice without an unspent skill point.
	ErrNoSkillPoint = errors.New("the player has no unspent skill point")
	// ErrUnknownSkill rejects a choice of anything but HeavyStrike or Sweep.
	ErrUnknownSkill = errors.New("the skill is not one the player can learn")
)

// CanLearn reports why the player can't learn the skill s now, or nil when
// they can: they must be level 1, have an unspent skill point, and have
// learned no skill on this expedition.
func (w *World) CanLearn(s Skill) error {
	g := w.Progress
	switch {
	case s != HeavyStrike && s != Sweep:
		return ErrUnknownSkill
	case g.Level < 1:
		return ErrNotLevel1
	case g.Skill != NoSkill:
		return ErrAlreadyChosen
	case g.SkillPoints < 1:
		return ErrNoSkillPoint
	}
	return nil
}

// CanChoose reports whether the player can choose a skill now, as CanLearn
// says for either skill. The choice opens only then.
func (w *World) CanChoose() bool { return w.CanLearn(HeavyStrike) == nil }

// Learn spends one skill point on the skill s and learns it, together, when
// CanLearn allows it. The attribute points stay as they are. It returns
// CanLearn's error, and changes nothing, otherwise. Confirming the choice
// calls it.
func (w *World) Learn(s Skill) error {
	if err := w.CanLearn(s); err != nil {
		return err
	}
	w.Progress.SkillPoints--
	w.Progress.Skill = s
	w.Choice.Open = false
	return nil
}

// Choice is the two-option skill choice. While it is open the world doesn't
// tick: Step routes the commands to the choice until a confirm or a cancel.
type Choice struct {
	// Open reports whether the choice shows.
	Open bool
	// Selected is the skill a confirm would learn. It starts on the first of
	// Skills each time the choice opens.
	Selected Skill
}

// stepChoice runs the choice for one tick and reports whether it took the
// tick: whether the choice was open, or opened on it. Each action needs a
// fresh press, a button that was up on the last tick: the menu button opens
// it when the player can choose, a left or right move selects that option,
// confirm learns the selected skill and closes it, and cancel closes it with
// the point unspent. A button held while the choice opens or closes does
// nothing until it is pressed again.
func (w *World) stepChoice(c Command) bool {
	prev := w.prev
	ch := &w.Choice
	if !ch.Open {
		if !c.Menu || prev.Menu || !w.CanChoose() {
			return false
		}
		*ch = Choice{Open: true, Selected: Skills[0]}
		w.attackHeld = c.Attack
		return true
	}
	w.attackHeld = c.Attack
	switch {
	case c.Cancel && !prev.Cancel:
		ch.Open = false
	case c.Confirm && !prev.Confirm:
		// The choice opens only when the player can choose, and nothing
		// changes while it shows, so Learn succeeds. Either way it closes.
		_ = w.Learn(ch.Selected)
		ch.Open = false
	case c.Move < 0 && prev.Move >= 0:
		ch.Selected = Skills[0]
	case c.Move > 0 && prev.Move <= 0:
		ch.Selected = Skills[len(Skills)-1]
	}
	return true
}

// SkillReady reports whether a fresh press of the skill button on the next
// tick would start the learned skill: the player learned one, no swing is
// under way then, and they have the MP for it then.
func (w *World) SkillReady() bool {
	return w.Progress.Skill != NoSkill && w.SwingRecovered() && w.SkillAffordable()
}

// SwingRecovered reports whether no swing is under way on the next tick, so a
// fresh press then could start one.
func (w *World) SwingRecovered() bool {
	s := w.Player.Swing
	return !s.Active || s.Tick+1 >= w.recovery(s)
}

// SkillAffordable reports whether the player has the MP for the learned
// skill on the next tick, counting the MP that tick recovers first. It is
// false without a learned skill.
func (w *World) SkillAffordable() bool {
	if w.Progress.Skill == NoSkill {
		return false
	}
	return w.mpNextTick() >= w.SkillBody(w.Progress.Skill).MPCost
}

// mpNextTick is the player's MP after the next tick's recovery.
func (w *World) mpNextTick() int {
	p := w.Player
	if p.MP < w.Body.MaxMP && p.ManaTicks+1 >= w.Body.MPRecoveryTicks {
		return p.MP + 1
	}
	return p.MP
}

// recovery is the tick of the swing s on which the next swing can start.
func (w *World) recovery(s Swing) int {
	m := w.Move(s.Skill)
	if s.Hit {
		return m.HitRecovery
	}
	return m.MissRecovery
}
