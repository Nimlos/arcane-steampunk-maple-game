# Glasswater water surface, #153 revision

[Lua source](water-surface.lua) · [Animation strip](water-surface.png) ·
[Yard 01](../../targets/glasswater-yard-v1.png)

Each opaque 960×260 frame starts at screen (0,100) at camera X0.
Horizontal parallax is 50%. At camera X0, 304 and 640, take 640 pixels
from source x0, 152 and 320 respectively. Screen y306–359 sits under the HUD.

The study adds daylight blues and sunlight colours to a local palette copy.
Teal shallows deepen into broad blue intervals. Broken warm reflections
follow the sun at source x178. A smaller cyan group at x592 catches the
light beyond the yard. The violet current is a separate overlay.

WaterSurface has 16 frames of 125 ms each. The two-second loop uses
arcane.motion.bob to shift each reflection group horizontally by at most
one pixel from its centre. Rows, colours and the underlying water stay
fixed, including across frame 16 to 1. No host travel or contact overlays.
