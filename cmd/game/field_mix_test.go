package main

import (
	"bytes"
	"crypto/sha256"
	"encoding/binary"
	"fmt"
	"io"
	"math"
	"sync"
	"testing"
)

func testMix(t *testing.T) *fieldMix {
	t.Helper()
	m, err := newFieldMix(soundFiles)
	if err != nil {
		t.Fatal(err)
	}
	return m
}

func TestEmbeddedEffectTakes(t *testing.T) {
	m := testMix(t)
	count := 0
	for id := walkSound; id < soundCount; id++ {
		v := &m.bank[id]
		count += len(v.clips)
		var prev *float32
		for range 10 {
			seen := map[*float32]bool{}
			for i := range v.clips {
				c := v.next()
				if len(c) < fieldRate/15 || len(c) > fieldRate || seen[&c[0]] || prev == &c[0] {
					t.Fatalf("invalid or repeated take %s %d", takes[id].name, i)
				}
				if id >= swingSound && &c[0] != &v.clips[[...]int{0, 3, 1, 4, 2}[i]][0] {
					t.Fatalf("wrong take for %s", takes[id].name)
				}
				prev = &c[0]
				seen[prev] = true
			}
		}
	}
	if count != 76 {
		t.Fatal(count)
	}
	// Recreate the approved manifest from the exact game files.
	var manifest bytes.Buffer
	for _, id := range []soundID{smallFeet, smallHurt, smallDefeat, bigFeet, bigHurt, bigDefeat, damageSound, swingSound} {
		for i := range takes[id].n {
			file := fmt.Sprintf("%s-%d.wav", takes[id].name, i+1)
			data, err := soundFiles.ReadFile("sounds/shell/" + file)
			if err != nil {
				t.Fatal(err)
			}
			fmt.Fprintf(&manifest, "%x  %s\n", sha256.Sum256(data), file)
		}
	}
	if got := fmt.Sprintf("%x", sha256.Sum256(manifest.Bytes())); got != "6b055c86d49b34b0c91df3c8dc85921deb29d298d0ec3ace3af4c7cd97c4182a" {
		t.Fatalf("Shell & Silk revision 2 bank changed: %s", got)
	}
}

func TestJacketPriority(t *testing.T) {
	for _, tc := range []struct {
		damageMS, replyMS int
		other, jacket     float32
	}{
		{0, 120, 1, 1}, {5, 120, .43, 1}, {27, 10, .43, 1}, {36, 10, .715, 1}, {45, 20, 1, 1}, {57, 51, 1, .259}, {150, 120, 1, .70},
	} {
		a, b := emphasis(tc.damageMS*fieldRate/1000, tc.replyMS*fieldRate/1000)
		if math.Abs(float64(a-tc.other)) > .002 || math.Abs(float64(b-tc.jacket)) > .002 {
			t.Errorf("%+v got %.4f, %.4f", tc, a, b)
		}
	}
}

func TestFieldStream(t *testing.T) {
	m := testMix(t)
	f := soundFrame{jacket: {id: damageSound, gain: .56}, sleeve: {id: swingSound, gain: .21}, lead: {bigDefeat, 70, .274}, answer: {smallHurt, -23, .274 * .34}, landing: {id: dropSound, gain: .56}}
	const frames = fieldRate / 60
	var buf [8 * frames]byte
	var peak float32
	for tick := range 320 {
		if tick%24 == 0 {
			m.submit(f)
		}
		n, err := m.Read(buf[:])
		if err != nil || n != len(buf) {
			t.Fatal(n, err)
		}
		for j := 0; j < n; j += 4 {
			x := math.Float32frombits(binary.LittleEndian.Uint32(buf[j:]))
			peak = max(peak, x, -x)
		}
	}
	if !(peak > .2 && peak < 1) {
		t.Fatalf("peak %.4f", peak)
	}
	t.Logf("crowded effects peak %.4f", peak)
	if n := testing.AllocsPerRun(30, func() { m.submit(f); m.Read(buf[:]) }); n != 0 {
		t.Errorf("allocations per trigger and block: %g", n)
	}
	m.clear(true)
	m.Read(buf[:])
	if !bytes.Equal(buf[8*fadeFrames:], make([]byte, len(buf)-8*fadeFrames)) {
		t.Fatal("old voices leaked into new run")
	}
	m.submit(soundFrame{lead: {smallHurt, 180, .274}})
	m.Read(buf[:])
	var l, r float64
	for j := 0; j < len(buf); j += 8 {
		l += math.Abs(float64(math.Float32frombits(binary.LittleEndian.Uint32(buf[j:]))))
		r += math.Abs(float64(math.Float32frombits(binary.LittleEndian.Uint32(buf[j+4:]))))
	}
	if !(l > 0 && math.Abs(r/l-math.Sqrt(1.4/.6)) < .001) {
		t.Fatalf("pan %.4f / %.4f", l, r)
	}
}

