// Package trialaudio provides a common player for the Reedbank job trials.
// It uses the game's native clock and the review desk's Web Audio clock.
package trialaudio

// Voice is a decoded cue. Pause before rewinding or changing gain.
type Voice interface {
	Play()
	Pause()
	Rewind() error
	SetVolume(float64)
}

// Loader decodes a WAV cue or the looping Reedbank Ogg score.
type Loader func(data []byte, gain float64, music bool) (Voice, error)
