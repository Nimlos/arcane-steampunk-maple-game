# Glasswater bank vegetation · #157

[Lua](bank-vegetation-cluster.lua) · [Animation strip](bank-vegetation-cluster.png) ·
[Yard 01](../../targets/glasswater-yard-v1.png)

Place one transparent 48×48 cell behind actors at 100% horizontal parallax.
At ground y226 put anchor (24,48) on the ground, giving cell top y178.
The roots end on screen y225 alongside the traveller's boots. Keep the
central opening clear and vary the spacing between placements.

BankReeds loops over 32 frames at 125 ms each. The tallest plume shifts
up to two pixels either way, the others one. Each spray keeps its shape
as the upper stem bends. Offset nearby loops slightly for a passing breeze.
No host travel or additional overlays are needed.

Compared with the round 3 forks, curved brass and linen seed heads have
more staggered tips. The three violet flowers stay at screen y219 or lower,
below idle Dewclaw eyes at y216–217. Rows 41–47 stay fixed in every pose.
Coverage ranges from 334 to 340 pixels per cell. The native-scale review
used a floor guide with the traveller and ordinary Dewclaw over the wetland,
water and current. Check contrast against the final terrain rim in assembly.
