package sim

// The Vanguard is a loan in the Reedbank spike. Neither the expedition nor
// a character's permanent skill bindings know about its input or timers.
type VanguardMove int

const (
	KeelCut VanguardMove = iota + 1
	LiftStep
	Breakwater
	Deadweight
)

const (
	CatchWindow  = 14 // first 233 ms of a fresh guard, including the press
	BallastTicks = 3 * TicksPerSecond
	GuardLimit   = TicksPerSecond
	KeelReturn   = 18
)

// Rank I prices and durations. Impact and recovery count from input tick zero.
type VanguardTiming struct {
	Cost, Cooldown, Impact, Recovery int
}

func (a VanguardMove) Timing() VanguardTiming {
	switch a {
	case KeelCut:
		return VanguardTiming{4, 0, 8, 24}
	case LiftStep:
		return VanguardTiming{5, 300, 3, 19}
	case Breakwater:
		return VanguardTiming{8, 540, 0, 18}
	case Deadweight:
		return VanguardTiming{14, 1500, 14, 38}
	}
	return VanguardTiming{}
}

type VanguardInput struct {
	Move                      int
	Jump, Attack, Guard, Down bool
	Skill                     VanguardMove
}

// VanguardBlow is a committed claw. Until is the remaining warning in ticks.
// Zero resolves one strike at Range pixels after movement.
type VanguardBlow struct {
	Monster, Dir, Range, Until int
}

type VanguardDenial int

const (
	VanguardBusy VanguardDenial = iota + 1
	VanguardCooldown
	VanguardMana
	VanguardGround
	VanguardEmpty
	VanguardLocked
)

// VanguardEvents only describes this update. A movement sound follows an
// accepted action, a contact sound follows Hits, once even on a group.
type VanguardEvents struct {
	Hits                                       []SwingHit
	Blocked, Refunded                          int
	Braced, Guarded, Caught, Vented, Feathered bool
	Denied                                     VanguardDenial
	Requested                                  VanguardMove
}

type Vanguard struct {
	Opening                    bool
	Action                     VanguardMove
	Age, Dir, Recovery         int
	Heavy                      bool
	Cooldown                   [Deadweight + 1]int
	Guard, GuardDir, BraceWait int
	Weight, RefundWait         int
	Slab, SlabDir, SlabTicks   int
	Events                     VanguardEvents
	prev                       VanguardInput
	featherDir                 int
	// Keel Cut can only return to the closest victim of its first contact.
	nearest  int
	stepHits []int
}

// Step shares the expedition's fixed movement and attack order. Restrict
// controls before movement, pay on acceptance after regen, and resolve hits
// before incoming blows. An interrupted or missed swing still costs mana.
func (v *Vanguard) Step(w *World, in VanguardInput, blows ...VanguardBlow) {
	v.Events = VanguardEvents{}
	v.tick(w, in)
	price := v.start(w, in)
	c := Command{Move: in.Move, Jump: in.Jump, Attack: in.Attack}
	if v.Guard > 0 {
		c.Move, c.Jump = 0, false
	}
	if v.Heavy || v.Action == Deadweight {
		c.Move, c.Jump = 0, false
	} else if v.Action == LiftStep && v.Age < LiftStepEnd {
		c.Move = 0
	}
	// A planted press cannot queue a jump for the first free frame.
	if in.Jump && v.prev.Jump && !w.prev.Jump {
		c.Jump = false
	}
	v.prev = in
	deaths, falls := w.Defeats, w.Respawns
	w.step(c, combatStep{
		prepare: func(w *World, _ Command) bool {
			w.Player.MP -= price
			if v.Action == LiftStep && !v.Heavy {
				v.stride(w)
			}
			return v.Action == 0 && v.Guard == 0 && !v.Events.Braced && in.Skill == 0
		},
		resolve: func() int {
			if w.Respawns != falls {
				return 0
			}
			return v.resolve(w, c)
		},
		contact: func() { v.defend(w, blows) },
	})
	if w.Defeats != deaths || w.Respawns != falls {
		*v = Vanguard{Opening: v.Opening, prev: in}
	}
}

func (v *Vanguard) tick(w *World, in VanguardInput) {
	for i, n := range v.Cooldown {
		if n > 0 {
			v.Cooldown[i]--
		}
	}
	v.RefundWait = max(0, v.RefundWait-1)
	v.BraceWait = max(0, v.BraceWait-1)
	v.Events.Vented = v.Weight == 1
	v.Weight = max(0, v.Weight-1)
	v.SlabTicks = max(0, v.SlabTicks-1)
	if v.SlabTicks == 0 {
		v.Slab = 0
	}
	if v.Guard > 0 {
		if v.Guard >= GuardLimit || !in.Guard && v.Guard >= CatchWindow {
			v.Guard = 0
			v.BraceWait = 12
		} else {
			v.Guard++
		}
	}
	if v.Action != 0 {
		v.Age++
		if v.Age >= v.Recovery {
			v.Action, v.Age, v.Heavy = 0, 0, false
		}
	}
	// Feather Edge rewards the first reversal after connecting on the run.
	// Only this free swing can end five ticks sooner. No time carries over.
	s := &w.Player.Swing
	if v.featherDir != 0 && s.Active && !w.SwingRecovered() && in.Move == -v.featherDir {
		s.Tick += 5
		v.featherDir = 0
		v.Events.Feathered = true
	}
	if w.SwingRecovered() {
		v.featherDir = 0
	}
}

