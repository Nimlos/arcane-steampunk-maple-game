# Settings 01 production proof · Draft 1

The owner supports proving Settings first. This brief authorises no issue edits,
factory releases, art-lock changes or screen approvals. Keep #115 as the tracking
epic. Preserve #76 and its separate HUD trial.

## First review

Show the owner one playable Ebitengine screen alongside
[Settings 01](../../ui/previews/settings-01.html). Start in Interface at
100/70/30 with Your effects focused. Change one value, then reduce all three to
zero. Can the player see what changed, where danger will land and whether their
changes have been applied? Undo must restore the last applied values.

Use [the guide](../../ui/style-guide.md) and [behaviour](../../ui/behaviour.md).
The #119 prototype reviewed at 9c3f9de supplies interaction code and tests.
Check its merge status before implementation. Never import flattened concept
images, study sprites or browser fonts as production assets.

## Lead handoffs

1. **Art Director** — Prepare two licensed serif specimens in the same layout,
   including 100%, accented names and a long label. Specify panel shading, trim,
   glints, focus, slider and button states. Identify original production assets
   for the scene, actors, effects and warning. Flag palette conflicts for the owner.
2. **UX Designer** — In parallel, map controller paths for category, row, adjust,
   pause, apply, undo, defaults and back. Distinguish focus from retained selection.
   Specify disabled actions, dirty state and focus return. Recommend step size,
   button mapping and behaviour on exit with an unapplied draft.
3. **Technical Director** — Prove measured text, scalable framing, clipping and
   independent effect layers at 640 × 360. Start with pane widths 129/214/279,
   five 39 px rows and a 246 × 122 preview. Keep the warning legible without
   requiring flashing. Show any necessary deviation with a matched alternative.
4. **Producer** — Prepare an offline list of proposed issues, owners, dependencies
   and evidence. Separate prototype corrections, shared components, preview,
   assembly and human review. Reuse existing work. Present proposals before filing.
   Filing and moving to Ready require separate decisions.

## Evidence and decisions

- Compare default, edited, zero, paused and reduced-motion states at native size,
  720p and 1080p. Include a short controller recording and a playable Mac build.
  List missing assets or differences alongside their effects on the player.
- Test Apply at 90%, edit to 80%, Undo to 90%. Verify category defaults, inactive
  controls, independent intensities and reduced flashing. A warning must remain
  clear against the actual scene at both extremes.
- The owner reviews the visual direction of this one screen first. Resolve gaps
  before extending it across all six categories. Track real platform integration
  separately and identify simulated options.
- For final Settings acceptance record functional results, visual sign-off and
  physical handheld findings separately. The owner decides when to expand to
  #120–127. Repeat matched concept review for every screen.

## Suggested first invocation

`$art-director Read docs/production/settings/brief.md and prepare the Settings 01 visual breakdown and font comparison plan. Keep the approved concept unchanged. Return the asset list and any decisions needed before implementation. Do not file or release work.`
