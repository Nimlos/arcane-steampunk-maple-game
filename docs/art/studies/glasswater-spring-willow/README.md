# Spring willow

One original transparent 144×128 pixel-art tree, drawn in `spring-willow.lua` and rendered to `spring-willow.png`. No water, reflection, terrain, or scene assembly is included.

## Placement and timing

- Canvas origin: screen (800,0) at camera X 0. Horizontal parallax: 50%; retain screen Y 0 under the supplied camera convention.
- Root/current socket: local (96,114), an opaque violet pixel. Place behind terrain and patrols.
- Camera X 0 / 304 / 640 gives tree origins (800,0) / (648,0) / (480,0), and root positions (896,114) / (744,114) / (576,114).
- Current origin (0,100) plus its local point (896,14) gives (896,114). Applying the matching 50% horizontal camera offset gives (576,114) at camera X 640, exactly the willow socket. This checks the supplied coordinate contract; a current PNG was not supplied for a visual seam check.
- Static tag `static`: frame 1, duration 1000 ms, no motion or host travel.
- Nontransparent bounds: x1–137, y2–120. The lowest root stays 10 px above the ledge at screen y130. No bright horizontal base suggests a landing surface; the low roots are short, sloping dark shapes. Native canvas retains a transparent margin.

## Visual review at 1×

Compared the actual PNG at native resolution with `glasswater-yard-v1.png` and the golden body render. Preserved three cues: narrow hanging leaf curtains, an exposed dark branching trunk, and violet veins at the root. The full standalone tree replaces the reference's cropped foreground bough; the crooked trunk leans left into its crown. The reference's tiny leaf detail is reduced to readable tapered clusters and open gaps. Top-left bark facets use restrained warm highlights; the root vein curves through (90,103) into the checked socket (96,114).

The locked palette has no green: gold/ochre leaves preserve the sunlit value pattern but differ from the original yellow-green hue. Purple uses the coat ramp. This is organic scenery and has no invented machinery. The golden reference supplies outline weight and stepped shading; leaves use darker rear clusters for separation.

## Round 2 — exposed branching

Compared the retained round-1 PNG and the revised render at 1× against the original target. The previous dense gold fringe concealed the branching. Shortened the upper curtains unevenly, removed three overlapping inner strands, narrowed most leaf clusters, and thickened the connected upper boughs. Windows around x30–46/y19–28, x57–70/y22–32 and x80–95/y31–48 now reveal dark wood and its connection to the trunk. In particular, the fork near (86,41) remains visible between the left diagonal bough and the right ascending limb. Lower curtains end at different heights, retaining the hanging-willow cue.

The first round-2 render exposed an overly bare arch; lengthened the strands at x54, x77 and x96 before accepting the final PNG. The final image preserves the target's legible diagonal branches through separated sunlit foliage. Tiny leaves remain simplified into tapered clusters, with the locked gold palette difference noted above. Violet roots and the socket are unchanged from round 1. Golden body comparison informed restrained stepped bark shading and dark contours. No water, reflection or horizontal landing edge was added. The current image is still unavailable, so only its numerical joint can be verified.

## Verification

Runner: the supplied `art.py --root` command.

- `study docs/art/studies/glasswater-spring-willow/spring-willow.lua`
- Reran the final source twice and compared complete PNG bytes to the inspected final render: both identical.
- SHA-256: `e8cde8ee1eabace2dcb4217a4f6a3117d9e06da328bb2209743019110d6b32f7`.
- Checked RGBA dimensions, nontransparent bounds, and opaque socket pixel `(134,96,154,255)` with Pillow.
- `lint` run without arguments: passed (4 assets, 25 studies).
