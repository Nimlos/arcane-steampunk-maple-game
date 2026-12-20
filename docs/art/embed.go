// Package art embeds the Meridian Gateway and Traveller movement studies
// so they run without reading the checkout.
package art

import "embed"

// FS holds the scene definition, layers, reference and movement strip,
// under their repository paths relative to docs/art.
//
//go:embed scenes/meridian-gateway/scene.json scenes/meridian-gateway/sunset.png
//go:embed studies/meridian-skyline/skyline.png studies/aether-koi/koi.png
//go:embed studies/meridian-platform/platform.png studies/meridian-canopy/canopy.png
//go:embed studies/aether-train/carriage.png studies/motion-20/trunk.png
//go:embed studies/traveller-motion/motion.png
//go:embed targets/meridian-sunset-v2.png
//go:embed motion/play/air.png motion/play/combat.png motion/play/stride.png motion/play/walk.png
//go:embed motion/play/ordinary.png motion/play/tough.png
var FS embed.FS
