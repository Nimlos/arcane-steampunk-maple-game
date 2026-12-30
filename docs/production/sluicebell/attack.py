"""Undertow. Fade the whole pump on interruption. The grille gulps even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 38147, plank, grit)
    # The brass grate seats in two steps. The widening bellows draw down in pitch.
    g.grain(0, 98, plank, .54, 1.12, 3)
    g.ring(0, 145, 382, 327, .22)
    g.ring(24, 126, 951, 923, .082)
    g.air(41, 472, 706, 211, .135, .68, 3)
    g.grain(500, 94, plank, .39, .87, 5)
    g.ring(500, 154, 283, 208, .21)
    g.air(500, 179, 368, 1200, .11, .77)

    # The chamber empties. Water and loose grit funnel into the intake for 350 ms.
    g.ring(700, 380, 163, 97, .35, 4)
    g.ring(700, 286, 382, 206, .32, 3)
    g.air(700, 351, 233, 690, .18, .34, 2)
    g.grain(717, 234, grit, .56, -.64, 154, 2200, 85)
    for ms in (758, 866, 942, 998, 1033):
        hz = g.roll(225, 412)
        g.ring(ms, 88, hz, hz * 1.72, .097, 4)
        g.grain(ms, 43, grit, .26, g.roll(1, 1.6), g.roll(4, 40), 2800)
    g.ring(1050, 147, 288, 227, .13)
    return g.finish()
