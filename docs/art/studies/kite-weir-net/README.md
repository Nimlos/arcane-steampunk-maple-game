# Kite Weir fishing lift

The [approved painting](../../targets/kite-weir-v1.png) guides the first
bridge at camera x0. Place each 410 × 235 frame at world (190, 6), behind
the deck and Traveller. Use 1× scale, full scroll and normal alpha. The
foot at local (362, 234) meets floor y240. The lowest braid reaches screen
y165, leaving 26 clear rows above the standing 48 px Traveller.

The [horizontal strip](net.png) holds 12 frames of 200 ms each in
`Loop`. Play at 40% speed for the [six-second swing](../../../production/kite-weir/brief.md).
The [Pixelaite source](net.lua) keeps the derrick fixed. The bridle and
net pivot around (187, 33) while the flask swings the other way from
(387, 57). The flask hangs upright from a swivel and the liquid follows
a little later. Frames 4 and 10 show opposite extremes. Add falling drops
and the deck in the scene.
