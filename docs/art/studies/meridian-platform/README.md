# Meridian platform

[Source](platform.lua) · [Native PNG](platform.png)

One deterministic transparent 336×80 frame. Tag `Platform`, frame 1,
1000 ms. Place at scene (0,109), behind canopy, train and luggage.
Floor top is local y39 / world y148, opaque across the entire width through
y79. The 48 px player stands on this line. No foreground obstruction.
Above the floor, x0–125 is clear; rear railing occupies x126–335 with cap
at y10 and low curb at y34–38. Finials avoid trunk x223–256 / y3–21.
Canopy pier overlays at x136/306 remain host-controlled.

Compared the actual PNG at 1× with the supplied sunset target, including
a 336×189 viewing copy, and with canopy, carriage and golden hat/coat PNGs.
Preserved cues: warm rose/plum slab lip and brass inlay; broad recessed
indigo arches; selectively gilded botanical fans and airy iron railing.
Brass and iron colours match the approved canopy/carriage studies.
Original Lua geometry uses shared curves and material rivets; no target
pixels enter the deliverable. Shared files are unchanged.

First platform study; no previous platform deliverables were present.
After the first render, shortened regular stone highlights at y40–45,
attached gilding to the arch contours at y56–76, and widened fan leaves.
The final frame has a crisp floor edge, quiet irregular slabs, darker
jointed fascia and cool recessed masonry. Detail is simplified to small
fan silhouettes and broad back-wall blocks; the 24 px viaduct depth crops
the lower arches. No atmospheric lighting or violet spill is baked in.
The host handles gallery playback and the assembled scene preview.

Validation: `art lint passed (4 assets, 14 studies)`. RGBA checks passed:
336×80; y39–79 fully opaque; x0–125/y0–38 fully transparent; y0–4 clear.
Commands used (with the supplied factory runner and workspace root):

```text
<art> study docs/art/studies/meridian-platform/platform.lua
<art> lint
```
