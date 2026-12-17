# Character 03 · UX review 1

17 December 2026 · Approved controls and proposed verification for [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120) · Backlog behind [Settings #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119), awaiting human review

Can a player tell why the off hand is occupied while Ring 2 is available, then spend a point without losing their place?

## What the studies show

The [approved frame](review/character-120-assembled.png) opens on Main hand with Quayside Blade named below Liora. The [assembly source](review/character-120-assembled.html) uses colour for changed values and puts the explicit preview comparison outside the canvas. Its arrows cross into attributes. A Chromium check confirmed that moving right from Off hand reaches Luck and left returns to Ring 2. Escape restored a Luck preview from 7 to 6 and returned the pool to three points. The footer is illustrative.

[Character 03](../../ui/previews/character-03.html) uses X for attributes and arrows for adjustment. Its Y shortcut can replace an unfinished edit with Effects. Reopening attributes resets the draft. This second finding comes from reading the study source. Controller paths below are predictions.

## Owner decision · Controller navigation · 17 December 2026

Keep equipment and attribute editing separate. In equipment, Up and Down
move within a column and Left and Right switch columns on the same row.
Stop at the outer edges. A inspects, X opens attributes, Y opens Effects
and B goes back.

In attributes, Up and Down select a row and Left and Right adjust draft
points. A applies, X cancels changes, Y opens Effects and B requests a
return to equipment. Protect unfinished changes on exit. Remember the
equipment slot and restore the invoking slot or row after Effects without
losing edits.

## Owner decision · Shared hand picker · 17 December 2026

Open the same picker from either hand with the current pairing selected.
Show a chain on the linked off hand and explain “Aether Staff uses both
hands.” Preview both current and proposed items before replacement.
Browsing leaves both slots unchanged. Require explicit confirmation,
update both slots together and restore focus to the hand that opened the
picker. Cancel restores the same focus without changing either item.

The tap counts below use A Equip on the preview as the confirmation.
Controller and physical handheld checks are still pending.

## Owner decision · Attribute allocation and cancellation · 17 December 2026

Left removes and Right adds one draft point. Never reduce a value below
its last applied amount. Show the remaining pool and both values on each
changed row, for example **Strength 12 → 15**.

- A applies all edits together and establishes the new baseline.
- X cancels uncommitted changes. Confirm cancellation when more than one
  attribute has changed. Several points on one row still count as one attribute.
- B returns to equipment. With pending changes, offer **Keep editing**
  (selected by default), **Apply and leave** and **Discard and leave**.
- Y opens Effects. Return to the same row with the draft and pool intact.

## Owner decision · Active effects · 17 December 2026

Y opens an overlay from equipment or attributes. Show each effect’s icon,
name, source and remaining duration. Label permanent effects **Permanent**.
State the exact benefit or penalty and identify buffs and debuffs without
relying on colour. Sources can include equipment, skills, party members
and enemies.

Up and Down move through effects. If the selected effect expires, focus
the next available effect. With no effects, show **No active effects**.
B returns to the exact equipment slot or attribute row that opened the
overlay. Preserve all uncommitted changes and remaining points.

Follow the [brief](brief.md), [art plan](art-direction.md), [screen behaviour](../../ui/behaviour.md#character), [UI guide](../../ui/style-guide.md) and [Settings recovery pattern](../settings/ux-review-1.md). Keep the static portrait for this proof. No new gear rules, formulas, services, production assets or Pumping Station changes.

## Proposed focus and live prompts

Use D-pad or left stick, one axis at a time. Stop at edges. Keep one gold focus outline, distinguish Equipped in text and consume held input on transitions. Update prompts for the current device and available actions. Block underlying controls in dialogs.

| Where | Movement and feedback | Actions |
|---|---|---|
| Equipment | Up/down within six rows. Left/right crosses to the matching row. Show focused slot label and item plaque together. Remember the slot on return within the session. | A Inspect, X Attributes, Y Effects, B Back |
| Item details | Show slot, full name and status. Ring 1 shows Violet Ring. Ring 2 shows the plus and Empty. Keep unavailable slots readable with a reason. | B Back to that exact slot |
| Hand equipment | Up/down through shield, dual wield and staff. Compare equipped and proposed names for both hands. Show the chain and “Aether Staff uses both hands” on the linked off hand. | A Equip only for a different available pair. B Cancel returns unchanged to the invoking hand. |
| Attributes | Up/down across the five named rows, starting at Strength and remembering the last row. Left/right removes/adds one draft point per tap. | Arrows Adjust, A Apply, X Cancel, B Back |
| Effects | Y from gear or attributes opens the list. Up/down selects a row and reveals its description, source, remaining time and written benefit or harm. | B Back to the exact slot or row, preserving edits |

For attributes, show Y Effects beside the section heading to keep four footer groups. Apply the same focus and return rules with keyboard input. On confirmed equip update both slots together, return to the initiating hand and name its result. Check the changed slot with sound muted and the glint disabled. Leave unchanged equipment quiet.

## Proposed recovery

Show **Preview**, remaining points and each edited value in the form **12 → 13** inside the pane. Leave combat totals at supplied values. At zero show “No points left” and disable addition. Allow removal only down to the last applied value. At baseline clear Preview and disable Apply and Cancel.

Keep row focus after A or X. For the multi-row X confirmation, offer
Keep editing first and Discard changes second. Stay in attributes after
discarding. Extend the approved B exit dialog to tab changes and menu
close. Up/down chooses, A confirms and B resumes editing. Continue to
the requested destination only after success or explicit discard.

On failed Apply or equip keep the prior committed state, selection and proposed changes. Explain the failure inline and allow A Retry or B Back with the same draft protection. Preserve focus and draft across disconnect. Require a fresh press on reconnect.

For Effects, distinguish missing data with “Effects unavailable” and offer Retry if supported. Keep the selected effect and scroll offset as timers change. On expiry take the next row, then the previous if last. Keep the scrollbar visible and the focused row fully in view.

## Shortest paths to test

Count fresh taps from the first focused frame, excluding opening the menu. Start with blade and shield unless specified. Each row stands alone.

| Goal | Path | Taps |
|---|---|---|
| Identify both hands | Read Main hand, Right | 1 |
| Replace shield with Tideknife from Main hand | A, Down, A | 3 |
| Equip staff and inspect the link | A, Down twice, A, Right | 5 |
| Replace staff with dual wield from the linked hand | From linked Off hand, A, Up, A. Return to Off hand with Tideknife | 3 |
| Cancel a replacement from the linked hand | From linked Off hand, A, Up, B. Return to Off hand with the staff link intact | 3 |
| Compare linked Off hand with empty Ring 2 and return | From Off hand, Up, A, B, Down | 4 |
| Inspect both rings and return to Ring 1 | Right, Up, A, B, Up, A, B | 7 |
| Preview Strength and cancel | X, Right, X | 3 |
| Repeat from that row and apply | Right, A | 2 |
| Inspect effects and resume editing | Y, B | 2 |

## Playable checks still pending

1. At 640 × 360 use a controller alone. Try the staff first. Ask which slot can take an item and why. Repeat in greyscale. Then try shield to knife and name the unchanged hand. From Off hand press Right and verify focus stays put. Press X then B and verify Off hand still has focus. Check all twelve labels, long names, both ring returns and both picker entry points.
2. Apply Strength 12 → 13, preview 14, inspect Effects, return and cancel to 13. Verify that Left cannot reduce the applied 13. Preview two points on one row and check that X cancels immediately. Edit two rows and check that X asks first. Try B with a draft and exercise all three choices, starting on Keep editing. Try zero points, tab changes, close, failure and reconnect. Test empty, one-row and overflowing effects lists. In greyscale, identify a buff and a debuff, their sources and exact effects. Compare a timer with Permanent. Let the selected effect expire in the middle, at the end and as the last remaining entry. Verify B restores the initiating slot or row, draft and point pool in each case.
3. Repeat on a physical handheld at normal viewing distance. Read the plaque, chain, plus, before/after numbers and live prompts aloud. Check button positions, accidental repeats and obscured labels. Compare motion and reduced motion separately when available.
4. Record build, device, actual taps, wrong turns and exact focus after B. Separate desktop controller results from physical handheld findings. Visual approval alone leaves playable acceptance and production release open.

## Owner approval · Equipped item details · 17 December 2026

[Try the inspection study](review/character-120-inspect.html). Click an item
to open its stats over the attributes pane, keeping all equipment visible.
Click a different slot to switch the details. Click the same slot again to
close and clear the selection. This study leaves the gear equipped. B closes
the popup and keeps keyboard focus on the slot.

The approved browser study puts inspection before Change hands. It adds one
action to the direct picker paths above. The linked off hand shows the
staff and explains why its bonuses count once. Empty Ring 2 has no bonuses.
All bonus values are illustrative. Verify the extra step on a controller
before revising the direct picker tap counts.
