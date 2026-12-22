# Caelbridge and the first expedition · production proposal 1

**Owner decision.** Should we test the [layout](layout.md) and
[encounters](gameplay.md) together as one reversible solo trip? The
[concepts](brief.md) are approved. All placements, rules and assignments
below are proposals. Commissioning remains a separate decision.

## Why this route

Give the player one clear invitation at a time. Follow the pennant, walk
aboard the koi, find a first hunting spot and decide how far to go.
Make the return useful. Three Dewclaws earn the first skill choice, the
Orchard gives Sweep two targets, and the ram offers a reason to try Heavy
Strike. A player who wants neither fight should still reach the lookout.

| Route | What it tests | Cost |
| --- | --- | --- |
| **Station to Sluice and back** | Whether a newcomer reads the ferry, finds a hunt and chooses to go back to it | Returning from the lookout requires another ram crossing or recovery on defeat |
| Branch after Reedbank | Whether the player chooses the harder hunt independently | Two distinct outward paths, destination cues and additional return tests |

Use the linear trip for this test. Count wrong turns, attempted interactions
with scenery and missed jumps. If players resent repeating the crossing or
cannot tell which hunt suits them, compare a fork before adding more content.

## What changes from the paintings

- Start on the platform. Keep the Commission approach open for a later
  quest pass. Use the pennant arch for the quay. The fountain marks recovery.
- Preserve the full fork and enlarged hull in the terminal panorama. Match
  the two boarding thresholds with the same ship. On the smaller pier the
  prow reaches farther across the frame. Check that the open water still reads.
- Make the cabin walkable during the three-second countdown and ten-second
  trip. Only the windows move. Test boarding and alighting with Up. The
  tea cart, telescope, market, lift, ladder and root door are scenery.
- Fit Reedbank's high detour into one vertical view. Lower the first Orchard
  shelf to 48 px above the path. Fit the ram into a 40 × 32 body. The
  flat test cleared it both ways at the turn. Test the actual ledges,
  return route and HUD on a controller before accepting them.

## Order and ownership

1. Record owner decisions on layout and gameplay against a revision.
   At commission have the Producer recheck live work, reuse or create a
   human tracking epic per commissioned ground and agree who tracks the
   shared city and ferry work. Keep shared cards in one place. Link the
   three hunts to shared prerequisites. Keep all tracking outside Ready.
2. Start the gameplay proof with the data reader and input. Follow the
   [dependency order](work.json) through the eight-map blockout and replay.
   Compare the two-way no-hit run, defeat recovery and repeat hunt. Retain
   the existing pumping-station test. See [engineering](engineering.md).
3. In parallel after commission, take the [inventory](art.json) to Art
   Studio. It proposes eight creations and seven adaptations. Keep the
   earlier sources intact. Reuse 36 inputs across scenes, counting repeated
   uses. Recheck the locked ochre ramps against the greener concepts.
   Select the dormouse and ram independently. Settle the vein reveal.
   Link the plaza vista to the quay, and the new ferry to the landing.
4. The preview includes assembly drafts for Station, Plaza and Cabin.
   Five other assemblies wait for the inputs above. Rerun after each hold
   clears. Require all approved inputs and one owner review per assembled
   scene at native scale before integration. Bind the exact delivered
   revisions and dependencies first. The ten integration entries describe
   future scope. They remain withheld.
5. On the tracking epics record the controller test in boxes and again
   with art, the return journey, handheld readability, and any untested
   devices. Keep scene approval and playtest acceptance separate.

## Existing work checked on 20 December 2026

The open Glasswater work under #87 and #88 covers the pumping station.
Preserve #163 → #146 → #147. Check the adapter from #146 before integrating
this route. Reuse the delivered Meridian, wetland, motion and Dewclaw
studies listed in the inventory. Keep #125 for atlas inspection and
#126, #127 and #243 in their existing scopes. No matching trip assignment
surfaced. Refresh the issue search before filing.

## Rebuild the private review

From the worktree root run

```sh
python3 docs/production/caelbridge-expedition/review.py > /tmp/caelbridge-production.html
```

Open the export directly. Markdown notes use markdown-it-py when available
and remain readable as source without it. The review validates exits,
geometry, assignments and target hashes. [plan.json](plan.json) deliberately
has no issue binding. Both offline compilers require a positive epic, so
the builder uses the [fictional example](../example.json) number only in
temporary files and removes it from the review. The ground planner holds
every task. Expand each proposed title to inspect its draft text and local
prerequisites. No preview grants approval or changes a board.

After commissioning, split the shared work and grounds, enter real epic
and dependency numbers, add accepted evidence and rerun the planners
according to [studio production](../README.md). Review exact changes before
filing. The owner controls Ready.
