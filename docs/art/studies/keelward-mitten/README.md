# Keelward · First in line

[Visual target](../../targets/keelward-v1.png) · [Pixelaite source](mitten.lua) · [Transparent strip](mitten.png)

Place this left-facing child at (576, 192) with full camera scroll.
Each 48 × 64 frame has its foot anchor at (24, 64), world (600, 256).
Both boots stay on row 63 as the child leans back to look up.

Start `Mitten` and the [basket’s](../keelward-basket/) `Pies` together
with zero offset. Each strip runs for eight seconds, 80 horizontal frames
of 100 ms. Frame numbers start at zero.

- **0–39** The child watches the basket descend and dips at the knees.
- **40–45** Once the basket stops, the elbow opens and the mitten rises.
- **46–50** The child holds the queue. The mitten reaches world (589, 218),
  six pixels above the rim. Pixel (588, 218) stays clear of both drawings.
- **51–56** The hand comes down with a smile.
- **57–79** The child looks back up as the basket rises. The bobble settles
  a beat after the shoulders. Frame 79 matches frame 0.
