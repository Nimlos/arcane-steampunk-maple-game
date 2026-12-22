package main

import (
	"bytes"
	"encoding/binary"
	"math"

	"arcanesteampunk/internal/sim"

	"github.com/hajimehoshi/ebiten/v2/audio"
)

const stationRate = 24000

type cue int

const (
	platform cue = iota
	chime
	page
	catch
	lock
	vent
	whistle
	boot
	cueCount
)

type stationSound struct {
	ctx     *audio.Context
	players [cueCount]*audio.Player
	active  bool
	foot    int
}

func newStationSound() *stationSound {
	s := &stationSound{ctx: audio.NewContext(stationRate)}
	for id := range cueCount {
		pcm := stationPCM(id)
		if id == platform {
			loop := audio.NewInfiniteLoop(bytes.NewReader(pcm), int64(len(pcm)))
			p, err := s.ctx.NewPlayer(loop)
			if err != nil {
				panic(err) // Seekable PCM in memory.
			}
			s.players[id] = p
		} else {
			s.players[id] = s.ctx.NewPlayerFromBytes(pcm)
		}
	}
	return s
}

// Compare the station clock before and after Update. All paths that hold the
// scene (including browser help) silence it without repeating a held cue.
func (g *game) updateStationAudio(before int) {
	s, room := g.sound, g.journey.areas["station"]
	if room.tick == before || g.route.Map.ID != "station" || g.journey.boxes ||
		!g.gate.Menu.StationSound() || !s.ctx.IsReady() {
		if s.active {
			for _, p := range s.players {
				p.Pause()
			}
			s.active = false
		}
		return
	}
	foot := g.journey.player.StrideHalf()
	if !s.active {
		s.players[platform].Play()
		s.active, s.foot = true, foot
	}
	if foot >= 0 && foot != s.foot {
		s.play(boot)
	}
	s.foot = foot
	stationCues(room.tick, room.conductor.tick, s.play)
}

func (s *stationSound) play(id cue) {
	p := s.players[id]
	if p.Rewind() == nil {
		p.Play()
	}
}

func stationCues(room, ledger int, play func(cue)) {
	if ledger == 15*poseTicks {
		play(page)
	}
	switch room % (6 * sim.TicksPerSecond) {
	case 15 * poseTicks:
		play(catch)
	case 33 * poseTicks:
		play(lock)
	case 34 * poseTicks:
		play(vent)
	}
	// The longer calls leave several cycles of the lift between them.
	switch room % (32 * sim.TicksPerSecond) {
	case 6 * poseTicks:
		play(chime)
	case 52 * poseTicks:
		play(whistle)
	}
}

// Render the platform at startup. Each clip is stereo signed 16-bit PCM.
// The canopy carries a low motor note, with paper just left of centre,
// the train to the left and the lift at the right.
func stationPCM(id cue) []byte {
	ms := [...]int{8000, 1740, 340, 180, 240, 1450, 1900, 130}[id]
	pan := [...]float64{0, -.12, -.13, .32, .32, .32, -.38, 0}[id]
	n := stationRate * ms / 1000
	pcm := make([]byte, n*4)
	seed := uint32(id + 1)
	var low, mid float64
	for i := range n {
		t := float64(i) / stationRate
		left := float64(n-1-i) / stationRate
		seed = 1664525*seed + 1013904223
		noise := float64(int32(seed)) / (1 << 31)
		low += .024 * (noise - low)
		mid += .36 * (noise - mid)
		air := mid - low
		tone := func(hz float64) float64 { return math.Sin(2 * math.Pi * hz * t) }
		var v float64
		switch id {
		case platform:
			v = (.014*tone(73) + .007*tone(110) + .088*low) * (.77 + .21*tone(.375))
			v *= min(1, t*3, left*3)
		case chime:
			for j, hz := range [...]float64{660, 495} {
				d := t - float64(j)*.38
				if d >= 0 {
					phase := 2 * math.Pi * hz * d
					v += min(1, d*120) * math.Exp(-3.9*d) * (.078*math.Sin(phase) + .019*math.Sin(phase*2.71))
				}
			}
		case page:
			v = (.115*air + .04*noise) * math.Pow(tone(3), 2) * math.Exp(-2*t)
		case catch, lock:
			pitch := 880.0
			if id == lock {
				pitch = 587
			}
			v = .17*noise*math.Exp(-104*t) + (.095*tone(pitch)+.041*tone(2.42*pitch))*math.Exp(-24*t)
		case vent:
			v = (.24*air + .09*low) * min(1, 20*t) * math.Exp(-2.2*t) * min(1, left*3)
		case whistle:
			bend := 1 - .024*math.Exp(-6*t) + .00085*tone(4)
			v = (.046*tone(330*bend) + .027*tone(392*bend) + .015*tone(495*bend) + .038*air) * min(1, t*4) * math.Pow(left/1.9, 1.3)
		case boot:
			v = (.14*tone(158-350*t) + .16*air) * math.Exp(-32*t)
		}
		v *= min(1, t*500, left*120) * .68 * 32767
		binary.LittleEndian.PutUint16(pcm[4*i:], uint16(int16(v*(1-pan))))
		binary.LittleEndian.PutUint16(pcm[4*i+2:], uint16(int16(v*(1+pan))))
	}
	return pcm
}
