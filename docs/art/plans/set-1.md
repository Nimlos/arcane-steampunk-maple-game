# Set 1 · Walkable environments

The owner selected all ten [concept 01 paintings](../targets/README.md#hunting-grounds--set-1)
on 31 December 2026. Compare each painting with the scene at its featured stop.
The owner approved all ten **walk 01** assemblies for the game. Existing level sketches
provided the first 48 surfaces. The added climbs give each screen a place to
pause, with a continuous route below. The simulation tests use a 24 px body
and the gallery shows the 48 px Traveller.

| Ground | View | Screens | Tops | Sources | New to Set 1 | Reused | Placements | Moving | Jumps east / west |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Alder Bank](../scenes/alder-bank/) | 2 | 4 | 8 | 40 | 3 | 37 | 113 | 47 | 6 / 5 |
| [A sheltered clearing](../scenes/root-clearing/) | 2 | 3 | 5 | 35 | 3 | 32 | 89 | 40 | 4 / 4 |
| [A braided stream](../scenes/braided-stream/) | 3 | 5 | 13 | 30 | 2 | 28 | 127 | 67 | 12 / 12 |
| [Grass above the spray](../scenes/silver-grass/) | 4 | 6 | 12 | 21 | 1 | 20 | 95 | 54 | 9 / 8 |
| [Bobbin Bank](../scenes/bobbin-bank/) | 1 | 4 | 6 | 28 | 4 | 24 | 73 | 26 | 5 / 5 |
| [Kite Weir](../scenes/kite-weir/) | 1 | 5 | 10 | 23 | 1 | 22 | 90 | 28 | 8 / 7 |
| [Lantern Fen](../scenes/lantern-fen/) | 1 | 4 | 8 | 22 | 2 | 20 | 89 | 37 | 6 / 6 |
| [Loom Reach](../scenes/loom-reach/) | 3 | 6 | 17 | 20 | 3 | 17 | 136 | 32 | 12 / 11 |
| [Kelp beds](../scenes/kelp-beds/) | 3 | 5 | 9 | 24 | 2 | 22 | 105 | 49 | 8 / 6 |
| [The violet grove](../scenes/violet-grove/) | 1 | 5 | 11 | 28 | 2 | 26 | 119 | 65 | 9 / 9 |

Across 47 screens there are **85 distinct source drawings**, including
19 new studies and 66 existing studies. This pass uses the original
source art for all reuses. Scale, timing, opacity and position are layout
changes. Each animation strip counts once. A source shared between two
routes appears in both rows and only once in the set total. The 1036
placements include 445 animated or moving layers. The original
[253 piece estimate](../../production/world-map/hunts.md#art-estimates) describes
proposed parts across concept views. It does not measure source files delivered.

## What to try

- **Alder Bank.** Climb the alder from the mist side or follow the water home. Watch the corks rise and settle along the branch.
- **A sheltered clearing.** Watch from the low perch, then drop to the leaves. Look for falling water outside the shelter.
- **A braided stream.** Run the bars or take the shallow bed and jump back up. Follow the falling drops from the stone curl.
- **Grass above the spray.** Run below the timber and climb it on the return. Watch the silver wind travel through the meadow.
- **Bobbin Bank.** Practise the short climb before the fork. Look for the light travelling over the shuttle.
- **Kite Weir.** Cross the upper lookout, then choose where to drop. Follow the counterweight beside the net.
- **Lantern Fen.** Take the paired racks across the two pools. Watch the lights in the dark reeds.
- **Loom Reach.** Drop into the gap below the cloth and climb out on either side. Watch the weave catch the last light.
- **Kelp beds.** Circle the fronds and climb the bench before turning. Watch the wave break behind the blades.
- **The violet grove.** Use the lower lane to change sides between the two trees. Compare the rising drops with the falling pollen.

## Verify the walk

The [scene files](../scenes/) list layer order, parallax, placement,
motion keys and clip offsets. The collision tops are independent of moving
props. The native exporter checks every shelf against the visible span,
including platforms made of multiple tiles. Use the commands in the
[review guide](../../production/world-map/hunts.md#refresh-a-study).

Count a landing only when the full body fits on a surface. Start at x80
or 80 px from the far boundary. Hold direction and press jump when grounded
and the distance to the next level or higher edge reaches 48 px, allowing
one 2.5 px simulation step. Repeat with 42 and 54 px. The browser trials
reached all 99 tops each way at all three distances. The table counts
the presses at 48 px. The guided walk visits the upper path going east
and returns below. To test a miss, start 12 px inside either lip and walk
off. A lower shelf may catch the Traveller before the bank. These tests
cover unopposed movement. Revisit pursuit and recovery with a roster.

[Play the connected routes](../../production/world-map/hunts.md#play-in-the-game).
Combat and regional sound remain separate passes.
