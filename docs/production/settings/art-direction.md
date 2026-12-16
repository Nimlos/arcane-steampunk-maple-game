# Settings 01 · Art direction review 1

Direction approved for planning under [#115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115), following the Creative Director’s *Settings 01 production proof · Draft 1*. Based on [the approved browser study](../../ui/previews/settings-01.html) at c0e0f32, [UI guide](../../ui/style-guide.md), [behaviour](../../ui/behaviour.md#settings) and [art lock](../../art/style-guide.md). Open [the offline comparison](review.html). The type specimens are browser captures for review only.

## Owner decision · 16 December 2026

The owner approved all five recommendations from Art Director review 1 in this session.

1. Use Liberation Serif Bold for the Ebitengine proof. Retain Noto Serif Bold as the comparison candidate pending handheld testing.
2. Use the [approved UI palette v1](palette-v1.html), column B, for the Settings proof.
3. Preserve delicate rounded brass framing, fine highlights and restrained engraving.
4. Plan an original illustrated pixel-art environment with animated travellers and independent skill and warning layers. Evaluate the existing runtime actor before commissioning new work.
5. Obtain owner visual sign-off on the playable Interface screen before extending production to the other Settings categories or menus.

UX and Technical Direction can proceed with planning. The Creative Director and Producer will bring the consolidated plan back for review. Issue filing, factory release, art-lock edits and acceptance of the playable screen remain separate decisions.

## The first glance

The brightest persistent line surrounds the setting under your thumb. Follow its gold track across to **You**. Two repetitions of exactly the same gesture let you judge the mint and lilac effects against it. At zero the three travellers still stand on the same ground. The scarlet landing zone still tells you where to move. The word **Edited** and the two newly available buttons tell you the changes are reversible. This sequence is the standard for the first playable frame.

[Prototype #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119) at 9c3f9de was outside origin/main at review. Check again before integration. Retain the draft model and useful tests. Its Gameplay placement, compact debug text, wide centre, unused space, Preview row, separate meters and textual danger report lose the direct comparison. Rebuild the presentation around Interface. Leave #76, the HUD trial and other screens alone.

## Native layout contract

Coordinates are top-left in 640 × 360 logical pixels. Text y values are optical centres. Maintain 5 px gutters and the larger right pane even with shorter strings. The browser’s outer page, help and reset controls are outside the game.

| Region | Placement and hierarchy |
|---|---|
| Navigation | y 0–30. Small cut-corner brass shoulder plates flank eight tabs in guide order. Centre text at x 83, 167, 241, 300, 357, 432, 511, 573 and y 12. Seven quiet vertical separators. Settings gets gold type and a 54 × 1 underline from (546,23) with one centred four-point glint. |
| Cabinet | Ink backing y 31–317. Panels start at (4,34), (138,34), (357,34), widths 129, 214, 279, height 280. Rounded outer radius 11, inset 3, inner radius 9. Four tiny stars per panel at x inset 9 and y 44/304. |
| Categories | Centre Settings at (68,58). Rule from (18,76), length 101. Six 107 × 29 buttons from (15,87), pitch 35. Display, Audio, Controls, Gameplay, Interface, Accessibility. Keep the chosen category visible while adjusting a row. |
| Settings | Heading at (154,57), Applied or Edited right aligned at (336,57). Rule from (153,76), length 182. Five 175 × 39 cards at x 150, y 86 + 43k. Label at x 158, y +11. Value line y +27. Keep focus and offset per category. |
| Scroll | Track (331,86), 7 × 211. Interface shows five of six, with Chat below Minimap and Quest tracker. Thumb span 211 × 5/6 before end insets, moving by 211/6. Preserve three grip marks. Full muted thumb for lists that fit. |
| Preview | Heading at (372,57), Pause/Play/Still at (552,46), 65 × 21. Window (371,80), 246 × 122, radius 5. No rule through the image. Centre “Enemy warnings stay visible” at (494,221) and “Your sliders only affect player skills.” at (494,241). |
| Actions | Undo changes at (372,264), 111 × 30. Apply changes at (492,264), 125 × 30. Keep both positions stable. |
| Footer | Fine continuous brass surround near (4,322), roughly 632 × 34, curled ends. Inset ink (10,326), 620 × 28. Five prompt groups from x 18 on 121 px pitch, centres y 340. Category, Adjust, Defaults, Apply, Undo. Show live device prompts. UX owns bindings, exit and pause access. |

The full study has 4/4/5/4/6/5 rows respectively. Reuse slider, cycling choice and toggle treatments for the other categories after first-screen review. Resolution, mappings, text size and other examples remain fixtures pending system work.

## Type decision

Recommend **Liberation Serif Bold** for the first engine proof. Its compact capitals and bracketed serifs keep the rhythm of the approved fallback rendering. **Noto Serif Bold** gives small labels heavier strokes and clearer large counters, but Skills nearly meets the separator and Professions needs more space. If handheld thin strokes fail, compare Noto with redistributed tab widths before reducing size. The study requests Georgia bold with generic serif fallback. The reference capture uses local fallback. No Georgia file, system lookup or debug font belongs in delivery.

| Bold role | Native px |
|---|---|
| Settings / pane titles | 17 / 16 |
| Tabs, categories, warning sentence | 13 |
| Supporting sentence, footer, action buttons | 12 |
| Row labels | 11.5 trial, compare 12 in engine |
| Percent, choices, status, lane badges, Pause | 11 |
| Choice chevrons / warning mark | 15 equivalent, use drawn symbols |

Chromium advance widths in px at fixed sizes, rounded. The gold tick under each specimen marks the 159 px label budget after 8 px side insets.

| String | Study fallback | Liberation | Noto |
|---|---:|---:|---:|
| Other players’ effects | 106 | 109 | 128 |
| Other players’ skill effect intensity | 170 | 175 | 207 |
| Accessibility | 69 | 71 | 84 |
| Enemy warnings stay visible | 158 | 161 | 187 |

The stress label intentionally exceeds the budget. Prefer an approved shorter translation, e.g. “Other players’ effects” in English. For unavoidable length, test a taller wrapped card and recompute visible rows and thumb with UX. Preserve the value line. Never horizontally compress, clip, or silently drop qualifiers. Keep percent signs aligned at x 318 with a fixed numeric box. Check Élodie, Søren, Åsa, Łukasz, curly apostrophes, zero, 100%, × and missing glyphs. Render measured runs with Ebitengine text/v2, match optical centres using face metrics and verify ink bounds at 1×. Keep text live and localisable. Test language-specific fallback separately.

Specimens explicitly load LiberationSerif-Bold.ttf (fonts-liberation 2.1.5-3build1) and NotoSerif-Bold.ttf (fonts-noto-core 20201225-2build1). Both installed package copyright files identify SIL OFL 1.1. No font files included here. For production pin the exact selected binary and ship its copyright and license in the package. Verify the selected distribution before embedding.

## Surface and state recipes

### UI palette v1 · Owner approved 16 December 2026

The owner accepted column B of the [offline palette comparison](palette-v1.html) in this session. Use these 16 colour targets for Settings interface surfaces, lettering, player identifiers and preview warnings. Keep environment and actor art on the world palette. The table takes precedence over study samples below. Other study colours remain reference samples.

| Role | Approved sRGB |
|---|---|
| Enamel top | `#2C1E40` |
| Enamel middle | `#171530` |
| Enamel foot | `#0E0E24` |
| Recess | `#101029` |
| Brass shadow | `#835739` |
| Brass edge | `#F1AE4E` |
| Focus fill | `#49304B` |
| Focus and You | `#FFDA87` |
| Ivory | `#FFF1D2` |
| Supporting copy | `#CCBEDF` |
| Party and Applied | `#84E7D0` |
| Others | `#DFAFFF` |
| Warning ground | `#A01935` |
| Warning rim | `#FFCB81` |
| Warning badge | `#9B192A` |
| Warning symbol | `#FFF3B7` |

The reviewed HTML matches the copy in `settings-01-palette-v1.zip` byte for byte. Its SHA-256 is `2d8393ac36acec8c21fc716082fb5a1730af66584d1b8400f16bc473bfb1f146`.

### Rendering notes

* **Ground and enamel.** Nearly black violet #09091C in the gaps. A quiet vertical wash from #2C1E40 at y 35 through #171530 at 55% to #0E0E24 at y 312. Recessed fields #101029. The slight warmth above the headings gives depth. Avoid visible texture behind letters.
* **Brass.** Fine outer light #F1AE4E and inset shadow #835739. Upper-left catches, darker lower-right returns. Small solid highlights, quiet brown hairlines #986239 and one centred 7 px diamond per rule. Keep glints stationary. Reserve curled engraving for the footer and shoulder fittings. No extra gears or animated border.
* **Text.** Warm ivory #FFF1D2, lavender #CCBEDF for supporting copy, gold #FFDA87 for headings and focus, mint #84E7D0 for applied status and selectable values. Quiet disabled lettering #A595B2 with a muted #494159 edge. Confirm contrast at native size.
* **Selection.** Resting category #17152E with bronze edge. Retained category #56314A with warm keyline. Active row #49304B with crisp gold outline and gold name/value. Inactive rows use #51405C edges. Propose a short inset focus stroke only on the active control if category, focus and primary action compete. Compare with the original first. Keep label positions fixed through press and release.
* **Adjustment.** Track (159,y+25), 115 × 4 in #65546A. Fill from left to rounded 115 × value/100. Ivory #FFF1C4 thumb with amber #D68F42 edge, 6 × 12 centred at x 159 plus fill, y+27. Retain thumb at 0 and 100. Pair gold, mint and lilac #DFAFFF with explicit names and percentages. Choices use paired gold chevrons near x 162/313 and mint value centred at 237. On/Off stays explicit.
* **Draft.** Applied in mint, both actions visibly inactive. Any difference shows Edited in gold, Undo with bronze edge, Apply with plum fill and bright edge. Returning to saved values clears Edited. Suppress unavailable footer actions or mute consistently. Pause becomes Play on freeze. Still is disabled when either reduction forces a static pose. Keep focus distinct from primary action styling.

**Implementation scope.** Technical Direction should identify which targets can be rendered with existing support and which require new palette entries. Route any art-lock changes through the owner’s separate art-direction workflow. Check the translucent warning fill, opaque rim and badge over actual artwork at zero and full intensity. Verify disabled text and focus at handheld size.

## Production inventory

Proposed destinations below are for planning. Keep editable deterministic source, transparent native renders, slice rectangles, safe insets, anchors, tags, timing and provenance together. Technical Director to confirm packaging and lint coverage. Never ship the study canvas, cropped HUD, browser fonts or raw study sheets.

| Part | Disposition and output | Acceptance at 1× |
|---|---|---|
| Typography | New licensed font package in internal/uiparts/fonts/ plus measured styles. | Stable baselines, clear accents and digits. Font fallback cannot change the active row geometry. |
| Panel and rule | Adapt [shared frame](../../../internal/uiparts/uiparts.go) tiling. Prototype a compact Settings variant in internal/uiparts/settings/ with fixed corners, tiled 1 px rules and transparent centre over a cached native wash. | Current 20 px fan corners and 5 px bands feel heavier than the study. Match the rounded twin line and tiny light points. Check all three widths and the narrow gutters. |
| Navigation, ornament and prompts | New trim sheet in the same package. Mirrored shoulder mounts about 26 × 17, four-point 11–12 px stars, 7 px diamond, separators, directional marks, footer end caps and repeatable middle. | Draw symbols independently of font fallback. Keep button legends dynamic. Preserve upper-left light when drawing the opposite cap. Never stretch a curl. |
| Controls | New native drawing primitives or sliced skins for buttons, row cards, focus, slider grip, sockets, badges and preview rim. Reuse shared track and gold/grey thumbs including grips. | The existing 36 px study row cannot stretch vertically and the 18 px menu row lacks a value line. Test 39 px cards, disabled, retained, focused, edited and both slider stops. |
| Preview environment | New original deterministic 246 × 122 opaque plate in internal/uiparts/settings/preview/. Use a dedicated pixel-art source with a static camera. | Blue-violet distance, hanging moss and a suspended rocky shelf high between lanes, thin reeds at left, sloped rock at right, narrow grassy footing. Reduce contrast behind figures. Match the study’s violet veil (#100B28 at about 66%) by eye on the new plate. No HUD, captions, seams or motion baked in. |
| Actor | Evaluate the existing [runtime atlas](../../../internal/travellerframes/atlas.json) and Idle/PalmWave timing for three instances. Require production clearance. If unavailable, author one matching original actor set for the preview. | 64 × 64 transparent, foot pivot (32,56). Keep upright readable profile, bright collar, swept cape, forward palm and planted boots. Same pose and scale in every lane. No player tint on skin. |
| Player effects | New transparent palm arc and sparks, plus a shared tintable orbit mask, under preview/. Align to PalmWave poses 1–14, 128 × 96 at actor origin minus (24,16). | Two bright curved fronts, small dispersing tips, fine ellipse with eight glints. Compare the original wave silhouette. Preserve the stroke at 70% and the faint trace at 30%. Clip without leaking into adjacent labels. |
| Danger | New independent transparent ground mask, rim, five chevrons and raised badge in preview/. | Stable deep crimson #A01935 translucent centre, pale amber #FFCB81 rim, ivory #FFF6BB marks, dark red badge. Readable by shape alone. Hold brightness through the full loop. |

### Scene assembly

1. Clip the plate and effects to the rounded window. Local actor origins (1,50), (82,50), (163,50) give global foot anchors (404,186), (485,186), (566,186). Keep detail away from boots and the warning edge.
2. Use one shared phase for three actors. Study loop 1.8 s, action then idle. Compare the runtime 750 ms PalmWave against the study's 48 ms pose steps. Keep the 350 ms extended pose for paired stills. Freeze movement and flashes together for the first reduced preview. UX and Technical Direction should verify both reductions independently.
3. Scale only the corresponding player effect group. Orbit centres (411,161), (492,161), (573,161), radii about 15–26 px with 5 px extra height. Gold You, mint Party, lilac Others. Keep the 58 × 18 nameplates centred at those x coordinates and y 96 fully opaque. Limit glow to the skill. No whole-pane fade.
4. Draw the warning above every player layer with opacity restored. Centre ellipse at (502,189), radii 49 × 9. Place five upward chevrons across x 470–534 at y 191. Raise a 16 × 19 exclamation badge from (494,163). Keep the lower rim inside the window. Zero removes the orbit, sparks and palm light only. Test all three at full strength against the same warning.

## Review sequence

* First compare one playable Interface frame to the original at 640 × 360, 1280 × 720 and 1920 × 1080. Scale the complete native result by whole numbers with nearest sampling. Keep the reference at matching phase and focus. Capture default 100/70/30, one edit, all zero before Apply, paused, reduced motion and reduced flashing. Include all-full and single-lane isolation. At matched time the warning layer itself must be identical. Check the composited outline by eye over changing scenery and effects.
* Apply 90, edit to 80, Undo to 90. Confirm category Defaults leaves other drafts intact. Scroll to Chat and back. Check clean and dirty states, no-colour differentiation and paused stillness across multiple frames. Verify that focus, warning location and draft state can each be identified without reading instructions.
* UX owns controls, adjustment increments, draft exit and focus return. Technical Direction owns font rasterisation, timing, clipping, packaging and any measured alternative. Producer records missing inputs and separate functional, visual and physical handheld findings. Require a playable Mac build and short controller recording for the owner review. Browser captures alone cannot establish any of these results.
* Verify the approved palette and visual direction in engine. Review the first assembled screen before expanding to all six categories. Keep platform settings, persistence and combat tuning separate. Expansion to #120–127 requires owner approval.
