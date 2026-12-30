# The drifting orchard

[Scene](scene.json) · [Approved painting](../../targets/floating-orchards-v1.png) · [Area brief](../../../production/floating-orchards/brief.md)

At 640 × 360, follow the lamp awning and waypost (X 0), full-size raft
(X 640), three root shelves (X 1280) and fruit gathered by the last trunk
(X 1920). The waypost and lamps stand in for the growers’ stitched branch.
The [route](../../../production/world-map/hunts.json) snaps the gold bank to
y272, four pixels below the painting brief. The eleven one-way tops leave the bank open
for the walk home. From the waypost, climb two decks to the first root at
y112. The next deck sits 32 px lower between the two high roots. Watch
the orange fall below the second root and check that the splash stays
visible. A 192 px deck leads down to the original three 128 px shelves
at y208, y160 and y208. One more root and a low deck lead into the pool.

The 135 placements use 27 images, including five new orchard studies.
The fixed lagoon starts at y172. Distant trees scroll at 16–42%, small
gardens at 58–69%, fruiting rafts at 75%, footing at 100% and near ferns
at 107%. At X 640 the main hull meets the water at y201. Its inverted
roots are part of the raft image.

Each raft carries its tree and reflection through an eight-second drift.
At X 640 the main raft moves 18 px either way and bobs 2 px. The low
orange drops at 2 s and hits the water at 2.4 s. The ring spreads over
the next second as the smaller fruit bobs up and drifts right. A new
orange fades in on the branch from 6 to 7.5 s. At X 1920 the second
fruiting tree lands its orange at 7.2 s.

The 19 strips use twelve 200 ms frames each. Hanging ferns run at 90%,
impact rings at 150% and the other water effects at 120%, so all repeat
at the eight-second boundary. Collision and jump tests remain for
integration.
