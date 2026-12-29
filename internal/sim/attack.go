package sim

import (
	"sort"

	"arcanesteampunk/internal/tuning"
)

// AttackBody is the player's melee attack in simulation units and ticks, made
// from the tuning data.
type AttackBody struct {
	// Reach is how far the attack box reaches forward past the front edge of
	// the player's body. The box starts at the player's center, so it also
	// covers a monster that stands inside the front half of the body, and it
	// is as tall as the body.
	Reach int
	// Impact is the first tick that can connect, counting from zero.
	Impact int
	// HitRecovery and MissRecovery are the ticks of a swing that hit or missed
	// on which the next swing can start.
	HitRecovery, MissRecovery int
	// Damage is how many hit points a hit takes from the monster.
	Damage int
}

// NewAttackBody converts the attack's tuning to simulation units.
func NewAttackBody(a tuning.Attack) AttackBody {
	return AttackBody{
		Reach:        a.ReachPx * Unit,
		Impact:       a.ImpactTicks,
		HitRecovery:  a.HitRecoveryTicks,
		MissRecovery: a.MissRecoveryTicks,
		Damage:       a.Damage,
	}
}

// AttackPhase is where a swing is.
type AttackPhase int

const (
	// AttackReady means no swing is under way: the next one can start.
	AttackReady AttackPhase = iota
	// AttackWindUp is a swing before its impact tick.
	AttackWindUp
	// AttackImpact is the tick the swing hits or misses.
	AttackImpact
	// AttackRecovery is a swing after its impact, until the next can start.
	AttackRecovery
)

func (p AttackPhase) String() string {
	switch p {
	case AttackReady:
		return "ready"
	case AttackWindUp:
		return "wind-up"
	case AttackImpact:
		return "impact"
	case AttackRecovery:
		return "recovery"
	}
	return "unknown"
}

// Swing is the player's melee swing: the basic attack or a learned skill. Its
// result stays after it ends, until the next swing starts.
type Swing struct {
	// Active reports whether a swing is under way.
	Active bool
	// Skill is the skill the swing uses, or NoSkill for the basic attack. It
	// sets the swing's reach, timing, damage, and how many monsters it hits.
	Skill Skill
	// Tick counts the ticks since the swing started: 0 on its first tick.
	Tick int
	// Dir is the direction the swing faces, locked when it starts: -1 is
	// left, 1 is right.
	Dir int
	// Resolved reports whether a hit landed or the window expired.
	Resolved bool
	// ResolvedAt anchors the HUD cue to the actual hit or miss.
	ResolvedAt int
	// Hit reports whether the swing hit a monster on its impact tick.
	Hit bool
	// Target is the index in Monsters of the monster it hit, or -1. A sweep
	// that hit several keeps the closest here, and every one in Hits.
	Target int
	// TargetID is the marker ID of the monster it hit, or 0.
	TargetID int
	// TargetHP is the hit monster's health just after the hit: 0 when the hit
	// defeated it.
	TargetHP int
	// Killed reports whether the hit defeated the monster.
	Killed bool
	// ImpactX and ImpactY are where the swing landed, in units, set on its
	// impact tick: the center of the monster it hit, or the middle of the
	// attack box's front edge when it missed. They stay after a killing blow
	// removes the monster, so the feedback can show where it fell.
	ImpactX, ImpactY int
	// Hits lists every monster the swing hit on its impact tick, closest
	// first, each once: one at most for the basic attack and Heavy Strike,
	// and every one in reach for a sweep. Target and the fields after it
	// repeat the first.
	Hits []SwingHit
}

// SwingHit is one monster a swing hit.
type SwingHit struct {
	// Target is the index in Monsters of the monster, and TargetID its
	// marker ID.
	Target, TargetID int
	// HP is its health just after the hit: 0 when the hit defeated it.
	HP int
	// Killed reports whether the hit defeated it.
	Killed bool
	// X and Y are its center when the hit landed, in units.
	X, Y int
}

