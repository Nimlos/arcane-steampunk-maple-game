// Package trial lends a rank I Vanguard kit for one isolated Reedbank hunt.
package trial

import (
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

type Mode int

const (
	Catch Mode = iota
	Flank
	Wall
	Banks
	Hunt
	Modes
)

func (m Mode) Name() string {
	return [...]string{"Catch", "Flank", "Ward", "Banks", "Hunt"}[m]
}

// The monster library's Bubble Nip and Anvil Drop each have twelve
// 100 ms poses. The eighth is the first dangerous one.
const (
	Strike  = 42
	ClawEnd = 72
)

type Claw struct {
	Active          bool
	Age, Dir, Reach int
	speed           int
}

func (c Claw) Warning() bool { return c.Active && c.Age < Strike }

// A visible wind-up describes a guard pressed on the *next* tick.
func (c Claw) Catchable() bool { return c.Warning() && c.Age >= Strike-sim.CatchWindow }

func (c Claw) Blow(i int) sim.VanguardBlow {
	return sim.VanguardBlow{Monster: i, Dir: c.Dir, Range: c.Reach, Until: Strike - c.Age}
}

type Tally struct {
	Ticks, Kills, Defeats, Damage, Denials          int
	Catches, Blocks, Doubles, Waves, Refunds, Turns int
}

type Trial struct {
	*expedition.Session
	Mode   Mode
	Late   bool
	Kit    sim.Vanguard
	Claws  []Claw
	Stats  Tally
	Tick   int
	tuning tuning.Tuning
}

// GuardCue follows the actual stance, protection, facing and attack
// shape. Keep drawing the danger bar even if this press would be too late.
func (r *Trial) GuardCue(i int) bool {
	c, p, k := r.Claws[i], &r.World.Player, &r.Kit
	return c.Catchable() && k.GuardReady() && p.Protected <= 1 && c.Dir == -p.Facing &&
		(k.Slab == 0 || k.SlabTicks <= 1 || k.SlabDir != p.Facing) && c.Blow(i).Reaches(r.World)
}

func New() (*Trial, error) {
	t, err := tuning.Default()
	if err != nil {
		return nil, err
	}
	t.Player.MaxMP = 60
	// The longer physical blade still strikes one target with a basic.
	t.Attack.ReachPx = 64 - t.Player.WidthPx/2
	s, err := expedition.NewReedbank(t)
	if err != nil {
		return nil, err
	}
	r := &Trial{Session: s, tuning: t}
	r.Reset(Catch)
	return r, nil
}

// Reset builds a temporary copy. The first three drills open mid-pursuit.
// In an open hunt every shell roams until a real hit lands.
func (r *Trial) Reset(mode Mode) {
	m := *r.Map.Level
	m.Spawn.X = 288
	m.Monsters = nil
	m.Areas = nil
	pack := func(lo, hi int, enemies ...int) {
		name := string('A' + rune(len(m.Areas)))
		m.Areas = append(m.Areas, level.Area{Name: name, Rect: level.Rect{X: lo, W: hi - lo, H: m.PixelH()}})
		for _, x := range enemies {
			mk := r.Map.Level.Monsters[0]
			mk.ID, mk.Area = len(m.Monsters)+1, name
			mk.At.X = x
			m.Monsters = append(m.Monsters, mk)
		}
	}
	switch mode {
	case Catch:
		pack(80, 576, 384)
	case Flank:
		left := 168
		if r.Late {
			left = 44
		}
		pack(32, 600, 396, left)
		m.Monsters[0].Kind = level.KindTough
	case Wall:
		pack(48, 592, 382)
		m.Monsters[0].Kind = level.KindTough
	case Banks:
		m.Spawn.X = 676
		pack(456, 710, 550)
		pack(816, 864, 842)
		m.Monsters[1].At.Y = r.Map.Shelves[0][2]
	case Hunt:
		m.Spawn.X = 166
		pack(182, 639, 310, 378, 525)
		pack(744, 1272, 859, 1016)
		pack(1392, 2028, 1510, 1668, 1800, 1890)
		pack(2104, 2496, 2228, 2344, 2410)
		m.Monsters[3].Kind, m.Monsters[7].Kind = level.KindTough, level.KindTough
	}
	r.Mode = mode
	r.World = sim.New(r.tuning, &m)
	r.Claws = make([]Claw, len(m.Monsters))
	if mode <= Wall {
		r.World.Player.MP = 45
		for i := range r.World.Monsters {
			s := &r.World.Monsters[i]
			s.Chasing = true
			s.Dir = -1
			if s.X < r.World.Player.X {
				s.Dir = 1
			}
		}
	}
	r.Kit = sim.Vanguard{Opening: r.Kit.Opening}
	r.Tick, r.Stats = 0, Tally{}
}

// Only a pursuing enemy can start an attack. It commits to one side and
// one piece of ground. Jumping over or moving out of reach really evades it.
func begin(w *sim.World, m *sim.Monster) Claw {
	p := &w.Player
	if m.Removed || !m.Chasing || m.Stagger != 0 || p.Y != m.Y {
		return Claw{}
	}
	reach := 27
	if m.Kind() == level.KindTough {
		reach = 47
	}
	d, dir := m.X-p.X, -1
	if d < 0 {
		d, dir = -d, 1
	}
	if d > (reach+6)*sim.Unit {
		return Claw{}
	}
	return Claw{Active: true, Dir: dir, Reach: reach, speed: m.Body.ChaseSpeed}
}

func (r *Trial) Step(in sim.VanguardInput) {
	r.Tick++
	w := r.World
	var blows []sim.VanguardBlow
	for i := range r.Claws {
		m, c := &w.Monsters[i], &r.Claws[i]
		if c.Active {
			c.Age++
			if c.Age >= ClawEnd {
				*c = Claw{}
			}
		}
		if !c.Active {
			*c = begin(w, m)
		}
		if c.Active {
			m.Body.ChaseSpeed = 0
			if c.Age <= Strike {
				blows = append(blows, c.Blow(i))
			}
		}
	}
	hp := w.Player.HP
	r.Kit.Step(w, in, blows...)
	for i := range r.Claws {
		m, c := &w.Monsters[i], &r.Claws[i]
		if !c.Active {
			continue
		}
		m.Body.ChaseSpeed = c.speed
		if m.Removed || m.Stagger > 0 || !m.Chasing {
			*c = Claw{}
		} else {
			m.Dir = c.Dir
		}
	}
	s, e := &r.Stats, &r.Kit.Events
	s.Ticks++
	s.Kills += len(w.KilledAll)
	s.Blocks += e.Blocked
	s.Refunds += e.Refunded
	if e.Caught {
		s.Catches++
	}
	if e.Feathered {
		s.Turns++
	}
	if e.Denied == sim.VanguardMana {
		s.Denials++
	}
	if r.Kit.Action == sim.KeelCut && r.Kit.Heavy && r.Kit.Age > sim.KeelCut.Timing().Impact && len(e.Hits) > 0 {
		s.Doubles++
	}
	if r.Kit.Action == sim.Deadweight && r.Kit.Heavy {
		for _, h := range e.Hits {
			if (h.X-w.Player.X)*r.Kit.Dir < 0 {
				s.Waves++
				break
			}
		}
	}
	if w.Defeats > 0 || w.Respawns > 0 {
		s.Defeats++
		s.Damage += hp
		total := *s
		r.Reset(r.Mode)
		r.Stats = total
	} else {
		s.Damage += max(0, hp-w.Player.HP)
	}
}
