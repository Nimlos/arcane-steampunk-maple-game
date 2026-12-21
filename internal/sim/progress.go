package sim

import "arcanesteampunk/internal/tuning"

// The points a player gets on reaching level 1. The skill point buys Heavy
// Strike or the sweep; the attribute points stay unspent until a later card
// lets the player spend them.
const (
	// Level1SkillPoints is the skill points level 1 awards.
	Level1SkillPoints = 1
	// Level1AttributePoints is the attribute points level 1 awards.
	Level1AttributePoints = 5
)

// Progress is the player's experience and level on this expedition. A fresh
// expedition, New, starts it at level 0 with nothing; the player's respawns,
// from a fall or a lethal contact hit, keep it.
type Progress struct {
	// Level is the player's character level: 0, then 1 once XP reaches the
	// tuned threshold. Level 1 is the last level of the box playtest.
	Level int
	// XP is the experience points earned. It stops at the level-1 threshold:
	// a defeat that overshoots it, or any defeat at level 1, adds no more.
	XP int
	// SkillPoints and AttributePoints are the unspent points the player
	// earned. Level 1 adds Level1SkillPoints and Level1AttributePoints once.
	SkillPoints, AttributePoints int
	// Skill is the job skill the player learned with a skill point, or
	// NoSkill. A player learns one skill at most on an expedition.
	Skill Skill
	// Chord is the chord slot the learned skill is bound to, plus one, or 0
	// while it is unbound. A fall keeps it; a restart clears it with the
	// rest of the progress.
	Chord int
}

// ProgressBody is how the player levels up, made from the tuning data.
type ProgressBody struct {
	// Level1XP is how many XP a level-0 player needs to reach level 1.
	Level1XP int
}

// NewProgressBody converts the progression's tuning.
func NewProgressBody(p tuning.Progression) ProgressBody {
	return ProgressBody{Level1XP: p.Level1XP}
}

// earn credits the player xp experience points for the monsters the player
// defeated on this tick, then levels a level-0 player who reached the
// threshold up to level 1, adding the level's points once.
func (w *World) earn(xp int) {
	if xp <= 0 {
		return
	}
	g := &w.Progress
	before := g.XP
	g.XP = min(g.XP+xp, w.Progression.Level1XP)
	w.Earned = g.XP - before
	if g.Level == 0 && g.XP >= w.Progression.Level1XP {
		g.Level = 1
		g.SkillPoints += Level1SkillPoints
		g.AttributePoints += Level1AttributePoints
		w.LeveledUp = true
	}
}
