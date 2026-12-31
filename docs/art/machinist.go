package art

import "embed"

// Machinist keeps the prototype mechanisms separate from the expedition.
//
//go:embed studies/machinist-*.png studies/machinist/operator.png
var Machinist embed.FS
