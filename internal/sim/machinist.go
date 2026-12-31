package sim

// MachinistTuning is loaded only by the Machinist trial. Distances are pixels
// and durations are 60 Hz simulation updates.
type MachinistTuning struct {
	Wheel                       WheelTuning
	Grenade                     GrenadeTuning
	Assembly                    AssemblyTuning
	Refund, Shield, ShieldTicks int
	PressTick, PressDamage      int
}

type Machinist struct {
	Tuning             MachinistTuning
	Full, Escape, Hunt bool
	EnhancedGlass      bool
	Tick, Recovery     int
	Wheel              Wheel
	Grenade            Grenade
	Assembly           Assembly
	PressHit           bool
	Bubble             Bubble
	Refunded           int
}

// WheelLanding reports whether a landed wheel can take a hold during
// the end of its own throw recovery. A later grenade's recovery still
// blocks a new hold, even if the same wheel is available.
func (k *Machinist) WheelLanding() bool {
	t := k.Tuning.Wheel
	return k.Wheel.Available() && t.Window-k.Wheel.Window < t.Recovery
}

// Tick existing devices even during a bite. A new press cannot take ownership
// from the claw, including on the update it closes or is interrupted.
func (k *Machinist) prepare(w *World, s *SnapTrial, c Command) bool {
	k.Tick++
	k.PressHit = false
	k.Bubble.tick()
	k.Wheel.tick()
	k.Grenade.tick()
	k.Assembly.tick()
	k.Recovery = max(0, k.Recovery-1)
	if c.CancelAssembly {
		k.Assembly.Interrupt()
	}
	if s.Age+s.GuardTicks > 0 || !w.SwingRecovered() {
		return false
	}
	t := k.Tuning
	g := c.Grenade && !w.prev.Grenade
	v := c.Wheel && !w.prev.Wheel
	// Once the jaws close, either placed device can be triggered while
	// the claw returns. New casts still wait for both recoveries.
	ready := s.Recovery == 0 && k.Recovery == 0
	a := c.Assembly && !w.prev.Assembly && k.Full && !c.CancelAssembly && s.Recovery == 0
	switch {
	case k.Assembly.Held > 0 || a && (k.Recovery == 0 || k.WheelLanding()):
		if k.Assembly.cast(w, t.Assembly, &k.Wheel, a, c.Assembly) {
			k.Recovery = t.Assembly.Recovery
		} else if a && k.Assembly.Held > 0 {
			k.Assembly.wheelOnly = k.Recovery > 0
		} else if a && w.Player.MP < t.Assembly.Cost {
			s.NeedMP = t.Assembly.Cost
		}
	case g && (ready || k.Grenade.Fuse > 0):
		if k.Grenade.cast(w, t.Grenade, c.Drop) && k.Grenade.Thrown {
			k.Recovery = t.Grenade.Recovery
		} else if k.Grenade.Cooldown == 0 && w.Player.MP < t.Grenade.Cost {
			s.NeedMP = t.Grenade.Cost
		}
	case v && (ready || k.Wheel.Available()):
		if k.Wheel.cast(w, t.Wheel, c.Drop) {
			k.Recovery = t.Wheel.Recovery
		} else if k.Wheel.Cooldown == 0 && w.Player.MP < t.Wheel.Cost {
			s.NeedMP = t.Wheel.Cost
		}
	default:
		return k.Recovery > 0
	}
	return true
}

func (k *Machinist) stamp() bool { return k.Escape && k.Tick == k.Tuning.PressTick }

func (k *Machinist) resolve(w *World) int {
	xp := k.Wheel.resolve(w, k.Tuning.Wheel, k.stamp(), k.Hunt)
	xp += k.Grenade.resolve(w, k.Tuning.Grenade)
	return xp + k.Assembly.resolve(w, k.Tuning.Assembly)
}

func (k *Machinist) defend(w *World, s *SnapTrial) {
	k.Refunded = k.dividend(w, s)
	if k.Full && s.Blocked {
		k.Bubble.block(k.Tuning)
	}
	p := &w.Player
	if k.stamp() && !k.Wheel.Shock && abs(p.X-264*Unit) < w.Body.Width/2+12*Unit && p.Protected == 0 {
		k.PressHit = true
		w.Hits++
		p.Protected = w.Body.Protection
		p.HP -= k.Bubble.absorb(k.Tuning.PressDamage)
		if p.HP <= 0 {
			w.defeat()
			return
		}
	}
	w.contactWithShield(&k.Bubble)
}
