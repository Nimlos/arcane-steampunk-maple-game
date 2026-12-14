# First arrival

Four outfit alternatives for one right-facing traveller. Each tagged pose is
a 64×64 frame with a 48 px figure, feet at local y55 and ground at y56.
The pose is a stride held for inspection. No job assignment, combat pose or
production gear anchors have been decided.

| Tag | Test at 1× |
| --- | --- |
| Sunset mantle | Can the gold hem and ponytail stay distinct against the train? |
| Viaduct courier | Does the cap, short scarf and offset satchel read as an adventurer or station staff? |
| Glasswing | Do the pale collar and low split tails leave both boots clear? |
| First crossing | Does the smaller folded collar stand out while the unadorned cape still reads as a beginner’s travelling clothes? |

From the worktree root with the usual art environment, render with
`tools/art/art.py study docs/art/studies/meridian-traveller/traveller.lua`
using the project Python. To review in Meridian, append a layer to a copy of
the scene definition with the following fields. Change the tag for each
outfit and keep the position fixed. The layer belongs in front of the train.

```json
{
  "id": "Traveller",
  "image": "docs/art/studies/meridian-traveller/traveller.png",
  "x": 72, "y": 92,
  "animation": {"tag": "Sunset mantle"},
  "shadows": [[18,56,29,2,"#40283e9e"]]
}
```

The drawing uses the station traveller as reference. Earlier character studies
used simpler faces and blockier clothing. This pass uses an eight-pixel head, raises the belt four pixels and narrows the
shoulders and boots while preserving the original height. These proportions
are a study outside the draft body standard. This test separates the raised
collar from the jaw, the hand from the belt and each outer contour from
the legs. Assess the compact face and the waylight against the moving scene
before locking any costume. A static silhouette cannot verify attack clearance.

## Beginner outfit study

Select the **First crossing** tag for the fourth pose. It borrows the mantle
and ponytail from A and the ivory collar from C. The shorter fold leaves the
profile clear. A violet stitch and a brass pin pick up the colour of the
waylight. The cape carries no rank emblem. This is a proposed starting
outfit, separate from the production body and gear contract.
