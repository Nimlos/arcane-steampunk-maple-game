# Glasswater violet current · #154

[Lua](violet-current.lua) · [Animation strip](violet-current.png) ·
[Yard 01](../../targets/glasswater-yard-v1.png)

VioletCurrent loops over 16 transparent 960×260 frames at 125 ms per
frame, matching WaterSurface. Keep both origins at screen (0,100) for
camera X0 and scroll both at 50%. The source offsets are 0, 152 and 320
at camera X0, 304 and 640. Camera Y62 is already accounted for.

Light travels from the spring willow toward the near eddy. Each crest
moves 76 pixels along the curve per two-second loop. The fine ribbons
flex and the reflections spread and contract against a steady halo.
The core holds local (896,14) through every frame. At camera X640 this
meets the willow socket at screen (576,114).

At native scale the entire effect occupies screen rows 102–152, above
the pipe patrol's standard health bar at rows 153–157 and body at
162–193. The background preview uses the revised wetland and water
and the draft spring willow. Check moving actors, stacked bars and
attack cues again in the assembled scene.
