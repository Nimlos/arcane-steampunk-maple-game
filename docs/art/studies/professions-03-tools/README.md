# Professions 03 · Tools and recipes

![Professions symbols](tools.png)

Original static Pixelaite drawings for the [Professions study](../../../ui/previews/professions-03.html).
The proposed local palette follows [Inventory goods](../inventory-02-goods/)
and [Character icons](../character-icons/). The concept informed the subjects
and colours. No screenshot pixels are embedded.

The transparent strip measures 792 × 24. Take a 24 × 24 cell at (24 × i, 0)
for zero-based index i. Centre on (12, 12) with normal alpha over the slot
before drawing text. In compact rows, indices 0–5 and 25–32 fit a 16 × 16
crop from (4, 4) within the cell. Use whole-number nearest-neighbour scaling
for larger previews. Match recipes by name because several share a colour.

| Index | Content in strip order |
| --- | --- |
| 0–5 | Marsh Rose, River Glass, Aether Shard, Sunstone, Copper Ore, Reed Silk |
| 6–9 | Rosewater Tonic, Aether Draught, Reed Elixir, Starlight Cordial |
| 10–13 | Willow Balm, Canal Mist, Ember Tonic, Twilight Elixir |
| 14–16 | Glass Bead, Violet Ring, Aether Pendant |
| 17–18 | Brass Gears, Mist Goggles |
| 19–20 | Glowstone, Tide Rune |
| 21–22 | Silk Wrap, Mistweave Cape |
| 23–24 | Copper Ingot, Harbour Shield |
| 25–31 | Gathering, Alchemist, Crystallier, Artificer, Runewright, Threadweaver, Aethersmith |
| 32 | Trainer lesson |

Render from the worktree root with

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/professions-03-tools/tools.lua
```
