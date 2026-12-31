package machinist

import (
	"fmt"
	"math"
	"syscall/js"
)

// Use the same Web Audio path as the listening desk. Decoded buffers play
// on the browser audio thread even while the game is drawing a frame.
type webVoice struct {
	ctx, buffer, source, gain js.Value
	volume, offset, started   float64
	music                     bool
}

func newVoiceLoader() voiceLoader {
	ctx := js.Global().Get("AudioContext").New(map[string]any{"sampleRate": 48000})
	// Unlock on a real gesture, including a drill selection before the
	// first cast. A suspended clock would queue the first sounds together.
	resume := ctx.Get("resume").Call("bind", ctx)
	for _, event := range []string{"keydown", "pointerdown"} {
		js.Global().Call("addEventListener", event, resume, map[string]any{"once": true})
	}
	return func(data []byte, gain float64, music bool) (trialVoice, error) {
		raw := js.Global().Get("Uint8Array").New(len(data))
		js.CopyBytesToJS(raw, data)
		var buffer js.Value
		var err error
		done := make(chan struct{})
		ok := js.FuncOf(func(_ js.Value, args []js.Value) any {
			buffer = args[0]
			close(done)
			return nil
		})
		fail := js.FuncOf(func(_ js.Value, args []js.Value) any {
			err = fmt.Errorf("decoding trial audio: %s", args[0].Get("message").String())
			close(done)
			return nil
		})
		ctx.Call("decodeAudioData", raw.Get("buffer")).Call("then", ok, fail)
		<-done
		ok.Release()
		fail.Release()
		if err != nil {
			return nil, err
		}
		return &webVoice{ctx: ctx, buffer: buffer, volume: gain, music: music}, nil
	}
}

func (v *webVoice) Play() {
	if v.ctx.Get("state").String() == "suspended" {
		v.ctx.Call("resume")
	}
	v.source = v.ctx.Call("createBufferSource")
	v.source.Set("buffer", v.buffer)
	v.source.Set("loop", v.music)
	v.gain = v.ctx.Call("createGain")
	v.gain.Get("gain").Set("value", v.volume)
	v.source.Call("connect", v.gain)
	v.gain.Call("connect", v.ctx.Get("destination"))
	v.started = v.ctx.Get("currentTime").Float()
	v.source.Call("start", v.started, v.offset)
}

func (v *webVoice) Pause() {
	if !v.source.Truthy() {
		return
	}
	now := v.ctx.Get("currentTime").Float()
	if v.music {
		v.offset = math.Mod(v.offset+now-v.started, v.buffer.Get("duration").Float())
	}
	// Release interrupted tails over four milliseconds to avoid clicks.
	gain := v.gain.Get("gain")
	gain.Call("setValueAtTime", v.volume, now)
	gain.Call("linearRampToValueAtTime", 0, now+.004)
	v.source.Call("stop", now+.004)
	v.source = js.Undefined()
	v.gain = js.Undefined()
}

// Volumes change only while the trial is stopped.
func (v *webVoice) SetVolume(volume float64) { v.volume = volume }

func (v *webVoice) Rewind() error {
	v.offset = 0
	return nil
}
