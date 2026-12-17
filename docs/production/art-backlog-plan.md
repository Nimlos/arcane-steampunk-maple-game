# Studio art plan for the current backlog

Historical planning snapshot. See the [live Art Studio guide](art-studio.md) for current delivery and board rules.

17 December 2026 · Proposal for owner review · Main `b71247c`

The live Producer snapshot has 30 Backlog cards, zero Ready, zero running and two in Needs human. No card needs to move to start planning. The next playable goal remains the Settings Interface controller proof in #119. This plan releases no work.

## Keep drawing and art direction in the studio

1. **At intake**, the Producer asks whether a worker would have to invent, redraw, animate, recolour or choose the visual direction of anything. If yes, keep the brief in the studio under its existing epic. Include compositor and coder briefs in this test. Never commission a factory worker to supply missing art.
2. **Before making art**, the Art Director inventories the [approved concepts](../ui/README.md), original landscape crops and existing native sources. Mark each asset for reuse, revision or creation. Record scale, palette, masks, anchors, layers and motion. Start a fresh artist session for each independent asset. Let the Art Director assemble, inspect at 1× and in motion, and return corrections directly. Bring the owner one assembled review per screen or scene.
3. **After approval**, merge the editable sources, renders, placement notes and approved comparison via PR. Give each consuming card a link to the approval, the merged revision, the exact inputs and a repeatable check. Compare against the actual worker checkout. Treat missing files, changed hashes and unresolved visual decisions as studio work. A browser screenshot can guide the comparison but cannot supply runtime pixels.
4. **Before Ready**, the Producer checks the art evidence, the code-only scope and all existing dependencies. Admit only code, tests or assembly of approved inputs with specified placement. The owner still selects Ready. If a worker discovers an art gap, preserve progress, stop for human review and return the gap to the Art Director. Resume only after the corrected source is available.

## Recommended enforcement

Today the factory accepts an artist implementer. Its Ready check looks for a supported implementer and open dependencies. A note or an extra label alone will not stop a job. A card in Backlog cannot start by itself.

- **Immediate board proposal** — Reconcile and close #197–201 as delivered by [PR #212](https://github.com/Nimlos/arcane-steampunk-maple-game/pull/212) after matching the five briefs to the merged sources. Keep #120–127 in Backlog and temporarily remove their coder assignment while art evidence is outstanding. Preserve their existing dependencies. Restore one coder assignment only when the studio handoff is complete and the scope is programming. Keep #44 human-owned. No extra factory art tickets are needed.
- **Durable factory proposal** — Use one eligibility rule in Producer review/release, coordinator intake and worker launch. Reject artist assignments. For coder and compositor assignments, require an explicit classification of no art needed or approved inputs with a verifiable merged source manifest and approval reference. Hold unknown, changed, missing and mixed-scope work. Recheck before a resume or feedback retry launches work. Apply the same rule to newly generated plans and manual Ready moves. Preserve independent review and merge paths for work already delivered.
- **Rollout** — Classify existing work first, including the two paused jobs. Dry-run against this snapshot before switching on enforcement. Test an artist card, a coder with an unresolved illustration, a missing or altered asset, an old worktree and a manual Ready move. All must stop before launch. A pure reducer and a verified assembly should pass the art check while still respecting blockers and owner release. Keep studio render, lint and offline review tools available.

## Backlog inventory

Each card has one row. The visual items below are checks against concepts and reuse candidates. Commission only confirmed gaps. Existing production holds remain in force.

