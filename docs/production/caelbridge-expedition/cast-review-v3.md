# The people of the koi line beside the Traveller

**Caelbridge playtest · Cast revision 3**

The owner approved the [conductor](../../art/studies/caelbridge-conductor/)
beside the playable Traveller in study `9c289e7`. Central Station now uses
that drawing. Each of the other 17 people has a new drawing by a separate
artist session using the [Traveller guide](traveller-npc-guide-v1.md).
The full cast is ready for owner review.

The [revision 2 roster](cast-review-v2.md) lists all 18 anchors. All 18 live
asset paths stayed the same. The approved conductor moved from the
comparison folder to the station sprite folder without pixel changes.
The cabin and exterior windows still share the same six people. The
dialogue, signs, landmarks and input ranges are unchanged.

## Review in play

Start at 640 × 360. Use [the playtest instructions](playtest.md) for controls
and the offline build. In the private review, choose a name to see a game
frame and the old drawing beside the Traveller and the new drawing. The
counter figures are raised to standing shoulder height for that comparison.
Use **Before** and **After** to check placement in the scene.

| Stop | What to check | Replay frame |
| --- | --- | --- |
| Central Station | The conductor looks across his ledger at the Traveller. The mechanic leans against the handwheel with both gloves on the rim. | `contract/conductor` |
| Founders’ Plaza | The florist and fruit seller frame the left arch. The courier leans into the delivery. Compare the clerk's quill with the surveyor's plans. | `city/market`, `contract/offer` |
| Koi Ferry Terminal | The ticket clears the booth. The singer's feather, the porter's pack and the usher's glove separate the three silhouettes. | `outward/terminal`, `outward/boarding` |
| Aboard the Koi | Check both hands on the cup, the pair on the bench, the purser under the gauge and the observer at the eyepiece. | `outward/windows` |
| Both berths | Look through the windows for the same people at 40% scale. Judge the silhouettes here and their faces inside. | `ferry/windows`, `ferry/landing` |
| Glasswater Landing | The steward's open hand and loop of line stay clear of the Traveller as the report opens. | `contract/report` |

The [replay files](../../../internal/expedition/testdata/) use the station start
for `city`, `outward` and `contract`, and the terminal start for `ferry`.
The frame name follows the slash. Use matching frames from `9c289e7` for a
before and after comparison.

These are single poses. The conductor, Commission clerk and pier steward
remain the three speakers. No animation, additional interactions or changes
to the shared art lock are part of this pass.

## Verification

The native and browser builds contain all 18 final renders. Across 11
matching 640 × 360 frame pairs, every changed pixel fell within the cast
layers. This includes the six figures visible through the glass at each berth. Both hands
reach the existing porcelain, and the observer's eye meets the brass
eyepiece. The crew inside the windows reads best by pose and colour.

The offline review and game were exercised in Chromium. Hardware controller,
Safari and Switch display checks remain open.
