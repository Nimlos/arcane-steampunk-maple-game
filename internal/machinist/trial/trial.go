// Package trial runs the Machinist setups without a window or a save.
package trial

import (
	_ "embed"
	"encoding/json"
	"slices"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

//go:embed tuning.json
var settings []byte

type Mode int

const (
	PickOne Mode = iota
	CatchBoth
	Hunt
	Escape
	Banks
	Pair
	Copper
	Glass
	Trio
	Modes
)

func (m Mode) Passive() bool { return m == Copper || m == Glass }
func (m Mode) Hunting() bool { return m == Hunt || m == Pair || m == Trio }

// HuntStats spans automatic respawns within one uninterrupted hunt.
type HuntStats struct {
	Ticks, Kills, DoubleCatches, DeniedMP, Defeats int
}

type Trial struct {
	*expedition.Session
	Mode   Mode
	Kit    sim.Machinist
	Snap   sim.SnapTrial
	Stats  HuntStats
	Ready  bool
	tuning tuning.Tuning
	hidden sim.Command
}

func New() (*Trial, error) {
	t, err := tuning.Default()
	if err != nil {
		return nil, err
	}
	t.Player.MaxMP = 60
	s, err := expedition.NewReedbank(t)
	if err != nil {
		return nil, err
	}
	r := &Trial{Session: s, tuning: t}
	if err := json.Unmarshal(settings, &r.Kit.Tuning); err != nil {
		return nil, err
	}
	r.Reset(PickOne, sim.Command{})
	return r, nil
}

// Reset copies just the changed spawn data. Hunts start immediately.
// The practice clocks wait for the first input.
func (r *Trial) Reset(mode Mode, held sim.Command) {
	m := *r.Map.Level
	hunt := mode.Hunting()
	r.Stats = HuntStats{}
	if mode == Pair || mode == Trio {
		// Join Reedbank's first two patrols across the safe gap. The shared
		// area governs pursuit as well as how far a grenade can pull.
		pair := level.Area{Name: "pair", Rect: m.Areas[0].Rect}
		right := m.Areas[1].Rect
		pair.Rect.W = right.X + right.W - pair.Rect.X
		m.Areas = append([]level.Area{pair}, m.Areas[2:]...)
		m.Monsters = slices.Clone(m.Monsters)
		m.Monsters[0].Area, m.Monsters[1].Area = pair.Name, pair.Name
		if mode == Trio {
			// Append so all existing shells keep their initial patrol direction.
			extra := m.Monsters[0]
			for _, mk := range m.Monsters {
				extra.ID = max(extra.ID, mk.ID+1)
			}
			extra.At.X = 265
			m.Monsters = append(m.Monsters, extra)
		}
	} else if mode == Banks {
		// One throw from the centre of the first real Reedbank shelf.
		first := r.Map.Shelves[0]
		m.Spawn.X = (first[0]+first[1])/2 - r.Kit.Tuning.Wheel.Range
	} else if mode != Hunt {
		m.Spawn.X = 264
		offsets, travel := [2]int{32, 104}, 72
		if mode == CatchBoth || mode == Copper {
			offsets, travel = [2]int{110, 134}, 0
		}
		if mode == Escape {
			offsets = [2]int{-54, 54}
		} else if mode == Glass {
			offsets = [2]int{-55, 66}
		}
		m.Monsters = slices.Clone(m.Monsters[:2])
		m.Areas = nil
		body := r.tuning.Monsters.Ordinary.WidthPx
		for i, dx := range offsets {
			mk := &m.Monsters[i]
			mk.At.X = m.Spawn.X + dx
			if mode == Escape || mode == Glass {
				mk.Area = m.Monsters[0].Area
				if i == 0 {
					m.Areas = []level.Area{{Name: mk.Area, Rect: level.Rect{X: 160, W: 336, H: m.PixelH()}}}
				}
				continue
			}
			// Start at each patrol's right edge to walk left together.
			m.Areas = append(m.Areas, level.Area{Name: mk.Area, Rect: level.Rect{
				X: mk.At.X - body/2 - travel, W: body + travel, H: m.PixelH(),
			}})
		}
	}
	r.World = sim.New(r.tuning, &m)
	if mode == Copper {
		r.World.Player.MP = 8
	}
	r.Kit = sim.Machinist{
		Tuning: r.Kit.Tuning, Full: r.Kit.Full || mode.Passive(), EnhancedGlass: r.Kit.EnhancedGlass,
		Escape: mode == Escape, Hunt: hunt || mode == Banks,
	}
	r.Mode, r.Ready, r.hidden, r.Snap = mode, !hunt, held, sim.SnapTrial{Kit: &r.Kit}
}

func (r *Trial) Interrupt(held sim.Command) {
	r.hidden = held
	r.Snap.Interrupt()
}

// Step returns the filtered controls for movement drawings. A defeat
// replaces the world so the presentation can reset on that same update.
func (r *Trial) Step(raw sim.Command) sim.Command {
	c := r.hidden.FilterHeld(raw)
	// Keep held triggers visible to the claw even while input is suppressed.
	c.ZL, c.ZR = raw.ZL, raw.ZR
	if r.Ready && c.Move == 0 && !c.Skill && !c.Jump && !c.Attack && !c.Wheel && !c.Grenade && !(c.Assembly && r.Kit.Full) {
		return c
	}
	r.Ready = false
	r.Snap.Step(r.World, c)
	if r.Mode.Hunting() {
		r.Stats.Ticks++
		r.Stats.Kills += len(r.World.KilledAll)
		r.Stats.Defeats += r.World.Defeats
		if r.Snap.NeedMP > 0 {
			r.Stats.DeniedMP++
		}
		if b := r.Snap.Close; b != nil && len(b.Hits) == 2 {
			r.Stats.DoubleCatches++
		}
	}
	if r.World.Defeats > 0 || r.World.Respawns > 0 {
		stats := r.Stats
		r.Reset(r.Mode, raw)
		r.Stats = stats
	}
	return c
}
