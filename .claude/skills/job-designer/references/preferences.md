# Studio preferences from the Machinist

Use these as starting judgements for new jobs. The owner can ask for a
different direction. Carry the reason across jobs. Leave the particular
claw, armour, sound and damage values with the Machinist.

## Find what already exists

1. Read the latest owner instruction, the applicable approved direction
   and any dated decisions about this job. Look for its earlier names,
   studies, review revisions, concept art, listening edits and playable
   versions. Search tracked files and relevant Git history. Leave other
   worktrees untouched.
2. Keep separate records for the **decision**, the **reference** the owner
   judged and **what the current build does**. An approved listening study
   does not verify its in-game edit. If a current build diverges, show the
   consequence and preserve the approved element while testing a fix.
3. For an agreed brief, keep a short note with the scope, decision, reason,
   reference or revision, what it supersedes and the next check. Add new
   feedback to that job first. Carry it across jobs when it expresses a
   general preference, with an example of a justified exception. Keep
   suggestions distinct from owner decisions.

[Studio direction](../../../../docs/studio-direction.md#characters-and-jobs)
starts characters classless, with a permanent job at 10. Later levels
30, 70 and 120 are trial milestones in that document. The
[level 1 expedition](../../../../docs/design/progression.md#first-playable)
and the two temporary rank I Machinist presets answer different questions.
Keep proposals for later branches separate from settled progression.

The following **local study revisions** may be absent from a fresh clone.
If available, inspect the relevant file with `git show`. Check for newer
work before relying on it. If unavailable, use the [family and branch studies](roster.md)
and the [documented trial](../../../../docs/production/game-balance.md#machinist-hunting-trial).
Continue with a labelled proposal. Mention missing material when it
affects the recommendation or what the owner can try.

```sh
git show 938740c:docs/production/adventurers-codex/brief.md
git show 938740c:docs/production/adventurers-codex/skills/README.md
git show 938740c:docs/production/adventurers-codex/skills/marksman.json
git show 0e4dc8f:docs/production/machinist/art-direction.md
git show 0e4dc8f:spikes/snap-shut/README.md
```

At the first revision, substitute the family ID for `marksman`. The
`jobs/` folder covers families and branches, `skills/` compares proposed
signatures and `progression/` explores later forks. Check each option's
status. In particular, three illustrated alternatives need not be three
skills in one kit. The later one-tap Snap and swaps onto monsters supersede
older ideas about manual release and occupied destinations in the trial.

## Defaults to apply without another round of questions

| What we learnt | Apply to the next job | When to do something different |
|---|---|---|
| A single press can still reward aim and spacing | Let the common action work easily on the move. Reserve deliberate timing for extra value. | A drawn shot can justify holding when release changes the target. Try a simple tap on ordinary enemies. |
| Both wheel and grenade needed airborne throws | Check every related move while rising, falling, turning and landing. Try higher and lower platforms. | A stance that channels weight into the floor can require footing. Make the reason visible and show when movement returns. |
| A creature on the wheel was a risk worth taking | Distinguish a dangerous legal landing from a wall, missing floor or solid obstruction. Check contact damage after arrival. | Preserve world collision and encounter boundaries. Give an invalid action a clear response without charging it. |
| The suspended claw and jacket had already been chosen | Carry the defining silhouette and hand gesture from the approved concept into motion at gameplay scale. | Keep individual faces, builds and colours. Preserve the recognisable gap or outline before tiny details. |
| The crab should come from the backpack | Show the source, travel, assembly, active part and finish of a summon. Account for what leaves the body and where it goes. | A magical apparition can form at a distant mark if the caster, mark and reveal explain the connection. |
| The summon and strike each needed weight | Plan separate preparation, release, contact and recovery cues. Test repeated hits, misses and the live mix against the reference. | Use the material and speed of this job. A light action can be quiet. Never promise impact on a miss. |
| Passives felt better once their effect could be followed | Make the trigger and benefit observable. Compare the same action with and without the passive. | A steady benefit can use an honest stat preview when a repeated effect would distract. |
| Simple hunting remained competitive | Let ordinary hunts stay relaxed. Reward deliberate play with safety, selectivity, reach or time to move on. | Elite and boss threats can ask for timing and teamwork. Check a credible defence for this job. |
