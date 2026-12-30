"""Scalding Purge. Copper jaws lock over the nozzle as the pump spins up."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 14956, plank, grit)
    # Opposing rows of teeth meet a fraction apart.
    for ms, force in ((0, .74), (23 + take, 1)):
        g.grain(ms, 84, plank, .49 * force, .83, 4)
        g.ring(ms, 121, 320, 271, .23 * force)
        g.ring(ms, 89, 971, 948, .085 * force)
    g.ring(21, 233, 146, 97, .31, rise=5)
    for ms in (106, 201, 278, 341, 394, 438, 474):
        g.grain(ms, 32, grit, .32, 1.27, g.roll(4, 33))
        g.ring(ms, 47, 407, 354, .083)
    g.ring(500, 177, 154, 109, .29)
    g.air(500, 190, 239, 863, .145, crest=.65)
    # Wet valve stutters twice into one continuous jet.
    g.ring(700, 207, 308, 192, .29, rise=2)
    for ms in (700, 756 + 4 * take):
        g.grain(ms, 112, grit, .45, .71, 8)
        g.air(ms, 96, 720, 282, .215, crest=.14)
    g.air(700, 489, 1690, 545, .18, crest=.28)
    g.air(700, 289, 4120, 2200, .058, crest=.17)
    return g.finish()
