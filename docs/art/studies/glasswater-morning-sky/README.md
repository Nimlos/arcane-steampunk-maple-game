# Glasswater morning sky

Original Lua study: [morning-sky.lua](morning-sky.lua), rendered as
[morning-sky.png](morning-sky.png). Native dimensions **640×360**.
Screen anchor **(0,0)**, **0% parallax on both axes**. One static frame,
tag **MorningSky**, duration **1000 ms**, held indefinitely; no travel or effects.
Reuse only Meridian's fixed background placement convention. No scene files changed.

## Native-scale review

Compared the supplied `glasswater-yard-v1.png` and the actual rendered PNG at 1×.
The supplied Yard image is the morning-light benchmark; no separately named Yard 01
reference was present. The warm cream sun remains centered at (179,31), peach
highlights crown the cloud banks around x290–380 and x420–550, and the blue sky
lightens toward the horizon. Cloud shadows stay lavender and highlights face
upper left. Golden hat rendering was inspected for compact directional highlights;
this distant sky intentionally has softer edges and no dark sprite outline.

The target's intricate cloud texture is simplified into joined lobes, irregular
lit shoulders and small horizontal shreds. The isolated sky leaves its lower area
empty, where the target has separate landscape layers. It contains no hills,
water, vegetation, machinery or station geometry. Compared with Meridian's
existing sunset backdrop, this is a full 640×360 blue morning sky with a higher
sun and peach cumulus, without the sunset's terrain or platform guide. There was
no earlier Glasswater sky study in this workspace.

First visual pass found a hard aureole boundary near (147,31) and overly regular
cloud lobes at x330 and x465. Revised the glow to blend against each sky row and
added small irregular upper cloud shoulders. Inspected the revised PNG at 1×:
the glow no longer has a hard circular rim; cloud banks remain readable.
Cloud detail is still broader and simpler than the target's painterly pixel texture.
Study-local colors are registered in memory; the shared palette file is unchanged.

## Verification

Commands use the launcher-supplied art runner and workspace root:

```text
<art> study docs/art/studies/glasswater-morning-sky/morning-sky.lua
<art> lint
```

After the final revision, rerendered twice and compared complete PNG bytes.
All three SHA-256 values matched:
`fcd45150c764f39cbd7a7f09d06f616fb5f000550c650fee7590e082762c5a25`.
Pillow verified 640×360 and alpha extrema (255,255): all 230400 pixels opaque.
At camera (0,62), (304,62), and (640,62), zero parallax leaves the same
screen rectangle (0,0)–(639,359) fully covered. This is a fixed-layer coverage
check, not scene assembly or gallery playback. Host must honor screen anchoring
on both axes. Focal detail ends at y68; the reserved HUD strip y306–359 contains
one uniform opaque sky color.

Final lint passed: **4 assets, 25 studies**.
