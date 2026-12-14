# Floating luggage · Meridian Gateway

[Source](trunk.lua) · [Transparent frame strip](trunk.png)

The **Trunk** tag loops through 32 frames of 64×64 at 80 ms each.
The 2.56 s loop opens on the approved still. The leather, roll, socket
and upper ring travel up and down two pixels. The lower ring spreads
as the trunk settles. The floor spill and contact shadow stay fixed.

Frame 1 anchors follow. Ground anchor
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
In the Meridian Gateway scene, press Play to review the hover. Scrub to
640 ms for the high pose and 1920 ms for the low pose. The animation
does not define collision.
