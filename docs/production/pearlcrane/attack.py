"""Scale Swing. The pan knocks against its own frame even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 687193, plank, grit)
    # Alternating links seat faster as the counterweight pulls the chain taut.
    for i, ms in enumerate((0, 98, 182, 254, 316, 369, 414, 452)):
        force = g.roll(.85, 1.12)
        g.grain(ms, 53, grit, .31 * force, 1 + .07*i, g.roll(4, 33), 2900)
        g.ring(ms, 84, 322, 267, .14 * force)
        g.ring(ms, 57, 1410 + 315*(i % 2), 1360 + 315*(i % 2), .078 * force)
    g.grain(500, 70, plank, .29, 1.3, 3)
    g.air(500, 210, 680, 168, .23, crest=.69)
    g.ring(500, 222, 189, 98, .24, rise=128, decay=.45)
    # Frame flex and two close pan modes beating against one another.
    g.grain(700, 127, plank, .59, .86, 3, 3200, .6)
    g.ring(700, 227, 151, 110, .31)
    for hz, length, gain in ((313, 456, .27), (321, 390, .14), (794, 248, .15), (1722, 99, .09)):
        g.ring(700, length, hz*1.012, hz, gain)
    return g.finish()
