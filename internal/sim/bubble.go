package sim

// Bubble records the damage still covered by a plate block. Absorbed is
// the amount stopped on this update, even if the last point was spent.
type Bubble struct {
	HP, Ticks, Absorbed int
}

func (b *Bubble) tick() {
	b.Absorbed = 0
	if b.Ticks > 0 {
		b.Ticks--
		if b.Ticks == 0 {
			b.HP = 0
		}
	}
}

// A second block replaces the remaining charge and starts a fresh window.
func (b *Bubble) block(t MachinistTuning) {
	b.HP, b.Ticks = t.Shield, t.ShieldTicks
}

func (b *Bubble) absorb(damage int) int {
	stopped := min(b.HP, damage)
	b.HP -= stopped
	b.Absorbed += stopped
	if b.HP == 0 {
		b.Ticks = 0
	}
	return damage - stopped
}
