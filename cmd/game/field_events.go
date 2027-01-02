package main

import (
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
)

// fieldEvents follows the same advancing ticks as the visual reactions.
// A held choice, conversation or menu must never replay a frozen impact.
type fieldEvents struct {
	patrol        int
	half          int
	wait, pattern int
}

// Keep the surrounding route studies silent.
func fieldAudio(area *expedition.Map) bool {
	return area.Site == nil || area.ID == expedition.Keelward || area.ID == expedition.Veyra
}

// On advancing ticks only. A landing can sound on the same tick.
func (f *soundFrame) hoist(s *expedition.Session) {
	x, gain := 1812, float32(.74) // Keelward's regulator socket
	tick := s.HoistTick()
	if s.Map.ID == expedition.Veyra {
		x = expedition.DeckStartX
		switch tick {
		case 48: // leading wheel
			gain = .32
		case 72: // deck lock
		case 96: // trailing wheel
			gain = .26
		default:
			return
		}
	} else if tick != 48 {
		return
	}
	f[answer] = gesture{id: pipeSound, dx: x - pixels(s.World.Player.X), gain: gain}
}

// The pump and its practice rooms draw both kinds as Dewclaws. Elsewhere
// a monster's combat stats alone don't identify its species.
func dewclaw(area *expedition.Map, i int) bool {
	return area == nil || (i < len(area.Patrols) && area.Patrols[i].Name == "Dewclaw")
}

func shell(kind string, id soundID) soundID {
	if kind == level.KindTough {
		return id + (bigFeet - smallFeet)
	}
	return id
}

// Swing hits arrive nearest first. Keep one fall and one living answer,
// or up to two grips if every target survived.
func (f *soundFrame) reactions(w *sim.World, area *expedition.Map, from level.Point) {
	var hits []sim.SwingHit
	if w.AttackPhase() == sim.AttackImpact {
		hits = w.Player.Swing.Hits
	}
	f.impactSounds(w, area, from, hits)
}

func (f *soundFrame) impactSounds(w *sim.World, area *expedition.Map, from level.Point, hits []sim.SwingHit) {
	var fall, first, second gesture
	if len(hits) > 0 {
		for _, h := range hits {
			if !dewclaw(area, h.Target) {
				continue
			}
			kind := w.Monsters[h.Target].Kind()
			dx := (h.X - w.Player.X) / sim.Unit
			switch {
			case h.Killed && fall.id == noSound:
				fall = gesture{shell(kind, smallDefeat), dx, .274}
			case !h.Killed && first.id == noSound:
				first = gesture{shell(kind, smallHurt), dx, .274}
			case !h.Killed && second.id == noSound:
				second = gesture{shell(kind, smallHurt), dx, .274}
			}
		}
	} else if w.HitBy >= 0 {
		// A lethal touch can clear Swing and move the player to spawn on
		// the impact tick. Only confirmed kills survive that reset.
		for _, i := range w.KilledAll {
			if dewclaw(area, i) {
				m := &w.Monsters[i]
				fall = gesture{shell(m.Kind(), smallDefeat), m.X/sim.Unit - from.X, .274}
				break
			}
		}
	}
	if fall.id != noSound {
		first, second = fall, first
	}
	second.gain *= .34
	f[lead], f[answer] = first, second
}

func (e *fieldEvents) approach(w *sim.World, area *expedition.Map, herd *creatureview.Herd) gesture {
	if e.wait > 0 {
		e.wait--
	}
	best, half, dx, distance := -1, 0, 0, 240
	for i := range w.Monsters {
		m := &w.Monsters[i]
		if m.Removed || !dewclaw(area, i) {
			continue
		}
		p := herd.Pose(i)
		offset := (m.X - w.Player.X) / sim.Unit
		d := max(offset, -offset)
		if p.Clip == creatureview.Patrol && d < distance {
			best, half, dx, distance = i, p.Ticks/4, offset, d
		}
	}
	plant := best >= 0 && e.patrol == best+1 && e.half != half
	e.patrol, e.half = best+1, half
	a := w.Player.Swing
	busy := a.Active && a.Tick >= 3 && (!a.Resolved || a.Tick <= a.ResolvedAt+2)
	if !plant || busy || e.wait > 0 || w.Player.Knockback > 0 {
		return gesture{}
	}
	m := &w.Monsters[best]
	pattern := [...]int{8, 32, 24, 8, 36}
	e.wait = pattern[e.pattern]
	e.pattern = (e.pattern + 1) % len(pattern)
	if m.Chasing {
		e.wait = 12
	}
	gain := float32(.073) * min(1, float32(240-distance)/192)
	if m.Kind() == level.KindTough {
		gain *= 1.2
	}
	return gesture{shell(m.Kind(), smallFeet), dx, gain}
}

