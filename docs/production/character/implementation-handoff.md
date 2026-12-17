# Character 03 · Programming handoff

17 December 2026 · [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120) · Backlog

**Hold for [Settings #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119).**
The owner approved the [assembly](review/character-120-assembly.html) and
[palette A](../../art/style-guide.md#character-03-palette-a). The controller
proof uses local fixtures. Keep production art creation, layered animation,
gameplay rules, services and Pumping Station changes outside this card.

## Settings review still required

The round 2 verifier passed the effect levels and edit controls. The owner
still needs to try the handheld controls. Use the #119 candidate, record its
commit and device, and keep the result with #119. The following path matches
candidate `9c3f9de`. Button letters below use the PC profile.

1. Open with centre-left, use a shoulder to reach Settings and find Gameplay.
   Check the six categories and enter the list. Read Self, Party and Others
   at 100%, 70% and 30%. Check focus and status text at normal playing distance.
2. Tap Left once on Self. Check that 90% is a preview. Press X to apply
   and Y to undo. Expect 100%. Change each slider independently down to
   zero. Confirm the enemy warning stays visible.
3. Confirm the Preview row twice to pause and resume. Use LT to restore
   the category defaults and check the values. Return to categories,
   open Accessibility and try reduced motion and reduced flashing separately.
4. Record what worked, missed inputs, clipped prompts or text, and whether
   the screen is comfortable to use. Include build, device, display size,
   button labels and any corrections needed. Keep desktop findings separate.

## Shared UI comparison

Compared main `e933cd0`, the unmerged #119 candidate `9c3f9de` and the
approved Character reference at `86f439e`. Recheck these findings against
the accepted Settings revision before implementation.

| Area | Finding and integration instruction |
|---|---|
| Brass | All three revisions have the same brass atlas. Reuse internal/uiparts Panel for rectangles at least 40 × 40, Track at 7 px and Thumb at 5 px with a 12 px minimum height. Use the full grey thumb when the list fits. Preserve Character's small frames and bespoke gauges. |
| Type and colour | Main supplies Liberation Serif Bold and engineMetrics in cmd/game/uifont.go. The candidate drawer still uses printColor. Measure long labels, defence values and prompts with the engine font at 640 × 360. Use Character palette A only within Character. |
| Input | The candidate already maps left and top face buttons to Apply and Undo, including scenario replay. Route each press once by active tab and overlay. Preserve Settings X/Z, Y/U and LT/C. In Character, X opens attributes or cancels an edit and Y opens Effects. Check printed prompts on the actual device. |
| Exit | Menu.Step processes Toggle before dialogs. Handle pending Character exits before that branch. Keep Gate suppression through close and release. A held face button must never attack or trigger a skill on return. |
| Draft | The candidate's Undo can restore the state before Apply. Character cancellation restores the latest successful allocation. Keep the models separate. Recheck the accepted implementation against main's internal/menu/settings package. |

## One programming owner

After #119 acceptance and integration, verify the approved references are
available from the implementation checkout. Main at `e933cd0` lacks the
Character study package. Deliver the references through the normal PR flow
before relying on them. Keep browser HTML and screenshots out of the game.
Use the [technical plan](technical-review-1.md) for model and layout, with
the [approved controls](ux-review-1.md) and these checks taking precedence.

1. Inspect both hands from either column. A opens details, then A opens
   the hand picker. Test sword and shield, dual wield and the linked staff.
   Count staff bonuses once. B restores focus. Check the chest defence icon.
   With pointer input, selecting the same item again clears inspection
   while leaving it equipped.
2. Inspect each ring independently. Empty Ring 2 has no bonuses. Apply
   12 → 13, preview 14, visit Effects, return and cancel to 13. Check the
   pool, failed commit, dirty tab and close requests, and final effect expiry.
3. Replay Settings and the other tabs. Preserve the existing brass gauge
   scenarios. Capture native, 720p and 1080p output and check reconnect,
   held buttons and focus return. Record actual taps on a controller.

The owner controls Ready. Resolve device prompt mapping and confirm the
accepted shared files before release to the factory.
