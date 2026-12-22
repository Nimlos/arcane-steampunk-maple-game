package main

import (
	"bytes"
	"embed"
	"errors"
	"fmt"
	"io"
	"time"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/vorbis"

	"arcanesteampunk/internal/menu"
)

//go:embed sounds/*.wav sounds/shell/*.wav sounds/score/plaza.ogg sounds/score/reedbank.ogg
var soundFiles embed.FS

// The device, streams and fixed set of players belong to the game, not to
// individual maps. Travel only changes which streams are playing.
type soundPlayer interface {
	Play()
	Pause()
	SetVolume(float64)
	Rewind() error
	Close() error
}

type gameSound struct {
	ready   func() bool
	mix     *fieldMix
	events  fieldEvents
	effects soundPlayer
	music   map[string]soundPlayer
	station *stationSound
	live    bool
	area    string
	fade    int
	pending soundFrame
}

// The default tick is paused. Only a play tick can resume the streams.
// This covers the menu, browser help, studies and controller reconnects.
type soundTick struct {
	live     bool
	area     string
	platform *landscape
	cues     soundFrame
}

// Keep a separate playhead for each place. The file names match the
// expedition's map IDs and the lengths refer to the original centre mixes.
type areaScore struct {
	area    string
	seconds int
}

var expeditionMusic = [...]areaScore{{"plaza", 100}, {"reedbank", 120}}

func (score areaScore) loop() (io.Reader, error) {
	data, err := soundFiles.ReadFile("sounds/score/" + score.area + ".ogg")
	if err != nil {
		return nil, err
	}
	track, err := vorbis.DecodeF32(bytes.NewReader(data))
	if err != nil {
		return nil, err
	}
	if track.SampleRate() != fieldRate || track.Length() != int64(score.seconds*fieldRate*8) {
		return nil, fmt.Errorf("unexpected %s audio format: %d Hz, %d bytes", score.area, track.SampleRate(), track.Length())
	}
	return audio.NewInfiniteLoopF32(track, track.Length()), nil
}

func newGameSound(route, disabled bool) (*gameSound, error) {
	if disabled {
		return nil, nil
	}
	mix, err := newFieldMix(soundFiles)
	if err != nil {
		return nil, err
	}
	ctx := audio.NewContext(fieldRate)
	s := &gameSound{ready: ctx.IsReady, mix: mix}
	p, err := ctx.NewPlayerF32(mix)
	if err != nil {
		return nil, err
	}
	p.SetBufferSize(30 * time.Millisecond)
	s.effects = p
	if route {
		s.music = make(map[string]soundPlayer, len(expeditionMusic))
		for _, score := range expeditionMusic {
			loop, err := score.loop()
			if err != nil {
				s.close()
				return nil, fmt.Errorf("load music for %s: %w", score.area, err)
			}
			player, err := ctx.NewPlayerF32(loop)
			if err != nil {
				s.close()
				return nil, err
			}
			s.music[score.area] = player
		}
		s.station, err = newStationSound(ctx)
		if err != nil {
			s.close()
			return nil, err
		}
	}
	return s, nil
}

func (s *gameSound) close() error {
	var err error
	if s.station != nil {
		for _, p := range s.station.players {
			if p != nil {
				err = errors.Join(err, p.Close())
			}
		}
	}
	for _, p := range s.music {
		err = errors.Join(err, p.Close())
	}
	return errors.Join(err, s.effects.Close())
}

func (s *gameSound) reset(restart bool) {
	s.events = fieldEvents{}
	s.pending = soundFrame{}
	s.mix.clear(restart)
}

func (s *gameSound) update(m *menu.Menu, t *soundTick) {
	// A device can take a tick to open. Keep the first footfall for
	// that tick only, so a browser waiting for a gesture cannot queue
	// up old sounds. Every tick, even a silent one, replaces it.
	if !s.ready() {
		s.pending = t.cues
		return
	}
	if t.live {
		if s.pending != (soundFrame{}) {
			s.mix.submit(s.pending)
		}
		if t.cues != (soundFrame{}) {
			s.mix.submit(t.cues)
		}
	}
	s.pending = soundFrame{}
	gain := m.SoundVolume()
	if s.station != nil {
		s.station.update(t.platform, m.StationSound() && t.live, gain)
	}
	if t.live {
		s.effects.SetVolume(gain)
		if !s.live {
			s.effects.Play()
		}
	} else if s.live {
		s.effects.Pause()
	}
	s.updateMusic(m, t)
	s.live = t.live
}

// Mute keeps time. Pause freezes the loop and the entrance ramp. Travel
// pauses the old loop before starting the new one at its saved position.
func (s *gameSound) updateMusic(m *menu.Menu, t *soundTick) {
	changed := s.area != t.area
	if s.live && (!t.live || changed) {
		if previous := s.music[s.area]; previous != nil {
			previous.Pause()
		}
	}
	if !t.live {
		return
	}
	if changed {
		s.fade = 0
		s.area = t.area
	}
	p := s.music[t.area]
	if p == nil {
		return
	}
	s.fade = min(45, s.fade+1)
	// At the default settings the music/effects ratio is .48, as in
	// the listening reference. The two sliders remain independent.
	p.SetVolume(m.MusicVolume() * (.48 * .8 / .7) * float64(s.fade) / 45)
	if changed || !s.live {
		p.Play()
	}
}