// AttackPhase returns where the player's swing is on this tick.
func (w *World) AttackPhase() AttackPhase {
	s := w.Player.Swing
	switch {
	case !s.Active:
		return AttackReady
	case !s.Resolved:
		return AttackWindUp
	case s.Tick == s.ResolvedAt:
		return AttackImpact
	}
	return AttackRecovery
}

// stepSwing advances the swing a tick and ends it on its recovery tick. Then,
// with no swing under way, a fresh press of the skill button starts the
// learned skill when the player can pay its MP cost, and spends the cost
// once; otherwise the attack button starts a basic swing. A new swing faces the
// way of the player's last horizontal input, move.
func (w *World) stepSwing(move int, attack bool, skill Skill) {
	p := &w.Player
	switch {
	case move < 0:
		p.Facing = -1
	case move > 0:
		p.Facing = 1
	}
	s := &p.Swing
	if s.Active {
		s.Tick++
		if s.Tick >= w.recovery(*s) {
			s.Active = false
		}
	}
	if s.Active {
		return
	}
	switch {
	case skill != NoSkill && p.MP >= w.SkillBody(skill).MPCost:
		*s = Swing{Active: true, Skill: skill, Dir: p.Facing, Target: -1}
		p.MP -= w.SkillBody(skill).MPCost
	case attack:
		*s = Swing{Active: true, Dir: p.Facing, Target: -1}
	}
}

// AttackBox returns the box a basic swing facing dir hits from where the
// player stands now, as SwingBox does.
func (w *World) AttackBox(dir int) (left, top, right, bottom int) {
	return w.SwingBox(NoSkill, dir)
}

// SwingBox returns the box a swing of the skill sk facing dir hits from where
// the player stands now: the left, top, right, and bottom edges, in units. It
// reaches from the player's center to the skill's reach past the front of
// their body, and is as tall as the body.
func (w *World) SwingBox(sk Skill, dir int) (left, top, right, bottom int) {
	pl, pt, pr, pb := w.Bounds()
	x, reach := w.Player.X, w.Move(sk).Reach
	if dir < 0 {
		return pl - reach, pt, x, pb
	}
	return x, pt, pr + reach, pb
}

// SwingTarget chooses the nearest horizontal center, preferring monsters
// ahead. Exact ties favor the least recently hit, then the lowest marker ID.
func (w *World) SwingTarget(dir int) (i int, ok bool) {
	ts := w.SwingTargets(NoSkill, dir)
	if len(ts) == 0 {
		return 0, false
	}
	return ts[0], true
}

// SwingTargets returns the index in Monsters of every monster a swing of the
// skill sk facing dir could hit from where the player stands now: the
// present monsters whose body overlaps the skill's box with a positive area
// and that no solid terrain hides. They come closest first, in SwingTarget's
// order, which picks the first.
func (w *World) SwingTargets(sk Skill, dir int) []int {
	al, at, ar, ab := w.SwingBox(sk, dir)
	var targets []int
	for j := range w.Monsters {
		m := &w.Monsters[j]
		if m.Removed {
			continue
		}
		ml, mt, mr, mb := m.Bounds()
		if overlaps(al, at, ar, ab, ml, mt, mr, mb) && !w.hidden(dir, m) {
			targets = append(targets, j)
		}
	}
	w.orderTargets(targets, dir)
	return targets
}

func (w *World) orderTargets(targets []int, dir int) {
	sort.Slice(targets, func(i, j int) bool { return w.preferTarget(&w.Monsters[targets[i]], &w.Monsters[targets[j]], dir) })
}

func (w *World) preferTarget(a, b *Monster, dir int) bool {
	da, db := (a.X-w.Player.X)*dir, (b.X-w.Player.X)*dir
	if (da < 0) != (db < 0) {
		return da >= 0
	}
	if abs(da) != abs(db) {
		return abs(da) < abs(db)
	}
	if a.lastHit != b.lastHit {
		return a.lastHit < b.lastHit
	}
	return a.Marker.ID < b.Marker.ID
}

