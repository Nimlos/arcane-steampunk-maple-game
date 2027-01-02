// Package production serves study cues to isolated playtests.
package production

import "embed"

//go:embed dewclaw-ordinary/attack-*.wav dewclaw-tough/attack-*.wav
var Claws embed.FS
