// Package art embeds the scene definition and the PNGs the Meridian Gateway
// study composes, so the study runs without reading the checkout.
package art

import "embed"

// FS holds the scene definition, its layer images and the approved reference,
// under their repository paths relative to docs/art.
//
//go:embed scenes/meridian-gateway/scene.json scenes/meridian-gateway/sunset.png
//go:embed studies/meridian-skyline/skyline.png studies/aether-koi/koi.png
//go:embed studies/meridian-platform/platform.png studies/meridian-canopy/canopy.png
//go:embed studies/aether-train/carriage.png studies/aether-luggage/trunk.png
//go:embed targets/meridian-sunset-v2.png
var FS embed.FS
