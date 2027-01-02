package vanguard

import (
	"encoding/binary"
	"errors"
	"math"
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/trialaudio"
	"arcanesteampunk/internal/vanguard/trial"
)

type testVoice struct {
	live   bool
	plays  int
	volume float64
	data   []byte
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

func testMixer(t *testing.T) *mixer {
	t.Helper()
	m, err := loadMixer(func(data []byte, gain float64, music bool) (trialaudio.Voice, error) {
		if len(data) < 44 || gain <= 0 || gain > 1 || music && string(data[:4]) != "OggS" || !music && string(data[:4]) != "RIFF" {
			return nil, errors.New("bad trial sound")
		}
		return &testVoice{volume: gain, data: data}, nil
	})
	if err != nil {
		t.Fatal(err)
	}
	return m
}

// Check the played level through the recoil, where the previous sword
// fell away. Measure the generated mono PCM after the mixer's gain.
func TestSwordFollowThrough(t *testing.T) {
	g, m := testGame(t), testMixer(t)
	g.sound = m
	rms := func(v *testVoice, from, to int) float64 {
		const tick = 48000 / sim.TicksPerSecond
		pcm := v.data[44:]
		var power float64
		for i := from * tick; i < to*tick && 2*i < len(pcm); i++ {
			x := float64(int16(binary.LittleEndian.Uint16(pcm[2*i:]))) / 32768
			power += x * x
		}
		return v.volume * math.Sqrt(power/float64((to-from)*tick))
	}
	for take := range 3 {
		// Even a miss should carry through the first four ticks after
		// extension at about -26 dBFS or above.
		g.update(buttons{retry: true})
		g.update(buttons{})
		g.update(buttons{VanguardInput: sim.VanguardInput{Attack: true}})
		swing, ok := m.windup.(*testVoice)
		edge := g.World.Attack.Impact
		if !ok || rms(swing, edge, edge+4) < .05 {
			t.Errorf("swing %d lost its wake", take)
		}
		// The body should stay within 6 dB of the initial bite, then
		// fall away before the second stroke of the loaded cut.
		for i := range m.flex {
			flex := m.flex[i].play(1).(*testVoice)
			body := rms(flex, 4, 8)
			if body < .06 || body < .5*rms(flex, 0, 2) {
				t.Errorf("steel %d take %d faded during recoil", i, take)
			}
			second := sim.KeelReturn - sim.KeelCut.Timing().Impact
			if rms(flex, second, second+2) > body*.15 {
				t.Errorf("steel %d take %d masked the return", i, take)
			}
		}
	}
}

func TestTrialAudio(t *testing.T) {
	m := testMixer(t)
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
		case 144:
			if count(m.returnAir) != 0 {
				t.Fatal("return started during the first impact")
			}
		case 145:
			if count(m.returnAir) != 1 || count(m.flex[1]) != 1 {
				t.Fatal("the return should move air five ticks before contact")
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

func TestVisitMix(t *testing.T) {
	g, m := testGame(t), testMixer(t)
	g.sound = m
	for _, scale := range []float64{1, 0, .5, 1} {
		g.Start(Preferences{Music: .63 * scale, Effects: .72 * scale})
		g.update(buttons{})
		g.update(buttons{VanguardInput: sim.VanguardInput{Attack: true}})
		swing := m.air[0].voices[0].(*testVoice)
		score := m.score.(*testVoice)
		if !swing.live || !score.live || math.Abs(swing.volume-.44*.72*.9*scale) > 1e-9 || math.Abs(score.volume-.28*scale) > 1e-9 {
			t.Fatalf("scale %v yielded swing %v and music %v", scale, swing.volume, score.volume)
		}
		g.Suspend()
		g.update(buttons{exit: true})
		if g.Active() || swing.live || score.live {
			t.Fatal("sound continued past the loan")
		}
	}
}

func TestGuardCutsOffOnlyTheWindup(t *testing.T) {
	g, m := testGame(t), testMixer(t)
	g.sound = m
	attack := buttons{VanguardInput: sim.VanguardInput{Attack: true}}
	guard := buttons{VanguardInput: sim.VanguardInput{Guard: true}}
	g.update(attack)
	for range 3 {
		g.update(buttons{})
	}
	g.update(guard)
	if count(m.air[0]) != 1 || m.air[0].voices[0].(*testVoice).live || count(m.flex[0]) != 0 {
		t.Fatal("guard left the cancelled sword in flight")
	}
	g.update(buttons{retry: true})
	g.update(buttons{}) // release the guard before starting again
	// A swing on tick 12 catches the approaching claw on the last
	// possible tick. The blade should already be in the air by then.
	g.update(buttons{start: true})
	for range 10 {
		g.update(buttons{})
	}
	g.update(attack)
	for range 10 {
		g.update(buttons{})
	}
	if count(m.air[0]) != 2 || count(m.flex[0]) != 0 {
		t.Fatal("air or steel out of sync on a late hit")
	}
	g.update(buttons{})
	g.update(guard)
	if count(m.flex[0]) != 1 || !m.flex[0].voices[0].(*testVoice).live || !m.air[0].voices[1].(*testVoice).live {
		t.Fatal("guard cut off an actual hit")
	}
}

func TestThrustMeetsTwoShells(t *testing.T) {
	g, m := testGame(t), testMixer(t)
	g.Reset(trial.Hunt)
	g.Kit.Action = sim.LiftStep
	m.play(g.Trial, true)
	for i := range 2 {
		g.Kit.Age = sim.LiftStep.Timing().Impact + i
		g.Kit.Events.Hits = []sim.SwingHit{{Target: i}}
		m.play(g.Trial, true)
	}
	if count(m.thrust[0]) != 1 || count(m.air[0]) != 0 || count(m.flex[0]) != 1 || count(m.hurt[0]) != 2 {
		t.Fatal("expected one thrust, one flex and two shell reactions")
	}
}

func TestCueHeader(t *testing.T) {
	raw := encodePCM([]float64{0, -1, .5, 1})
	if len(raw) != 52 || binary.LittleEndian.Uint32(raw[24:]) != 48000 || binary.LittleEndian.Uint32(raw[40:]) != 8 || int16(binary.LittleEndian.Uint16(raw[46:])) != -32767 || binary.LittleEndian.Uint16(raw[50:]) != 32767 {
		t.Fatal("unexpected browser PCM encoding")
	}
}
