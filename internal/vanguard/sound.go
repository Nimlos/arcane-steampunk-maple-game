package vanguard

import (
	"encoding/binary"
	"fmt"
	"io/fs"
	"math"

	"arcanesteampunk/cmd/game/sounds"
	"arcanesteampunk/docs/production"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/trialaudio"
	"arcanesteampunk/internal/vanguard/foley"
	"arcanesteampunk/internal/vanguard/trial"
)

// Render each procedural layer once. Keep the 48 kHz samples for Web Audio
// and use the same one-time native conversion as the Machinist trial.
func encodePCM(samples []float64) []byte {
	u := binary.LittleEndian
	n := len(samples) * 2
	b := make([]byte, n+44)
	copy(b, "RIFF")
	u.PutUint32(b[4:], uint32(n+36))
	copy(b[8:], "WAVEfmt ")
	u.PutUint32(b[16:], 16)
	u.PutUint16(b[20:], 1)
	u.PutUint16(b[22:], 1)
	u.PutUint32(b[24:], 48000)
	u.PutUint32(b[28:], 96000)
	u.PutUint16(b[32:], 2)
	u.PutUint16(b[34:], 16)
	copy(b[36:], "data")
	u.PutUint32(b[40:], uint32(n))
	for i, x := range samples {
		u.PutUint16(b[44+2*i:], uint16(int16(math.Round(x*32767))))
	}
	return b
}

type cue struct {
	voices     []trialaudio.Voice
	next       int
	base, gain float64
}

func (c *cue) play(scale float64) trialaudio.Voice {
	v := c.voices[c.next]
	c.next = (c.next + 1) % len(c.voices)
	v.Pause()
	_ = v.Rewind()
	v.SetVolume(c.gain * scale)
	v.Play()
	return v
}

type mixer struct {
	score                                               trialaudio.Voice
	music, running                                      bool
	voices                                              []trialaudio.Voice
	cues                                                []*cue
	brace, vent, fall, returnAir, damage, jump, land    cue
	air, thrust, flex, block, quake, claw, hurt, defeat [2]cue
	windup                                              trialaudio.Voice
	thrustHit                                           bool
	attacks                                             map[int]trialaudio.Voice
}

func newMixer() (*mixer, error) { return loadMixer(trialaudio.NewLoader()) }

func loadMixer(load trialaudio.Loader) (*mixer, error) {
	m := &mixer{attacks: map[int]trialaudio.Voice{}}
	score, err := sounds.Reedbank.ReadFile("score/reedbank.ogg")
	if err != nil {
		return nil, err
	}
	m.score, err = load(score, .28, true)
	if err != nil {
		return nil, err
	}
	add := func(c *cue, gain float64, data []byte) {
		if err != nil {
			return
		}
		if len(c.voices) == 0 {
			c.base, c.gain = gain, gain*.72
			m.cues = append(m.cues, c)
		}
		var v trialaudio.Voice
		v, err = load(data, c.gain, false)
		if err == nil {
			m.voices = append(m.voices, v)
			c.voices = append(c.voices, v)
		}
	}
	file := func(c *cue, gain float64, src fs.ReadFileFS, name string) {
		if err != nil {
			return
		}
		var b []byte
		b, err = src.ReadFile(name)
		add(c, gain, b)
	}
	for i, kind := range []string{"ordinary", "tough"} {
		for _, n := range []int{1, 4, 2, 5, 3} {
			file(&m.hurt[i], .274, sounds.Reedbank, fmt.Sprintf("shell/%s-hurt-%d.wav", kind, n))
			file(&m.defeat[i], .274, sounds.Reedbank, fmt.Sprintf("shell/%s-defeat-%d.wav", kind, n))
		}
		for n := 1; n <= 2; n++ {
			file(&m.claw[i], .34, production.Claws, fmt.Sprintf("dewclaw-%s/attack-%d.wav", kind, n))
		}
	}
	for _, n := range []int{1, 4, 2, 5, 3} {
		file(&m.damage, .56, sounds.Reedbank, fmt.Sprintf("shell/contact-%d.wav", n))
	}
	for i := range 3 {
		file(&m.jump, .19, sounds.Reedbank, fmt.Sprintf("jump%d.wav", i))
		file(&m.land, .22, sounds.Reedbank, fmt.Sprintf("land%d.wav", i))
	}
	add(&m.brace, 1, encodePCM(foley.Brace()))
	add(&m.vent, 1, encodePCM(foley.Vent()))
	// Match the weight of Grand Assembly through recoil. Leave space
	// for the shell and keep one steel response even on a group hit.
	for take := range 3 {
		add(&m.fall, .54, encodePCM(foley.Fall(take)))
		add(&m.returnAir, .44, encodePCM(foley.Return(take)))
		for i := range 2 {
			add(&m.air[i], .44, encodePCM(foley.Swing(take, i == 1)))
			add(&m.thrust[i], .41, encodePCM(foley.Thrust(take, i == 1)))
			add(&m.flex[i], .82, encodePCM(foley.Flex(take, i == 1)))
			add(&m.block[i], 1, encodePCM(foley.Block(take, i == 1)))
			add(&m.quake[i], .84, encodePCM(foley.Quake(take, i == 1)))
		}
	}
	if err != nil {
		return nil, err
	}
	return m, nil
}

