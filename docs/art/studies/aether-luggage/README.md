# Floating luggage · Meridian Gateway

[Source](trunk.lua) · [Native transparent PNG](trunk.png)

Static 64×64 study. Tag **Trunk**, frame 1, **1000 ms** hold. Ground anchor
y56; trunk body x15–48, y20–38; strapped roll y14–19; right socket (48,30).
Levitation rings sit around y42 and y48, the suspended diamond ends at y52,
and the translucent spill centres on (32,54). A 48px traveller on this ground
would span y8–55. No ground pixels or scenery are drawn.

Original deterministic Lua uses shared curves for unequal elliptical tracery,
lighting for the socket halo, and materials for tiny brass fasteners. Private
palette additions reuse the carriage's wine, brass and violet colours. Warm
upper-left highlights, dark bottom occlusion and selective violet reflections
separate leather, metal and cloth without noisy texture.

Inspected the actual PNG at 1× against meridian-sunset-v2 and the carriage and
golden body PNGs. Preserved the oxblood/brass silhouette with strapped roll,
right violet connector, and fine rings/diamond over a faint spill. Corner wear
is asymmetric. Roll folds, clasp engraving and elaborate corner fittings are
simplified to readable clusters; the concept's external cable is omitted as
requested. No previous luggage study was present. Compared with the carriage,
this uses fewer wear clusters and thinner fittings for the smaller scale.

Rendered with `art.py study docs/art/studies/aether-luggage/trunk.lua` and
checked with `art.py lint`, using the supplied runner and workspace root.
Host handles offline gallery playback. This is a static material study,
without a bobbing animation or production collision data.
