//go:build !js

package machinist

import (
	"bytes"
	"errors"
	"io"
	"time"

	"github.com/hajimehoshi/ebiten/v2/audio"
	"github.com/hajimehoshi/ebiten/v2/audio/vorbis"
	"github.com/hajimehoshi/ebiten/v2/audio/wav"
)

// Keep the native game's streaming score and one-time effect conversion.
func newVoiceLoader() voiceLoader {
	const rate = 44100
	ctx := audio.CurrentContext()
	if ctx == nil {
		ctx = audio.NewContext(rate)
	}
	return func(data []byte, gain float64, music bool) (trialVoice, error) {
		if music {
			track, err := vorbis.DecodeF32(bytes.NewReader(data))
			if err != nil {
				return nil, err
			}
			if track.SampleRate() != rate || track.Length() != 120*rate*8 {
				return nil, errors.New("unexpected Reedbank stream format")
			}
			score, err := ctx.NewPlayerF32(audio.NewInfiniteLoopF32(track, track.Length()))
			if err != nil {
				return nil, err
			}
			score.SetVolume(gain)
			return score, nil
		}
		stream, err := wav.DecodeWithSampleRate(rate, bytes.NewReader(data))
		if err != nil {
			return nil, err
		}
		pcm, err := io.ReadAll(stream)
		if err != nil {
			return nil, err
		}
		voice := ctx.NewPlayerFromBytes(pcm)
		voice.SetBufferSize(30 * time.Millisecond)
		voice.SetVolume(gain)
		return voice, nil
	}
}
