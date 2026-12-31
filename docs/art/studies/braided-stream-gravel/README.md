# Braided Stream gravel bar

[Concept 01](../../../production/braided-stream/concept-01.png) · [Pixelaite source](gravel.lua) · [Transparent render](gravel.png)

Place this 100 × 12 px terrain piece once per landing. Align row 0 with the
floor directly below the Traveller’s soles. Scale the whole bar to each
landing with nearest-neighbour sampling. Keep the gaps between bars open
for the current.

Yellow sand and peach gravel mark the dry top. Short blue-green reflections
pick out the lower edges of the wet stones. These colours are local to the
study. The scene supplies moving water.

To render from the main checkout, run
`.venv/bin/python tools/art/art.py study docs/art/studies/braided-stream-gravel/gravel.lua`.