func (e *fieldEvents) observe(w *sim.World, area *expedition.Map, herd *creatureview.Herd, step travellerview.Cue, from level.Point) (f soundFrame) {
	if w.Restarted {
		*e = fieldEvents{}
		return
	}
	if w.Player.Swing.Active && w.Player.Swing.Tick == 0 {
		f[sleeve] = gesture{id: swingSound, gain: .21}
	}
	f.reactions(w, area, from)
	if w.HitBy >= 0 {
		f[jacket] = gesture{id: damageSound, gain: .56}
		e.wait = max(e.wait, 7)
	}
	if f[lead].id == noSound && w.HitBy < 0 {
		f[scuttle] = e.approach(w, area, herd)
	} else {
		e.patrol = 0
	}
	if step != travellerview.Silent {
		ground := contactSurface(w, step, from)
		if area != nil && (area.ID == "reedbank" || area.ID == "orchard") {
			ground = grass
		}
		if area != nil && (area.ID == expedition.Keelward || area.ID == expedition.Veyra) {
			feet := w.Player.Feet()
			if step == travellerview.Takeoff {
				feet = from
			}
			if feet.Y < area.Floor || area.ID == expedition.Veyra && feet.X >= expedition.DeckStartX && feet.X < expedition.DeckEndX {
				ground = brassPipe
			}
		}
		f.footfall(step, ground)
	}
	return
}

func (f *soundFrame) footfall(step travellerview.Cue, ground footing) {
	which := [...]slot{0, stride, stride, jump, landing, landing}[step]
	id := [...]soundID{0, walkSound, runSound, jumpSound, landSound, dropSound}[step]
	boot, contact := ground.mix(step)
	// Reserve the centre for the cloth shove and shell. The surface
	// stays in the same proportion to the sole as in Underfoot.
	const weight = .56
	f[which] = gesture{id: id, gain: float32(boot * weight)}
	if contact != 0 {
		material := grassSound
		if ground == brassPipe {
			material = pipeSound
		}
		f[surface] = gesture{id: material, gain: float32(contact * weight)}
	}
}

type footing string

const (
	firm      footing = ""
	grass     footing = "grass"
	brassPipe footing = "pipe"
)

// Movement uses the support before a jump and the new contact everywhere else.
func contactSurface(w *sim.World, cue travellerview.Cue, from level.Point) footing {
	feet := w.Player.Feet()
	if cue == travellerview.Takeoff {
		feet = from
	}
	m := w.Map
	tile := m.TileSize
	row := feet.Y / tile
	// At a ledge the centre can hang over air. Use the closest supporting
	// pixel under the player's collision box instead.
	if !m.SolidAt(feet.X/tile, row) {
		half := w.Body.Width / (2 * sim.Unit)
		for dx := 1; dx <= half; dx++ {
			if m.SolidAt((feet.X-dx)/tile, row) {
				feet.X -= dx
				break
			}
			if m.SolidAt((feet.X+dx)/tile, row) {
				feet.X += dx
				break
			}
		}
	}
	if pipe, ok := m.Area(level.AreaPipe); ok {
		// The last deck tile extends one column into the spring in
		// Glasswater. Require a continuous span ending at that tile.
		x := feet.X / tile
		prev := level.Point{X: feet.X - tile, Y: feet.Y}
		if pipe.Rect.Contains(feet) || (pipe.Rect.Contains(prev) && m.SolidAt(x-1, row) &&
			m.SolidAt(x, row) && !m.SolidAt(x+1, row)) {
			return brassPipe
		}
	}
	if spring, ok := m.Area(level.AreaSpring); ok && spring.Rect.Contains(feet) {
		return grass
	}
	return firm
}

func (f footing) mix(cue travellerview.Cue) (boot, contact float64) {
	switch f {
	case grass:
		boot = 0.30
	case brassPipe:
		boot = 0.45
	default:
		return 1, 0
	}
	switch cue {
	case travellerview.WalkStep:
		contact = 0.6
	case travellerview.RunStep:
		contact = 0.9
	case travellerview.Takeoff:
		contact = 0.8
	case travellerview.Touchdown:
		contact = 1
	case travellerview.HardLanding:
		contact = 1.2
	}
	return boot, contact
}
