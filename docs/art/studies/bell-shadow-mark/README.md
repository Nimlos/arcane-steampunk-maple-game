# Bell Shadow storm bell

Place [the still](mark.png) at screen (0, 0) behind the Traveller. The
566 × 154 canvas includes the windblown red ties reaching the left crop.
The bronze shell spans x = 129–565. The rim and knot stay fixed.

The scene supplies the moving clapper. In the [reference pose](../../../production/bell-shadow/concept-01.png),
the shaft emerges near (392, 39) and the brass weight centres on (488, 102).
Give the weight radii of about 47 and 36 pixels and tilt its long axis
24° up to the right.

The [Pixelaite source](mark.lua) extends the palette locally for the worn
casting, soot, verdigris and red cloth. Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/bell-shadow-mark/mark.lua
```
