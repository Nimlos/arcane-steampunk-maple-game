# Aether koi ferry — graceful swim

Deliverables: [koi.lua](koi.lua), [koi.png](koi.png).

| Playback | Value |
| --- | --- |
| Tag | `Koi`, frames 1–36 |
| Timing | 100 ms each; 3.6 seconds per loop |
| Native frame | 160×80, transparent, right-facing |
| PNG | 5760×80 horizontal strip, chronological left to right |
| Occupied bounds over cycle | x5–154, y5–74; no clipping |
| Translation | One-pixel vertical lift; horizontal travel belongs to the host |

## Motion and anchors

The approved pass-2 drawing and study-local RGBA palette are retained.
Frame one preserves its pixels. A shared drawing function renders every pose
from the original geometry; there is no image warp or accumulated transform.

- **Tail:** fixed peduncle at x43–44, y38–44. Flex increases toward the forked
  tips near (10,19) and (12,58), with delayed tips and different lobe response.
- **Dorsal:** its attachment remains fixed at y25 and below. Curved membrane,
  brass edge, rays and reflections bend together above that attachment.
- **Near pectoral:** root at (111,47)–(125,50) remains fixed. The long tip
  near (82,69) follows a later, broader sweep.
- **Far ventral:** attachment around (91,48)–(111,50); quieter, earlier sweep
  toward (66,65).
- All anchors and the complete saloon share the same rigid ±1 px lift.
  Passengers, glazing, ribs and fittings retain their registration.
- A short violet glint travels aft along the existing belly conduit.
  Three tiny motes drift behind the tail with staggered fade envelopes.
  Effects fade out at the loop boundary; frame one gains no new pixels.

All curves use continuous periodic, rest-subtracted sine functions, evaluated
before sampling to the pixel grid. The last pose is followed by frame one;
there is no duplicated endpoint or pause. `arcane.curves`, `arcane.lighting`
and `arcane.motion` are reused without library changes.

## Visual review

Compared with the attached `meridian-sunset-v2.png` and the approved still:
the forked fish silhouette and translucent sails survive throughout the cycle;
the curved brass saloon and all four travellers stay intact; the existing
violet propulsion line now carries a restrained travelling glint. The golden
body, coat and hat informed the material check: the approved warm brass,
upper-left highlights and violet shadows remain unchanged.

Compared with the previous static study, this adds fin articulation, tail
undulation and gentle lift without redesigning the ferry. Inspected every
rendered pose at 1× and 65% (104×52) on muted sunset, plus representative
poses on a dark background, including frames 34–36 → 1. Tail and pectoral
sweeps remain readable at 65%;
fine rays and individual passenger features merge at that scale. The
approved cabin remains denser and the fin contours coarser than the target.
Native pixel rounding makes the one-pixel lift discrete. Motes are deliberately
faint; they are secondary to the silhouette. Gallery playback and offline scene controls passed review.
The crossing takes 48 seconds. Set Crossing ms to zero to inspect a stationary loop.

## Verification

Using the launcher-supplied art command:

```text
study docs/art/studies/aether-koi/koi.lua
lint
```

- Study rendered successfully; lint passed: **4 assets, 15 studies**.
- Original static drawing reconstructed in memory by removing motion wrappers:
  **zero changed palette pixels** in each original phase-zero cel
  (`localized light`, `ferry`, `near fin`); the added effect cel is empty.
- Cabin region x61–123, y32–45: **zero changed ferry-layer pixels** in all
  36 frames after accounting for vertical lift.
- Seeds **1** and **9187** produce identical complete sprite data.
- Confirmed one `Koi` tag, 36 frames, 100 ms durations, transparent margins.
  Loop-seam change is 260 pixels, within the ordinary unshifted transition
  range of 174–509; larger whole-frame differences occur only on lift steps.

The first frame matches the approved still pixel for pixel. The scene at zero milliseconds matches the previously approved station PNG byte for byte.
