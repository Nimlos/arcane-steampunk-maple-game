# Veyra · Freight platform

[Visual target](../../targets/veyra-v3.png) · [Pixelaite source](platform.lua) · [Transparent strip](platform.png)

Draw the 208 × 46 deck at (1664, 256) with full camera scroll, over the
fixed street and behind the [fruit cart](../veyra-cart/). The scene
raises it six pixels at rest. The tread starts on local row 0. The jaw
and two arched supports ride posts at world x1696, x1760 and x1824.

Hold frame 0 until [Edda](../veyra-edda/) gives the signal. Play
`Platform` once for 24 frames of 100 ms each. Frame numbers start at zero.

- On frame 8 the front wheel reaches the stone and the deck is level.
- The jaw slides 16 px left. On frame 12 the bolt meets the seam at
  (1664, 282). Its glint coincides with the [lock sound](../../../production/veyra/brief.md#listening-to-the-first-playable-street)
  at tick 72. The violet lamp turns teal.
- The light settles as the rear wheel clears the seam on frame 16.
  The jaw retracts from frame 19. Frame 23 matches frame 0.
