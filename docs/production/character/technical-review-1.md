# Character 03 · Technical review 1

17 December 2026 · Proposal for [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120) under #115 · Backlog, blocked by [Settings #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119) in Needs human

**Finish studio art first.** Plan the eventual controller proof with local fixtures and an approved still. Keep #120 in Backlog behind Settings. The main risks are closing over a draft, confusing the linked hand with an empty ring and letting held buttons reach combat. The [brief](brief.md), [art plan](art-direction.md) and [four approved UX decisions](ux-review-1.md) govern the proof. Browser approval covers appearance and motion. Playable acceptance remains open.

## What exists on origin/main e933cd0

- Go 1.27 and Ebitengine v2.10.6 already provide the native 640 × 360 path. Keep the eight tabs, integer presentation and [Gate](../../../internal/menu/gate.go). Gate pauses simulation through opening and closing and suppresses held gameplay commands afterwards.
- [Character](../../../internal/menu/fixture.go) has twelve strings, an empty Effects category and sample meters. The [generic menu](../../../internal/menu/menu.go) toggles closed before processing dialogs. Intercept exit requests before that branch. A dedicated Character state and layout can preserve two-dimensional focus and nested return paths without changing list behaviour elsewhere.
- [Settings](https://github.com/Nimlos/arcane-steampunk-maple-game/blob/e933cd03713f17c88bcc5d984cdd26a645edecfe/internal/menu/settings/settings.go) provides an example of a pure model with a latest successful baseline. Its option rows cannot represent a shared point pool or a hand pair. Its model is separate from the live menu. Recheck [#119 integration](../settings/implementation-handoff.md) before touching shared files.
- Reuse the embedded Liberation Serif Bold, cmd/game/uifont.go metrics and suitable brass pieces from internal/uiparts. The live [drawer](../../../cmd/game/menu.go) still uses fixed debug glyphs and caches entire strings. Measure actual labels and prompts, including arrows and long names. Draw changing timer digits from bounded resources. Verify shared components after Settings review. Palette B approval remains scoped to Settings.

## Owner choices for planning

1. **Art handoff.** Use an approved native still and symbols for the existing proof after studio review. Keep browser crops and review PNGs out of the game. Scope layered animation separately.
2. **Controller prompts.** Recommend retaining the current PC positions and replay convention for the proof, with a device mapping for printed letters. PC A/B/X/Y mean bottom/right/left/top. On a Nintendo layout those positions carry B/A/Y/X. Decide whether handheld actions follow printed letters or positions before handheld sign-off. Matching letters changes physical controls. Matching positions changes prompts. Verify on the named pad.

## Proposed programming order after art and Settings review

1. **UI programmer** builds a deterministic Character model and tests in internal/menu/character. Supply stable slot, item, pair and effect IDs, resource values and maxima, five applied attributes, available points and supplied totals. Keep confirmed changes in memory across menu reopen for this run. No gameplay writes, formulas, persistence, services or Pumping Station edits.
2. **UI programmer** builds a read-only layout from the model. Start on Main hand. Show twelve labelled slots in two columns of six, one gold focus, the selected item plaque and independent Ring 1 and Ring 2 details. Stop at edges. Cross on the same row. Draw static scenery and figure first, then panels, labels and values, then the active overlay and its prompts. Check native bounds and greyscale before integration.
3. **One integration owner** coordinates with #119 on menu dispatch, layout, cmd/game input and drawing, scenario mappings and captures. Extend Buttons, readMenu and the scenario adapter together for X and Y, with keyboard X/Y proposed alongside Enter/Escape. Replay already maps pad X/Y to attack/skill. Keep Gate filtering both. Resolve one axis per tick, require fresh actions after transitions and reconnect, and retain drafts on disconnect. Keep repeated navigation separate from single-tap point edits.
4. **QA and UX** verify the paths below with the integration owner. Producer records build, device, actual taps and missed prompts separately for desktop controller and physical handheld. Keep subjective review with the owner.

## State transitions to prove

- In the [inspection study](review/character-120-inspect.html), A opens details and Change hands opens the same picker at the equipped pair. Compare the extra tap with the earlier controller proposal. Compare both current and proposed hands across blade with shield, blade with Tideknife and Aether Staff. A confirms a different pair atomically. B cancels. Restore the invoking hand. Draw the chain and “Aether Staff uses both hands” distinctly from Ring 2’s plus and Empty. Inspect other slots without changing them.
- X enters attributes. Track one nonnegative delta per row. Show applied → proposed and remaining pool. Left refunds only draft points. Block Right at zero. A commits all together and replaces the baseline. X clears one changed row immediately, even with multiple points. For several changed rows offer Keep editing first and Discard changes. Stay on the row after Apply or cancel.
- Dirty B offers Keep editing by default, Apply and leave or Discard and leave. Propose the same protection for tab and close requests. Remember the destination. Block underlying input. Failed fixture commits preserve baseline, proposal and focus for retry or back. Only success or explicit discard continues a pending exit.
- Y from gear or attributes opens Effects. Show icon, name, source, written buff or debuff, exact impact and remaining time or Permanent. Preserve selection by ID and scroll with Up/Down. Inject deterministic fixture updates to test expiry while the world stays paused. Select next, then previous, then “No active effects”. Distinguish unavailable data. B restores exact slot or row, pool and draft. Leave live timer policy to gameplay design.

## Verification and cost

The baseline run of `go test -count=1 ./internal/menu/... ./internal/uiparts/...` passed all four packages. [Scenario tests](../../../internal/menu/scenario_test.go) require six Character globes in brass-meters snapshots across ui-menu-navigation, ui-menu-lists and ui-menu-sizes. Preserve empty, half and full HP/MP coverage at 1×/2×/3× in a dedicated brass fixture before retiring the old Meters route. Update old category assumptions and replay the other tabs, scrolling, long names and close suppression.

Automate [UX paths](ux-review-1.md#shortest-paths-to-test), including both picker origins, rings, failed commits, expiry and reconnect. Apply 12 → 13, preview 14, open and close Effects, then cancel to 13. Check all dirty exits and held X/Y through close. Capture native, 720p and 1080p frames. Run factory checks before delivery.

Propose the Settings goal of 60 Hz, 16.67 ms for the whole frame. Measure baseline and proof on the same device, cold open, 30 reopens, heap and texture growth, allocations and 60 seconds each of idle, rapid edits and overflowing Effects. Report update, draw submission and presented frame p50/p95/p99 and misses separately. Repeat with later animation and reduced motion. No Character frame, memory, load or Switch measurements exist from this review.

## Studio deliverables before programming

The three stills have visual approval. Follow the [Art Director closeout](art-review-2.md) for the remaining clean assembly and reuse checks. Supply native bounds, pivots, grip coordinates, foot contacts and draw order per pose. Layer regional backdrop, terrace and shadow, rear cape and hair, job body, pose-specific arms and equipment, gripping fingers and foreground details. Preserve face and job outfit. Change hands, headgear, cape and approved accessories only. Keep accessory selection and rarity tiers open.

Validate original packed layers and anchors at build time. Share item IDs and icon sources across 38 px slots and 35 px picker controls. Keep rarity gems, link, empty and focus marks separate. Add five 20 px insignia. Drive each glass fill, pointer and fixed numeric label from the same supplied current and maximum values. Clip bubbles to liquid and test zero, one, half and full independently.

## Later runtime integration

Use a menu-local 720-tick loop at 60 Hz for the approved 12-second idles. Check planted feet, shield rim, reversed knife and both staff grips at motion extremes and the seam. Reduced motion holds the approved still. Confirmed equip triggers one feedback event for changed slots and one material sound through Audio. Browsing, cancellation and failure stay quiet. Keep motion independent of simulation and drawing frequency.

## Producer handoff

`$producer Review docs/production/character/technical-review-1.md against #120 after studio art approval and owner acceptance of #119. Confirm device mapping and integration ownership. File only approved programming work and preserve the existing dependency.`

Planning only. No new assignments, board changes, art-lock edits or release.
