package main

import (
	"bytes"
	"embed"
	"fmt"
	"math/rand/v2"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/wav"

	"arcanesteampunk/internal/menu"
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

type movementSounds struct {
	rng  *rand.Rand
	bank map[travellerview.Cue]*variations
	// Separate voices let takeoff and impact interrupt a stride without
	// cutting each other off. Each family replaces only its own tail.
	step, jump, land *audio.Player
}

func newMovementSounds() (*movementSounds, error) {
	ctx := audio.NewContext(sampleRate)
	s := &movementSounds{
		rng:  rand.New(rand.NewPCG(73, 42)),
		bank: make(map[travellerview.Cue]*variations),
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
		group := &variations{}
		for i := range spec.count {
			path := fmt.Sprintf("sounds/%s%d.wav", spec.name, i)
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
		s.bank[spec.cue] = group
	}
	return s, nil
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

func (s *movementSounds) play(cue travellerview.Cue, m *menu.Menu) error {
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
	if *voice != nil {
		(*voice).Pause()
	}
	p := s.bank[cue].next(s.rng)
	if err := p.Rewind(); err != nil {
		return err
	}
	p.SetVolume(gain)
	p.Play()
	*voice = p
	return nil
}
