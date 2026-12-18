# Map 01 location markers

![Seven transparent map glyphs](markers.png)

The 140 × 20 strip has seven 20 × 20 cells. From index 0 they show a portal, landmark, Caelbridge, koi ferry, landing jetty, trail reeds and western rail. Use the same cyan arch for every portal. Each drawing occupies at most the central 12 × 12 pixels.

Place each glyph over a dark map circle for contrast. The preview draws selection separately. The colours are a study proposal outside the art lock.

Render from the checkout root with the project environment and Pixelaite available.

```sh
.venv/bin/python tools/art/art.py study docs/art/studies/map-01-markers/markers.lua
```
