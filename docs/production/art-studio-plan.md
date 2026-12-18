# Art Studio implementation plan

Historical planning snapshot. See the [live Art Studio guide](art-studio.md) for current delivery and board rules.

**Decision for the owner** · Start with a read-only pilot using Settings. Reuse its approved work to prove the board, pictures and programming handoff. Use Character for the first live delivery. Keep Inventory as the first fresh art commission after menu expansion is authorised.

17 December 2026 · Proposal · [30-card audit](art-backlog-plan.md) · [Settings approval](settings/art-review-2.md) · [Current concept gallery](../ui/README.md)

## What success looks like

The owner can open one screen card, see its concept and latest assembled result, and identify the programming work waiting for it. Artists can work independently. The owner sees one finished assembly per review round. No card that still requires drawing, art direction or visual approval starts a factory worker. An accepted art delivery never releases a programming job automatically.

The refreshed baseline has 30 Backlog cards, no Ready or running work and two Needs human jobs. The only visible project is Nimlos project 1, the existing factory. No project, issue, label, dependency or factory setting is changed by this plan.

## Board and ownership

Create **Art Studio** as a separate GitHub Project under Nimlos, using the same game repository. Record the returned project ID, owner and number separately from factory/config.json. Match factory project 1 by owner and number. Keep art issues out of factory auto-add rules. Use the existing repository visibility policy, check project visibility separately, and test image access with an intended reviewer.

| Status | Who advances it | Evidence needed to leave |
| --- | --- | --- |
| Ideas | Creative Director | Parent epic, purpose and scope |
| Concept | Creative Director | Chosen concept, scene or screen revision, original images and relevant crops |
| Art Direction | Art Director | Asset inventory, reuse decisions, sizes, palette, anchors and movement |
| In Production | Artists | Editable sources, native renders, checks and assembled draft |
| Director Review | Art Director | In-context review at 1× and in motion, with corrections resolved |
| Owner Review | Owner | Explicit acceptance of a specific assembled revision, or feedback to Director Review |
| Approved | Producer | Merged PR, matching input hashes and a programming handoff |
| Delivered | Producer | Record the merged commit, close the delivery issue and verify downstream blockers |

Use one delivery issue per screen, location or character. Make an asset checklist the default. Use child issues only for work that needs its own assignment, revision history or shared dependency. Keep children in Art Studio with no factory implementer. Aggregate them into the parent review. Use a separate human study for research such as #44. A completed study alone cannot satisfy a runtime art dependency.

Start with Status, Area, Kind and assignee. Use three views, grouped production board, owner review queue and deliveries awaiting merge. Put scope, dependencies and links in the issue. Put the images in the issue body so review works without board thumbnails. Keep a direct link to the repo gallery. Add a fourth read-only report for programming cards waiting on art.

### Example parent · Inventory 02

- **Purpose** — Compare either ring, distinguish favourites and show Junk stack value. Epic #115. Consumer #121. Preserve the existing #120 blocker.
- **Pictures** — Original Inventory 02, relevant uncropped references, exact item crops and latest native assembly. Include an offline interactive comparison when useful.
- **Inventory** — Check reuse of Character gear first. Identify gaps among five tab symbols, stack icons, favourites, Junk and ring states.
- **Review** — Record the Art Director's findings, corrections, approval date and reviewed commit. Keep previous revisions accessible.
- **Delivery** — Link the source directory, checksums, merged PR, merge commit, placement notes and consumer checks. Leave blank until applicable.

## Repository contract

Reuse existing files by path and digest. Keep existing protected targets and the art lock under their current approval process.

| Content | Location |
| --- | --- |
| Original concepts and crops | Existing gallery or targets first. Put new unregistered material in `docs/art/concepts/<slug>/vNN/` with provenance, crop rectangle and tint instructions. |
| Editable art and native PNGs | Existing `docs/art/studies/<asset>/` layout, with README, render command and rights |
| Studio decisions and proofs | `docs/production/<slug>/` for the brief, inventory, offline assembly, native comparison, approval and handoff |
| Input verification | Reuse the [Settings checksum format](settings/approved-art.sha256). Link a reviewed revision plus file hashes to the consuming card. |

Embed commit-pinned repository images in issues. Store an original and any derived crop once. Record coordinates and any overlay separately. Use the actual underlying landscape alongside the assembled reference, as in Settings. Ship regenerated native inputs only. Never copy a concept screenshot into a runtime asset.

A squash merge changes the commit ID. Verify approved file hashes against the merged tree and record the actual merge commit in the issue. An unchanged file survives an unrelated main update. A changed input reopens the relevant art review and blocks affected consumers. Avoid putting a manifest's own future commit hash in that manifest.

## Implementation sequence

Each row is a proposed reviewable deliverable. These are planning units, not filed issues. Keep visual production in the studio.