// Two full passes through each production decoder, including both wraps.
func TestAreaPlayback(t *testing.T) {
	want := map[string]struct {
		seconds int
		sha     string
	}{
		"plaza":    {100, "76506b947d0817e2bdc4240ca7d9b447183bd3f7ed3e6a80dfc171e2fdbd9e67"},
		"reedbank": {120, "4aeee8664b90c6f7d09e4e7a20255c38ae3571bfe08ce70d6053fe72bb1e3119"},
	}
	for _, score := range expeditionMusic {
		spec, ok := want[score.area]
		if !ok || score.seconds != spec.seconds {
			t.Fatalf("unexpected area or duration: %+v", score)
		}
		delete(want, score.area)
		t.Run(score.area, func(t *testing.T) {
			encoded, err := soundFiles.ReadFile("sounds/score/" + score.area + ".ogg")
			if err != nil {
				t.Fatal(err)
			}
			if got := fmt.Sprintf("%x", sha256.Sum256(encoded)); got != spec.sha {
				t.Fatalf("unexpected centre mix: %s", got)
			}
			checkLoop(t, score)
		})
	}
	if len(want) != 0 {
		t.Fatal("missing music", want)
	}
}

func checkLoop(t *testing.T, score areaScore) {
	t.Helper()
	track, err := score.loop()
	if err != nil {
		t.Fatal(err)
	}
	const size = 8 * 4096
	var first, last, next [size]byte
	if _, err := io.ReadFull(track, first[:]); err != nil {
		t.Fatal(err)
	}
	var prev []byte
	for pass := range 2 {
		h := sha256.New()
		h.Write(first[:])
		if _, err = io.CopyN(h, track, int64(score.seconds*fieldRate*8-2*size)); err != nil {
			t.Fatal(err)
		}
		if _, err = io.ReadFull(track, last[:]); err != nil {
			t.Fatal(err)
		}
		h.Write(last[:])
		if pass > 0 && !bytes.Equal(h.Sum(nil), prev) {
			t.Fatal("decoded audio changed on the second pass")
		}
		prev = h.Sum(nil)
		if _, err := io.ReadFull(track, next[:]); err != nil || first != next {
			t.Fatalf("loop changed at wrap %d (%v)", pass+1, err)
		}
		for ch := range 2 {
			a := math.Float32frombits(binary.LittleEndian.Uint32(last[size-8+4*ch:]))
			b := math.Float32frombits(binary.LittleEndian.Uint32(next[4*ch:]))
			if math.Abs(float64(a-b)) > .06 {
				t.Errorf("step at join %.5f -> %.5f", a, b)
			}
		}
	}
}

// Exercise the audio reader while the game submits hits, travels and
// restarts. Run with -race to check the shared voices and take rotations.
func TestConcurrentFieldMix(t *testing.T) {
	m := testMix(t)
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		b := make([]byte, fieldRate/60*8)
		for range 1200 {
			n, err := m.Read(b)
			if n != len(b) || err != nil {
				t.Errorf("read %d %v", n, err)
				return
			}
			for i := 0; i < n; i += 4 {
				x := math.Float32frombits(binary.LittleEndian.Uint32(b[i:]))
				if math.IsNaN(float64(x)) {
					t.Error("NaN in mix")
					return
				}
			}
		}
	}()
	for i := range 1600 {
		if i%50 == 0 {
			m.clear(i%150 == 0)
		}
		m.submit(soundFrame{jacket: {id: damageSound, gain: .56}, stride: {id: runSound, gain: .35}, lead: {id: smallHurt, gain: .274}})
	}
	wg.Wait()
}
