# First full Glasswater playtest

Production handoff, 20 December 2026. One packaged revision should take the player from the yard to the spring with live menus, combat, progression and HUD. The owner will test the combined candidate once. Keep World Map, Professions and Social deferred.

## Mana batch

| Order | Work | Prerequisite | Evidence |
| --- | --- | --- | --- |
| 1 | #281, tunable MP and recovery | [Combat decision](../../design/combat.md#mana-and-attack-recovery) in #280 | Start at 80 MP. Test the 14/15 tick boundary, cap, pause, room isolation, restart and invalid tuning. |
| 1 | #283, Skills costs | #273 and #280 merged | Heavy Strike costs 8 MP and Palm Wave costs 6 MP in both detail views. Preserve other skills' timers and passive details. |
| 2 | #282, combat and playtest strip | #281 closed | One charge per accepted swing, including misses and interruptions. Check recovery, exact MP, insufficient MP, free basic attack, both costs and three routes. |

The values are playtest assumptions. The group skill is called Palm Strike in the design, Palm Wave in Skills and Sweep in combat. Use one identity. Keep #281 in tuning and simulation and #283 in the Skills views. Coordinate any shared replay edits before merging. Check all three together with the same tuning.

## Remaining programming briefs for owner review

These are proposed one-PR scopes. Each needs its own approved issue, blockers and admission before release. Preserve the existing simulations, named snapshots and scale coverage. Use the approved #224 assemblies for visual comparison. Use actual game captures with live text and focus. No worker should draw missing art.

| Draft | Wait for | Work and acceptance |
| --- | --- | --- |
| A1 · Shared equipment | #257, #272 | Use one expedition loadout across Character and Inventory. Compare and equip either ring, handle an empty slot, resolve shield versus two-handed weapon and count the linked weapon once. Verify both tabs after switching and reopening. |
| A2 · Live attributes | A1, #282 | Connect the five earned points to the six [design attributes](../../design/progression.md). Test cancel, overspending and single commit. Prove Strength affects damage and Constitution affects maximum HP using the agreed table. Keep the skill point separate. Test restart. |
| B1 · Learn a skill | #282, #283 | Use one learned state for the choice prompt and Skills. Start at level zero. Exercise both choices in separate runs. Cancel without spending and reject a second purchase. Check MP use and fresh-press recovery with no cooldown. |
| B2 · Controller bindings | B1 | Bind the learned skill outside combat. Verify old and new bindings, invalid or passive selections, modifier release, keyboard and native pad input. Preserve jump, reconnect and neutral-release behaviour. |
| D · Spring objective | #146, #274 | Proposed objective is to reach the spring once. Feed Journal and tracker from the expedition's SpringReached event. Check untrack, replace, reopen, cancel, abandonment, fall and restart. Complete once on evasion, Heavy Strike and Sweep routes. Keep practice rooms isolated. |
| E · Live illustrated HUD | A2, B2, D, #258, #259, #146 and approved dynamic meter assets | Use actual HP, MP, level, XP, costs, action state and tracker. Verify empty, partial and full meters, direct Journal entry and focus return, Settings visibility, warnings at zero effects and both enemy types. Preserve #76 and the 640×306 world above the 54 px strip. Keep the key 8 study separate. |
| F · Combined Mac candidate | E and all preceding merges | Pin one merged revision. Check Intel and Apple silicon binaries, signature where required, checksums and notices. Verify the illustrated launch path, both renderers, three routes, menu round trips, fall, defeat, restart and reconnect. Record automated results against the build hash. |

A1 can overlap B1 if the loadout work stays in Character and Inventory. D can overlap model-only work. Serialize changes to shared simulation, menu routing, game entry points, HUD drawing and the same replay files. If scopes overlap, record a blocker before release.

## Decisions before filing

- **Equipment and attributes.** The current Character sample has five attributes and illustrative formulas. Confirm starting gear, item modifiers, the six-row presentation, per-point effects and restart behaviour. Keep all six design attributes available.
- **Bindings.** Confirm temporary button positions and native trigger availability. The sample nine slots differ from the full-game direction. Preserve the existing labels during the trial.
- **Journal.** Proposed trial starts tracked, retains progress on a fall, resets with a new expedition and grants no additional reward. Confirm abandonment and reacceptance behaviour.
- **HUD.** The [approved static console](../../art/studies/hud-06-console/README.md) paints example levels. Confirm reusable gauge layers, masks and XP treatment with Art Studio before E. Do not present painted levels as live resources.

## One hardware session

Keep #91, #115 and #147 open for the owner's combined test. Record controller, OS, machine, revision, comfort and warning visibility. Run the package outside the checkout. Record stationary camera X 0, 304 and 640 samples, crowded combat and menu transitions. Separate CPU draw submission and allocations from GPU and whole-frame timing. Report available percentiles and missed frames against 16.67 ms. Link evidence and the owner's actual verdict to #88. Automated checks cannot close the physical reviews.
