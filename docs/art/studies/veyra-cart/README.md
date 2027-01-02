# Veyra · The fruit cart

[Visual target](../../targets/veyra-v3.png) · [Pixelaite source](cart.lua) · [Strip](cart.png)

Place the 100 × 64 cart at (1704, 192) with full camera scroll. Hold
frame 0 until the porter pushes. Loop `Cart` for 16 frames of 50 ms
each while moving left at 75 px/s. Each wheel turns once in 60 px.
Follow the ivory inlay on one of the five spokes.

Set the separate 40 × 26 crate at local (30, 14) between the baskets.
Its base rests on row 40. Draw the [porter](../veyra-porter/) in front
at local (93, 0) so his glove meets the handle at (99, 38).

The hubs sit at (20, 54) and (80, 54). Both treads touch row 63 above
the street at y256. The front wheel, centre of the load and rear wheel
pass the [join at x1664](../../../production/veyra/brief.md#listening-to-the-first-playable-street)
at ticks 48, 72 and 96 respectively.
