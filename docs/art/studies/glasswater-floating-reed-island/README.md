# Floating reed island

One reusable, original Lua scenery asset. Source: `floating-reed-island.lua`;
render: `floating-reed-island.png`. Native canvas: transparent **80×80**.
Root-crown anchor: **(40,40)**, measured from the top-left in zero-based pixels.
For repeated placements, draw at `(placement_x - 40, placement_y - 40)`.

Static tag: `Static`, frame 1, duration 1000 ms, held indefinitely. No host travel,
contact animation or separate effect sequence. Suggested compositor parallax:
**0.75× camera X**, behind patrols, with vertical position fixed to its scenery
plane. This is placement guidance, not scene assembly or a collision platform.

## Visual review

Compared the actual PNG at 1× with `glasswater-yard-v1.png`, especially the floating
islands near (340,98) and (565,114). Preserved the asymmetric golden reed fan,
broken moss rim and open hanging roots around a violet liquid pendant. Simplified
the target's many fine grasses into eight feathered reeds and seven main roots.
The locked palette shifts yellow-green moss to muted olive highlights over cool
teal shadows. Violet light is confined to the pendant and nearby root reflections;
the target's broad luminous haze is simplified to a liquid glint. No concept pixels
were embedded, traced or resampled. No previous island study was supplied.

Initial critique: the central moss edge around (32,40) was too thin and straight.
Added downward tufts at (25,41), (34,41) and (48,41). Short, staggered olive
highlights replace a bright horizontal landing edge. Light falls from upper left;
the peat underside and droplet have dark outline/shadow edges, while fine reeds
use selective coloured edges for scenery-scale readability. Compared with the
golden body's 1× render: similar discrete shading and dark lower edges, with finer
organic stems appropriate to background vegetation.

Checked frame 1 on sky `#79b8ed` and water `#195a85` at 1× and 2×: the root gaps
remain open, including between the left fork and central pendant at y54–60.
The pendant at (40,57) retains a weighted belly and upper-left glint. Dark roots
have lower contrast against water, as intended for scenery behind patrols.
All nontransparent pixels lie in **x8–67, y7–66**; every tip and light mark remains
inside the canvas. No stray detached particles or clipped tips.

## Verification

Used the supplied art runner with this workspace root:

- `study docs/art/studies/glasswater-floating-reed-island/floating-reed-island.lua`
  for the initial render, then twice after the local moss revision.
- Compared both revised PNGs using SHA-256: identical bytes,
  `b382c2710306f06ead30d5dbb0b3124fecbd6ea24786c2024e4edf2f5d09169e`.
- `lint` (without asset arguments); result recorded in the delivery report.

Uses the unchanged master palette and shared `arcane.curves` module.
