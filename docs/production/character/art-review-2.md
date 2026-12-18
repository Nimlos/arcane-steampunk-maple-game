# Character 03 · Art Director closeout

17 December 2026 · [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120) · Backlog behind [Settings #119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119) in Needs human

**Retain the approved art.** The visual references cover the static controller proof. Visual sign-off is complete. The owner approved [Character palette A](../../art/style-guide.md#character-03-palette-a) on 17 December 2026. Recheck shared components after the owner accepts Settings before handing off programming. The existing issue excludes production art, new gameplay rules, external services and Pumping Station changes.

## Follow-up · Independent assembly

The [pass 8 review](review/character-120-assembly.html) addresses the missing
art, shared brass reuse and prompt discrepancies below. See the [source and
placement notes](art-direction.md#studio-art-pass-8--independent-assembly--17-december-2026).
The owner approved this assembly on 17 December 2026. The findings below
describe the earlier Effects review and explain the changes in pass 8.

## Native review

[Toggle the earlier image](review/character-120-art-audit.html) in the 640 × 360 equipment view. The [Effects review](review/character-120-effects.html) starts with an earlier composite and draws over it. Hiding that composite and its label repair shows exactly which parts depend on it. The remaining screen includes browser text and shapes as well as native drawings.

Both rings, the off-hand chain and the staff's single set of bonuses read clearly. Attribute previews distinguish before and after values. Effects preserves the draft. The three [smoothed poses](review/character-120-caelbridge-idles.html) keep grips aligned and clear the centred label. Preserve those decisions. Controller, handheld and engine acceptance remain open.

## Source inventory

All 21 rendered PNGs in the 17 Character study folders matched the bytes embedded in the Effects review. Each has a paired Lua source. These sources are local to the creative worktree and still need delivery through the project workflow.

| Inputs | Sources and contract |
|---|---|
| Figure and setting | [Guard](../../art/studies/character-guard/), [dual](../../art/studies/character-dual/), [staff](../../art/studies/character-staff/) at (72, 76). Each has 22 layers and anchors. [Terrace](../../art/studies/character-caelbridge/) at (57, 54). The [saved scenes](art-direction.md#studio-art-pass-2--caelbridge--17-december-2026) define contact shadows. Use a still for the proof. |
| Items and symbols | [Atlas](../../art/studies/character-icons/atlas.json) contains 13 items, empty and linked states, five attributes, Attack and Defence. [Frames](../../art/studies/character-slot/) hold 28 px items. Preserve the approved plus tint. |
| Inspection and pairing | [Plaque](../../art/studies/character-plaque/), [picker](../../art/studies/character-hands/) and [row](../../art/studies/character-hand-row/). Item details reuse the [confirmation panel](../../art/studies/character-confirm/) corners. |
| Resources and points | [HP](../../art/studies/character-hp/) and [MP](../../art/studies/character-mp/) each contain six 60 px parts. [Controls](../../art/studies/character-adjust/) and [rows](../../art/studies/character-attribute-row/) cover draft and disabled states. |
| Effects | [Panel](../../art/studies/character-effects/), [badges](../../art/studies/character-effect-marks/) and [duration](../../art/studies/character-duration/). Timer values, sources and bonuses are examples. |

## Remaining studio work in order

1. **Rebuild the base at 640 × 360 with the earlier composite disabled.** Check the shared brass frame first. The upper portrait opening and the crest behind Liora, level and job disappear. Give one artist the remaining portrait surround and crest, leaving the lettering live. Verify the sword tip, hair and staff crystal at the top edge across poses.
2. **Restore the combat summary from separate inputs.** Compare the existing Attack and Defence icons at summary size. Draw the missing Crit star separately and test the three symbols with live text and changing values. Keep the totals fixed during draft allocation.
3. **Check the shared UI and reconcile the review states.** Tabs, dividers, plate surrounds and footer trim need the reuse pass below. Keep the slot label, value plates, pool badge, dialog choices and Effects rows as layout elements where the result matches. The inspection study clears selection on a repeated click. The combined Effects study retains the plaque and can show Inspect while A closes an open ring. Align the two and verify B restores focus. Preserve a full grey scrollbar when a short list fits. Compare the extra inspection action before Change hands against the earlier direct-picker tap counts.
4. **Completed in pass 8.** The owner approved the assembly and retained its interface, figure and terrace colours for Character. Keep the studio work outside the factory queue.

## Settings and shared UI

Checked against [main e933cd0](https://github.com/Nimlos/arcane-steampunk-maple-game/tree/e933cd03713f17c88bcc5d984cdd26a645edecfe) and the [Settings handoff](../settings/implementation-handoff.md).

- **Available.** The embedded Liberation Serif Bold in the Effects review matches the SHA-256 declared by [the font package](https://github.com/Nimlos/arcane-steampunk-maple-game/blob/e933cd03713f17c88bcc5d984cdd26a645edecfe/internal/uiparts/fonts/fonts.go). Use its metrics and verify ink at native size. The [shared brass pieces](../../../internal/uiparts/uiparts.go) include fixed 20 px panel corners. The scrollbar uses a 7 px track and a 5 px thumb. The Effects study draws a 4 px bar. Try the shared track within the outer margin and verify clearance. Keep the approved Character vessels separate from the shared three-level globes.
- **Pending.** [Trim #201](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/201), [skin #202](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/202) and [layout and prompts #203](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/203) were open at review. Check corners, rules, keycaps, shoulder prompts and footer ends after delivery. Reuse depends on fit. Character still needs its own portrait opening and label geometry.
- **Palette.** [Settings palette B](../../art/style-guide.md#settings-01-ui-palette-b) applies to Settings. The subsequent [palette decision](art-direction.md#production-palette-a) covers Character only.

## Later integration

Separate the [motion scripts](review/motion/), regional changes, visible equipment variation, rarity tiers, equip glints, audio and device validation from the fixture proof. The full screen still needs native packing and engine checks. Keep review HTML and screenshots out of game assets.
