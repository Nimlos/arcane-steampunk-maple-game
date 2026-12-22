# First full Glasswater playtest

Production handoff updated 22 December 2026. One packaged revision should take the player from the yard to the spring with live menus, combat, progression and HUD. The owner will test the combined candidate once. Keep World Map, Professions and Social deferred.

## Roadmap to the combined playtest

**Complete for Caelbridge.** [PR #318](https://github.com/Nimlos/arcane-steampunk-maple-game/pull/318)
merged at `632b1b7`. The [live illustrated HUD](../caelbridge-expedition/playtest.md#read-the-live-hud)
covers Station, Plaza, Terminal, Koi Ferry, Landing, Reedbank, Orchard and Sluice.
The [renderer](../../../cmd/game/expedition_view.go) reads HP, MP, level, XP,
skill cost and readiness from play. It shows bindings, minimap exits, up to
three tracked contracts, Journal shortcuts and pursuit warnings. The game
builds the dynamic fills from approved artwork at startup. No additional
meter artwork blocks this implementation.

The PR reports scripted coverage of all eight areas, native and integer
scales, trigger layers, Journal returns, and warnings at 100%, 50% and 0%
effects. The 10,099-tick replay matched the prior simulation. The pumping
station retains its separate playtest strip and key 8 study. Sample timed
effects and potions remain outside the live HUD.

**Next steps**

1. Replace Caelbridge’s Travelling kit reference page with live Inventory
   in [#321](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/321).
   Then [#322](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/322)
   adapts the #307 calculations to the five approved Character 03 rows
   and connects allocation and worn gear to combat in both modes.
   Reuse the existing artwork.
2. Package one Mac revision and verify both launch paths. Compare the
   Caelbridge route with its blockout and run the Glasswater routes below.
   Record the build hash, regression results and timing measurements.
3. Keep the physical review open on [#115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115),
   #91 and #147. Follow the [hardware checklist](#one-hardware-session)
   and record the owner's verdict on #88. Cross-builds and scripted input
   leave controller comfort and handheld readability unverified.

## Mana batch

| Order | Work | Prerequisite | Evidence |
| --- | --- | --- | --- |
| 1 | #281, tunable MP and recovery | [Combat decision](../../design/combat.md#mana-and-attack-recovery) in #280 | Start at 80 MP. Test the 14/15 tick boundary, cap, pause, room isolation, restart and invalid tuning. |
| 1 | #283, Skills costs | #273 and #280 merged | Heavy Strike costs 8 MP and Palm Wave costs 6 MP in both detail views. Preserve other skills' timers and passive details. |
| 2 | #282, combat and playtest strip | #281 closed | One charge per accepted swing, including misses and interruptions. Check recovery, exact MP, insufficient MP, free basic attack, both costs and three routes. |

The values are playtest assumptions. The group skill is called Palm Strike in the design, Palm Wave in Skills and Sweep in combat. Use one identity. Keep #281 in tuning and simulation and #283 in the Skills views. Coordinate any shared replay edits before merging. Check all three together with the same tuning.

## Integration status and acceptance checks

Preserve the existing simulations, named snapshots and scale coverage. Use
actual game captures with live text and focus. Return missing artwork to
Art Studio. New work still requires approval before release.

| Work | Status | Acceptance checks |
| --- | --- | --- |
| A1 · Shared equipment | #289 merged for Glasswater | Use one expedition loadout across Character and Inventory. Compare and equip either ring, handle an empty slot, resolve shield versus two-handed weapon and count the linked weapon once. Verify both tabs after switching and reopening. |
| A2 · Live attributes | #322 follows #321 | Spend the five earned points across the [five attributes](../../design/progression.md#attributes). Test cancel, overspending, single commit and restart. With two Strength, three Vitality and the loan ring, verify +4 damage per hit, +15 maximum HP without healing and one less contact damage above the floor. Keep the skill point separate. |
| B1 · Learn a skill | #298 merged | Use one learned state for the choice prompt and Skills. Start at level zero. Exercise both choices in separate runs. Cancel without spending and reject a second purchase. Check MP use and fresh-press recovery with no cooldown. |
| B2 · Controller bindings | #306 merged, physical testing open | Bind the learned skill outside combat. Verify old and new bindings, invalid or passive selections, modifier release, keyboard and native pad input. Preserve jump, reconnect and neutral-release behaviour. |
| D · Spring objective | #290 merged for Glasswater | The objective is to reach the spring once. Feed Journal and tracker from the expedition's SpringReached event. Check untrack, replace, reopen, cancel, abandonment, fall and restart. Complete once on evasion, Heavy Strike and Sweep routes. Keep practice rooms isolated. |
| E · Live illustrated HUD | #318 merged for all eight Caelbridge areas | Recheck meters, device prompts, Journal return, minimap and tracker toggles, and warnings at zero effects on the packaged build. Preserve #76 and the separate pumping-station study. |
| F · Combined Mac candidate | Open after remaining live integration | Pin one merged revision. Check Intel and Apple silicon binaries, signature where required, checksums and notices. Verify the illustrated launch path, both renderers, three routes, menu round trips, fall, defeat, restart and reconnect. Record automated results against the build hash. |

## One hardware session

- [ ] On a physical controller, travel from Station through the ferry,
  learn a skill, change its binding, release modifiers, open a tracked
  contract and return to play. Verify focus after disconnect and reconnect.
- [ ] Check crowded combat at zero player effects, low MP prompts, the
  return ram jump and handheld text legibility. Record Switch separately.
- [ ] Complete the illustrated and grey-box pumping-station comparison
  under #147. Record Settings M4 findings for #119 and #213.
- [ ] Record controller, OS, machine, revision, comfort and warning visibility. Run the package outside the checkout. Record stationary camera X 0, 304 and 640 samples, crowded combat and menu transitions. Separate CPU draw submission and allocations from GPU and whole-frame timing. Report available percentiles and missed frames against 16.67 ms. Link evidence and the owner's actual verdict to #88. Automated checks cannot close the physical reviews.
