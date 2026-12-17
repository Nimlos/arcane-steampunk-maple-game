# Settings 01 · Technical Director handoff

16 December 2026 · [Epic #115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115) · Planning only

Read [Creative Director Draft 1](brief.md), [Art Direction 1](art-direction.md), [approved palette B](palette-v1.html), [UX review 1](ux-review-1.md) and [the visual comparison](review.html). The creative and UX documents here preserve the originals, including UX commit ff4cff4. This note resolves their outstanding cross-references. The owner endorsed all six UX recommendations for planning and approved the 16 roles in palette B. The edited-category diamond remains a comparison trial. No further visual decision blocks technical planning.

## What the proof must preserve

Start in Interface on Your effects at 100/70/30. Follow the [approved study](../../ui/previews/settings-01.html) for composition and UX review 1 for controller behaviour. Use 129/214/279 px panes, five 39 px cards and a 246 × 122 illustrated window at 640 × 360. Use the other categories as fixtures to test navigation and draft recovery. Full category production follows the owner's Interface review.

| Area | Reconciled direction |
|---|---|
| Focus | Reserve the only bright gold focus outline for the active row, category or dialog choice. Use a quieter keyline and plum fill for retained selection. A remembered row keeps its position when focus leaves. Enabled Apply can use a bright label and brass edge without the focus outline. |
| Footer | Keep five fixed groups. Rows show B Category, arrows Adjust, Y Defaults, A Apply and X Undo. Categories show B Back and A Select in the first two positions. Mute duplicate or unavailable actions in place. Keep ZR beside Pause or Play in the preview header. Check fit with measured glyphs before changing the 65 × 21 button. Hide the active ZR cue under Still. |
| Edited state | Keep Edited visible whenever any category differs from the baseline. Compare the original with a stationary diamond on edited categories only. Existing rule diamonds are decorative. Check Accessibility for crowding, and keep the edit mark distinct from the focus outline. Compare a clean category while another has edits. |
| Type | Compare Liberation Serif Bold at 12 and 11.5 px on the same row. Keep 11 px values and 12 px prompts. Five rows is the standard English case. For longer translations wrap the label, preserve the value line and compute scroll range and thumb from actual content height. |
| Preview | Hold the extended 350 ms pose when paused or under either reduction. Restore the manual pause preference after both reductions clear. Continue showing intensity changes. Compare the same phase at zero and full, with independent labels, actors, warning rim, chevrons and badge. Use original production inputs only. |
| Dialogs | Use the same enamel and brass framing. Block underlying interaction, prefer cancellation on Defaults and multi-category Undo, and focus Keep editing on dirty exit. B returns to the initiating control. Keep the requested destination until Apply succeeds or Discard is explicit. |

## Prototype corrections to account for

At 9c3f9de, [#119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119) stores the pre-Apply state and can roll back a committed value. After applying 90 and editing to 80, X must restore **90**. A second X must be unavailable. Apply and Undo span the draft. Y resets only the current category and leaves playback preference intact. Move intensity controls from Gameplay to Interface, use five-point steps, and test held input across transitions. Recheck integration status before implementation.

## Contrast checks for the matched comparison

UX proposes 4.5:1 for text and 3:1 for essential edges. The following ratios use linearised sRGB relative luminance of opaque swatches, before rasterisation. They identify places to inspect in the engine.

| Pair | Ratio | Technical review |
|---|---:|---|
| Gold on plum focus | 8.65:1 | Preserve the gold label and focus edge. |
| Study thumb amber #D68F42 on gold #FFDA87 | 1.99:1 | Compare a one-pixel recess-colour separator where the grip crosses the fill. #101029 against gold is 13.85:1. Keep the light grip visible against the dark track. |
| Study track #65546A on focused plum | 1.68:1 | Compare a thin brass edge or end ticks in #F1AE4E against plum at 6.03:1. Check both stops and 5%. |
| Warning rim against opaque crimson | 5.26:1 | Recheck against the actual translucent composite over the scene at both extremes. |

These are trials within the approved palette. Show the original and each alternative at matched size before adopting a change.

## Return to the owner

Present the rendering approach, reusable parts, missing assets, any deviations with comparisons, and technical risks for the Producer. Keep planning separate from commissioning. For the later playable review, include native, 720p and 1080p comparisons, a Mac build and controller recording. Record functional, visual and physical handheld findings separately. Confirm handheld reviewer and recorder with the Producer. Preserve #76 and the HUD trial. No issue edits, art-lock changes or factory release.
