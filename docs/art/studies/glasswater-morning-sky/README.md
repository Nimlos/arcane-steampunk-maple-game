# Glasswater morning sky

Deliverables: [morning-sky.lua](morning-sky.lua) and [morning-sky.png](morning-sky.png).
Native size **640×360**. Screen anchor **(0,0)**. Parallax **0% on both axes**.
One static frame: **MorningSky**, **1000 ms**, held indefinitely. No host travel,
contact poses or overlays. Reuses only the Meridian fixed-placement convention.

## Round 3 visual review

Replaced the round-2 grid-generated cloudlets with hand-placed groups of unequal
size, spacing and highlight coverage. Removed repeated lavender underside marks.
Quiet rose shoulders and larger shadow clefts at (328–347,27–35),
(469–492,24–31), and (497–514,28–34) interrupt the texture. Only two small
deep shadow accents remain in the main banks. After inspecting the first pass,
added asymmetric cuts and sparse contour fragments to break smooth peach patches.

Compared the actual PNG at 1× against the supplied target and the retained round-2
PNG. The banks no longer read as rows of equally shaded cells. They retain their
positions, warm peach crowns and cool shadows. The sun at (179,31), aureole and
blue horizon fade are unchanged. The target's fine painterly cloudlets are
simplified into fewer pixel masses; some shoulders remain broader and smoother.
Changes are confined to x279–639, y2–48. No excluded scene subjects were added.

Final round-3 verification: rerendered twice and compared full PNG bytes against
the inspected render; all three match SHA-256
`75c29946774c37a649de9d796776f86f065aad563e85e208a28cfc0ab35e9366`.
Pillow verified 640×360, alpha extrema (255,255), and one uniform HUD-strip color.
At camera (0,62), (304,62), and (640,62), fixed screen anchor (0,0) and zero
parallax give full opaque coverage. This is a layer-contract check, not an
integrated scene test. Focal detail remains above y69. Ran `<art> study` for
the source below and `<art> lint`; lint passed: **4 assets, 25 studies**.

## Previous round 2 record

Compared the actual PNG and supplied `glasswater-yard-v1.png` at native 1×.
The supplied image serves as Yard 01; no separately named Yard 01 was supplied.
Inspected the golden hat PNG and directional highlight technique for reference.
The distant clouds retain soft colored edges rather than foreground outlines.

Preserved cues:
- Warm cream sun centered near (179,31), with its existing smooth aureole unchanged.
- Peach illumination over lavender cloud shadows, with the principal banks still
  around x290–380 and x420–550.
- Blue sky fading toward the pale horizon; sky and sun pixels outside the cloud
  revision are unchanged.

Addressed the carried finding at (315–375,13–44) and (438–535,5–44): replaced
broad nested lobes with smaller uneven cloudlets and short staggered tails.
At 1×, peach facets now interrupt the upper contours and lavender gaps separate
lower cloudlets instead of long straight bases. The initial revision had too many
similarly small cells; the second pass varied widths and heights and reduced dark
underside accents. Both banks remain connected and readable. The right-hand bank
uses the same revised drawing function for consistent texture.

Compared with the retained round-1 PNG, the rounded stacks have finer broken
edges and more internal depth. Changed pixels are confined to x279–639, y2–48.
The target still has finer painterly shading; this study simplifies it into discrete
pixel clusters. No tracing, resampling or embedded reference imagery is used.
No hills, water, vegetation, machinery or station geometry is included.

## Verification

Ran the supplied runner with the workspace root:

```text
<art> study docs/art/studies/glasswater-morning-sky/morning-sky.lua
<art> lint
```

After the final visual revision, rerendered twice and compared complete PNG bytes.
All three outputs match SHA-256:
`e86240442583394fb1b8eb335ed4efd3a4531e54354808d2b07b804717a21168`.
Pillow verified dimensions 640×360 and alpha extrema (255,255): 230400 opaque pixels.
At camera (0,62), (304,62), and (640,62), fixed screen anchoring and zero parallax
retain full coverage of (0,0)–(639,359). This checks the layer contract; no scene
assembly or gallery playback was performed. Focal detail ends at y68. The reserved
HUD area y306–359 contains one uniform opaque sky color.

Final lint passed: **4 assets, 25 studies**.
The existing study-local palette registration is retained; shared files are unchanged.
