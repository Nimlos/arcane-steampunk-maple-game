# Map 01 world terrain

![World map study](world.png)

Place this opaque 468 × 268 study at (10, 40) on the 640 × 360 menu. The western rail terminus and Caelbridge sit at local (106, 126) and (297, 92). Draw the route above the viaduct with quadratic control point (201.5, 61), then add the two interactive markers and labels. Other buildings are decorative.

The coastline, mountain ranges and local palette are proposals for owner review. The project atlas in `docs/ui/previews/images/atlas.png` informed the composition. Every pixel comes from the editable Lua source. The layer is static.

From the main checkout, render with `.venv/bin/python tools/art/art.py study docs/art/studies/map-01-world/world.lua`.
