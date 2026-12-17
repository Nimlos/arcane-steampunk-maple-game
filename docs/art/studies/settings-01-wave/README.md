# Settings 01 palm wave · #198

[Compare the three lanes at 1×](../../../production/settings/review/settings-01-assembly.html).
At 350 ms the palm opens into two curved fronts. The gold pair at 100% has a
bright ridge on each curve, with sparks just off both tips. Mint at 70% keeps
the gap between the ridges. At 30% the lilac curves are faint and the mist
nearly disappears. The tips drift apart as the traveller recovers.

## Drawing contract

* Slice [wave.png](wave.png) left to right. The 1792 × 96 RGBA strip has
  14 rectangles at (128 × i, 0), each 128 × 96, for i from 0 to 13.
  Advance with the matching PalmWave pose every 48 ms. Hold index 7 at
  350 ms. Hide the wave from 672 ms through the end of the 1800 ms loop.
* Frame pivot (24,16) coincides with the 64 × 64 actor origin. The foot
  anchor is (56,72) in wave space. At the hold, the palm glint is at
  (80,41) and the two crests cross the same row at x 85 and 91.
* Treat gold `#FFDA87` as a mask. Substitute the lane's gold, mint
  `#84E7D0` or lilac `#DFAFFF` in straight RGB. Keep the ivory
  `#FFF1D2` glints and ridges. Preserve coverage (alpha bytes 0, 56, 128,
  188, 255), then scale both colours by the same lane opacity once.
  At zero the entire wave disappears. The orbit and warning draw separately.

## Clearance

All bounds below include the last painted pixel. Across all frames the
wave occupies x 43–79, y 3–47 relative to the actor. At index 7 this
contracts to x 52–68, y 8–42. Checked against mapped traveller poses
24–37 in the 246 × 122 preview at 1×.

| Actor origin | Full animation x | Held x |
|---|---|---|
| (1,50) | 44–80 | 53–69 |
| (82,50) | 125–161 | 134–150 |
| (163,50) | 206–242 | 215–231 |

Ink stays within preview rows 53–97, below the nameplates ending at y 25.
At least six blank columns separate each wave from the next traveller.
The last lane leaves three clear columns at the right edge.

## Source and verification

Original project artwork drawn in [wave.lua](wave.lua) with Pixelaite.
The [Settings reference](../../targets/settings-01-interface-v1.png) and
[first crossing gesture](../first-crossing-motion/palm-wave.lua) informed
the silhouette and timing. No imported pixels or third-party artwork.

Regenerate from a worktree under `.worktrees/` and check the PNG digest.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/settings-01-wave/wave.lua
sha256sum docs/art/studies/settings-01-wave/wave.png
```

SHA-256 `afce9ace8aa6ce98ddd35f4ffc004939e91028243f95f00560e326bb5a10b4a7`
