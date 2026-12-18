# Settings 01 · Orbit and glints · #199

[Compare the three lanes at 1×](../../../production/settings/review/settings-01-assembly.html)

![Twelve native orbit masks from the smallest to the largest](orbit.png)

## Using the mask

Slice the 768 × 72 RGBA strip from left to right. Frame `i` runs from 0 to 11,
starts at (64 × i, 0) and measures 64 × 72. Its pivot (32,36) lands at
(40,81), (121,81) or (202,81) in the preview. Draw at (8,45), (89,45) and
(170,45) respectively, after the traveller and before the wave.

Use `i = round(11 × min(t / 600, 1))` for elapsed milliseconds in the
1800 ms loop. The horizontal radius is 15 + i and the vertical radius is
20 + i. Eight glints turn clockwise during growth. Hold frame 11 after
600 ms. For the paused or reduced preview at 350 ms use frame 6.

Replace gold `#FFDA87` in straight RGB with the lane colour. Keep the eight
ivory `#FFF1D2` centres. Preserve coverage (alpha bytes 0, 26, 56, 128, 188,
255), then apply lane opacity once to the whole mask. At zero skip the mask.

## Native comparison

Checked all twelve frames with the plate, mapped travellers, wave and
independent warning at 1×. The glints sit two or three pixels beyond
the ellipse so their points stand clear of its fine edge.

| Time | Radii | Gold 100% | Mint `#84E7D0` 70% | Lilac `#DFAFFF` 30% |
|---|---|---|---|---|
| 0 ms | 15 × 20 | Close to the raised hand | Clear above the warning badge | Faint over the cape |
| 350 ms | 21 × 26 | Bright beside the twin fronts | Lower arc passes behind the badge | Fine line around the head |
| 600 ms | 26 × 31 | Extends below the boots | Warning rim remains in front | Glints still visible against the sky |

Across the strip all ink stays inside local x 4–60 and y 2–70 inclusive.
This leaves at least 4, 2, 3 and 1 transparent pixels on the left, top,
right and bottom. In the preview the topmost ink is at y 47, with at
least 24 empty columns between neighbouring orbits.

## Source and regeneration

Original project artwork drawn in [orbit.lua](orbit.lua) with Pixelaite.
The [Interface target](../../targets/settings-01-interface-v1.png) and
[Settings study](../../../ui/previews/settings-01.html) guided scale and
timing. No imported pixels or third-party artwork.

Run from a worktree under `.worktrees/`.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/settings-01-orbit/orbit.lua
sha256sum docs/art/studies/settings-01-orbit/orbit.png
```

Two renders matched SHA-256 `202074183bf44db4ee5c3ee4aab587fd07e3c2d7a7ac8a52a1003629c0a10a9e`.
