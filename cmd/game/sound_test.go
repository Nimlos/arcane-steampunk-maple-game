package main

import (
	"bytes"
	"encoding/binary"
	"io"
	"math"
	"math/rand/v2"
	"testing"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/wav"
)

func TestVariationsExhaustSetWithoutRepeats(t *testing.T) {
	rng := rand.New(rand.NewPCG(73, 42))
	for _, count := range []int{4, 6} {
		v := variations{}
		for range count {
			v.players = append(v.players, new(audio.Player))
		}
		var last *audio.Player
		for range 100 {
			seen := map[*audio.Player]bool{}
			for range count {
				p := v.next(rng)
				if p == last || seen[p] {
					t.Fatal("repeated take")
				}
				seen[p] = true
				last = p
			}
		}
	}
}

func TestMovementSamples(t *testing.T) {
	files, err := movementFiles.ReadDir("sounds")
	if err != nil {
		t.Fatal(err)
	}
	if len(files) != 24 {
		t.Fatalf("expected 24 movement takes, got %d", len(files))
	}
	seen := map[string]bool{}
	for _, file := range files {
		path := "sounds/" + file.Name()
		data, err := movementFiles.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		s, err := wav.DecodeF32(bytes.NewReader(data))
		if err != nil {
			t.Fatal(err)
		}
		pcm, err := io.ReadAll(s)
		if err != nil {
			t.Fatal(err)
		}
		if s.SampleRate() != sampleRate || len(pcm) == 0 || len(pcm) > sampleRate*8*3/10 || seen[string(pcm)] {
			t.Fatalf("%s: wrong rate, length or duplicated audio", path)
		}
		seen[string(pcm)] = true
		var peak float64
		for i := 0; i < len(pcm); i += 8 {
			sample := math.Float32frombits(binary.LittleEndian.Uint32(pcm[i:]))
			peak = max(peak, math.Abs(float64(sample)))
			if (i == 0 || i == len(pcm)-8) && sample != 0 {
				t.Fatalf("%s: nonzero edge", path)
			}
		}
		if !(peak > 0.1 && peak < 0.4) {
			t.Fatalf("%s: peak %v outside movement mix", path, peak)
		}
	}
}
