package main

import (
	"encoding/binary"
	"math"
	"testing"

	"github.com/hajimehoshi/ebiten/v2/audio"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
)

type testPlayer struct {
	plays, pauses, rewinds, closes int
	gain                           float64
}

func (p *testPlayer) Play()               { p.plays++ }
func (p *testPlayer) Pause()              { p.pauses++ }
func (p *testPlayer) SetVolume(v float64) { p.gain = v }
func (p *testPlayer) Rewind() error       { p.rewinds++; return nil }
func (p *testPlayer) Close() error        { p.closes++; return nil }

func TestDisabledSound(t *testing.T) {
	before := audio.CurrentContext()
	for _, route := range []bool{false, true} {
		s, err := newGameSound(route, true)
		if err != nil || s != nil || audio.CurrentContext() != before {
			t.Fatal("silent mode opened audio", err)
		}
	}
}

// A full second of synthesized station sound must last the same time as
// a second of music. Measure both pitches in the combined output.
func TestStationSampleRate(t *testing.T) {
	sine := func(hz, i, rate int) float64 {
		return math.Sin(2 * math.Pi * float64(i*hz) / float64(rate))
	}
	pcm := make([]byte, 4*stationRate)
	for i := range stationRate {
		sample := uint16(int16(8192 * sine(240, i, stationRate)))
		binary.LittleEndian.PutUint16(pcm[4*i:], sample)
		binary.LittleEndian.PutUint16(pcm[4*i+2:], sample)
	}
	out, err := stationAtDeviceRate(pcm)
	if err != nil || len(out) != fieldRate*4 {
		t.Fatalf("one second of station audio became %d stereo frames, %v", len(out)/4, err)
	}
	var station, score float64
	for i := range fieldRate {
		x := float64(int16(binary.LittleEndian.Uint16(out[4*i:])))/8192 + sine(440, i, fieldRate)
		station += x * sine(240, i, fieldRate)
		score += x * sine(440, i, fieldRate)
	}
	if math.Abs(2*station/fieldRate-1) > .01 || math.Abs(2*score/fieldRate-1) > .01 {
		t.Fatalf("wrong pitch after rate conversion, amplitudes %g/%g", 2*station/fieldRate, 2*score/fieldRate)
	}
}

func TestDeviceUnlock(t *testing.T) {
	m := menu.New(menu.Fixture())
	for _, delayed := range []bool{false, true} {
		ready := false
		p := &testPlayer{}
		s := gameSound{ready: func() bool { return ready }, effects: p, mix: testMix(t)}
		step := soundTick{live: true, cues: soundFrame{stride: {id: runSound, gain: .56}}}
		s.update(m, &step)
		if delayed {
			s.update(m, &soundTick{live: true})
		}
		if p.plays != 0 {
			t.Fatal("played before unlock")
		}
		ready = true
		s.update(m, &soundTick{live: true})
		s.update(m, &soundTick{live: true})
		if p.plays != 1 || (s.mix.voices[stride].clip != nil) == delayed || s.mix.tails[stride].clip != nil {
			t.Fatalf("footstep lost, late or duplicated, delayed=%t", delayed)
		}
	}
}

func TestSoundTravel(t *testing.T) {
	m := menu.New(menu.Fixture())
	m.UseLiveJournal(m.Quests)
	tap := func(b menu.Buttons) {
		m.Open, m.Tab = true, 7
		m.Step(b)
		m.Step(menu.Buttons{})
		m.Open = false
	}
	fx, bgm, plaza := &testPlayer{}, &testPlayer{}, &testPlayer{}
	s := gameSound{ready: func() bool { return true }, effects: fx, music: map[string]soundPlayer{"reedbank": bgm, "plaza": plaza}, station: &stationSound{}, mix: testMix(t)}
	var platformPlayers [cueCount]testPlayer
	for id := range cueCount {
		s.station.players[id] = &platformPlayers[id]
	}
	station := soundTick{live: true, area: "station", platform: &landscape{tick: 6 * poseTicks}}
	s.update(m, &station)
	if platformPlayers[platform].plays != 0 || bgm.plays != 0 {
		t.Fatal("station ambience should start off")
	}
	tap(menu.Buttons{SettingsInput: settings.Input{Held: settings.Y}})
	s.update(m, &station)
	station.platform.tick++
	s.update(m, &station)
	if platformPlayers[platform].plays != 1 || platformPlayers[chime].rewinds != 1 || platformPlayers[chime].plays != 1 {
		t.Fatal("station loop or event lost")
	}

	trail := soundTick{live: true, area: "reedbank"}
	for range 10 {
		s.update(m, &trail)
	}
	for range 60 {
		s.update(m, &soundTick{})
	}
	if s.fade != 10 || bgm.plays != 1 || bgm.pauses != 1 || fx.pauses != 1 || platformPlayers[platform].pauses != 1 {
		t.Fatal("pause or transfer did not freeze the right streams")
	}
	for i := range 160 {
		f := trail
		if i%24 == 0 {
			f.cues[lead] = gesture{id: smallHurt, gain: .274}
		}
		s.update(m, &f)
	}
	if fx.gain != .72 || math.Abs(bgm.gain-.3456) > 1e-8 || bgm.plays != 2 || bgm.rewinds != 0 {
		t.Fatalf("combat changed playback, music %+v, effects %+v", bgm, fx)
	}
	for range 7 {
		tap(menu.Buttons{Left: true})
	}
	s.update(m, &trail)
	if bgm.gain != 0 || fx.gain != .72 || bgm.pauses != 1 {
		t.Fatal("music mute affected effects or stopped the loop")
	}
	tap(menu.Buttons{Right: true})
	for range 8 {
		tap(menu.Buttons{Down: true})
	}
	s.update(m, &trail)
	if fx.gain != 0 || bgm.gain == 0 || bgm.plays != 2 {
		t.Fatal("effects mute affected music")
	}
	if plaza.plays != 0 {
		t.Fatal("Plaza music started before arrival")
	}
	for i := range 50 {
		city := soundTick{live: true, area: "plaza"}
		s.update(m, &city)
		if s.fade != 1 || bgm.plays != bgm.pauses || plaza.plays != i+1 || plaza.plays != plaza.pauses+1 {
			t.Fatal("music did not switch on entering the plaza")
		}
		s.update(m, &city)
		if plaza.plays != i+1 || s.fade != 2 || plaza.gain <= 0 || plaza.rewinds != 0 {
			t.Fatal("Plaza music restarted or lost its gain")
		}
		for _, id := range []string{"landing", "cabin", "terminal", "station", "sluice", "orchard"} {
			s.update(m, &soundTick{live: true, area: id})
			if bgm.plays != bgm.pauses || plaza.plays != plaza.pauses || s.fade != 0 {
				t.Fatal("music leaked to", id)
			}
		}
		s.update(m, &trail)
		s.update(m, &trail)
		if bgm.plays != 3+i || bgm.plays != bgm.pauses+1 || bgm.rewinds != 0 || fx.plays != 2 {
			t.Fatal("unexpected restart or stacked music")
		}
	}
	if err := s.close(); err != nil || fx.closes != 1 || bgm.closes != 1 || plaza.closes != 1 {
		t.Fatal("field players did not close", err)
	}
	for i, p := range platformPlayers {
		if p.closes != 1 {
			t.Fatal("station player left open", i)
		}
	}
}
