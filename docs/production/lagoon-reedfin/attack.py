"""Bubble Dart. Start on fin lift and fade the whole voice if interrupted."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 151764, plank, grit)
    # Tiny lip clicks merge into a widening chamber of air.
    for at, hz in ((0, 780), (46, 620), (123, 435)):
        g.ring(at, 44, hz, hz * 1.8, .26)
        g.air(at, 24, 1830, 810, .13, crest=.08)
    g.air(85, 563, 490, 198, .19, crest=.69, q=6)
    g.ring(130, 450, 365, 127, .24, rise=292, decay=.65)
    # Pinch the neck of the bubble, then let it snap free.
    g.ring(500, 198, 187, 348, .28, rise=89, decay=1)
    g.ring(700, 146, 174, 396, .67, rise=2)
    g.ring(700, 186, 98, 134, .44, rise=4)
    g.air(700, 63, 835, 1520, .23, crest=.12)
    g.grain(731, 213, grit, .17, speed=.83, cutoff=2950)
    g.air(735, 455, 2050, 540, .09, crest=.21)
    for at in (778, 807, 854, 905, 986):
        hz = g.roll(575, 1200)
        g.ring(at, 32, hz, hz * 1.45, .11 * (1100 - at) / 322)
    return g.finish()
