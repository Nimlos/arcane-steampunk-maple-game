# Set 2 · First environment commission

The owner selected the ten [regional paintings](../../production/world-map/hunts-2.md)
on 30 December 2026. Each brief pins its approved painting, camera and
footing. The [inventory](set-2.json) separates the first drawing from the
other parts of each view. The [target register](../targets/README.md)
identifies the visual references.

## First pass

Each artist drew one landmark in Pixelaite. Follow the links for the
transparent PNG, editable Lua, timing and attachment notes. Origins refer
to the top left of each canvas in a 640 × 360 view. The post repeats at
two positions. The wave extends past the right edge.

| Ground | First drawing | Camera X | Next assembly check |
| --- | --- | ---: | --- |
| Silver saddles | [Ropewalk wheel](../studies/silver-saddles-wheel/) | 0 | Cover the spoke ends with the hub and cross with rope |
| Shipyard shelves | [Unfinished hull](../studies/shipyard-shelves-hull/) | 0 | Fit the three cradle contacts under the keel |
| Floating stones | [Floating hillside](../studies/floating-stones-slab/) | 0 | Test the crest overlap and match the shadow during drift |
| Drifting orchard | [Raft tree](../studies/floating-orchards-trunk/) | 640 | Fit three stems and keep the opening beneath the root |
| Moving snow line | [Ice blade](../studies/snow-line-blade/) | 640 | Keep dawn visible through the eye when the shore covers the foot |
| Green flood line | [Overflow horn](../studies/flood-line-horn/) | 0 | Fit the feed and brace behind the bell |
| Old waterline | [Mooring post](../studies/old-waterline-post/) | 0 | Run the chain between the inner rings only |
| Cooled flows | [Curling breaker](../studies/cooled-flows-wave/) | 0 | Follow the lip with moving foam and keep the barrel open |
| Storm-bent crowns | [Bent pine](../studies/storm-crowns-pine/) | 0 | Check three crown contacts and the lower bough |
| Drying canopy | [Canopy crook](../studies/drying-canopy-crook/) | 1280 | Attach the lichen and keep the mirror clear |

The ten pictured views account for **239 inventory entries**. These
drawings cover 10 of 168 new pieces. The remaining estimate includes
158 new pieces and 45 adaptations. Check the 26 reuse candidates against
the assembled art before accepting them. A shared source counts once per
view. Extensions across the 53 proposed screens need their own estimates.

## First complete route

[The old waterline](../scenes/old-waterline/README.md) is the first
assembled environment. It uses 28 pieces across five screens. Keep this
inventory as the initial estimate and first-pass record. Use the scene
for actual placements and avoid commissioning completed pieces again.

## Next passes

1. Fit the adjoining parts above. Preserve separate motion, light and
   foreground layers. Give each new drawing or adaptation a fresh session.
2. Add the horizon, ground and major depth layers. Check the Traveller
   against each silhouette and verify the actual placement count against
   the [scene limit](../scenes/README.md#version-1).
3. Assemble the moving elements and foreground cover. Inspect the joins
   in motion at both camera limits. Bring the owner the assembled scene
   before extending the route or integrating gameplay. Handle rosters
   separately through the monster library.

The [private comparison](../../production/art-previews.md#browse-world-art)
shows work in progress. The production board still needs a tracking issue
per ground. Check [Art Studio](../../production/art-studio.md) for existing
work before filing. Once a real tracking issue exists, export that ground's
first pass by setting GROUND to its slug and EPIC to its issue number.

```sh
.venv/bin/python tools/art/landmarks.py /tmp/ground.json --inventory "$GROUND" --epic "$EPIC"
factory/bin/art-plan /tmp/ground.json --out /tmp/ground-review
```

This offline export describes the first assignment for review. Keep its
existing drawing and avoid duplicating the assignment. The other new
drawings and adaptations stay on hold for individual briefs. Neither
command files issues or releases work.
