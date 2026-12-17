# Character 03 · Equipment and attributes

The [approved drawings](../../../production/character/review/character-120-insignia-v2.html)
supply the pixel maps and local colours. All 20 rendered cells matched the
reviewed pixels, including transparency. These colours await a Character UI
decision. The Settings exception covers Settings alone.

![Equipment](equipment.png)

![Empty and linked states](states.png)

![Attribute insignia](insignia.png)

[Atlas](atlas.json) maps names to zero-based rectangles in x, y, width, height
order. Centre each 28 × 28 item or state in the slot. Ring 1 and Ring 2 share
the ring drawing. Use the chain for an occupied second hand and the plus for
an empty slot. Keep focus, rarity and text separate. Each insignia is 20 × 20.

The [inspection study](../../../production/character/review/character-120-inspect.html)
adds two 20 × 20 combat symbols for item bonuses.

![Defence shield and Attack blades](combat.png)

Render from the worktree root with

```sh
for sheet in equipment states insignia combat; do
  ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study "docs/art/studies/character-icons/$sheet.lua"
done
```
