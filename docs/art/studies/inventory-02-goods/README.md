# Inventory 02 · Goods and symbols

![Inventory goods strip](goods.png)

Original Pixelaite drawings for the [inventory study](../../../ui/previews/inventory-02.html).
The local palette builds on the [Character icons](../character-icons/) with
additional shades for blue glass and pink crystal. It awaits owner review.
The drawings use no pixels from the screenshot.

The transparent 504 × 28 strip holds static 28 × 28 cells. For zero-based
index *i*, start at (28 × *i*, 0). Centre each item on its slot. Draw the same
cell at 2× nearest neighbour in the inspection pane. Use the central 14 × 14
at offset (7, 7) for indices 12–17 at native size. Composite with normal
alpha over the slot or tab background. Draw the favourite star and stack
count above the item.

| Index | Content in strip order |
| --- | --- |
| 0–2 | Rosewater Tonic, Aether Draught, Reed Elixir |
| 3–6 | Aether Shard, Sunstone, River Glass, Moth Crystal |
| 7–8 | Sealed Dispatch, Koi Ferry Pass |
| 9–11 | Stripped Cog, Cracked Shell, Dented Bell |
| 12 | Favourite |
| 13–17 | Gear, Consumables, Materials, Quest Items, Junk |

Render from the worktree root with

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/inventory-02-goods/goods.lua
```
