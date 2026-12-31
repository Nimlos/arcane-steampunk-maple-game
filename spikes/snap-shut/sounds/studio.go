//go:build machiniststudio

// Package sounds makes only the final game cues available to an explicitly
// private build. Prepare the recordings locally before enabling this tag.
package sounds

import "embed"

//go:embed fresh-*.wav fuse.wav burst.wav ready.wav
var Files embed.FS
