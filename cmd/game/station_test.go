package main

import (
	"encoding/binary"
	"slices"
	"testing"
)

func TestConductorGreeting(t *testing.T) {
	var c conductorPose
	for range 80 * poseTicks {
		c.step(128, true)
		if c.frame() >= 55 && c.frame() < 72 {
			t.Fatal("salute before approach")
		}
	}
	c.step(90, false)
	if c.greeted {
		t.Fatal("greeted a jump")
	}
	c.step(90, true)
	if c.frame() != 58 {
		t.Fatal("missed approach")
	}
	for range 6 * poseTicks {
		c.step(45, true)
	}
	if c.frame() != 64 {
		t.Fatal("did not touch brim")
	}
	for range 8 * poseTicks {
		c.step(100, true)
	}
	for range 80 * poseTicks {
		c.step(95, true)
		if c.frame() < 37 || c.frame() >= 55 {
			t.Fatal("repeated salute at the edge")
		}
	}
	c.step(-118, true)
	c.step(-90, true)
	if c.frame() != 58 {
		t.Fatal("missed return from plaza side")
	}
	c.listen()
	if c.frame() != 37 {
		t.Fatal("dialogue did not settle the gesture")
	}
}

func TestStationCues(t *testing.T) {
	var got []cue
	var c conductorPose
	for i := 1; i <= 60*poseTicks; i++ {
		c.step(128, true)
		stationCues(i, c.tick, func(id cue) { got = append(got, id) })
	}
	if !slices.Equal(got, []cue{chime, page, catch, lock, vent, whistle}) {
		t.Fatal(got)
	}
	c.listen()
	for i := 1; i <= 60*poseTicks; i++ {
		c.step(30, true)
		stationCues(i, c.tick, func(id cue) {
			if id == page {
				t.Fatal("rustle during attention pose")
			}
		})
	}
}

func TestStationMix(t *testing.T) {
	sum := 0
	for id := range cueCount {
		pcm := stationPCM(id)
		peak := 0
		for i := 0; i < len(pcm); i += 2 {
			v := int(int16(binary.LittleEndian.Uint16(pcm[i:])))
			peak = max(peak, v, -v)
			if (i < 4 || i >= len(pcm)-4) && v != 0 {
				t.Errorf("cue %d has a hard edge", id)
			}
		}
		if peak < 200 {
			t.Errorf("cue %d too quiet", id)
		}
		sum += peak
	}
	// Leave headroom even if all the cues peak at once.
	if sum >= 32768 {
		t.Errorf("combined peaks %d exceed headroom", sum)
	}
}
