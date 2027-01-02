// Package sounds lets standalone trials use the field recordings directly.
package sounds

import "embed"

//go:embed jump*.wav land*.wav score/reedbank.ogg shell/*-hurt-*.wav shell/*-defeat-*.wav shell/contact-*.wav
var Reedbank embed.FS
