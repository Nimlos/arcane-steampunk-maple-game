# Character 03 · Programming handoff

17 December 2026 · [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120) · Backlog

**Hold for [Settings #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119).**
The owner approved the [assembly](review/character-120-assembly.html) and
[palette A](../../art/style-guide.md#character-03-palette-a). The controller
proof uses local fixtures. Keep production art creation, layered animation,
gameplay rules, services and Pumping Station changes outside this card.

## Settings review still required

Use the [Settings review checklist](../settings/review-checklist.md) for
the integrated #119 candidate. Record the revision, device, bindings and
actual controller results. Keep #120 in Backlog until #119 is accepted.
The old prototype used different controls and step sizes. Use the prompts
from the current build and the approved [Settings contract](../settings/implementation-handoff.md).

## Delivery inputs

Verify the approved [Character assembly](review/character-120-assembly.html)
and the [input manifest](approved-art.sha256) in the implementation checkout.
Run `sha256sum -c docs/production/character/approved-art.sha256` at the repository root.
Keep the composite and interactive fixture out of the game package.

## Shared UI comparison

Compared main `e933cd0`, the unmerged #119 candidate `9c3f9de` and the
approved Character reference at `86f439e`. Recheck these findings against
the accepted Settings revision before implementation.

| Area | Finding and integration instruction |
|---|---|
| Brass | All three revisions have the same brass atlas. Reuse internal/uiparts Panel for rectangles at least 40 × 40, Track at 7 px and Thumb at 5 px with a 12 px minimum height. Use the full grey thumb when the list fits. Preserve Character's small frames and bespoke gauges. |
| Type and colour | Main supplies Liberation Serif Bold and engineMetrics in cmd/game/uifont.go. The candidate drawer still uses printColor. Measure long labels, defence values and prompts with the engine font at 640 × 360. Use Character palette A only within Character. |
| Input | Resolve the current shared bindings against the accepted #119 revision. Route each press once by active tab and overlay. In Character, X opens attributes or cancels an edit and Y opens Effects. Check printed prompts on the actual device. |
| Exit | Menu.Step processes Toggle before dialogs. Handle pending Character exits before that branch. Keep Gate suppression through close and release. A held face button must never attack or trigger a skill on return. |
| Draft | Settings Undo restores the latest applied state. Character cancellation restores the latest successful allocation. Keep the models separate. Recheck the accepted implementation against main's internal/menu/settings package. |

## One programming owner

After #119 acceptance and integration, verify the approved references are
available from the implementation checkout. Keep browser HTML and screenshots out of the game.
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