// Keep the reviewed balance at the expedition defaults. Scale the original
// gains every visit, even after a previous visit with a muted channel.
func (m *mixer) start(music, effects float64) {
	m.score.SetVolume(.28 * music / .63)
	for _, c := range m.cues {
		c.gain, c.next = c.base*effects, 0
	}
}

func (m *mixer) stopFX() {
	if m == nil || !m.running {
		return
	}
	for _, v := range m.voices {
		v.Pause()
	}
	clear(m.attacks)
	m.windup = nil
	m.thrustHit = false
	m.running = false
}

func (m *mixer) pause() {
	if m == nil {
		return
	}
	if m.music {
		m.score.Pause()
		m.music = false
	}
	m.stopFX()
}

func (m *mixer) background(mute, noScore bool) {
	if m == nil {
		return
	}
	if mute {
		m.pause()
		return
	}
	if m.music == noScore {
		if noScore {
			m.score.Pause()
		} else {
			m.score.Play()
		}
		m.music = !noScore
	}
}

func variant(b bool) int {
	if b {
		return 1
	}
	return 0
}

func (m *mixer) play(r *trial.Trial, grounded bool) {
	if m == nil {
		return
	}
	m.running = true
	k, p := &r.Kit, &r.World.Player
	e := k.Events
	if grounded && !p.Grounded && p.VY < 0 {
		m.jump.play(1)
	}
	if !grounded && p.Grounded {
		m.land.play(1)
	}
	if e.Braced {
		m.brace.play(1)
	}
	if e.Vented {
		m.vent.play(1)
	}
	// Guard or a stored skill can interrupt a free swing before release.
	// Once the edge has passed, leave its tail and any real contact alone.
	if m.windup != nil {
		if !p.Swing.Active {
			m.windup.Pause()
			m.windup = nil
		} else if p.Swing.Tick >= r.World.Attack.Impact {
			m.windup = nil
		}
	}
	if p.Swing.Active && p.Swing.Tick == 0 {
		m.windup = m.air[0].play(.9)
	}
	weight := variant(k.Heavy)
	if k.Age == 0 {
		switch k.Action {
		case sim.KeelCut:
			m.air[weight].play(1)
		case sim.LiftStep:
			m.thrustHit = false
			m.thrust[weight].play(1)
		case sim.Breakwater:
			m.brace.play(1)
		case sim.Deadweight:
			m.fall.play(1)
		}
	}
	if k.Action == sim.KeelCut && k.Heavy && k.Age == sim.KeelReturn-5 {
		m.returnAir.play(1)
	}
	if k.Action == sim.Deadweight && k.Age == sim.Deadweight.Timing().Impact && p.Grounded {
		m.quake[weight].play(1)
	}
	for i, a := range r.Claws {
		// Interrupt the incoming warning at its source if the attack was
		// staggered or killed. A miss still has the claw's own release.
		if a.Active && a.Age == 0 {
			f := variant(r.World.Monsters[i].Kind() == level.KindTough)
			v := m.claw[f].play(1)
			for j, other := range m.attacks {
				if other == v {
					delete(m.attacks, j)
				}
			}
			m.attacks[i] = v
		} else if v := m.attacks[i]; v != nil && !a.Active {
			v.Pause()
			delete(m.attacks, i)
		}
	}
	if e.Blocked > 0 {
		m.block[variant(e.Caught)].play(1)
	}
	// One steel response per stroke. A thrust can cross two shells on
	// successive ticks, while each half of a loaded cut is its own stroke.
	if len(e.Hits) > 0 && k.Action != sim.Deadweight && !(k.Action == sim.LiftStep && m.thrustHit) {
		m.flex[weight].play(1)
		m.thrustHit = k.Action == sim.LiftStep
	}
	for i, h := range e.Hits {
		if i >= 2 {
			break
		}
		f := variant(r.World.Monsters[h.Target].Kind() == level.KindTough)
		body := &m.hurt[f]
		if h.Killed {
			body = &m.defeat[f]
		}
		scale := 1.0
		if i > 0 {
			scale = .34
		}
		body.play(scale)
	}
	if r.World.HitBy >= 0 {
		m.damage.play(1)
	}
}