| Card | Owner and disposition | Next action |
| --- | --- | --- |
| #197 | Delivered in #212 | Verify the raised shore, daylight plate and grounded boots against the assembly. |
| #198 | Delivered in #212 | Match the 14-frame palm wave and sparks. |
| #199 | Delivered in #212 | Match the 12-frame orbit and eight glints. |
| #200 | Delivered in #212 | Match the independent landing warning at zero and full effects. |
| #201 | Delivered in #212 | Match the four brass trim bands and slice notes. |
| #120 | Character · approved on a branch | Prepare a focused PR from [the approved package](https://github.com/Nimlos/arcane-steampunk-maple-game/tree/1bfce4abad7bb4ef91744380679b5c3f9c7222e6/docs/production/character). Reconcile palette A and shared UI against current main. Replace historical Settings controls in the handoff with the current #119 checklist. Keep the #119 hold. |
| #121 | Inventory 02 · studio | Reuse Character gear and comparison treatments. Inventory the five tab symbols, stack items, favourites, Junk and ring states. Keep #120 first. |
| #122 | Skills 03 · studio | Audit existing traveller, palm wave and heavy aether clips. Check six job identities, skill icons, passive and binding states and the outfit-independent demonstration. Keep any new animation outside this coding card. |
| #123 | Journal 03 · studio | Establish region, quest, giver, objective and tracker symbols. Check hidden, completed and empty states. Share the three numbered tracker positions with HUD. |
| #124 | HUD 06 · studio | Reuse Journal markers and approved warning conventions. Audit globes, action layers, minimap, portals and status icons in crowded combat. Preserve #76 and the #123 dependency. |
| #125 | Map 01 · studio | Compare the three scales with the atlas and Caelbridge, Glasswater and Reedbank references. Inventory route, ferry, exit, focus and hidden-resource treatments. |
| #126 | Professions 03 · studio | Reuse Inventory materials. Check recipe, station, trainer and specialisation symbols, missing inputs and cooldown states. |
| #127 | Social 02 · studio | Check roster, presence, party, guild, privacy and blocked states against shared UI. Approve reuse alone if sufficient. Hidden characters must reveal no details. |
| #44 | Human Art Director study | Storyboard basic strike and miss, Sweep and rune wave with the same gear. Check grip, reach and same-job silhouettes at native size. Recommend the separate motion test. |
| #193 | Programming · no new art | Pure navigation, dialogs and draft recovery using #192. |
| #196 | Programming · no new art | Validate existing palette B and input hashes. Required by both rendering jobs. |
| #202 | Programming · approved inputs | Consume #201 trim and #196 roles. Test seams, controls, focus and disabled states. |
| #203 | Programming · existing components | Combine #193, #194 and #202. Test measured layout, focus, wrapping and hit targets. |
| #204 | Programming · approved inputs | Consume #195 mapping, #196 roles and #197–200. Match the clock, contact, clipping, tint and warning. |
| #205 | QA automation | Exercise #203 and #204 together before #119 integration. |
| #146 | Programming · hold for scene approval | Integrate only the scene accepted in #163. Preserve both routes and grey-box parity. |
| #163 | Owner scene review | Wait for #172. Inspect camera stops, seams, willow contact, traversal and HUD clearance. Return asset defects to the studio. |
| #147 | Owner controller comparison | Follow #146 with both renderers and use #91 as baseline. |
| #91 | Owner movement playtest | Record device, build and grey-box results. |
| #43 | Narrative direction | Frontier society brief. No production art required. |
| #85 | Human tracking | Movement and playtest infrastructure. |
| #86 | Human tracking | Combat fundamentals with placeholders. |
| #87 | Human tracking | First expedition and progression. |
| #88 | Human tracking | Glasswater scene and expedition acceptance. |
| #115 | Human tracking | Settings proof and subsequent menu sign-offs. |

## Order and separate holds

1. Reconcile the five Settings deliveries against the [handoff](settings/implementation-handoff.md) and [checksums](settings/approved-art.sha256). Prepare #120 for publication. #193 and #196 are independent programming candidates subject to owner release. After their prerequisites, #202 feeds #203 and #204 feeds the shared #205 proof with #203.
2. **#119 stays in Needs human.** Keep the #205 production prerequisite visible even though the live issue dependency list only records closed #118. Review a current integrated candidate, then record playable visuals and physical controller results separately. Obtain owner approval before expanding the menus. The #120–127 inventory is planning only.
3. Once expansion is authorised, prioritise Inventory with Character reuse and Journal with HUD reuse. Then review Skills, Map, Professions and Social. #44 can proceed independently as studio research. This ordering introduces no new issue dependencies.
4. **#172 stays in Needs human.** The current report lacks complete animation wrap and continuous willow-root glow evidence and the standalone layout for equality checking. Main contains [the approved layout](glasswater/review/approved-layout.json). Verify its inclusion in the actual review packet before any authorised retry. Preserve #172 → #163 → #146 → #147. A missing proof alone does not justify a redraw.
