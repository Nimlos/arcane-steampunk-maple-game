package trial

import "arcanesteampunk/internal/sim"

// Demo sends the same buttons a player can use. The drills never script
// a catch, a collision or an outcome. Tick zero is the neutral start.
func (r *Trial) Demo() sim.VanguardInput {
	t := r.Tick + 1
	var in sim.VanguardInput
	switch r.Mode {
	case Catch:
		in.Guard = t >= 99 && t <= 108
		if t == 132 {
			in.Skill, in.Down = sim.KeelCut, true
		}
	case Flank:
		in.Guard = t >= 80 && t <= 89
		if r.Kit.Opening && !r.Late {
			in.Jump = t == 116
		} else if r.Late {
			if t == 103 {
				in.Skill, in.Down = sim.KeelCut, true
			}
		} else if t == 102 {
			in.Skill, in.Down = sim.Deadweight, true
		}
		if r.Late && t >= 138 && t <= 154 {
			in.Move = -1
		}
		if t == 146 && (r.Late || !r.Kit.Opening) {
			in.Move, in.Skill = -1, sim.KeelCut
		}
	case Wall:
		in.Guard = t >= 69 && t <= 78
		if t == 107 {
			in.Skill, in.Down = sim.Breakwater, true
		}
	case Banks:
		if t >= 12 && t < 44 {
			in.Move = 1
		}
		in.Jump = t == 14
		if t == 19 {
			in.Skill = sim.LiftStep
		}
		if t == 50 || t == 76 {
			in.Skill = sim.KeelCut
		}
	case Hunt:
		if t <= 54 || t >= 111 && t < 235 {
			in.Move = 1
		}
		// Run into the last pack with a free swing, then turn on
		// contact. Feather Edge opens the return five ticks earlier.
		in.Attack = t == 208
		if t >= 219 && t <= 226 {
			in.Move = -1
		}
		cut := 227
		if r.Kit.Opening {
			cut += 5
		}
		if t == 55 || t == 82 || t == cut || t == cut+24 {
			in.Skill = sim.KeelCut
		}
	}
	return in
}

func (r *Trial) DemoTicks() int {
	return [...]int{185, 165, 225, 119, 292}[r.Mode]
}
