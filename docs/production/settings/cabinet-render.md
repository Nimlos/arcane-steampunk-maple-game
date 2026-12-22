# Settings 01 · Compact cabinet renderer (#202)

Run `make pump` and press **7** for the cabinet proof.

`internal/uiparts/settings` embeds a byte copy of the approved #201 trim
(`trim.png`, SHA-256 `daa9aea2…aaba7`, checked against `approved-art.sha256`) and
exposes its 24 slices, frame, rule, keycap, footer, shoulder and choice pieces,
the control looks and a CPU `Scene` used by the tests. It never imports
Ebitengine; #119 draws the same `Piece` rectangles on the GPU.

Review sheets (native pixels, regenerate with
`SETTINGS_SHEETS=<dir> go test ./internal/uiparts/settings -run TestWriteReviewSheets`):
[slider-edges.png](review/cabinet/slider-edges.png) and
[control-states.png](review/cabinet/control-states.png).

## Control states

Kinds: category, card, action, toggle, choice, modal. A state is Focused,
Retained, Disabled, Primary, On and a draft (clean, edited, applied). Colours
come only from palette B roles or blends of two roles.

| State | Fill | Edge | Ink |
| --- | --- | --- | --- |
| Resting | mid | shade (bronze) | text |
| Retained | focus/mid 1:1 | light/shade 1:1 (warm keyline) | text |
| Focused | focus | gold, one 1 px outline | gold |
| Disabled | field | muted/field 1:4 | muted/field 3:5, never outlined |
| Edited | as base | light | value gold |
| Applied | as base | as base | value mint |

A `Scene` refuses a second focused control (`ErrSecondOutline`), so a scene
holds one outline, a dialog included. The edit diamond on categories is a
trial and is not drawn.

## Slider edge, 115 × 4 track and 6 × 12 grip

Fill is `(115·v+50)/100`: 0, 6, 81, 115 at 0/5/70/100. The grip is centred on
the fill end and overhangs the track by 3 px at the stops.

| Pair (colour / greyscale) | Contrast |
| --- | --- |
| Fill amber (light) to grip gold | 1.43 / 1.50 |
| Track (field) to focused card plum | 1.60 / 1.57 |
| Brass shade edge to plum | 1.87 / 1.84 |
| Grip gold to recess separator | 13.85 / 13.66 |
| Brass end tick to plum | 6.03 / 5.81 |
| Fill to track | 9.67 / 9.14 |

The review quoted 1.99 and 1.68 for the first two pairs. These roles measure
lower, so both original pairs fail the 3:1 essential-edge target.

- **Original**: grip and fill merge at 5 and 70, and the track fades into the plum.
- **Separator** (1 px recess columns beside the grip): the grip edge is 13.85:1 in colour and 13.66:1 in greyscale at every value.
- **End ticks** (brass, 6.03:1 on plum): the stops show, but the grip still merges with the fill. The grip covers the tick at the stop it sits on.
- **Both**: the grip is clear and both stops show. This is the recommended pairing.
- **Continuous** (optional, 1 px brass shade above and below the track): 1.87:1 on plum, so it does not reach 3:1. Use light instead of shade if the track edge needs to carry on its own. The renderer keeps the shade form, so no new colour is adopted.

Nothing here changes the art lock or the shared `uiparts` geometry, whose
Track and Thumb grips are guarded by `TestOriginalTrackAndThumbGripsAreUnchanged`.

## Capture evidence

The isolated proof view (key 7 in `cmd/game`, 1-3 close it, not the live menu) draws `settings.ProofSheet` pages. The `hud-pipe-640x360` scenario snapshots them at 640x360: `cabinet-layout` (panels 129/214/279 with 5 px gutters), `cabinet-category`, `cabinet-card`, `cabinet-action`, `cabinet-toggle`, `cabinet-choice`, `cabinet-modal` (every state, one outline) and `cabinet-slider-edges` (five edges at 0/5/70/100, colour and grey). `TestFivePixelGuttersBetweenPanels` and `TestGutterColumnsStayClearOfFramesAndWash` measure the gutters, and `TestCaptionsStayClearOfArt` keeps every caption off the art.
