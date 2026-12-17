# Settings 01 · Proposed issue bodies

[Plan and blocker table](production-plan.md) · [Verification matrix](review-checklist.md)

Offline drafts under #115. Headings give proposed titles after the local ID. Apply each Requires line as actual issue links only after authorisation. Include the following Design paragraph in every body once the packet is accessible.

> Follow #114 Settings 01 in docs/ui/previews/settings-01.html and docs/production/settings/production-plan.md, technical-review-1.md, art-direction.md and ux-review-1.md. Preserve the approved inputs and the scope of #119. Supply a reproducible check or named native capture for each criterion. No art-lock edits, live settings services, shared combat changes, HUD trial changes or other screen redesign.

All artist drafts also include this requirement.

> Deliver one original deterministic asset with editable Pixelaite source, regenerated PNG and README under docs/art/studies/settings-01-<asset>/ using the basename below. Document rights, palette, native bounds, frame rectangles, pivots, timing, safe insets and hashes as applicable. Verify regeneration, permitted source colours, transparency and the stated 1× comparison. Keep reference images out of runtime. No code integration or shared README edits.

S06–S10 share one registered native reference to preserve their spatial relationship. Use the [implementation handoff](implementation-handoff.md) for staging evidence. Require registration before filing. F01 remains conditional. The separate issues for assembly use code to render a live menu with moving layers. This proof has no hunting-ground compositor assignment.

## S01 · Settings — Restore the applied draft baseline

