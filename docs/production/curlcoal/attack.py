"""Curlcoal's Spore Halo. Fade the winding fronds if interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 140827, plank, grit)
    # The dry leaf edges brush faster as the three heads draw together.
    for i, start in enumerate((0, 207, 372)):
        span = 201 - 39*i
        g.grain(start, span, grit, .44, .75 + .27*i, 9 + i*7, 2900, 6)
        g.air(start, span, 610 + 170*i, 1880 + 220*i, .066, crest=.61)
    g.ring(500, 94, 195, 335, .14, rise=4)
    g.grain(500, 140, grit, .55, -1.05, 156, 2100, 46)
    g.air(500, 184, 310, 940, .13, crest=.73, q=3)

    # The first pod vents on the strike. Two smaller chambers follow.
    for start, hz, gain in ((700, 254, .46), (755, 341, .38), (827, 292, .34)):
        g.ring(start, 86, hz*1.86, hz, gain, rise=.6, decay=5)
        g.ring(start, 42, hz*3.4, hz*2.7, gain*.32)
        g.grain(start, 29, plank, gain*.43, hz/215, 4, 2300, .6)
    g.ring(700, 317, 146, 98, .24, rise=9)
    g.air(700, 482, 351, 189, .11, crest=.34, q=2)
    g.air(725, 391, 1760, 515, .059, crest=.39)
    return g.finish()
