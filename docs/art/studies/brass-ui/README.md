# Brass UI — card 117, round 3

Original deterministic Pixelaite study: [source](ui.lua), [native strip](ui.png).
Continues the round 2 deliverables; fixes the carried finding about value plates
obscuring half-full liquid. Only the shared meter drawing function changed.

## Review and reference comparison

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

Only `ui.lua`, `ui.png` and this README are deliverables. Reference comparison
scratch images are deliberately outside the study and are not for import.
