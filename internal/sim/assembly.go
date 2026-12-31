package sim

// AssemblyTuning uses pixels for the sweep radius and updates for all timers.
type AssemblyTuning struct {
	Cost, Cooldown, Radius, Damage, Hold, Recovery, StrikeDelay int
}

// Assembly tracks the pending input independently of the deployed wheel.
type Assembly struct {
	X, Y, Held, Cooldown int
	aimedAtWheel         bool
	wheelOnly            bool
	strikeIn             int

	// Events last one update. Built launches the crab, Strike closes the claws.
	Built, Remote, Rejected bool
	Strike                  bool
	Hits                    []SwingHit
}

func (a *Assembly) tick() {
	a.Cooldown = max(0, a.Cooldown-1)
	a.Built, a.Remote, a.Rejected = false, false, false
	a.Strike = a.strikeIn == 1
	a.strikeIn = max(0, a.strikeIn-1)
	a.Hits = nil
}

// Interrupt cancels a held input without interpreting it as a tap.
func (a *Assembly) Interrupt() {
	a.Held, a.aimedAtWheel, a.wheelOnly = 0, false, false
}

// A short release builds at the player's feet unless the hold began
// during throw recovery. Holding to the threshold attempts a remote
// build once, even if the wheel has since expired.
func (a *Assembly) cast(w *World, t AssemblyTuning, wheel *Wheel, pressed, down bool) bool {
	if pressed {
		if a.Cooldown > 0 || w.Player.MP < t.Cost {
			a.Rejected = true
			return false
		}
		a.aimedAtWheel = wheel.Available()
	} else if a.Held == 0 {
		return false
	}
	if down {
		a.Held++
		if a.Held < t.Hold {
			return false
		}
	}
	remote := down
	canBuild := w.Player.Grounded && !a.wheelOnly
	if remote {
		canBuild = a.aimedAtWheel && wheel.Available()
	}
	a.Interrupt()
	if !canBuild || w.Player.MP < t.Cost {
		a.Rejected = true
		return false
	}
	a.X, a.Y = w.Player.X, w.Player.Y
	if remote {
		a.X, a.Y = wheel.X, wheel.Y
		wheel.Consume()
	}
	w.Player.MP -= t.Cost
	a.Cooldown, a.Built, a.Remote = t.Cooldown, true, remote
	a.strikeIn = t.StrikeDelay
	a.Strike = a.strikeIn == 0
	return true
}

// Both pincers share one target list. A monster under the pivot takes one
// hit, and each surviving shell on the sides recoils toward the pivot.
func (a *Assembly) resolve(w *World, t AssemblyTuning) int {
	if !a.Strike {
		return 0
	}
	targets := floorTargets(w, a.X, a.Y, t.Radius*Unit, 4)
	hits, xp := w.damageTargets(targets, 1, t.Damage)
	for _, h := range hits {
		m := &w.Monsters[h.Target]
		m.push = clamp(a.X-m.X, m.push)
	}
	a.Hits = hits
	return xp
}
