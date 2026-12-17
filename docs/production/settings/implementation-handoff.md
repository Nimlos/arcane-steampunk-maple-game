# Settings 01 · Implementation handoff

16 December 2026 · [Approved plan](production-plan.md) · [Issue drafts](proposed-issues.md) · [Review evidence](review-checklist.md)

These contracts make independent assignments possible from a clean checkout. They preserve the six planning decisions. The first three packages can be built independently. No card needs to read a sibling worktree.

## Approved Interface art · 17 December 2026

Use the [Raised shore assembly and five source studies](art-review-2.md)
at `27fff2e` for visual comparison. Regenerate the artwork from the Lua
sources. Keep the turf at local y 106, the contact shadows under planted boots
and the enemy warning above the player effects. Compare the daylight plate
with its tinted appearance in the assembly before judging contrast.

### Programming handoff for #115

Once the art PR lands, check the worker checkout against the
[approved source and render hashes](approved-art.sha256). From the repository
root run `sha256sum -c docs/production/settings/approved-art.sha256`.
Regenerate the required studies with the art runner and repeat the check.
Each source directory contains the Lua, native PNG and slicing notes.
The five studies already contain the approved art for #197–#201.

| Consumer | Approved inputs | Runtime destination |
| --- | --- | --- |
| #202 · Cabinet | [#201 trim](../../art/studies/settings-01-trim/) and #196 roles | `internal/uiparts/settings/` |
| #204 · Combat preview | [#197 plate](../../art/studies/settings-01-plate/), [#198 wave](../../art/studies/settings-01-wave/), [#199 orbit](../../art/studies/settings-01-orbit/), [#200 warning](../../art/studies/settings-01-warning/), [#195 mapped traveller](traveller-mapping/report.md) and #196 roles | `internal/uiparts/settings/preview/` |

For #204, compare at 1× with the [approved assembly](review/settings-01-assembly.html).
Start with effects off and verify footing through the 108-tick loop. Match
the muted lake behind the actors, keeping the tint off the actors and effects.
Draw the warning last. At tick 21 compare default, isolated and full effects
with the same pose held under pause and either accessibility reduction.

#203 combines #193 input, #194 metrics and #202 parts. #205 checks #203
and #204 together before the #119 integration review. Keep #119 on its
existing human hold. Record playable and handheld results separately in the
[review checklist](review-checklist.md).

## S01 and S02 · Draft and input boundary

Use internal/menu/settings for the pure model and action reducer. Leave internal/menu/menu.go, fixture.go, layout.go, scenario_test.go, cmd/game/menu.go and existing scenarios to the integration owner. S12 can add dedicated Settings layout files without activating the route. Keep one source of truth for the draft, current baseline, pending destination, modal return focus, dirty categories, input repeat and preview state. Do not copy the prototype's pre-Apply history.

Use these stable category and row keys in display order. Qualify row IDs as category.row. The [approved fixture study](../../ui/previews/settings-01.html) supplies the choice labels and defaults. Set both reductions off for the deterministic default comparison. Mark simulated options in the evidence.

| Category ID | Row IDs |
|---|---|
| display | resolution, window_mode, ui_scale, brightness |
| audio | master, music, effects, ambience |
| controls | prompts, vibration, jump, interact, dead_zone |
| gameplay | damage_numbers, auto_pickup, loot_filter, interactions |
| interface | self, party, others, minimap, quest_tracker, chat |
| accessibility | colour_cues, reduce_flashing, text_size, screen_shake, reduce_motion |

Never key focus or status by visible text. The initial focused ID is interface.self. An empty category keeps focus on its plate. Store the last row ID and native vertical offset by category. S02 owns semantic button transitions and a prompt profile. Only #119 samples real devices. Keep controller and keyboard mappings aligned with Technical 1.

### Portable regression vectors from the #119 comparison

Each row starts independently on Interface at 100/70/30 Applied unless stated. A tap includes a release before the next tap. The tests below replace stale prototype expectations. They require no checkout of the factory branch.

| Input | Expected result |
|---|---|
| Left twice, A, Left twice, X, X | Draft and baseline both 90/70/30 after first X. Second X disabled. Focus unchanged. |
| Left at tick 0, held through ticks 20, 21, 26, 27 | Self 95, 95, 90, 90, 85 respectively. Party and Others unchanged. |
| Hold Left to 0, Down, hold Left to 0, Down, hold Left to 0, X | Edited 0/0/0 before X. Applied 100/70/30 after X. |
| Left, B, Down, A, Down, Right | Self 95, Reduce flashing On. Both categories dirty. Still at tick 21. |
| Continue previous case with X then B, Y then B | Cancel starts selected in each modal. Both edits and invoking focus survive. |
| Continue with confirmed Y | Only Accessibility resets. Self 95 remains edited. Manual pause unchanged. |
| Edit, request next tab, fail Apply and leave, retry successfully | Before retry preserve draft, destination and error. On success leave exactly once. |
| Edit, request close, disconnect, reconnect, B | Restore the invoking control and draft. No leaked command or implicit discard. |

## S03 · Verified font inputs