func (v *Vanguard) start(w *World, in VanguardInput) int {
	fresh := in.Skill != 0 && in.Skill != v.prev.Skill
	guard := in.Guard && !v.prev.Guard
	if !fresh && !guard {
		return 0
	}
	v.Events.Requested = in.Skill
	if v.Guard > 0 || v.Action != 0 || (!guard && !in.Down && !w.SwingRecovered()) {
		v.Events.Denied = VanguardBusy
		return 0
	}
	d := w.Player.Facing
	if in.Move != 0 {
		d = in.Move
	}
	if guard {
		if v.BraceWait > 0 {
			v.Events.Denied = VanguardBusy
			return 0
		}
		// A fresh guard takes priority over a free swing, even if the
		// attack button is held. A paid skill keeps its commitment.
		v.stopFreeSwing(w)
		v.Guard, v.GuardDir = 1, d
		v.Events.Braced = true
		w.Player.Facing = d
		return 0
	}
	a := in.Skill
	t := a.Timing()
	switch {
	case a < KeelCut || a > Deadweight || v.Opening && a == Deadweight:
		v.Events.Denied = VanguardLocked
	case v.Cooldown[a] > 0:
		v.Events.Denied = VanguardCooldown
	case (a == Deadweight || in.Down) && (!w.Player.Grounded || in.Jump && !v.prev.Jump):
		v.Events.Denied = VanguardGround
	case in.Down && v.Weight == 0:
		v.Events.Denied = VanguardEmpty
	case w.mpNextTick() < t.Cost:
		v.Events.Denied = VanguardMana
	default:
		v.Dir, v.Action, v.Heavy, v.Age = d, a, in.Down, 0
		v.Cooldown[a], v.Recovery = t.Cooldown, t.Recovery
		w.Player.Facing = d
		if v.Heavy {
			// A held free attack can resume one tick after the catch.
			// The explicit spend takes priority, only after validation.
			v.stopFreeSwing(w)
			v.Weight = 0
			if a == KeelCut {
				v.Recovery = 32
			}
		}
		v.nearest = -1
		v.stepHits = v.stepHits[:0]
		if a == Breakwater {
			v.Slab, v.SlabDir, v.SlabTicks = 1, d, 120
			if v.Heavy {
				v.Slab = 2
			}
		}
		return t.Cost
	}
	return 0
}

func (v *Vanguard) stopFreeSwing(w *World) {
	w.Player.Swing.Active = false
	v.featherDir = 0
	v.Events.Feathered = false
}

func (v *Vanguard) resolve(w *World, c Command) int {
	if v.Action == 0 {
		xp := w.resolveSwing()
		s := &w.Player.Swing
		if w.AttackPhase() == AttackImpact && s.Hit {
			v.Events.Hits = s.Hits
			if !v.Opening && c.Move != 0 {
				v.featherDir = c.Move
			}
		}
		return xp
	}
	switch v.Action {
	case KeelCut:
		if v.Age == KeelCut.Timing().Impact {
			targets := v.ahead(w, 64, 3)
			if len(targets) > 0 {
				v.nearest = targets[0]
			}
			return v.hit(w, targets, v.Dir, 15)
		}
		if v.Heavy && v.Age == KeelReturn && v.nearest >= 0 {
			for _, i := range v.ahead(w, 64, len(w.Monsters)) {
				if i == v.nearest {
					return v.hit(w, []int{i}, v.Dir, 15)
				}
			}
		}
	case LiftStep:
		return v.stepImpact(w)
	case Deadweight:
		if v.Age == Deadweight.Timing().Impact && w.Player.Grounded {
			return v.quake(w)
		}
	}
	return 0
}

func (v *Vanguard) ahead(w *World, reach, limit int) []int {
	p := &w.Player
	l, r := p.X, p.X+reach*Unit*v.Dir
	var targets []int
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed {
			continue
		}
		ml, mt, mr, mb := m.Bounds()
		if overlaps(min(l, r), p.Y-w.Body.Height, max(l, r), p.Y, ml, mt, mr, mb) && !w.hidden(v.Dir, m) {
			targets = append(targets, i)
		}
	}
	w.orderTargets(targets, v.Dir)
	return targets[:min(limit, len(targets))]
}

func (v *Vanguard) hit(w *World, targets []int, dir, damage int) int {
	if len(targets) == 0 {
		return 0
	}
	hits, xp := w.damageTargets(targets, dir, w.Hit(damage))
	v.Events.Hits = append(v.Events.Hits, hits...)
	return xp
}