| Step | Lead and change | Exit test |
| --- | --- | --- |
| 1 · Offline pilot | Producer and Art Director prepare a parent template, board configuration preview and migration report. Use real Settings #197–201 and PR #212. | Show original crop, approved assembly and five matching studies. Dry run proposes no duplicate asset cards and writes nothing to GitHub. |
| 2 · Factory protection | Tools programmer adds a common eligibility check and an audit-only mode. Exercise it on all 30 backlog cards and both paused jobs. | The matrix below passes. Confirm the live coordinator checkout actually contains the merged rule before enforcing it. |
| 3 · Board pilot | Owner session creates the separate project after reviewing a preview of exact changes. Add one historical Settings delivery linked to #212. Verify images and project isolation. | A second run creates nothing. The art issue never enters the factory queue. Existing #119 and #172 states are unchanged. |
| 4 · Live delivery | Producer and Art Director prepare the Character-only PR from the approved branch. Reconcile against current main and replace obsolete Settings instructions. | #120 has an art dependency, the assembly matches the approval, and the handoff verifies after merge. #119 still blocks #120. |
| 5 · Migrate remaining work | Producer creates the remaining parents, connects dependencies and applies the verified safeguard. Run in small, logged batches. | The reconciliation report lists every original card once, every new issue ID and every preserved dependency. No automatic Ready moves. |
| 6 · Operator workflow | Add `.agents/skills/art-studio/SKILL.md` backed by the tested read-only report and explicit preview/apply commands. Update Producer, Art Director and filing guidance. | “Show art backlog”, “Awaiting my review” and “Which programming cards are waiting?” agree with live data. “Start Inventory” checks scope and approval before any changes. |

### Factory protection in step 2

- **Classification.** Use a reviewed, machine-readable section on each implementation issue. Require either an explicit no-art justification or approved input references with source paths, SHA-256 values and delivery evidence. Allow pre-existing deliveries such as #212 through the same checks. Require the Producer to inspect actual scope. A label or keyword search cannot reliably detect a hidden illustration request.
- **Dependency.** Add a real GitHub blocked-by link from the programming issue to each applicable studio delivery issue. The producer currently reads issue blockers even when the blocker lives outside its board. Prove this with a cross-project fixture and a live read before migration. Never add art issues to the factory to satisfy a lookup. Reject missing, truncated or inaccessible evidence.
- **Enforcement.** Share one decision and actionable reason across `factory/lib/factorykit/producer.py`, `board.py`, `rules.py` and the actual worker entry in `loop.py`. Check the approved files on merged main and in the actual worktree before launch. Recheck manual Ready, resume, feedback and retry. Preserve evidence collection, safe status reporting and independent merge review. Keep in-flight work intact.
- **Other entry points.** Update `artplan.py`, its release command, ground planning, filing templates and legacy dispatch paths. Keep inventory previews, rendering and lint available. Prevent artist launch even if a stale plan still requests it. A compositor may assemble approved inputs at agreed positions. A request to choose a new visual treatment goes back to the studio.
- **Safe transition.** While implementation is pending, keep unresolved art in Backlog. After board-change approval, temporarily remove the coder assignment from #120–127 until real blockers and classification are verified. Preserve owner-only release. Never reassign a paused job just to enable a retry.

### Acceptance tests

| Scenario | Expected result |
| --- | --- |
| Artist issue, including old art-plan release or direct Ready | No worker starts |
| Unknown classification, mixed drawing and coding, missing or inaccessible proof | Hold with the missing evidence named |
| Open studio dependency on a different board | Producer and coordinator both block the programming issue |
| Closed art issue without merged assets, stale worktree or changed file | Hold even with no open issue blockers |
| Pending feedback or interrupted run after an asset changed | Preserve job and feedback. Do not relaunch |
| Verified #193 pure input task or #204 with valid inputs | Art check passes. Existing dependencies, ownership, capacity and release checks still apply |
| Owner accepts art before PR merge | Approved only. Programming remains blocked |
| Merged inputs verified, delivery closed, unrelated blocker remains | Delivered in Art Studio. Programming remains blocked |
| Repeat or interrupted migration | Reuse exact issue IDs, preserve links and resume from last confirmed action |

Extend the existing producer, GitHub, rules, board, art-plan and loop tests. Use test doubles for launch and write assertions. Run repository checks and the audit report before production enforcement. Never test a refusal by starting a real job.

## Migration order

1. **Settings** — Use #212 at `b71247c` as the delivered example. Reconcile #197–201 against the merged files before closing the original art cards. Keep links to their history. Preserve #196 for #202 and #204, and the #193, #203 and #205 programming sequence. Keep #119 in Needs human pending integrated proof and owner controller testing.
2. **Character** — Start Approved. The package is on `creative-review-dec16` at `1bfce4a`. Check its diff, palette scope and handoff before a focused PR. Preserve #119 → #120 → #121.
3. **Menu backlog** — Plan separate parents for Inventory #121, Skills #122, Journal #123, HUD #124, Map #125, Professions #126 and Social #127. Start with Art Direction inventory only. Respect the Settings expansion hold. After authorisation pair Inventory with Character reuse and Journal with HUD reuse. Keep #123 → #124 intact.
4. **Existing special cases** — Track #44 as Concept research without duplicating it. Track Glasswater at Director Review through links to #172 and #163. Preserve #172 → #163 → #146 → #147. A missing review packet needs verification before commissioning art. Leave #43, #85–88, #91 and #115 under existing human ownership.

## Cutover and recovery

Before any write, snapshot project IDs, issue IDs, fields, labels, open blockers and revision hashes. Show proposed additions and removals. Check for duplicate issues and reject intervening changes. Create the studio delivery and verify its blocker before retiring any temporary hold. Re-read both projects and compare with the baseline after each batch.

On a mismatch stop writes, keep affected programming work held, and report the last successful action. Reverse only logged changes from this migration after checking for later edits. Preserve issue histories, assets and approvals. If the checker itself fails, pause affected releases and fix the checker before proceeding.

**First review deliverable** — A Settings example card, a mock board, a read-only migration diff and the factory refusal test report. Review these together before creating a live project.
