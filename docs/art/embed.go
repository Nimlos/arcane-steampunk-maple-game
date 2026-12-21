// Package art embeds the Meridian Gateway and Traveller movement studies and
// the Glasswater expedition backdrop, so they run without reading the checkout.
package art

import "embed"

// FS holds the scene definition, layers, reference and movement strip,
// under their repository paths relative to docs/art.
//
//go:embed scenes/meridian-gateway/scene.json scenes/meridian-gateway/sunset.png
//go:embed studies/meridian-skyline/skyline.png studies/aether-koi/koi.png
//go:embed studies/meridian-platform/platform.png studies/meridian-canopy/canopy.png
//go:embed studies/aether-train/carriage.png studies/motion-20/trunk.png
//go:embed studies/traveller-motion/motion.png studies/traveller-motion/smooth.png
//go:embed studies/traveller-motion/spring.png
//go:embed targets/meridian-sunset-v2.png
//go:embed scenes/glasswater-station/scene.json
//go:embed studies/glasswater-morning-sky/morning-sky.png studies/glasswater-distant-wetland/distant-wetland.png
//go:embed studies/glasswater-water-surface/water-surface.png studies/glasswater-violet-current/violet-current.png
//go:embed studies/glasswater-floating-reed-island/floating-reed-island.png studies/glasswater-spring-willow/spring-willow.png
//go:embed studies/glasswater-station-terrain-tiles/station-terrain-tiles.png studies/glasswater-waterline/waterline.png
//go:embed studies/glasswater-pipe-bridge/pipe-bridge.png studies/glasswater-bank-vegetation-cluster/bank-vegetation-cluster.png
//go:embed studies/glasswater-pump-mechanism/pump-mechanism.png studies/glasswater-glass-riser/glass-riser.png
//go:embed studies/glasswater-aether-tank/aether-tank.png
//go:embed motion/play/air.png motion/play/combat.png motion/play/combat-layers.png motion/play/stride.png motion/play/walk.png
//go:embed motion/play/ordinary.png motion/play/tough.png
var FS embed.FS
