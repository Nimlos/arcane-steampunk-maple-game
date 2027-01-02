// Package art embeds the Meridian Gateway, Glasswater and Caelbridge scenes
// and movement studies so they run without reading the checkout.
package art

import "embed"

// FS holds scene definitions, layers, references and movement sheets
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
//go:embed motion/refinish/*.png
//go:embed motion/play/air.png motion/play/combat.png motion/play/combat-layers.png motion/play/stride.png motion/play/walk.png
//go:embed motion/play/ordinary.png motion/play/tough.png
//go:embed scenes/expedition-orchard/scene.json
//go:embed studies/motion-20/water-surface.png studies/motion-20/violet-current.png studies/motion-20/bank-vegetation-cluster.png
//go:embed studies/expedition-bellfruit/bellfruit.png studies/expedition-orchard-bank/orchard-bank.png studies/expedition-orchard-islets/islets.png
//go:embed studies/bellfruit-dormouse/dormouse.png studies/bellfruit-dormouse/bellfruit.png studies/sluice-river-ram/ram.png
//go:embed studies/expedition-orchard-air/petals.png studies/expedition-orchard-air/sun.png
//go:embed scenes/expedition-sluice/scene.json
//go:embed studies/map-01-region/region.png studies/map-01-markers/markers.png
//go:embed studies/map-continent/continent.png
//go:embed studies/character-icons/equipment.png studies/character-icons/insignia.png
//go:embed studies/expedition-sluice-distance/aqueduct.png studies/expedition-iris/iris.png
//go:embed studies/expedition-causeway/causeway.png studies/expedition-falls/falls.png
//go:embed studies/expedition-feeder/feeder.png
//go:embed studies/caelbridge-*/*.png
//go:embed studies/expedition-sluice-distance/willow.png
//go:embed scenes/expedition-terminal/scene.json scenes/expedition-cabin/scene.json scenes/expedition-landing/scene.json
//go:embed studies/expedition-crossing/crossing.png studies/expedition-ferry/ferry.png
//go:embed studies/expedition-quay/quay.png
//go:embed studies/expedition-saloon/saloon.png studies/expedition-saloon/door.png studies/expedition-saloon/passengers.png
//go:embed studies/expedition-pier/pier.png studies/expedition-pier/current.png
//go:embed scenes/expedition-station/scene.json scenes/expedition-plaza/scene.json
//go:embed studies/expedition-evening/evening.png studies/expedition-concourse/concourse.png
//go:embed studies/expedition-bridge/bridge.png studies/expedition-square/square.png studies/expedition-fountain/fountain.png
//go:embed scenes/expedition-reedbank/scene.json
//go:embed studies/expedition-catkins/catkins.png studies/expedition-grotto/grotto.png studies/expedition-trail/trail.png
//go:embed studies/expedition-shallows/shallows.png studies/expedition-shallows/runoff.png
//go:embed scenes/fern-pools/game.json studies/fern-pools/*.png studies/fern-route/*.png
//go:embed scenes/city-n03/scene.json studies/keelward-*/*.png
//go:embed scenes/city-n07/scene.json studies/veyra-*/*.png
//go:embed studies/floating-stones-slab/slab.png studies/floating-stones-crest/crest.png studies/fall-curtain-mark/mark.png
//go:embed studies/shipyard-shelves-cradle/cradle.png studies/shipyard-shelves-crane/crane.png studies/shipyard-shelves-floe/floe.png
//go:embed studies/shipyard-shelves-gantry/gantry.png studies/shipyard-shelves-hull/hull.png
var FS embed.FS
