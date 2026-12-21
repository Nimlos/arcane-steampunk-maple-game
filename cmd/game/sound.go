package main

import (
	"bytes"
	"embed"
	"fmt"
	"math/rand/v2"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/wav"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
)

//go:embed sounds/*.wav
var movementFiles embed.FS

const sampleRate = 48000

type variations struct {
	players []*audio.Player
	index   int
	last    *audio.Player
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

type movementSounds struct {
	rng, surfaceRNG *rand.Rand
	surfaces        map[footing]*variations
	bank            map[travellerview.Cue]*variations
	// Separate voices let takeoff and impact interrupt a stride without
	// cutting each other off. Each family replaces only its own tail.
	step, jump, land, contact *audio.Player
}

func newMovementSounds() (*movementSounds, error) {
	ctx := audio.NewContext(sampleRate)
	s := &movementSounds{
		rng:        rand.New(rand.NewPCG(73, 42)),
		bank:       make(map[travellerview.Cue]*variations),
		surfaceRNG: rand.New(rand.NewPCG(81, 27)),
		surfaces:   make(map[footing]*variations),
	}
	for _, spec := range []struct {
		cue   travellerview.Cue
		name  string
		count int
	}{
		{travellerview.WalkStep, "walk", 6},
		{travellerview.RunStep, "run", 6},
		{travellerview.Takeoff, "jump", 4},
		{travellerview.Touchdown, "land", 4},
		{travellerview.HardLanding, "drop", 4},
	} {
		group, err := loadVariations(ctx, spec.name, spec.count)
		if err != nil {
			return nil, err
		}
		s.bank[spec.cue] = group
	}
	for _, kind := range []footing{grass, brassPipe} {
		group, err := loadVariations(ctx, string(kind), 6)
		if err != nil {
			return nil, err
		}
		s.surfaces[kind] = group
	}
	return s, nil
}

func loadVariations(ctx *audio.Context, name string, count int) (*variations, error) {
	group := &variations{}
	for i := range count {
		path := fmt.Sprintf("sounds/%s%d.wav", name, i)
		data, err := movementFiles.ReadFile(path)
		if err != nil {
			return nil, err
		}
		stream, err := wav.DecodeF32(bytes.NewReader(data))
		if err != nil {
			return nil, fmt.Errorf("%s: %w", path, err)
		}
		if stream.SampleRate() != sampleRate {
			return nil, fmt.Errorf("%s: expected %d Hz", path, sampleRate)
		}
		p, err := ctx.NewPlayerF32(stream)
		if err != nil {
			return nil, err
		}
		group.players = append(group.players, p)
	}
	return group, nil
}

// Play a shuffled set before reusing a take, including across long runs.
func (v *variations) next(rng *rand.Rand) *audio.Player {
	if v.index == 0 {
		rng.Shuffle(len(v.players), func(i, j int) { v.players[i], v.players[j] = v.players[j], v.players[i] })
		if v.players[0] == v.last {
			v.players[0], v.players[1] = v.players[1], v.players[0]
		}
	}
	v.last = v.players[v.index]
	v.index = (v.index + 1) % len(v.players)
	return v.last
}

// Reduce the hard sole transient under the contact layer. Both voices
// follow the applied volume. The original boot shuffle is independent.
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

func (s *movementSounds) play(cue travellerview.Cue, m *menu.Menu, w *sim.World, from level.Point) error {
	if s == nil || cue == travellerview.Silent {
		return nil
	}
	gain := m.SoundVolume()
	if gain == 0 {
		return nil
	}
	voice := &s.step
	switch cue {
	case travellerview.Takeoff:
		voice = &s.jump
	case travellerview.Touchdown, travellerview.HardLanding:
		voice = &s.land
	}
	kind := contactSurface(w, cue, from)
	boot, contact := kind.mix(cue)
	if err := playTake(voice, s.bank[cue].next(s.rng), boot*gain); err != nil {
		return err
	}
	if contact == 0 {
		return nil
	}
	return playTake(&s.contact, s.surfaces[kind].next(s.surfaceRNG), contact*gain)
}

func playTake(voice **audio.Player, p *audio.Player, gain float64) error {
	if *voice != nil {
		(*voice).Pause()
	}
	if err := p.Rewind(); err != nil {
		return err
	}
	p.SetVolume(gain)
	p.Play()
	*voice = p
	return nil
}
