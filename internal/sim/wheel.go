package sim

// WheelTuning uses pixels for distances and simulation updates for timers.
type WheelTuning struct {
	Cost, Cooldown, Range, Flight, Window, Catch, Radius, Damage, Recovery int
}

// Wheel belongs to the Machinist trial. X,Y mark the landing during
// flight, then the wheel's feet, including after a swap.
type Wheel struct {
	X, Y, FromX, FromY              int
	Flight, Window, Catch, Cooldown int
	// Events last until the next tick.
	Swapped, Thrown, Shock, Blocked bool
	Hits                            []SwingHit
}

// tick runs before input. A window of N includes the action itself and
// the following N-1 updates. Neither exchange nor consumption restarts it.
func (v *Wheel) tick() {
	v.Thrown, v.Swapped, v.Shock, v.Blocked, v.Hits = false, false, false, false, nil
	v.Flight = max(0, v.Flight-1)
	v.Window = max(0, v.Window-1)
	v.Catch = max(0, v.Catch-1)
	v.Cooldown = max(0, v.Cooldown-1)
}

// Available reports whether the wheel is ready for either a swap or a crab.
func (v *Wheel) Available() bool { return v.Window > 0 && v.Flight == 0 }

// Consume spends the deployed wheel without resetting the throw cooldown.
func (v *Wheel) Consume() { v.Window, v.Flight = 0, 0 }

// The wheel can cross open space and one-way tops. Check support under
// the marker itself and leave enough room for the whole player on arrival.
func wheelLanding(w *World, x, y int) bool {
	t := w.tile()
	col, row := floorDiv(x, t), floorDiv(y, t)
	if y%t != 0 || !w.rowBlocks(row, col, col, true) {
		return false
	}
	probe := World{Map: w.Map, Body: w.Body, Player: Player{X: x, Y: y}}
	if probe.Stuck() {
		return false
	}
	// Clear the higher bank, then descend on the lower side. A solid
	// wall across the route or a roof over the lower end stops the swap.
	p := &w.Player
	high := min(p.Y, y) - 1
	return snapClear(w, p.X, high, x, high) &&
		snapClear(w, p.X, p.Y-1, p.X, high) && snapClear(w, x, high, x, y-1)
}

// Aim at the highest landing within reach. Down chooses the lowest.
// If the player's footprint would just clip a shelf at full range,
// pull the marker back onto that shelf instead of losing it to the floor.
func wheelTarget(w *World, reach int, down bool) (x, y int, found bool) {
	p, tile := &w.Player, w.tile()
	top := max(w.Body.Height, p.Y-reach*Unit)
	first := (top + tile - 1) / tile
	for d := reach; d > 0; d-- {
		if found && (down || (reach-d)*Unit > w.Body.Width/2) {
			break
		}
		candidate := p.X + p.Facing*d*Unit
		for row := first; row < w.Map.H; row++ {
			height := row * tile
			if found && !down && height >= y {
				break
			}
			if wheelLanding(w, candidate, height) {
				x, y, found = candidate, height, true
				if !down {
					break
				}
			}
		}
	}
	return x, y, found
}

// Leave the spent wheel on the bank below the departure point. A swap
// over a pit still rescues the player even when no such bank exists.
func wheelFloor(w *World) int {
	if !w.Player.Grounded {
		probe := World{Map: w.Map, Body: w.Body, Player: w.Player}
		if probe.moveY(max(0, w.Map.PixelH()*Unit-probe.Player.Y)) {
			return probe.Player.Y
		}
	}
	return w.Player.Y
}

// CanSwap is also the landing indicator. Recheck on the actual input tick.
func (v *Wheel) CanSwap(w *World) bool {
	return v.Available() && wheelLanding(w, v.X, v.Y)
}

func (v *Wheel) cast(w *World, t WheelTuning, down bool) bool {
	p := &w.Player
	if v.Available() {
		if !v.CanSwap(w) {
			v.Blocked = true
			return false
		}
		p.X, p.Y, v.X, v.Y = v.X, v.Y, p.X, wheelFloor(w)
		p.VY, p.Grounded = 0, true
		v.Consume()
		v.Swapped, v.Catch = true, t.Catch
		return true
	}
	if v.Cooldown > 0 || p.MP < t.Cost {
		return false
	}
	x, y, ok := wheelTarget(w, t.Range, down)
	if !ok {
		v.Blocked = true
		return false
	}
	*v = Wheel{FromX: p.X, FromY: p.Y, X: x, Y: y, Flight: t.Flight, Window: t.Window, Cooldown: t.Cooldown, Thrown: true}
	p.MP -= t.Cost
	return true
}

// A contact blow in Hunt can trigger the wheel instead of the practice press.
func (v *Wheel) struck(w *World) bool {
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if !m.Removed && m.Stagger == 0 && m.Y == v.Y && abs(m.X-v.X) < m.Body.Width/2+8*Unit {
			return true
		}
	}
	return false
}

func (v *Wheel) resolve(w *World, t WheelTuning, press, hunt bool) int {
	if v.Catch == 0 {
		return 0
	}
	// The press has a 12 px half-width and the wheel an 8 px radius.
	if !(press && abs(v.X-264*Unit) < 20*Unit) && !(hunt && v.struck(w)) {
		return 0
	}
	v.Catch, v.Shock = 0, true
	targets := floorTargets(w, v.X, v.Y, t.Radius*Unit, 2)
	if len(targets) == 0 {
		return 0
	}
	var xp int
	v.Hits, xp = w.damageTargets(targets, 1, t.Damage)
	// The shock pushes outward on both sides of the wheel.
	for _, i := range targets {
		m := &w.Monsters[i]
		if m.X < v.X {
			m.push = -m.push
		}
	}
	return xp
}
