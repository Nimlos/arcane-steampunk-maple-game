# Keelward · Winter quay

Visual target: keelward-v1

[The suspended dry dock](../../targets/keelward-v1.png) guides the angled
oak braces, brass collars and twin spillways. [Pixelaite source](quay.lua)
draws [eight opaque 320 × 104 frames](quay.png) in one horizontal strip.

Anchor the first tile at (0, 256) by its top left. Repeat every 320 pixels
at 100% camera scroll. The Traveller's soles meet row 0 across the entire
width. The tide reaches row 44, leaving the foam visible above the HUD at
row 50.

Loop `Quay` at 125 ms per frame for one second. Water spills at local
x = 121 and 278. The outer three columns on each side hold still through
the cycle so adjacent tiles can start at different times.