**implementer:coder** · Requires no issue · Use the [portable #119 vectors](implementation-handoff.md).

Port the useful #119 model and fixture cases into an isolated Settings package on main. Keep the existing menu dispatch untouched.

- [ ] Start on Interface with Your effects 100, Party 70, Others 30, Minimap, Quest tracker and Chat. Supply five other fixture categories in study order with stable IDs and both reductions.
- [ ] Compare the entire draft with the latest successful Apply. Test 100 → 90 → Apply → 80 → Undo → 90, disabled second Undo and manually returning to Applied.
- [ ] Verify category Defaults preserves other edits, Apply failure preserves the baseline and session reopening retains applied values. Keep manual pause independent.

Exclude input binding, rendering, disk persistence and a second #119 job.

## S02 · Settings — Protect edits across controller navigation

**implementer:coder** · Requires S01.

Build a pure action reducer and device profiles for the two focus levels. Expose read-only state for prompts and pending destinations.

- [ ] Replay every input path in Technical 1, including five-point steps, repeat at tick 21 then every six ticks, endpoint clamps, fresh toggles, choices, remembered row and offset, empty and unavailable states.
- [ ] Test B retreat, A entry or Apply, X Undo, Y category Defaults, ZR manual pause, L/R tab requests and close. Check keyboard equivalents, prompt parity, dominant-axis lock and neutral release.
- [ ] Confirm edited Defaults and multi-category Undo with Cancel first. Test dirty Back, tab and close, Keep editing first, Discard, Apply failure and retry. Block simultaneous inputs, held actions and disconnect leakage.
- [ ] Verify either reduction forces Still and removing both restores manual preference in either order.

Exclude device polling, final Nintendo glyph certification and edits to shared menu files.

## S03 · Settings — Package Liberation Serif Bold and native metrics

**implementer:coder** · Requires no issue · Include all four indirect requirements in the dependency decision.

Embed the Technical 1 font in internal/uiparts/fonts with reproducible run measurement and rendering samples.

**Dependency decision** — Liberation Serif Bold from fonts-liberation 1:2.1.5-3build1, OFL 1.1. Use existing Ebitengine v2.10.6 text/v2. The offline probe resolved go-text/typesetting v0.3.5, srwiley/rasterx v0.0.0-20220730225603-2ab79fcdd4ef, x/image v0.45.0 and x/text v0.41.0. See [verified inputs](implementation-handoff.md). Return any additional dependency for review.

- [ ] Match the recorded SHA-256, include full licence and copyright in distribution, pin module sums and verify offline rendering without host fonts.
- [ ] Compare 12 and 11.5 px at one baseline with actual ink bounds, accents, descenders, percentages, missing glyph reporting, all tabs and ZR keycap fit.
- [ ] Verify the standard label fits 159 px and the stress label requests wrapping. Expose measured advances, ascent, descent and line height to pure layout tests.

Exclude automatic Noto substitution, unapproved fallback fonts and menu dispatch.

## S04 · Settings — Generate and validate the approved UI roles

**implementer:coder** · Requires no issue · Hold for separate art-lock workflow.

Generate one Go table in internal/uiparts/settings from the Settings 01 UI palette B table in docs/art/style-guide.md. Provide reusable validation for internal sheets beyond existing asset lint.

- [ ] Compare every one of B’s 16 named sRGB roles byte for byte with the approved table. Regeneration produces no diff.
- [ ] Reject unknown solids, swapped roles and UI colours in world inputs. Exercise valid transparency, documented masks, alpha and derived blends separately.
- [ ] Supply repeatable source-hash, frame-bounds and palette checks for consuming packages.

Exclude editing the lock, runtime HTML parsing and global palette replacement.

## S05 · Settings — Compare a world-palette traveller mapping

**implementer:coder** · Requires no issue.

Build an isolated proof mapping for the cleared runtime atlas. Keep the shared texture source and combat timing intact.

- [ ] Verify the audited hash and inventory 24 Idle and 16 PalmWave poses. Report the 16 out-of-palette colours and explicit mapping for each.
- [ ] Pair original and mapped poses at 1× including atlas 146. Test unchanged alpha, silhouette, 64 × 64 bounds, (32,56) pivot and world-only output.
- [ ] Show the collar, profile, palm, cape and boots against a subdued field. Supply reproducible comparisons and report any lost detail.

Exclude adopting a lossy mapping, skin tint, editing the shared atlas and commissioning replacement art.

## S06 · Settings art — Paint the suspended shelf preview plate

**implementer:artist** · Requires no issue · Asset and basename plate.

Visual target: settings-01-interface-v1

Paint the world-palette environment behind all lanes.

- [ ] Deliver one opaque 246 × 122 image at local origin (0,0), blue-violet depth, moss and high suspended shelf, reeds left, rock right and grassy footing.
- [ ] At 1× keep local feet (33,106), (114,106), (195,106) grounded and the ellipse at (131,109) with radii 49/9 clear of busy detail.

Exclude actors, player light, warnings, text, baked HUD and camera motion.

## S07 · Settings art — Draw the palm wave and attached sparks

**implementer:artist** · Requires no issue · Asset and basename wave.

Visual target: settings-01-interface-v1

Draw one tintable attack gesture aligned with the approved existing pose contract.

- [ ] Supply 14 transparent 128 × 96 frames indexed 0–13, offset (−24,−16) from actor origin at 48 ms per frame.
- [ ] Check the two curved fronts and dispersing tips at index 7, full power, 70% and 30% at 1×. Mark safe bounds near adjacent actors and labels.

Exclude the independent orbit, actors and danger.

## S08 · Settings art — Draw the orbit and eight glints

**implementer:artist** · Requires no issue · Asset and basename orbit.

Visual target: settings-01-interface-v1

Supply a reusable transparent tint mask for the orbit. Use 64 × 72 frames centred at (32,36). Pack twelve frames left to right in a 768 × 72 strip.

- [ ] Supply masks for integer horizontal radii 15–26, vertical radius five greater, with eight glints and a 600 ms growth guide.
- [ ] Inspect both extremes at 1× with approved gold, mint and lilac role tints. Verify transparent padding and no clipped glints.

Exclude baked lane colours, wave frames and runtime animation.

## S09 · Settings art — Draw the independent landing warning

**implementer:artist** · Requires no issue · Asset and basename warning.

Visual target: settings-01-interface-v1

Deliver one registered danger graphic in a transparent 246 × 122 local canvas for direct overlay.

- [ ] Centre the ground at (131,109), radii 49/9, with approved crimson at initial alpha 186/255, opaque rim and five upward chevrons at local y 111.
- [ ] Place the raised 16 × 19 badge at (123,83) with the approved symbol role. Inspect the complete lower rim, marks and exclamation at 1× and in greyscale.

Exclude pulses, skill effects, people and background pixels.

## S10 · Settings art — Draw compact brass cabinet fittings

**implementer:artist** · Requires no issue · Asset and basename trim.

Visual target: settings-01-interface-v1

Supply one native trim atlas for the cabinet skin. Use a transparent 256 × 128 sheet with top-left slice origins. Reserve y 0–31 for the four fixed corners and tileable rules, 32–63 for stars, diamonds, separators and keycap edges, 64–95 for the paired shoulder mounts and 96–127 for the footer ends and repeating centre. Record exact non-overlapping slice rectangles for the S11 packer.

- [ ] Show fixed 11 px outer and 9 px inner corners with 3 px inset, 1 px rules, 7 px diamonds, small stationary stars, shoulder mounts, separators, keycap edges and separately lit footer curls.
- [ ] Provide transparent interiors, tile boundaries and safe insets. At 1× demonstrate joins at 129/214/279 widths and correct upper-left highlights at both ends.

Exclude text, stretched curls, global brass replacement and UI code.

## S11 · Settings — Render compact cabinet and control states

**implementer:coder** · Requires S04, S10.

Regenerate the approved trim into internal/uiparts/settings. Build native pieces for washed panels, rules, navigation, prompts, footer, controls and dialogs.

- [ ] Test slice hashes, corners, tiled seams, minimum sizes and original Track/Thumb grips. Preserve shading, 5 px gutters and clear text insets.
- [ ] Render retained, focused, disabled, edited and applied states for category, card, action, toggle, choice and modal. Keep exactly one active outline.
- [ ] Verify the 115 × 4 track and 6 × 12 grip at 0/5/70/100. Compare original, separator, end ticks and both, including greyscale. Document edge contrast and an optional continuous edge if needed.

Exclude changing shared geometry, adopting trial variants or implementing navigation.

## S12 · Settings — Lay out measured cards and live prompts

**implementer:coder** · Requires S02, S03, S11 · UI integration owner.

Build the scoped layout in internal/menu with a metrics interface, positioned runs, clip rectangles and matching hit targets. Keep the route inactive until #119.

- [ ] Match Technical 1 coordinates for the three panes, five cards, heading/status, eight tabs, 65 × 21 playback control and five fixed footer groups. Test both profiles, inactive slots and hidden ZR under Still.
- [ ] Verify 211 px clip, 254 px content, 43 px maximum offset, 5/6 thumb and Chat after five Downs. Recompute taller wrapped cards and thumb travel, preserve values and focus through resize. Match wheel, click and drag bounds.
- [ ] Show clean, edited elsewhere, Accessibility with and without diamond, long label, unavailable, empty and every dialog state with restored focus.

Exclude global layout migration and edits to other screens.

## S13 · Settings — Composite the synchronised combat preview

**implementer:coder** · Requires S04–S09 · Hold for Art clearance of the selected actor and scene inputs.

Regenerate approved runtime inputs in internal/uiparts/settings/preview. Render read-only phase, handles and intensities within the native window.

- [ ] Check source hashes, frames, pivots, palette, alpha, foot positions and corner sentinels. Share resources and preserve the original actor timing outside Settings.
- [ ] Run the Technical 1 clock tests and paired idle transition. At tick 21 show 146/7 and freeze every moving layer for Pause or either reduction. Redraw intensity changes while held.
- [ ] Check one lane at a time, zero and full, opaque labels, warning-only pixel equality, composite overlap and no bleed. Provide the brightest crossing render.

Exclude simulation updates, wall-clock dependence and full-screen processing.

## S14 · Settings QA — Make the proof comparisons repeatable

**implementer:coder** · Requires S12, S13.

Provide an isolated test driver using production package interfaces and recorded inputs. Make the same cases reusable by #119 against the integrated game.

- [ ] Replay the functional and capture sets in review-checklist.md. Key outputs by revision, state, phase, scale and device profile. Repeated identical runs agree.
- [ ] Demonstrate failed checks for wrong Undo, changed warning layer, clipped grip and held-input leakage. Distinguish expected translucent background changes.
- [ ] Provide repeatable performance sampling steps, missing-metric reporting and commands for the existing menu and gameplay regression scenarios.

Exclude accepting mock frames as integrated proof, physical review and changing shared dispatch.

## Existing #119 · UI — Prove Settings and player effect intensity

**Retain implementer:coder and existing job** · Proposed additional blocker S14 · Integration lead. This is a proposed addendum for later coordination. Keep all existing criteria and the human stop.

Connect the reviewed components behind Settings dispatch in the real eight-tab menu. Reconcile 9c3f9de against current main, preserve relevant tests and replace temporary bars and stale behaviour. Keep Gate and one final integer scale pass.

- [ ] Exercise the complete real-device input path, read-only rendering, shared texture access in box mode, cross-category recovery and unchanged gameplay boundaries. Run S14 cases against the game and update the existing menu scenarios.
- [ ] Supply revision-matched evidence from review-checklist.md for QA, including the corrected Undo trace, palette and contrast variants, actual scene extremes, timing and performance report.
- [ ] Preserve the existing handheld review requirement. Producer records the owner’s session on #119 when authorised. Keep expansion on hold pending explicit owner direction.

Exclude closing on automated evidence alone, other category production and wider menu rollout.

## F01 · Settings art — Replace the traveller only if mapping fails

**implementer:artist** · Requires S05 and explicit owner choice · Asset and basename traveller.

Visual target: settings-01-traveller-v1

Conditional reserve. Draw one world-palette actor set for use in all lanes if the mapped actor loses required detail.

- [ ] Provide 24 Idle and 16 PalmWave transparent frames at 64 × 64, pivot (32,56), retaining the same timing and pose correspondence including gesture 7.
- [ ] Show grounded feet, bright collar, swept cape, clear palm and profile at 1× with wave alignment and no skin tint. Supply mapping to the proof indices.

Exclude replacement of shared combat art or three separately tinted characters.
