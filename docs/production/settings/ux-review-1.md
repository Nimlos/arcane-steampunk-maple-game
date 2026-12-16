# Settings 01 · UX review 1

16 December 2026 · [Epic #115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115) · [Prototype #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119)

The owner responded positively to the six recommendations below. Use them for
planning. Production, factory release and acceptance of the playable screen
remain separate decisions.

The player should be able to turn off all three player effects, point to where
danger will land and restore the previous settings without losing their place.

## Six recommendations

1. Open the proof on Interface → Your effects. Use two focus levels and adjust values directly.
2. Use A to apply from a row, X to undo, Y for category defaults and ZR to pause. B always backs out.
3. Adjust intensity by five percentage points per tap. Allow holding for faster adjustment.
4. Share a draft across categories. Apply and Undo cover the whole draft. Defaults affects only the current category. Protect unfinished changes on exit.
5. Show a steady comparison pose when either motion or flashing is reduced. Keep the enemy warning independent.
6. Trial a stationary diamond on each edited category. Compare it with the original before adopting it.

## Focus and prompts

| Focus | Movement and feedback | A | B |
|---|---|---|---|
| Setting | Up/down moves one row. Left/right changes its value and preview immediately. | Apply if edited | Focus current category |
| Category | Up/down browses categories. Right enters the remembered row. | Enter list | Request exit |
| Dialog | Up/down selects an action. Block all underlying input. | Confirm selection | Cancel and return to invoking control |

Use the D-pad or left stick. Lock each stick gesture to one axis. Left on a
slider at zero stays there. Stop at list edges. Clear repeats on focus changes
and consume held inputs before returning control to gameplay. Remember the
category, row and offset per category for the session.

Keep one bright gold outline on the active control. Retain the selected category
with a quieter keyline. Keep five Interface rows fully visible. Down from Quest
tracker scrolls by one row to Chat. Show a full muted thumb when everything fits.
An empty category retains category focus and explains why it is empty.
Unavailable rows remain inspectable with a reason and no adjustment prompt.

Keep the five footer groups in place. On rows show B Category, arrows Adjust,
Y Defaults, A Apply and X Undo. In categories show B Back and A Select in the
first two groups and mute the duplicate Apply prompt. Mute unavailable actions.
Place ZR beside Pause or Play in the preview header. Use live device glyphs
and equivalent keyboard actions. Verify Nintendo button positions on hardware.

## Adjustment and recovery

Trial a 350 ms delay and 100 ms repeat for sliders. Clamp at 0% and 100%.
Keep the handle and aligned percentage visible at both stops. Left sets Off
and Right sets On. Require a fresh press for toggles. Stop ordered choices at
their ends. Only unordered choices may cycle.

Show Edited whenever any draft value differs from the session baseline.
Returning every value to that baseline restores Applied and disables both
actions. Apply updates the baseline and keeps focus. Undo restores that
baseline. Verify Apply at 90%, edit to 80%, Undo to 90%. The prototype at
9c3f9de can undo an earlier Apply and needs reconciliation with this flow.

Confirm Defaults before replacing an edited category. Preserve every other
category's draft. Confirm Undo when several categories have edits. Default
both confirmations to cancellation. If a future Apply fails, retain the draft
and focus, explain the failure and offer retry.

Changing categories never prompts. When edited, intercept B from categories,
L/R tab changes and the menu-close shortcut. Offer **Keep editing** first,
then **Apply and leave** and **Discard and leave**. B cancels. Continue to the
requested destination only after successful Apply or explicit Discard.
Controller disconnect preserves the draft and focus.

## Preview and handheld review

Preserve the [study](../../ui/previews/settings-01.html), [UI guide](../../ui/style-guide.md)
and [Settings behaviour](../../ui/behaviour.md#settings) with the approved
Art Director review 1. Keep fine rounded brass, three fixed panes and the
illustrated preview. Keep You, Party and Others labelled at 100%, 70% and 30%
initially. Zero removes only that lane's player effects. Keep the warning rim,
chevrons and badge readable at zero and at full intensity.

Pause shows the extended comparison pose. Either reduction forces Still,
disables playback and stops movement and flashes, including warning flashes.
Keep intensity adjustments visible. Remember manual pause independently of
draft actions and restore it when both reductions clear. Test each reduction
separately and together using fixtures before expanding category production.

Compare Liberation Serif Bold row labels at 12 and 11.5 logical pixels.
Inspect 11 px values, status and nameplates and 12 px prompts at 640 × 360,
1280 × 720 and 1920 × 1080. Check accents, long translations and greyscale.
Wrap long labels onto taller cards and recalculate scrolling. Preserve the
value line. Trial 4.5:1 text contrast and 3:1 essential edges and focus.
Exact palette values remain under separate art review.

## Controller walkthroughs

Counts start on Your effects at default values unless stated. These are
predictions for testing. A hold counts as one gesture.

| Goal | Path | Count |
|---|---|---|
| Apply 90% to self | Left twice, A | 3 |
| Apply 60% to party | Down, Left twice, A | 4 |
| Inspect all zero before Apply | Hold Left, Down, hold Left, Down, hold Left | 5 |
| Restore those edits in Interface alone | X | 1 |
| Reach Chat | Down five times | 5 |
| Enter Accessibility | B, Down, A | 3 |
| Adjust a remembered nonzero slider on return | Left, A | 2 |

Record functional checks, visual comparison and physical handheld findings
separately. Supply a playable Mac build and short controller recording for
owner visual review. Confirm who performs the handheld review and who records
it on #119. Proposed roles are owner for play, UX for the script and Producer
for the record. Obtain owner sign-off on Interface before expanding production.

The Creative Director's visual comparison and approved art review informed
this handoff. Reconcile it with *Settings 01 production proof · Draft 1*
when that standalone brief is available. Preserve #76 and the HUD trial.
Persistence, platform integration and combat tuning remain outside this proof.
