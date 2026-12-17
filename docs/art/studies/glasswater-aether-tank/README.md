# Glasswater aether tank

Draw this transparent study at **(16, 66)** with 100% parallax, after the
pump and glass riser and before the traveller. The inlet joins the left edge
of the riser's top collar at screen (141, 80). The vessel spans x45–109
and its feet rest on row 225. The outlet pipe passes overhead.

The **Tank** loop has 16 frames at 125 ms each. The 2304×160 strip holds
144×160 frames from left to right. A moving highlight follows the elbow
into the tank. The falling stream stirs the surface and bubbles rise past
the level marks. The level stays steady over the two-second loop.

## Review

At 640×360 the first window read as solid iron above the liquid. Opening
that space to the scenery and adding a small ripple made the inlet visible.
Checked the 16 distinct poses on the motion sheet. Both feet stay fixed
throughout, and two renders produced identical PNG bytes.

Run these commands from the worktree root with the shared environment.

```sh
root=$(realpath ../..)
export PIXELAITE_PX="$root/tools/pixelaite/px/px.lua"
src=docs/art/studies/glasswater-aether-tank/aether-tank.lua
"$root/.venv/bin/python" tools/art/art.py study "$src"
"$root/.venv/bin/python" tools/art/art.py motion "$src" Tank --floor 160 --travel 0 --scale 1 --out /tmp/tank-motion.png
```
