# Studio production

## Design a new area

Start with the [new continent drawing](world-map/continent.html) and
[terrain brief](world-map/continent.md). Use the [15-region atlas](world-map/regions.html)
and its [brief](world-map/regions.md) to choose a landscape and a small part
of it for a future location. In N02, preserve the
[approved shores of Caelbridge and Glasswater](world-map/caelbridge-sites.md).
Use the [settlement map](world-map/town-sites.html#all) for the
[approved spacing](world-map/town-sites.md#review-record) of eight major
cities and sixteen smaller towns.
Select a pin to copy a brief for one place. Only Caelbridge has a fixed site.
For a regional example, compare [three waterfall forest densities](world-map/forest.html#b-compare)
and preserve the [two approved crossings](waterfall-forest/brief.md#two-independent-crossings).
For journeys between settlements, use [regional loops](world-map/journeys.html#b-overview).
The [travel decision](world-map/journeys.md#review-record) leaves individual links open.
Use the [regional hunting ranges](world-map/levels.md#ordinary-hunts-and-risky-crossings)
to find nearby hunts that suit the same players. For N02, check the
[Reed delta hunting grounds](reed-delta/README.md) for playable levels,
gaps and proposed overlaps before drafting a new ground.
The earlier [route studies](world-map/README.md#earlier-route-studies)
explore possible journeys. Their markers and place counts remain open.

For local routes, use the [side-scroller layout study](level-layout/README.md)
and [compare three blockouts](level-layout/review.html) with the Level
Designer. Check the first approach, retreat and repeated use.

Start every town, hunting ground, interior or other playable location with
`$creative-director`. Save the concept in `docs/production/<slug>/brief.md`.
Keep design conversations and open questions off the project board. Link
approved references and use the existing game and art direction workflows
for changes to system documents or the art lock.

Before commissioning a town or city painting, write down [how the place
should feel](settlements/city-feel.md). Give the artist a moment from
daily life, what changes on a return visit and a visible test for that
feeling. Share it in the area brief. Review each picture at 640 × 360
without captions. If it misses, name the specific moment to change, keep
what worked and ask the same artist for another pass. Save the original
for comparison and bring the recommendation to the owner.

As soon as the player’s purpose and rough route are clear, the Creative
Director brings in `$audio-director`. Share the brief, neighbouring areas,
landmarks and likely player actions while the concept can still change.
Include the Audio Director’s proposal in the concept review with the owner.
Record open choices separately from approved decisions.

The Audio Director writes an **Audio** section in the same brief using the
[audio guidelines](../audio/README.md). Walk the route in both directions.

- **Arrival and departure.** What identifies the place? Describe how music
  and ambience carry over, change or fall silent at each boundary.
- **Landmarks and actions.** Name the sources players hear and the events
  that trigger effects. Which signals must cut through the busiest mix?
- **[Surfaces underfoot](../audio/README.md#movement-and-surfaces).** Mark
  the materials along the route, including where a jump can start on one
  and end on another. List contact sounds to reuse and any gaps in the
  library. Which surfaces should players recognise in a blind comparison?
- **Return visits.** What repeats, varies or stays quiet? Identify sounds to
  reuse and any new cues needed. Give the team a listening check for a repeat visit.

For example, can a player hear the ferry latch over a crowded town quay?
On a hunting ground, can they tell a landed blow from taking damage while
the reeds rustle and the music loops?

Revisit the affected sounds with the Audio Director when routes, encounters
or interactions change. When the owner commissions new sounds, use
[one brief per cue or effect](../audio/README.md#brief-one-cue) and a fresh
session for each. Keep listening reviews private.

## Hunting ground production

For `$creative-director create a hunting ground`, start with the area brief
above. Record the region and suggested hunter levels separately from
the enemy levels and ranks. Keep individual ranges provisional until
reviewed. The following steps cover commissioning and building the ground.

### Current route pass

Finish the routes and the Monster Library before populating new hunting
grounds. Review terrain, landmarks, camera movement and the return trip
with the Traveller alone. Keep encounter ideas in the brief for the
later roster review. Defer sound production. For future arrangements,
record how the location draws on its [regional soundtrack](../audio/music-guide.md#regional-soundtracks).

### From concept to walkable preview

Use [Pools in the ferns](fern-pools/brief.md) as the example for a new
hunting ground. Choose the length, routes and asset count for each place.

1. **Choose the view.** From the world map, identify the approaches and
   where friends might meet. Review one environment concept with the
   owner at the 640 × 360 gameplay scale. Use the Traveller for scale,
   explore one to three oversized landmarks and leave room for encounters.
2. **Build the first screen.** Once the owner approves the reference and
   requests artwork, have `$art-director` break it into reusable parts.
   Assemble the silhouettes and playable surfaces first. Add depth, motion
   and smaller details in passes. Check the original concept beside the
   pixel scene at 1× between passes.
3. **Extend the route.** With `$level-designer`, place the first view on
   the route and plan what changes as the camera moves. Reuse the kit,
   then commission missing pieces for landmarks, landings and joins.
   Report unique assets, new or adapted pieces and placements separately.
4. **Walk it both ways.** Use the Traveller and current movement tuning.
   Try each approach, optional climb and recovery after a missed jump.
   Check the views between stops for seams and obscured landings. Can
   players find their meeting place on the return trip with guides off?
5. **Review from the map.** Link the concept, pixel scene and walk from
   the same [private world map entry](art-previews.md#browse-world-art).
   Offer a guided walk and manual controls. Verify the links and controls
   on desktop and phone layouts. Record the owner's decision against the
   exact revision. Keep final scene approval and gameplay integration
   separate from approval of the concept.

### Select monsters

The owner can approve a hunting ground environment with the roster open.
For every ground, [review the roster separately](monster-library/README.md#select-a-hunting-ground-roster).
Search the [Monster Library](monster-library/) first. Record form links,
placements and any gaps in the shared brief. Review the roster in context
with the owner before production.

### Art Studio

Use [Art Studio](art-studio.md) for visual work. One human-owned delivery
blocks its programming consumers until the accepted sources reach main.

### Studio brief

| Lead | What the next person needs |
| --- | --- |
| Creative Director | Player experience, concept, landmarks, creature sheets, approved decisions and open questions |
| Game Designer | Encounter loop, contact and attack rules, damage, HP, rewards, respawn and playtest expectations |
| Level Designer | Scaled map, traversal limits, camera stops, patrol bounds, spawn points, safe areas and exits |
| Art Director | Registered references, anchors, animation clips, placement and the [art inventory](../art/plans/README.md) |
| Enemy Designer | Selected forms, encounter cues, behaviour, animations and contact areas |
| Audio Director | Music and ambience along the route, sound effects and their triggers, mix priorities and listening checks |
| Technical Director | Existing systems to reuse, new code or data, dependencies, verification and integration order |
| Producer | Current milestone, tracking epic, linked assignments, outstanding decisions and evidence |

The owner decides when to commission the ground. At that point the Producer
reuses or creates one tracking issue with the owner's authorization. Keep it
outside the factory queue, without an implementer label. Reuse an existing
parent if the ground is already tracked. Do not move an epic to Ready.
Work on art, audio and gameplay can proceed independently as their inputs settle.

### Prepare the batches

1. The Art Director runs `factory/bin/art-plan` with the commissioned epic.
   Review the generated artist and compositor proposals together. Put
   `epic_checks` on the epic. Keep art assignments on the studio board.
2. Ask `$technical-director plan <slug>` to prepare
   `docs/production/<slug>/plan.json`. Copy the structure of
   [the fictional example](example.json). Run this offline example to see
   a proposed route, a design question and a withheld integration.

   ```sh
   factory/bin/ground-plan docs/production/example.json
   ```

   Use a positive epic number. Each decision is null until explicitly accepted,
   then a short evidence reference such as an owner comment and approved revision.
   Clear affected decisions when the underlying work changes. The preview
   trusts these references. It cannot grant approval or verify the evidence.

   List work in prerequisite order using unique keys. Include the issue number
   for existing work, including art and assembly. For new coder work use
   `gameplay` for independent simulation, map or data work and `integration`
   for anything relying on the final scene. Supply `after` as a list of earlier
   keys. Use `question` to hold an unresolved task and all its dependents.
   Replace it with a summary, design link or brief, checks and exclusions once
   resolved. Use an optional `decisions` list for the decisions section of $file-card.
3. Present the exact proposed titles, bodies and blockers. Keep each PR small
   enough for one worker to verify. File only the owner's approved proposals
   with $file-card. Resolve local keys to real GitHub dependencies, record the
   resulting issue numbers in the plan and rerun the preview. Never file
   example data, studio holds, manual checks or an existing issue again.
   Filing and moving to Ready are separate owner decisions.

### Track and accept

Use `$producer ground <slug>` during a briefing. Refresh from the current plan,
art inventory and live children. Maintain the checklist above the coder previews
in a clearly marked section of the epic. Use GitHub task references for child
issues so their checkboxes follow issue closures. Preserve unrelated text,
review history and completed tasks. Verify merged PRs before reporting completion.
With authorization to maintain the epic, update only this section when changed.
Otherwise return its proposed diff. Never infer owner decisions from issue status.

After assembly the owner reviews motion, camera extremes, readability and
placement at native scale. Record the accepted revision under `scene`. Only
then propose scene integration. If the scene changes, recheck approval before
filing or releasing. Test the integrated build on controller and record the
outcome under `playtest`. A failed review stays open with observations and
can lead to an approved fix. Keep legacy reviews and their blockers in place,
including Glasswater #163 before #146. Never automatically close a review.

The planner runs on demand and writes only to stdout. The Producer maintains
the epic during sessions. No background service or change to PM permissions
is required.

## Studio art reviews

Once the owner settles the concept and scope, agree on shared dimensions,
palette, placement and motion timing. Give each artist one asset in a fresh
session. Run independent commissions in parallel. The Art Director reviews
the pieces in context, sends specific corrections directly to artists and
checks the revised assembly at native scale and in motion.

Bring the owner one complete composition for final art approval. Include
working preview controls where interaction affects readability. Escalate
earlier only when the work needs a new direction or a decision reserved for
the owner. Keep existing factory dependencies, integration reviews and
physical playtests separate. See the [Settings example](settings/art-review-2.md).
