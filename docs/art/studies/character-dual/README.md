# Liora with the Tideknife

![Quayside Blade and Tideknife](dual.png)

This native still carries the [approved guard](../character-guard/README.md)
into the reverse grip from the [Character assembly](../../../production/character/review/character-120-assembled.html).
The editable Pixelaite source preserves the guard's face, hair, outfit,
cape and stance. Study colours remain local. The PNG has a transparent
background so the terrace and contact shadow can be reviewed separately.

## Placement

Place the 192 × 208 image at (72, 76) in the 640 × 360 menu. The Lua uses
menu coordinates. [dual.json](dual.json) lists layers from back to front and
anchors relative to the image's upper left. Both blades are already angled.

- The sword pivots at (193, 158) and points to (249, 98). Keep the blade
  clear of the face and the other glove.
- The far wrist at (228, 148) carries the reverse grip at (233, 145).
  The pommel sits above the glove. The point at (243, 182) falls below
  the bracer. Draw each set of fingers over its own weapon.
- Keep the boot contacts at (146, 274) and (214, 270).

Check Necklace against the sword and Trinket against the grip. Ring 1
touches the knife tip. Gloves and Pants cross the cape. Both lower label
positions proposed in the guard study clear this still. Check again during
idle motion.

## Rebuild

Run from the worktree root.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-dual/dual.lua
```
