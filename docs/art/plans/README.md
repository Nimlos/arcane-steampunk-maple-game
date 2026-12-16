# Hunting ground production plans

Ask the creative director to create a hunting ground or the art director to
plan an existing epic. The director coordinates the individual refinement
sessions in that chat. A `director:art` label identifies an epic for people.
The PM continues to watch implementation cards only.

## Preview

The director records the plan as JSON. [Glasswater](glasswater.json) is a
complete proposal using the actual Epic 4 cards. Rebuild the portable preview
from the repository root with

```sh
factory/bin/art-plan docs/art/plans/glasswater.json --out /tmp/arcane-glasswater-plan
```

Open `review.html` for the inventory and expandable briefs. The adjacent
`plan.json` contains the exact publication data. Preview runs offline,
checks registered target digests with the artist launcher and hashes existing
art. Save a version of the inventory for each review. Keep previews outside
the checkout.

Give the inventory an epic number, name, scene slug, registered environment
target and shared view. For [new grounds](../../production/README.md), omit `review` and
`review_blockers`. Copy the generated `epic_checks` onto the tracking epic.
Only supply `review` for an existing human review issue. Preserve any direct links from the
review to numbered artist inputs in `review_blockers`. Include camera stops
and shared placement notes as an array of lines in `assembly` so offline
compositors see them. Carry site-specific owner checks into the final
review with the optional list of strings in `review_checks`. Each asset has a unique name, a mode
and a brief. Specify `issue` to preserve an existing card.

| Mode | Additional fields | Result |
|---|---|---|
| reuse | png | Existing immutable input, no assignment |
| existing | issue, png | Keep the prior assignment as an assembly blocker |
| create | title, png, checks | One new study or refinement of its Backlog issue |
| adapt | title, png, checks, source | A separate study preserving the original |
| hold | reason in brief | Defer this decision and withhold assembly and release |

Use the exact planned PNG path, including case. Use at least two concrete
checks per assignment, one target slug per subject and optional numeric
`blockers` for external approvals. Set `target` on each creature to override
the environment reference. Repeated placements share one inventory entry.
Existing cards retain their previous release state. Record any previously
unreleased work as create or adapt if it belongs in this batch.

## One owner decision

Present all titles, bodies, blockers, existing assignments and the digest.
Concept approval alone does not release work. Once the owner approves the
complete batch for production, the director uses the file-card skill to
file the exact plan in Backlog. Check for duplicate issues first. Preserve
prior decisions and stop on conflicting edits. Add real GitHub dependencies.
The compositor waits for every artist assignment. Record the owner's visual
review after assembly and withhold new integration cards until acceptance.
For legacy plans retain the existing review and its integration dependencies.
Keep existing unrelated blockers and revise the plan if they differ.

For new issues save a JSON object mapping each new card key from plan.json
to its GitHub number. Existing keys such as `#145` resolve directly.
Run the following in the owner session using the owner's authenticated gh
environment and the reviewed inventory and digest.

```sh
factory/bin/art-plan "$inventory" --out "$output" --bindings "$bindings" --release "$approved_sha256"
```

The command checks the owner login, plan fingerprint, roles, Backlog status,
exact text and GitHub dependencies before moving any work. The digest
identifies the plan. It is not a credential. The normal owner attribution,
capacity, blocker and feedback checks remain in effect. Ready cards with
open dependencies wait for the coordinator. Keep the factory checkout
synced before release. Never run this command inside a worker or unattended
PM process. If interrupted after a move, inspect live status before continuing.
Do not reset running jobs or file duplicate cards.

After assembly, use the saved layout and the approved references to review
the scene with the owner. Check motion and camera extremes in `arcane_art`.
Keep integration blocked until the owner accepts the scene.