The local file /usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf matches fonts-liberation 1:2.1.5-3build1 and the Technical 1 SHA-256. The package copyright file /usr/share/doc/fonts-liberation/copyright has SHA-256 f32df582a2aab128c07b2f7e36e7b928dc5f6bd82657b905c04f91459f9e5cf9 and includes the SIL OFL 1.1 text. Verify both before copying to the delivery package in S03. Runtime lookup is prohibited.

An isolated copy of the root module with only a text/v2 import added compiled with GOPROXY=off and a fresh build cache on this host. The module cache supplied the following four additional indirect requirements. Keep Ebitengine v2.10.6. S03 owns module sums, binary embedding and distribution notices.

| Module | Version |
|---|---|
| github.com/go-text/typesetting | v0.3.5 |
| github.com/srwiley/rasterx | v0.0.0-20220730225603-2ab79fcdd4ef |
| golang.org/x/image | v0.45.0 |
| golang.org/x/text | v0.41.0 |

## S04–S13 · Rendering boundary

S04 supplies named Settings roles and input validators. S05 supplies a comparison only. S06–S10 supply original deterministic sources. S11 owns native skin primitives and the trim packer. S12 owns measured layout and hit geometry. S13 owns the validated preview packer, phase selection and draw order. Do not edit the existing shared atlas or combat clock. S14 exercises the stable inputs below before #119 routes the live menu.

| Producer | Consumer and data |
|---|---|
| S02 | S12 consumes a read-only snapshot of focused ID, category memory, values, statuses, prompt profile, availability, modal and failure. S13 receives tick modulo 108, manual pause, both reduction flags and three integer percentages in self/party/others order. |
| S03 | S12 uses advance, line height, ascent and descent at the requested style and size. Test with fixture metrics and verify actual ink using the pinned face. |
| S12 | #119 draws positioned text, piece states, clips and hit rectangles in integer native coordinates. Use the same geometry for pointer input. Clip the list to 211 px. |
| S13 | #119 passes the native destination at (371,80), validated art handles and preview inputs. Freeze phase at tick 21 when paused or reduced. S02 resumes from the visible phase. S13 never advances the model or simulation. |

## Existing #119 · Integration hold

At the check, origin/main was 4e64f69 and the preserved job tip was 9c3f9de. No matching branch PR surfaced. The nine prototype paths have no overlapping main edits since their merge base c85a1d81. Recheck after the prerequisites land. Preserve the controller scenarios in scenarios/ui-menu-lists.json and scenarios/ui-menu-sizes.json and the test coverage for starting values, independence, clamps and enemy isolation. Rework internal/menu/settings.go and settings_test.go expectations against S01–S02. Remove the temporary meter path and obsolete Preview row when connecting the read-only frames. Recheck ui-menu-navigation, Gate and gameplay suppression.

The factory reuses an existing worktree after fetch. Fetch alone does not integrate new main content. The PM cannot produce candidate evidence by recording a review retry. After S14, the integration owner must verify the latest base and reviewed package revisions, reconcile in the authorised candidate branch, run the real game and present an unmerged build. Preserve the human stop and use the review checklist before recording any outcome. Do not modify the job directory, supply feedback or move the card during preparation.

## Original artist brief · One native Settings reference

Use the approved #114 Settings study in the original 640 × 360 Still pose for S06–S10. The registered ID is settings-01-interface-v1. The native canvas capture from the preserved second round of #119 has SHA-256 dce7e1004a74cd6351e3c1db4b50697f443aa79382cee4a6f3e8b59ac4e8bf7f. It is an original project comparison reference only. The footer bindings are historical. Never ship this image or source production pixels from it.

The five artist drafts passed offline UI staging and visual-target checks. The trusted registry on main must still contain the approved file and hash before filing. Artist workers see the UI archive, assets, study sources and the attached target. Include the relevant dimensions, role values, output paths and tests directly in each issue. The department packet alone is insufficient in the isolated worker.

| Assignment | Native source output | Alignment check |
|---|---|---|
| S06 | plate, 246 × 122 opaque | Static field with quiet footing at y 106 |
| S07 | wave, 14 frames of 128 × 96 in a 1792 × 96 strip | Frame 7 at actor origin minus (24,16) |
| S08 | orbit, 12 frames of 64 × 72 in a 768 × 72 strip | Centre (32,36) leaves space at maximum radii 26/31 |
| S09 | warning, 246 × 122 transparent | Badge at (123,83), lower perimeter inside rounded window |
| S10 | trim, 256 × 128 transparent | Four 32 px bands for corners and rules, symbols and keycaps, shoulders, footer. Preserve independent end lighting. |

Use docs/art/studies/settings-01-NAME/NAME.lua with matching PNG and README.md. For the new sources the art runner produces horizontal frame strips. S11 and S13 consume regenerated assets with explicit slice and pose checks. Scope B to Settings surfaces, identifiers, skills and danger. Preserve world-only eligibility for actors and scenery by keeping the 16 roles separate from the world list. The [protected role table](../../art/style-guide.md#settings-01-ui-palette-b) supplies the source for S04.

The working main checkout was behind the fetched baseline at inspection. Before starting any worker, check the trusted checkout has the merged packet and registry and that the worker's base contains the intended input hashes. Never substitute the main checkout's older atlas for the verified 4e64f69 input.
