package art

import "embed"

// Study animations for the Reedbank Vanguard trial.
//
//go:embed studies/vanguard/*.png studies/dewclaw-ordinary/dewclaw-ordinary.png studies/dewclaw-tough/dewclaw-tough.png
var Vanguard embed.FS
