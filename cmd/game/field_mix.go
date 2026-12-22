package main

import (
	"bytes"
	"encoding/binary"
	"fmt"
	"io"
	"io/fs"
	"math"
	"math/rand/v2"
	"sync"

	"github.com/hajimehoshi/ebiten/v2/audio/wav"
)

// Keep the approved shell attacks and song loops at their original rate.
// Only the 48 kHz boots and 24 kHz station need conversion, once at load.
const fieldRate = 44100

type soundID uint8

const (
	noSound soundID = iota
	walkSound
	runSound
	jumpSound
	landSound
	dropSound
	grassSound
	pipeSound
	swingSound
	damageSound
	smallFeet
	smallHurt
	smallDefeat
	bigFeet
	bigHurt
	bigDefeat
	soundCount
)

var takes = [soundCount]struct {
	name string
	n    int
}{
	walkSound: {"walk", 6}, runSound: {"run", 6}, jumpSound: {"jump", 4},
	landSound: {"land", 4}, dropSound: {"drop", 4}, grassSound: {"grass", 6}, pipeSound: {"pipe", 6},
	swingSound: {"swing", 5}, damageSound: {"contact", 5},
	smallFeet: {"ordinary-scuttle", 5}, smallHurt: {"ordinary-hurt", 5}, smallDefeat: {"ordinary-defeat", 5},
	bigFeet: {"tough-scuttle", 5}, bigHurt: {"tough-hurt", 5}, bigDefeat: {"tough-defeat", 5},
}

type variations struct {
	clips [][]float32
	order [6]int
	index int
	rng   *rand.Rand
}

func (v *variations) reset(id soundID) {
	v.index = 0
	if id < swingSound {
		for i := range takes[id].n {
			v.order[i] = i
		}
		v.rng = rand.New(rand.NewPCG(73, uint64(id)))
	} else {
		// The listening study uses the same rotation per cue and size.
		v.order = [6]int{0, 3, 1, 4, 2}
	}
}

func (v *variations) next() []float32 {
	n := len(v.clips)
	if v.index == 0 && v.rng != nil {
		last := v.order[n-1]
		v.rng.Shuffle(n, func(i, j int) { v.order[i], v.order[j] = v.order[j], v.order[i] })
		if v.order[0] == last {
			v.order[0], v.order[1] = v.order[1], v.order[0]
		}
	}
	clip := v.clips[v.order[v.index]]
	v.index = (v.index + 1) % n
	return clip
}

func loadTake(files fs.FS, path string) ([]float32, error) {
	raw, err := fs.ReadFile(files, path)
	if err != nil {
		return nil, err
	}
	stream, err := wav.DecodeWithSampleRate(fieldRate, bytes.NewReader(raw))
	if err != nil {
		return nil, err
	}
	pcm, err := io.ReadAll(stream)
	if err != nil {
		return nil, err
	}
	if len(pcm) == 0 || len(pcm)%4 != 0 {
		return nil, fmt.Errorf("invalid PCM length %d", len(pcm))
	}
	// All dry takes are mono. DecodeWithSampleRate returns duplicated stereo.
	mono := make([]float32, len(pcm)/4)
	for i := range mono {
		mono[i] = float32(int16(binary.LittleEndian.Uint16(pcm[4*i:]))) / 32768
	}
	return mono, nil
}

func newFieldMix(files fs.FS) (*fieldMix, error) {
	m := &fieldMix{}
	for id := walkSound; id < soundCount; id++ {
		v, spec := &m.bank[id], takes[id]
		v.reset(id)
		for i := range spec.n {
			path := fmt.Sprintf("sounds/%s%d.wav", spec.name, i)
			if id >= swingSound {
				path = fmt.Sprintf("sounds/shell/%s-%d.wav", spec.name, i+1)
			}
			clip, err := loadTake(files, path)
			if err != nil {
				return nil, fmt.Errorf("%s: %w", path, err)
			}
			v.clips = append(v.clips, clip)
		}
	}
	m.sinceDamage, m.sinceImpact = fieldRate, fieldRate
	return m, nil
}

// Each slot can have one owner and one interrupted tail. A sweep cannot
// evict a hit to the Traveller, regardless of the number of targets.
type slot int

const (
	stride slot = iota
	jump
	landing
	surface
	sleeve
	jacket
	scuttle
	lead
	answer
	slotCount
)

