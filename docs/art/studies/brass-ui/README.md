# Brass UI — card 117, round 5

Original deterministic Pixelaite study: [source](ui.lua), [native strip](ui.png).
Continues the existing study. Round 5 changes only HP/MP glass and liquid in
response to owner feedback. No concept pixels are copied into a deliverable.

## Round 5 globe review

Compared the approved HUD at 640×360 (ignoring the capture's extra scanline),
Character at 640×360, the golden hat, and the original and revised study at 1×.
Preserved cues: round brass-mounted glass, curved liquid with a bright surface,
and upper-left glass reflections. Fine illustrated caustics become short pixel
arcs and one submerged bubble. Engraved frames and all other UI remain unchanged.

The previous globes had two flat colours divided diagonally. Curved directional
bands now deepen the lower-right liquid, a shallow elliptical meniscus describes
the half state, and broken ivory reflections sit above both empty and full glass.
The locked palette keeps HP copper-red and MP muted purple; it does not match
the reference's saturated crimson/violet or bloom. No palette or library changes.

Checked half HP at (426,77): the surface spans y=112–117, the lower liquid
remains exposed, and `60/120` is unobstructed at y=146. Also checked the full MP
HUD globe at (564,278): curved purple bands and the upper-left ivory reflection
remain distinct at native size, with `80/80` on the separate plate. Enlarged
half-HP inspection confirmed the reflection and meniscus use connected clusters.
Empty / half / full remain distinguishable in both frames.

A pixel comparison against round 4 found 29,446 changed pixels, all within the
eight glass interiors in each frame (radius <29 around their existing centres).
Pixelaite's radius-28 ellipse includes a fractional boundary beyond radius 28.
Panels, selection, disabled row, both scrollbars, brass rims, plates, labels and
layout are pixel-identical. Dimensions and stretch regions below still apply.

Two successive `study` renders produced identical SHA-256:
`79bf5cadf34ea0aba92e80e41c1ebfa45c55f5e356f0aba4803599fcb4abb259`.
Tags and 1000 ms static holds are unchanged; these are not motion clips.
Round 5 commands: `<art> study docs/art/studies/brass-ui/ui.lua` (twice),
then `<art> lint` — PASS, 4 assets and 24 studies.

## Review and reference comparison

### Native comparison inputs

This table presents the approved #114 reference alongside the original study.
The reference column is 640 pixels wide. The study retains its full 1280×360
strip: labelled states on the left, transparent parts on the right, each 640×360.
View at 100% and scroll horizontally; do not fit the strip to a 640-pixel window.
If a Markdown viewer constrains images, open the linked inputs at actual size.

<table>
<tr><th>Approved #114 HUD</th><th>#117 original study — two native frames</th></tr>
<tr>
<td valign="top"><a href="../../../ui/previews/images/hud-tracked.png"><img src="../../../ui/previews/images/hud-tracked.png" width="640" height="361" alt="Approved tracked HUD at native capture size"></a></td>
<td valign="top"><a href="ui.png"><img src="ui.png" width="1280" height="360" alt="Selected row, disabled row, both scrollbar states and six meter states at native size, followed by transparent parts"></a></td>
</tr>
<tr><th>Approved #114 Character at game resolution</th><th>Framing comparison</th></tr>
<tr>
<td valign="top"><a href="../../../ui/previews/images/character.png"><img src="../../../ui/previews/images/character.png" width="640" height="360" alt="Approved Character framing on a 640 by 360 game canvas"></a></td>
<td>Compare double brass rules and fan corners with study panels at (4,34) and (315,34). Selection at (20,117), the disabled row at (20,158), and both scrollbar states at x=282/294 appear together in the left study frame.</td>
</tr>
</table>

Accessible preview inputs: [approved HUD](../../../ui/previews/images/hud-tracked.png),
[approved Character](../../../ui/previews/images/character.png), and [study strip](ui.png).
The HUD capture has an extra bottom scanline; its first 360 rows are the game
canvas. Character is displayed at game resolution. These existing references
remain outside the study deliverables. The stills do not show both scrolling
states; their specification is in the [UI guide](../../../ui/style-guide.md#navigation-and-feedback)
and Skills 03 layout source, and the study demonstrates them simultaneously.

This is a study, not a kind-approved asset. Use `study` and global `lint` below.
The asset-only `preview` command requires `asset.json` and does not apply to
this folder. The table supplies the missing comparison input without adding an
invented asset kind or copying reference artwork into the production pipeline.

Historical round 4 native review: the half-HP state at (426,77) retains its exposed liquid
surface at y=113 and its value plate below the glass at y=142. The disabled
barred square differs from the selected pointer, and the grey full-height thumb
differs from the shorter gold thumb. Brass framing, pointer selection and paired
bottom-edge globes survive the simplification; engraved leaves and bloom become
fan lobes and thin brass rules. No drawing or timing changed from round 3.

The strip contains two 640×360 frames, left to right. Compare frame 1 at 1×
with `docs/ui/previews/images/hud-tracked.png` (ignore its extra bottom scanline)
and `docs/ui/previews/images/character.png` displayed at 640×360. Both were
inspected side by side locally; reference pixels are absent from this deliverable.
Skills 03 HTML supplied panel/row hierarchy only; no HTML was executed.

Preserved cues from #114:
- Brass double rules, clipped corners, fan ornaments and small central diamonds.
  Four filled fan lobes replace the illustration's intricate leaf engraving.
- Gold outline, plum interior and left pointer identify selection at (20,117).
  The disabled row at (20,158) has a grey barred-square mark and no pointer;
  selection does not depend on colour alone. Gold fractional and grey full-height
  scrollbar thumbs are visible simultaneously at x=282 and x=294.
- Round glass meters occupy the bottom corners; engraved feet and clear dark
  value plates survive simplification. Upper-left glints follow the golden hat's
  light direction; outlines and detail are restrained beside the golden gear.

The six upper-right globes show HP then MP, each empty / half / full left to
right. At 1×, checked half HP at (426,77) and half MP at (426,163): their
continuous lower liquid halves are now exposed. HP liquid ends at y=139;
its plate occupies (435,142)–(489,155), with its top rule at y=141.
MP liquid ends at y=225; its plate occupies (435,228)–(489,241).
The HUD HP at (4,278) similarly exposes liquid through y=340, with its
plate at y=343–356. Both frames use this same geometry. The 55×14 opaque
plates retain clear backgrounds for values, including 120/120. The foot's
central diamond is replaced by two side diamonds clear of the text.

Compared with #114, this is a flatter, quieter component study, without concept
scenery, bloom, item art or serif typography. The locked palette uses copper-red
HP and dark-purple MP, rather than the concept's saturated crimson/violet.
Sample bitmap lettering is review scaffolding, not a proposed production font.
Compared with round 2, the plates moved down 26 pixels without changing globe
anchors or the 72×80 footprint. The original round's native critique revisions enlarged
row labels from 7 to 14 pixels, filled the fan lobes and strengthened rim/glass
highlights. Small value samples remain 7 pixels high; coder should use the
provided plate's full 11-pixel safe height with the chosen game font.

## Components and stretch contract

Coordinates below are frame-local, zero-based; add 640 to x for frame 2 in
the exported PNG. Rectangles are x,y,width,height. Frame 2 omits the backing
and all sample lettering. Unpainted pixels have alpha 0; drawn parts are opaque.
Panel interiors are transparent except where other demonstrated components sit.
For a clean empty panel, call `panel` on a fresh cel; do not crop the entire
demonstration panel with its contents and use that as an empty nine-slice.

| Component | Rectangle | Stretch / content contract |
|---|---|---|
| Left panel | 4,34,302,222 | Keep 20×20 corners fixed; repeat straight rules between corners. Minimum 40×40. Content inset 20. Centre transparent. |
| Right panel | 315,34,321,222 | Same construction and insets. |
| Normal row | 20,76,254,36 | 16-pixel left cap, 3-pixel right cap; repeat middle horizontally. Text begins x+20, y+11. |
| Selected row | 20,117,254,36 | Same; keep pointer and left rule fixed. |
| Disabled row | 20,158,254,36 | Same; preserve barred-square marker. |
| Scrolling track | 282,76,7,118 | Track centre repeats vertically; 1-pixel end caps. Gold thumb: 283,96,5,36. |
| Fitting track | 294,76,7,118 | Grey thumb: 295,77,5,116; fills usable track. |
| Thumb parts | as above | Preserve 1-pixel caps and central 3-line grip; repeat solid vertical body. Gold thumb height is visible/total × usable track, clamped to at least 12. Position in remaining track follows scroll fraction. |
| HP globes | 330/426/522,77,72,80 | Fixed size; no stretching. Empty/half/full. |
| MP globes | 330/426/522,163,72,80 | Fixed size; no stretching. Empty/half/full. |
| HUD HP / MP | 4/564,278,72,80 | Bottom-edge placement demonstration. |
| Value plate | globe x+9,y+65,55,14 | Safe text rectangle x+12,y+67,49,11; top rule at y+64. Draw labels last. Plate stays below liquid ending at y+62. |
| HUD strip | 82,325,476,29 | Dedicated shallow frame; preserve 20-pixel side caps, repeat horizontal centre. No vertical stretching. |
| Action cells | 216+35n,290,29,28; n=0..5 | Fixed size; index 2 selected. Placeholder interiors, not skill icons. |

The Lua drawing functions are the reusable source of geometry. Layers separate
backing, glass/liquid, brass/controls and sample labels. Extract frame-only rims
from `brass-and-controls`; draw liquid on `glass-and-liquid` beneath them. Clip
liquid to the 26-pixel circle around (x+36,y+36); preserve the dark glass surround.
For intermediate values, compute the chord at the fill height rather than
reusing the half-state surface length. The three demonstrated states are exact.
No library files were changed; `arcane.materials.rivet` supplies corner highlights.

## Timing and checks

These are static states, not animation. Tags `native-comparison` (frame 1) and
`transparent-parts` (frame 2) each hold for 1000 ms, so the offline gallery can
show them independently. No host travel, contacts or overlays apply.

Commands run using the supplied `<art>` runner:
- `<art> study docs/art/studies/brass-ui/ui.lua` — rendered and visually revised.
- `<art> lint` — passed: 4 assets, 24 studies.
- SHA-256 before/after an additional study render — identical:
  `2bc8dfc1e4ce92186809c21ad1480dc8ea5acb5e93b70a72008c28ef4b843316`.

Round 4 repeated `study` and global `lint`: PASS (4 assets, 24 studies).
The regenerated PNG retains the exact hash above. Both relative reference
image paths resolve locally. The native comparison was inspected as a scratch
sheet with the 640×360 study beside each reference; no browser was opened.

Only `ui.lua`, `ui.png` and this README are deliverables. Reference comparison
scratch images are deliberately outside the study and are not for import.
