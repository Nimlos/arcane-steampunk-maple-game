package sim

import "arcanesteampunk/internal/tuning"

// AttackBody is the player's melee attack in simulation units and ticks, made
// from the tuning data.
type AttackBody struct {
	// Reach is how far the attack box reaches forward past the front edge of
	// the player's body. The box starts at the player's center, so it also
	// covers a monster that stands inside the front half of the body, and it
	// is as tall as the body.
	Reach int
	// Impact is the tick of a swing, counted from its start at 0, on which it
	// hits or misses.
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

// Swing is the player's melee swing. Its result stays after it ends, until the
// next swing starts.
type Swing struct {
	// Active reports whether a swing is under way.
	Active bool
	// Tick counts the ticks since the swing started: 0 on its first tick.
	Tick int
	// Dir is the direction the swing faces, locked when it starts: -1 is
	// left, 1 is right.
	Dir int
	// Resolved reports whether the swing reached its impact tick.
	Resolved bool
	// Hit reports whether the swing hit a monster on its impact tick.
	Hit bool
	// Target is the index in Monsters of the monster it hit, or -1.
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
}

// AttackPhase returns where the player's swing is on this tick.
func (w *World) AttackPhase() AttackPhase {
	s := w.Player.Swing
	switch {
	case !s.Active:
		return AttackReady
	case s.Tick < w.Attack.Impact:
		return AttackWindUp
	case s.Tick == w.Attack.Impact:
		return AttackImpact
	}
	return AttackRecovery
}

// stepSwing advances the swing a tick and ends it on its recovery tick. Then,
// with no swing under way and the attack button down, a new swing starts,
// facing the way of the player's last horizontal input.
func (w *World) stepSwing(c Command) {
	p := &w.Player
	switch {
	case c.Move < 0:
		p.Facing = -1
	case c.Move > 0:
		p.Facing = 1
	}
	s := &p.Swing
	if s.Active {
		s.Tick++
		recovery := w.Attack.MissRecovery
		if s.Hit {
			recovery = w.Attack.HitRecovery
		}
		if s.Tick >= recovery {
			s.Active = false
		}
	}
	if !s.Active && c.Attack {
		*s = Swing{Active: true, Dir: p.Facing, Target: -1}
	}
}

// AttackBox returns the box a swing facing dir hits from where the player
// stands now: the left, top, right, and bottom edges, in units. It reaches
// from the player's center to Reach past the front of their body, and is as
// tall as the body.
func (w *World) AttackBox(dir int) (left, top, right, bottom int) {
	pl, pt, pr, pb := w.Bounds()
	x := w.Player.X
	if dir < 0 {
		return pl - w.Attack.Reach, pt, x, pb
	}
	return x, pt, pr + w.Attack.Reach, pb
}

// SwingTarget returns the index in Monsters of the monster a swing facing dir
// would hit from where the player stands now: of the present monsters whose
// body overlaps the attack box with a positive area and that no solid
// terrain hides, the closest one ahead. A monster whose center is ahead of
// the player's center, or on it, beats one whose center is behind, which
// only reaches into the box. Then the monster whose near side is closest
// ahead of the player's center wins, a near side on or behind the center
// counting as on it. The lowest marker ID breaks a tie. ok is false when
// there is none.
func (w *World) SwingTarget(dir int) (i int, ok bool) {
	al, at, ar, ab := w.AttackBox(dir)
	best, bestID, bestBehind := 0, 0, false
	for j := range w.Monsters {
		m := &w.Monsters[j]
		if m.Removed {
			continue
		}
		ml, mt, mr, mb := m.Bounds()
		if !overlaps(al, at, ar, ab, ml, mt, mr, mb) || w.hidden(dir, m) {
			continue
		}
		behind := (m.X-w.Player.X)*dir < 0
		d := ml - al
		if dir < 0 {
			d = ar - mr
		}
		d = max(d, 0)
		better := !ok ||
			bestBehind && !behind ||
			behind == bestBehind && (d < best || d == best && m.Marker.ID < bestID)
		if better {
			i, best, bestID, bestBehind, ok = j, d, m.Marker.ID, behind, true
		}
	}
	return i, ok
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

// resolveSwing lets a swing on its impact tick hit its target, from where the
// player stands now and facing the way the swing does. A hit takes the
// attack's damage from the monster. A monster left with health chases the
// player from the next tick; one left with none is defeated and removed
// until its kind's respawn delay is up. A swing resolves once, and hits at
// most one monster. It returns the XP its defeats earn: the defeated
// monster's kind's reward, or 0.
func (w *World) resolveSwing() (xp int) {
	s := &w.Player.Swing
	if !s.Active || s.Resolved || s.Tick != w.Attack.Impact {
		return 0
	}
	s.Resolved = true
	i, ok := w.SwingTarget(s.Dir)
	if !ok {
		l, t, r, b := w.AttackBox(s.Dir)
		s.ImpactX, s.ImpactY = r, (t+b)/2
		if s.Dir < 0 {
			s.ImpactX = l
		}
		return 0
	}
	m := &w.Monsters[i]
	s.ImpactX, s.ImpactY = m.X, m.Y-m.Body.Height/2
	m.HP = max(0, m.HP-w.Attack.Damage)
	s.Hit, s.Target, s.TargetID, s.TargetHP = true, i, m.Marker.ID, m.HP
	if m.HP > 0 {
		m.Chasing, m.Pause = true, 0
		return 0
	}
	s.Killed = true
	w.RemoveMonster(i)
	w.Kills++
	w.Killed = i
	return m.Body.XP
}
