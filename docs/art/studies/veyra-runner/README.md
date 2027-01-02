# Veyra · Bridge courier

[Visual target](../../targets/veyra-v3.png) · [Pixelaite source](runner.lua) · [Transparent strip](runner.png)

A high ochre pack sets the blue runner apart from the
[red scarves](../caelbridge-courier/run.png). The load settles one frame
after the shoulders on each step.

Place the 32 × 24 frames at (992, 123) before travel. Draw at native
size with the [bridge’s](../veyra-bridge/) 80% horizontal scroll.
The foot anchor (16, 24) meets the deck at y147. The winder passes
in front.

Loop the eight right-facing frames of `Runner` at 50 ms each. Move
30 px per cycle at 75 px/s. Frames 1–3 and 5–7 roll from flat boot to
toe on row 23. Both boots clear the deck in frames 4 and 8. Keep
each courier’s animation and travel on the same clock.
