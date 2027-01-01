# Keelward · Captain Iven

Visual target: keelward-v1

[Captain Iven](captain.lua) watches the suspended dry dock with folded
arms. His white sleeve carries the signal. The brass fan on his coat
echoes the [cradle](../keelward-hoist/).

Place the [transparent strip](captain.png) at (1726, 192) in `city-n03`.
Each 48 × 64 frame faces left. Mirror around the foot anchor (24, 64) to
face a visitor on the right. Both soles stay on row 63 above the walk at
world (1750, 256).

`Captain` has 60 frames of 100 ms each. Frame numbers below start at zero.

- Loop 0–39 for a four-second breath and blink.
- On the practice signal, play 40–59 once alongside the
  [regulator](../keelward-regulator/). The palm reaches full height at
  frame 48, 800 ms in, as the catch engages on regulator frame 28.
  Hold through frame 52. Iven signals without touching the lever.
- Frames 39, 40 and 59 match frame 0, so the two-second response can
  return directly to the idle loop.
