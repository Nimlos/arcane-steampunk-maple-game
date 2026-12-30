"""Branch Shear. Fade the pump and blades together on interruption."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 581142, plank, grit)
    # A pump stroke under each pivot as the blades part.
    for start, speed in ((0, .89), (226 + 6*take, 1.14)):
        g.ring(start, 265, 136, 96, .18, rise=9, decay=2.8)
        g.ring(start, 220, 312, 211, .13, rise=7, decay=3)
        g.air(start, 208, 650*speed, 1560*speed, .065, crest=.42, q=5)
        for tooth in range(7):
            g.grain(start + 24*tooth, 38, grit, .26, speed, g.roll(4, 56), 2400)
    # The valve releases and the cutting edges slide together.
    g.grain(500, 70, plank, .32, 1.4, 4)
    g.air(500, 200, 320, 1140, .13, crest=.74)
    g.air(596, 104, 980, 2900, .072, crest=.82, q=3)
    # The frame takes the stop even on a miss. One snip at the tips.
    g.grain(700, 154, plank, .62, .77, 3, 1250)
    g.ring(700, 332, 157, 104, .39, decay=6)
    g.ring(700, 231, 358, 237, .31, decay=5)
    g.air(700, 36, 3800, 1720, .19, crest=.09)
    g.ring(700, 128, 1786, 1640, .12, rise=.4, decay=7)
    return g.finish()
