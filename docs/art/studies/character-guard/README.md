# Liora at guard

![Quayside Blade and Harbour Shield](guard.png)

This still tests the first hand combination in the [approved Character assembly](../../../production/character/review/character-120-assembled.html) at native size. The Lua draws each layer directly with Pixelaite. Its local colours are part of the study. The PNG is a transparent composite. Scenery, shadow and interface belong to the surrounding scene.

## Placement

Place the upper left at (72, 76) in a 640 × 360 menu with no scaling. The Lua uses menu coordinates. [guard.json](guard.json) records the drawing order and **local** pixel centres from the upper left, with x increasing right and y increasing down. Add the origin to obtain menu coordinates. The named points describe this still. Both weapons are already angled.

- Ground the rear sole at (146, 274) and the forward sole at (214, 270). Preserve the different contact rows on the terrace.
- The near elbow at (169, 152) leads to the sword grip at (193, 158). The fingers cover the hilt. Check the tip at (231, 85) below the nameplate.
- The far arm pivots at (204, 137). I placed the concealed grip at (231, 145) inside the glove, six pixels left of the shield centre. The shield covers the fingers. Hide the shield layer to review this inferred grip.
- Hide both cape panels together to inspect the stance. The mantle and collar remain with the tunic. The separate satchel and vial preserve the reference appearance while accessory visibility remains open.

Review the face, rim, sweeping hem and contacts at 1×. Check the silhouette behind both columns of focus labels. This study covers one still. Other loadouts, movement and integration need separate checks.

## Rebuild

From a worktree under `.worktrees/` run

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-guard/guard.lua
```