// hidden reports whether solid terrain stands between the player's front and
// the monster m, ahead in the direction dir: whether a solid tile overlaps,
// with a positive area, the gap from the front of the player's body to the
// near side of m's, across the heights the player's body and m's share.
func (w *World) hidden(dir int, m *Monster) bool {
	pl, pt, pr, pb := w.Bounds()
	ml, mt, mr, mb := m.Bounds()
	gl, gr := pr, ml
	if dir < 0 {
		gl, gr = mr, pl
	}
	gt, gb := max(pt, mt), min(pb, mb)
	if gl >= gr || gt >= gb {
		return false
	}
	t := w.tile()
	for ty := floorDiv(gt, t); ty <= floorDiv(gb-1, t); ty++ {
		for tx := floorDiv(gl, t); tx <= floorDiv(gr-1, t); tx++ {
			if w.solid(tx, ty) {
				return true
			}
		}
	}
	return false
}

const basicWindowTicks = 4

// resolveSwing lets a swing on its impact tick hit its targets, from where the
// player stands now and facing the way the swing does: the closest one for
// the basic attack and Heavy Strike, and every one for a sweep, each once.
// Every hit lands before any monster's touch on the tick. A hit takes the
// swing's damage from the monster. A monster left with health chases the
// player after stagger; one left with none is defeated and removed
// until its kind's respawn delay is up. A swing resolves once. It returns the
// XP its defeats earn: the sum of the defeated monsters' kinds' rewards.
func (w *World) resolveSwing() (xp int) {
	s := &w.Player.Swing
	move := w.Move(s.Skill)
	if !s.Active || s.Resolved || s.Tick < move.Impact {
		return 0
	}
	targets := w.SwingTargets(s.Skill, s.Dir)
	// The basic swing can connect on any of four ticks. Respect shorter custom recoveries.
	if len(targets) == 0 && s.Skill == NoSkill && s.Tick-move.Impact < basicWindowTicks-1 && s.Tick+1 < min(move.HitRecovery, move.MissRecovery) {
		return 0
	}
	s.Resolved, s.ResolvedAt = true, s.Tick
	if !s.Skill.MultiTarget() && len(targets) > 1 {
		targets = targets[:1]
	}
	if len(targets) == 0 {
		l, t, r, b := w.SwingBox(s.Skill, s.Dir)
		s.ImpactX, s.ImpactY = r, (t+b)/2
		if s.Dir < 0 {
			s.ImpactX = l
		}
		return 0
	}
	s.Hits, xp = w.damageTargets(targets, s.Dir, move.Damage)
	h := s.Hits[0]
	s.Hit, s.Target, s.TargetID, s.TargetHP, s.Killed = true, h.Target, h.TargetID, h.HP, h.Killed
	s.ImpactX, s.ImpactY = h.X, h.Y
	return xp
}

// damageTargets applies one impact to a nonempty group in target order.
func (w *World) damageTargets(targets []int, dir, damage int) (hits []SwingHit, xp int) {
	w.hitSequence++
	for _, i := range targets {
		m := &w.Monsters[i]
		h := SwingHit{Target: i, TargetID: m.Marker.ID, X: m.X, Y: m.Y - m.Body.Height/2}
		m.HP = max(0, m.HP-damage)
		h.HP = m.HP
		if m.HP > 0 {
			m.stagger(dir, w.hitSequence)
		} else {
			h.Killed = true
			w.RemoveMonster(i)
			w.Kills++
			if w.Killed < 0 {
				w.Killed = i
			}
			w.KilledAll = append(w.KilledAll, i)
			xp += m.Body.XP
		}
		hits = append(hits, h)
	}
	return hits, xp
}
