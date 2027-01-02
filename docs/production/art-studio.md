# Art Studio

[Studio overview](https://github.com/users/Nimlos/projects/2/views/1) · [All production](https://github.com/users/Nimlos/projects/2/views/2) · [Owner review](https://github.com/users/Nimlos/projects/2/views/3) · [Approved](https://github.com/users/Nimlos/projects/2/views/4) · [Inventory](https://github.com/users/Nimlos/projects/2/views/5)

Nimlos project 2 tracks visual work. The overview omits individual assets.
Project 1 tracks implementation. The studio project is private, but the
repository, images and issues are public. Use project-owned references only.

Use the [private review desk](art-previews.md) for interactive previews and
revision links in the owner session. Publish only public evidence on GitHub.

## Delivery workflow

1. **Ideas and Concept** — Creative Director checks for an existing delivery
   and records the intended experience, original concept and relevant crops.
2. **Art Direction** — The Art Director inventories reuse, revisions and new
   assets. Set dimensions, palette, timing and anchors before production.
3. **In Production** — Use one fresh artist session per independent asset.
   Run parallel sessions when inputs permit. Keep one subject's frames together.
4. **Director Review** — Assemble at native size, inspect motion and contrasting
   states, send corrections to the artist, and recheck in context.
5. **Owner Review** — Show one assembled result with a comparison and working
   controls when useful. Return feedback to Director Review.
6. **Approved** — Record explicit owner acceptance of the revision. Merge
   editable sources, renders, placement notes and the handoff via PR.
7. **Delivered** — Verify the approved inputs against the merged tree.
   Record the merge commit and close the studio issue. The owner still
   decides when to release the programming card.

## Set 8 · Walk 01 review

The owner selected the [ten paintings](world-map/hunts-8.md) on 2 January
2027. Compare each [animated assembly](../art/plans/set-8.md) with its
painting at `/#world/hunts-8`. Review the featured camera and the guided
return before integrating the routes. Monsters and audio remain deferred.

## Set 7 · Connected routes

Open `/#world/hunts-7` on the private desk to compare each of the
[ten approved paintings](world-map/hunts-7.md) with its
[animated assembly](../art/plans/set-7.md). The owner approved all ten routes on
2 January 2027. Choose **Game playtest** to try their exits in the
connected world. The roster and regional audio are deferred.

## Set 6 · Connected routes

The owner approved all ten [Walk 01 assemblies](../art/plans/set-6.md)
for [connected play](world-map/hunts-6.md#play-in-the-game). Compare the
paintings and walks at `/#world/hunts-6` on the private desk. Choose
**Game playtest** to try their exits in the game.
The roster and soundtrack are separate.

## Copyable delivery issue

Use one issue per screen, scene or character. Set Area, Kind and Status.
Use the labels `studio:art` and `for human` without any implementer.
Put the original image and latest assembly at the top. Link to immutable
repository revisions. Record the full source crop and overlay separately.
Use the [Settings delivery](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/213)
as an example.

```markdown
# Art Studio · Subject and revision

![Concept](COMMIT_PINNED_IMAGE_URL)

Epic #… · Programming #… · [Interactive proof](PROOF_URL)

## Visual goal

## Reuse and asset checklist

- [ ] Record sources, rights, crop, anchors and timing
- [ ] Check the assembly at native size and in motion
- [ ] Resolve director feedback

## Owner review

Reviewed revision, decision, date and changes requested

## Delivery

Merged PR, commit, file hashes, placement notes and remaining programming blockers
```

Add a GitHub blocked-by relation from each programming consumer to the
delivery. Keep unrelated blockers. Check both projects after filing or
editing. The factory project has an auto-add workflow. Remove any extra
factory membership for a newly filed studio issue after checking its
identity and studio membership. Never delete the issue. Closed historical
factory records may remain for traceability. Avoid duplicating an existing
parent or creating a factory worker for an asset checklist item.

## Programming admission

Run `factory/bin/producer art-audit` from the trusted checkout. It reads
the factory project, including open blockers on other projects. The last
column is SHA-256 of the live issue title, a newline and the full body.
A passed art check does not imply Ready. Check ordinary dependencies,
available capacity and review holds with `factory/bin/producer briefing`.

The owner and Producer review the actual scope. Any new illustration,
animation production, recolouring or art direction stays in the studio.
For reviewed work, submit an update to the protected `factory/config.json`
through a PR. Never register a new digest without reading the changed brief.

- In `art_intake` key the entry by issue number. Set `brief` to the audit
  digest and `role` to coder or compositor. For pure code record a short
  `no_art` reason. For approved inputs reference a named `delivery`.
  Use `hold` for an explicit unresolved decision.
- In `art_deliveries` record the approval and merge revision in `approval`.
  Pin the `files` map from repository paths to SHA-256 values. Compare
  them with the approved assembly and the merged tree. Reissue the
  delivery after any visual revision. Keep the programming issue blocked
  during rework.
- Refresh the trusted checkout and restart the coordinator at an idle
  boundary when its code or configuration changes. Check workers separately.
  Fetching a ref does not update an existing worktree. A stale input
  requires reconciliation before the next worker call. Never discard work
  to bypass the hold.

The checks apply to Producer release, manual Ready moves, worker startup
and retries. The legacy art planner still previews inventories offline.
Artist releases are refused. Continue to run the local art tools for studies.

## Migration record · 17 December 2026

- Settings #213 records #197–201 and PR #212. Character #215 records PR
  #214. Keep #120 behind #119. The former Settings prototype controls are
  superseded by the current [Settings handoff](settings/implementation-handoff.md).
- Inventory #216, Skills #217, Journal #218, HUD #219, Map #220,
  Professions #221 and Social #222 are planning issues for #121–127
  respectively. Menu expansion still needs owner approval.
- #44 retains its #50 storyboard. #163 retains the Glasswater owner review.
  Preserve #172 → #163 → #146 → #147. The #211 input hashes cover the
  existing layers and layout only. Neither approval of the integrated scene
  nor a retry follows from this move.
- #119 stays held while #205 and the owner review path remain outstanding.
  Reassess the registered scope before the approved integration round.
