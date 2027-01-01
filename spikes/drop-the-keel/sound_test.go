package main

import (
	"encoding/binary"
	"errors"
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/trialaudio"
	"arcanesteampunk/spikes/drop-the-keel/trial"
)

type testVoice struct {
	live   bool
	plays  int
	volume float64
}

func (v *testVoice) Play()               { v.plays++; v.live = true }
func (v *testVoice) Pause()              { v.live = false }
func (*testVoice) Rewind() error         { return nil }
func (v *testVoice) SetVolume(n float64) { v.volume = n }

func count(c cue) int {
	total := 0
	for _, v := range c.voices {
		total += v.(*testVoice).plays
	}
	return total
}

func TestTrialAudio(t *testing.T) {
	m, err := loadMixer(func(data []byte, gain float64, music bool) (trialaudio.Voice, error) {
		if len(data) < 44 || gain <= 0 || gain > 1 || music && string(data[:4]) != "OggS" || !music && string(data[:4]) != "RIFF" {
			return nil, errors.New("bad trial sound")
		}
		return &testVoice{volume: gain}, nil
	})
	if err != nil {
		t.Fatal(err)
	}
	g := testGame(t)
	g.sound = m
	silent := func() {
		t.Helper()
		if m.music || m.score.(*testVoice).live || len(m.attacks) != 0 {
			t.Fatal("old track or attack carried over")
		}
		for _, v := range m.voices {
			if v.(*testVoice).live {
				t.Fatal("old effect carried over")
			}
		}
	}
	g.update(buttons{watch: true})
	for i := 1; i <= 150; i++ {
		g.update(buttons{})
		switch i {
		case 105:
			if len(m.attacks) != 1 || count(m.brace) != 1 || count(m.block[1]) != 0 {
				t.Fatal("catch sounded before contact")
			}
		case 106:
			if len(m.attacks) != 0 || count(m.block[1]) != 1 || count(m.block[0]) != 0 {
				t.Fatal("catch did not cut off the warning")
			}
		case 132:
			if count(m.air[1]) != 1 || count(m.flex[1]) != 0 {
				t.Fatal("air or impact fired at wrong phase")
			}
		case 140:
			if count(m.flex[1]) != 1 || count(m.hurt[0]) != 1 {
				t.Fatal("missing first impact")
			}
		case 150:
			if count(m.returnAir) != 1 || count(m.flex[1]) != 2 || count(m.defeat[0]) != 1 {
				t.Fatal("missing return or kill")
			}
		}
	}
	if m.score.(*testVoice).plays != 1 {
		t.Fatal("score restarted during play")
	}
	g.update(buttons{pause: true})
	silent()
	g.update(buttons{selectMode: true, mode: trial.Flank, watch: true})
	for range 116 {
		g.update(buttons{})
	}
	if count(m.fall) != 1 || count(m.quake[1]) != 1 || count(m.flex[1]) != 2 || len(m.attacks) != 0 {
		t.Fatal("slam doubled its impact or left a warning")
	}
	g.update(buttons{mute: true})
	silent()
	g.update(buttons{watch: true})
	for range 116 {
		g.update(buttons{})
	}
	if count(m.quake[1]) != 1 || g.Stats.Waves != 1 {
		t.Fatal("muted play affected sound or combat")
	}
	g.update(buttons{mute: true, music: true})
	if m.music || count(m.quake[1]) != 1 {
		t.Fatal("unmute replayed a missed hit")
	}
	g.update(buttons{selectMode: true, mode: trial.Hunt})
	g.update(buttons{})
	g.update(buttons{VanguardInput: sim.VanguardInput{Skill: sim.KeelCut}})
	for range 24 {
		g.update(buttons{})
	}
	if count(m.air[0]) != 1 || count(m.flex[0]) != 0 {
		t.Fatal("empty cut needs only the swing")
	}
	g.update(buttons{retry: true})
	silent()
}

func TestCueHeader(t *testing.T) {
	raw := encodePCM([]float64{0, -1, .5, 1})
	if len(raw) != 52 || binary.LittleEndian.Uint32(raw[24:]) != 48000 || binary.LittleEndian.Uint32(raw[40:]) != 8 || int16(binary.LittleEndian.Uint16(raw[46:])) != -32767 || binary.LittleEndian.Uint16(raw[50:]) != 32767 {
		t.Fatal("unexpected browser PCM encoding")
	}
}
