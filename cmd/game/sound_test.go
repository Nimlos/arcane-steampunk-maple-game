package main

import (
	"bytes"
	"encoding/binary"
	"io"
	"math"
	"math/rand/v2"
	"strings"
	"testing"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/wav"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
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

const (
	bootPeakLimit    = 0.4
	contactPeakLimit = 0.2
)

func TestMovementSamples(t *testing.T) {
	files, err := movementFiles.ReadDir("sounds")
	if err != nil {
		t.Fatal(err)
	}
	if len(files) != 36 {
		t.Fatalf("expected 36 movement takes, got %d", len(files))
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
		limit := bootPeakLimit
		if strings.HasPrefix(file.Name(), "grass") || strings.HasPrefix(file.Name(), "pipe") {
			limit = contactPeakLimit
			if len(pcm) > sampleRate*8/8 {
				t.Fatalf("%s: contact layer exceeds 125 ms", path)
			}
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
		if !(peak > 0.1 && peak < limit) {
			t.Fatalf("%s: peak %v outside movement mix", path, peak)
		}
	}
}

func TestContactSurface(t *testing.T) {
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(cfg, m)
	for _, tc := range []struct {
		x, y int
		want footing
	}{
		{80, 288, firm}, {360, 256, firm},
		{518, 256, brassPipe}, {528, 256, brassPipe}, {700, 256, brassPipe},
		{896, 256, brassPipe}, {911, 256, brassPipe}, {923, 256, brassPipe},
		{926, 288, grass}, {1070, 192, grass},
	} {
		w.Player.X, w.Player.Y = tc.x*sim.Unit, tc.y*sim.Unit
		if got := contactSurface(w, travellerview.RunStep, level.Point{}); got != tc.want {
			t.Errorf("feet at (%d,%d) gave %q, want %q", tc.x, tc.y, got, tc.want)
		}
	}
	// A real running jump from the last bridge tile lands on the bank.
	w.Monsters = nil
	w.Player.X, w.Player.Y = 904*sim.Unit, 256*sim.Unit
	from := w.Player.Feet()
	w.Step(sim.Command{Jump: true, Move: 1})
	if w.Player.Grounded || contactSurface(w, travellerview.Takeoff, from) != brassPipe {
		t.Fatal("takeoff lost its supporting tile")
	}
	for range 60 {
		w.Step(sim.Command{Move: 1})
		if w.Player.Grounded {
			break
		}
	}
	if !w.Player.Grounded || contactSurface(w, travellerview.Touchdown, from) != grass {
		t.Fatal("landing missed the grass")
	}
	m.Areas = nil
	if got := contactSurface(w, travellerview.WalkStep, from); got != firm {
		t.Fatalf("unmapped ground gave %q", got)
	}
}

func TestSurfaceMix(t *testing.T) {
	for _, cue := range []travellerview.Cue{travellerview.WalkStep, travellerview.RunStep, travellerview.Takeoff, travellerview.Touchdown, travellerview.HardLanding} {
		if boot, layer := firm.mix(cue); boot != 1 || layer != 0 {
			t.Fatal("yard sound changed")
		}
		for _, surface := range []footing{grass, brassPipe} {
			boot, layer := surface.mix(cue)
			if boot <= 0 || boot >= 1 || layer <= 0 || boot*bootPeakLimit+layer*contactPeakLimit >= 1 {
				t.Errorf("unexpected mix on %s for %v: boot %v contact %v", surface, cue, boot, layer)
			}
		}
	}
}
