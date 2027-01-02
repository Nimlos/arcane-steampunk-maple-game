# Veyra · Fruit porter

[Visual target](../../targets/veyra-v3.png) · [Pixelaite source](porter.lua) · [Transparent strip](porter.png)

Draw the porter in front of the [fruit cart](../veyra-cart/) at cart-local
(93, 0). Both layers follow the deck. On the level street his origin is
(cart centre + 43, 192). The glove at (6, 38) meets the handle at
cart-local (99, 38) in every pose. The soles meet row 63 above y256.

`Porter` has 32 left-facing 64 × 64 frames of 50 ms each. Frame numbers
start at zero.

- Loop 16–31 while waiting. He keeps both boots flat as his weight comes
  over the forward knee and the breeze lifts his scarf.
- At the [signal](../../../production/veyra/brief.md), start 0–15 with the
  wheels. The leading boot stays in place as the rear heel lifts. Loop
  once per 60 px of leftward travel at 75 px/s. Each step covers 30 px.
- Return to frame 16 when the next cart stops.
