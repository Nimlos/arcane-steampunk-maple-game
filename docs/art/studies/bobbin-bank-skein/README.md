# Bobbin Bank skein rack

Place `skein.png` at (0, 129) on the first screen, after the
[shuttle](../bobbin-bank-shuttle/) and before the glints, grass and Traveller.
Keep both objects at 100% scale and parallax. The feet end at row 239,
just above the path.

The running silk leaves the loop at (52, 168), sags to row 198 and ends
inside the lower eye at (150, 184). These screen positions use the
[scene](../../scenes/bobbin-bank/scene.json) shuttle origin (115, 51).
The rack and thread share one transparent 152 × 112 study. Its local
oak and gold colours match the shuttle.

Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/bobbin-bank-skein/skein.lua
```
