# Floating reed island

One reusable original Lua scenery asset: `floating-reed-island.lua` and
`floating-reed-island.png`. Transparent native canvas: **80×80**.
Root-crown anchor: **(40,40)**, zero-based from top-left. Repeat placements at
`(placement_x - 40, placement_y - 40)` behind patrols.

Static tag: **Static**, frame 1, **1000 ms**, held indefinitely. No host travel,
contact poses or separate effects. Suggested compositor parallax: **0.75× camera X**,
with vertical position fixed to its scenery plane. This is scenery, not a landing
platform; no scene assembly or game changes are included.

## Round 2 visual review

Compared the actual rendered PNG at 1× against `glasswater-yard-v1.png`, especially
the islands near (340,98) and (565,114), and against the retained round 1 PNG.
The asymmetric golden reed fan and suspended root silhouette remain unchanged.
Eight feathered reeds and seven main roots simplify the target detail. Golden body
comparison retains discrete shading and dark lower edges, with finer scenery stems.

Addressed both carried findings with local edits:

- Rim, x14–65/y33–42: overlapping irregular moss cushions replace the smooth teal
  shelf. Staggered ochre clusters, recessed clefts around x20,35,50, and small lower
  tufts break both edges. Highlights remain separated; no continuous bright landing
  edge. The locked palette gives the moss an ochre/teal appearance, less green than
  the target. The target haze remains simplified to local color and highlights.
- Droplet, x37–44/y49–62: a curved upper-left highlight at (39,54), (38,55–57)
  and brighter violet shoulder pixels separate the liquid from the roots at 1×.
  The lower-right belly remains dark and weighted, consistent with upper-left light.

Checked frame 1 at 1× on sky **#79b8ed** and water **#195a85**, plus enlarged
inspection: open root gaps remain visible around the left fork and pendant at
y54–60. The curved glint is now readable on water, unlike the subdued round 1
mark. All nontransparent pixels remain inside **x8–67, y7–66** inclusive;
no clipped tips, light marks or detached particles. No concept pixels were embedded,
traced or resampled. Uses the unchanged master palette and `arcane.curves`.

## Verification

Used the supplied art runner with this workspace root:

- `study docs/art/studies/glasswater-floating-reed-island/floating-reed-island.lua`
  for visual review, then rerendered twice and compared the full PNG bytes: identical.
- SHA-256: `195f0c0c3362f22efd63269d46168000501d749524b9196ae4cd538349a496c6`.
- `lint` without asset arguments: passed (4 assets, 25 studies).