type gesture struct {
	id   soundID
	dx   int
	gain float32
}
type soundFrame [slotCount]gesture

type voice struct {
	clip        []float32
	next        int
	left, right float32
	fade        int
}

const fadeFrames = 8 * fieldRate / 1000

// fieldMix is one stereo F32 stream. Update submits all results of a tick
// together. Only Read advances sample time, even at a variable display rate.
type fieldMix struct {
	mu                       sync.Mutex
	bank                     [soundCount]variations
	voices, tails            [slotCount]voice
	sinceDamage, sinceImpact int
}

func (m *fieldMix) retire(s slot) {
	if m.voices[s].clip != nil {
		m.tails[s] = m.voices[s]
		m.tails[s].fade = fadeFrames
		m.voices[s] = voice{}
	}
}

func (m *fieldMix) clear(restart bool) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if restart {
		for id := walkSound; id < soundCount; id++ {
			m.bank[id].reset(id)
		}
	}
	for s := range slotCount {
		m.retire(s)
	}
	m.sinceDamage, m.sinceImpact = fieldRate, fieldRate
}

func (m *fieldMix) submit(frame soundFrame) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if frame[jacket].id != noSound {
		m.sinceDamage = 0
		m.retire(scuttle)
	}
	if frame[lead].id != noSound {
		m.sinceImpact = 0
		m.retire(scuttle)
		m.retire(answer)
	}
	for i, g := range frame {
		if g.id == noSound {
			continue
		}
		m.retire(slot(i))
		pan := max(-.4, min(.4, float64(g.dx)/300))
		m.voices[i] = voice{clip: m.bank[g.id].next(), left: g.gain * float32(math.Sqrt(1-pan)), right: g.gain * float32(math.Sqrt(1+pan))}
	}
}

// At a shove give the jacket 45 ms of space. From 45 to 57 ms tuck
// its breath under a returning hit. All ramps follow sample time.
func emphasis(damage, impact int) (other, cloth float32) {
	other, cloth = 1, 1
	if damage >= fieldRate/2 {
		return
	}
	d := float32(damage) * (1000.0 / fieldRate)
	if d < 45 {
		other -= .57 * min(d/3, 1, (45-d)/18)
	}
	if d > 45 {
		breath := float32(1)
		if impact < fieldRate*116/1000 {
			ms := float32(impact) * (1000.0 / fieldRate)
			breath -= .63 * min(ms/5, 1, (116-ms)/46)
		}
		cloth += min(1, (d-45)/12) * (.7*breath - 1)
	}
	return
}

func (m *fieldMix) Read(dst []byte) (int, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	n := len(dst) / 8 * 8
	// Most of the time the score is playing alone. Skip empty slots for
	// this block, without allocating or calling into the simulation.
	var slots [slotCount]slot
	active := slots[:0]
	for i := range slotCount {
		if m.voices[i].clip != nil || m.tails[i].clip != nil {
			active = append(active, i)
		}
	}
	if len(active) == 0 {
		m.sinceDamage = min(fieldRate, m.sinceDamage+n/8)
		m.sinceImpact = min(fieldRate, m.sinceImpact+n/8)
		clear(dst[:n])
		return n, nil
	}
	for out := dst[:n]; len(out) > 0; out = out[8:] {
		other, cloth := emphasis(m.sinceDamage, m.sinceImpact)
		m.sinceDamage = min(fieldRate, m.sinceDamage+1)
		m.sinceImpact = min(fieldRate, m.sinceImpact+1)
		var left, right float32
		for _, i := range active {
			gain := other
			if i == jacket {
				gain = cloth
			}
			for _, v := range [2]*voice{&m.voices[i], &m.tails[i]} {
				if v.clip == nil {
					continue
				}
				x := v.clip[v.next] * gain
				v.next++
				if v.fade > 0 {
					x *= float32(v.fade) / fadeFrames
					v.fade--
					if v.fade == 0 {
						v.clip = nil
					}
				}
				left += x * v.left
				right += x * v.right
				if v.next == len(v.clip) {
					v.clip = nil
				}
			}
		}
		binary.LittleEndian.PutUint32(out, math.Float32bits(left))
		binary.LittleEndian.PutUint32(out[4:], math.Float32bits(right))
	}
	return n, nil
}
