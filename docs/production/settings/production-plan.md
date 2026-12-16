# Settings 01 · Production plan 1

16 December 2026 · [Epic #115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115) · Owner-approved production plan · Offline

**First playable outcome** — In the real menu, reduce all three players’ skill effects to zero. Identify the unchanged landing zone on the illustrated ground, tell whether the draft has been applied and recover the last applied values. Do this comfortably on a handheld using only the controller.

[Implementation handoff](implementation-handoff.md) · [Proposed issue bodies](proposed-issues.md) · [Candidate and review checklist](review-checklist.md) · [Visual comparison](review.html) · [Palette B](palette-v1.html)

## Owner approval · 16 December 2026

The owner approved all six planning decisions presented for revision `b227dc8` in the Settings 01 Producer session.

1. Prove one full-fidelity Interface screen before extending production to the other categories.
2. Preserve #119 and its human review. Correct the prototype and use that job for final integration.
3. Plan fourteen prerequisites (S01–S14) and one conditional replacement (F01).
4. Compare a world-palette mapping of the existing traveller first. F01 requires a separate owner decision if mapping fails.
5. Follow the seven dependency-driven waves below, subject to capacity and recorded blockers.
6. Review native components, integrated functionality, the playable visual result and physical handheld use. Record the last three outcomes separately.

## Preparation authorisation · 16 December 2026

The owner subsequently authorised registering the native study, incorporating palette B into the protected guide, publishing the preparation PR and filing verified Backlog cards. The first approval below records the earlier limits. No implementation, Ready moves or #119 resumption are included.

### Original planning limits

The issue bodies remain offline drafts. This approval does not commission work, authorise issue creation or edits, change the art lock, resume #119, release any batch or accept a playable screen.

1. Separately, when commissioning is wanted, route palette B through owner art direction and make the approved original references available to the artists. These are studio steps. No worker may edit the lock. The 16 colours and the interaction direction are already settled.
2. Before any job resumes, agree with the PM how to bring the existing #119 branch up to date for candidate review while its human criterion stays open. Do not retry the old build to satisfy a playtest. Filing in Backlog, resuming a job and releasing a named batch each require their own authority.

## Baseline and reconciliation

The [producer handoff](producer-handoff.md) reconciles [Creative Draft 1](brief.md), [Art 1](art-direction.md), [UX 1](ux-review-1.md), [cross-discipline notes](technical-handoff.md) and [Technical 1](technical-review-1.md). Technical 1 matches commit 7e7ee16. UX matches ff4cff4. Use the [study](../../ui/previews/settings-01.html) for composition. Later approvals settle older open questions, including device responsibilities. Prototype screenshots and browser shortcuts are historical.

| Evidence on 16 December | Production consequence |
|---|---|
| Board shows 0/3 running, 0 Ready, 2 Needs human and 19 Backlog | Three slots at most across the project. Recheck before any batch. #172 is a separate Glasswater review. Preserve #172 → #163 → #146 → #147. |
| #114 approved studies, #115 open in Backlog | Keep the epic for human tracking. Interface is the only full-fidelity screen in this round. |
| #116, #117 and #118 closed | Reuse the eight tabs, Gate, input suppression, deterministic scenarios, Piece, Track, Thumb and grip geometry. Keep shared meters unchanged. Existing heavy corners, thick bands, short rows and fixed-cell text cannot deliver this screen. |
| [#119](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119) open in Needs human, round 2 coder verification | Local factory/119-ui-prove-settings-and at 9c3f9de is outside fetched origin/main 4e64f69. No matching PR found by branch or issue search. Recheck before starting and again before integration. Preserve the job, branch, reports and comments. |
| Round 2 checked starts, isolation, bars and stills. Its Undo test accepted 100 after applying 90. Warning still flashed under reduction. Pause was set directly. | Reuse useful tests and fixture work. Replace the incorrect expectations, ten-point steps, Gameplay placement, Preview row, debug type and separate meters. Test real actions. A meter or textual warning cannot demonstrate where to move. |
| Runtime atlas SHA-256 on clean 4e64f69 matches the handoff, 57238164891e2fc1a43ae8535386ec1779c69b78f582221e3e0f63818954f153 | Provenance verified. Sixteen of 32 visible actor colours fall outside the world palette. Test proof-only mapping before use. Preserve shared atlas and timings. Reaudit changed inputs. All 20 brass colours were within the world palette. |

**Avoid a dependency cycle.** New cards build isolated, tested packages from main. They may port useful logic from a reviewed, accessible #119 diff but cannot depend on its merge or a sibling worktree. Producer and integration lead prepare the source comparison before assignment. Reserve the existing #119 PR for connecting those packages and adapting its scenarios. One UI integrator owns shared layout, tab dispatch and cmd/game/menu.go. Do not run a second Settings integration job. If the branch merges meanwhile, reconcile the diff and bring any changed integration scope back before filing.

#119 keeps its handheld requirement. For an unmerged review, stage the corrected candidate with the existing job owner after the prerequisites land. If the coordinator cannot stage it while paused, use an authorised isolated review branch combining the preserved tip and merged prerequisites through the normal PR flow. Keep the job untouched, reconcile identical changes with its owner before resumption and repeat evidence if the candidate changes. Never mark the earlier prototype accepted to unblock work.

## Inventory, owners and proposed sequence

Each S number is a local proposal. The Requires column lists immediate issue blockers to record after filing. Studio holds below apply independently. Each row has one implementer. Art and UX may review without becoming co-implementers.

| ID | Deliverable and lead | Requires | Exit evidence |
|---|---|---|---|
| S01 | Gameplay programmer · isolated draft and fixture model | — | Baseline, defaults and regression tests |
| S02 | UI programmer · semantic input and dialog transitions | S01 | Deterministic controller and keyboard traces |
| S03 | UI programmer · pinned type, metrics and notices | — | Native ink and dependency report |
| S04 | Tools programmer · generated UI roles and validation | — | Byte checks and rejected samples |
| S05 | Technical artist working as coder · traveller mapping probe | — | Source hash, world-colour audit and paired poses |
| S06 | Environment artist · opaque scene plate | — | Native footprint and palette proof |
| S07 | Effects artist · palm wave and attached sparks | — | Fourteen registered frames |
| S08 | Effects artist · orbit and glint mask | — | Radius and opacity samples |
| S09 | UI artist · warning with badge | — | Independent danger render |
| S10 | UI artist · compact trim and fittings sheet | — | Slice map, corners and seams |
| S11 | UI programmer · cabinet and control drawing parts | S04, S10 | State sheet and contrast comparisons |
| S12 | UI integrator · measured Settings layout | S02, S03, S11 | Geometry, hit tests and wrapped cards |
| S13 | Rendering programmer · local clock and layered illustration | S04, S05, S06, S07, S08, S09 | Tick, clipping and lane comparisons |
| S14 | QA automation programmer · deterministic proof harness | S12, S13 | Reproducible matrix and regression checks |
| #119 | Same UI integrator · wire the real screen and existing scenarios | S14, with S12 and S13 transitively | Integrated candidate and separate human record |
| F01 | Character artist · replacement only on owner instruction | S05 | One compliant pose set. Add F01 as a blocker of S13 if selected. |

### Studio holds and critical path

- **Before assignment** — Make the approved packet available in the checkout used by workers. Identify the reviewed #119 source or portable tests, freeze stable IDs and the layout/preview interface described in Technical 1. Check the exact font binary, licence, module versions and offline availability. No new framework.
- **Before colour production** — Owner and Art Director integrate B separately. Hold S04, S07–S11 and their consumers until the authorised source exists. Only derived coverage, gradients, alpha and tints may extend those solids. World-only S05 and S06 can proceed independently of B when their other inputs are cleared.
- **Before art filing** — Verify the [registered native reference](../../art/targets/README.md#settings-01--interface) in the trusted checkout. All five artist assignments use the same approved composition. Existing #114 coder captures are comparison aids. Do not extract production assets from them. Verify the proposed source paths with the art runner. Artist workers produce original Lua/PNG and README files in their allowed source tree. Coders regenerate validated runtime outputs from those new sources. No copied study sheet, HUD crop, browser font or runtime Lua.
- **Before assembly** — Art reviews mapped Idle/PalmWave at 1×. If the collar, palm, cape, profile or foot contact fails, show the paired difference to the owner and hold S13 for a mapping revision or F01. Use the accepted mapping or replacement exclusively. Art reviews each new native asset and its boundaries before use. Do not adopt trial colours, smaller type or extra effects silently.
- **Before expansion** — Complete the [review checklist](review-checklist.md). Resolve material differences and obtain explicit owner approval for the next scope. The other five categories only provide interactive fixtures in this proof.

The critical convergence is measured controls → S12 and compliant illustration → S13, then S14 → #119 → owner review. Palette authorisation and actor legibility can delay the illustration path. Start the mapping early. If capacity falls, defer ornament production behind input, type and the actor test, then serialize art. Preserve the finished brass, original illustration, animation and warning comparison in the review build.

### Approved sequence subject to separate release

| Wave | Up to three slots | Why this order |
|---|---|---|
| 1 | S01, S03, S05 | Expose baseline, font and actor risks first. |
| 2 | S02, S04, S06 | Input, role source and quiet background can progress independently after holds clear. |
| 3 | S10, S07, S09 | Unblock controls and establish the brightest overlap. |
| 4 | S11, S08, F01 only if commissioned | Complete the parts and remaining illustration inputs. |
| 5 | S12, S13 | Separate measured layout from native preview rendering. |
| 6 | S14 | Run deterministic package comparisons before integrating. |
| 7 | Existing #119 only | Stage the real controller path, capture, review and reconcile the existing stop. |

The owner approved the sequence for planning only. Check capacity, files and live blockers again. Record actual blocked-by links. Keep manual holds out of Ready even when issue dependencies are clear. Never use the list order as enforcement. No release code has been requested.

## Following milestones

After Interface approval, return with a separate category plan for Display, Audio, Controls, Gameplay and Accessibility, plus remaining Interface fixtures. Preserve study row counts 4/4/5/4/6/5 in category order. Track each simulated option separately from persistence, platform services, remapping, live combat and accessibility integration. Review the completed Settings flow again before requesting wider rollout.

Keep #119 blocking #120 Character, #122 Skills, #123 Journal, #125 Map, #126 Professions and #127 Social. Preserve #120 → #121 Inventory and #123 → #124 HUD. Even after closure clears a board dependency, hold all eight until explicit owner expansion approval. Repeat matched owner review per screen. #115 also requires the busy HUD with three tracked quests, stacked effects and visible danger at zero. Preserve #76, its separate HUD trial and pumping station throughout.
