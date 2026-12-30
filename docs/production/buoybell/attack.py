"""Sounding Ring. Fade the whole voice if interrupted during the lift."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 158249, plank, grit)
    for ms, speed in ((0, .79), (207, .95)):
        g.grain(ms, 84, plank, .44, speed, 3, 780)
        g.ring(ms, 98, 420 * speed, 314 * speed, .19)
    g.air(212, 461, 161, 804, .115, crest=.69, q=4)
    g.ring(500, 177, 175, 372, .105, rise=48, decay=1.6)

    # The clapper excites two closely spaced modes in the submerged skirt.
    g.grain(700, 72, plank, .34, 1.24, 4, 1950)
    g.ring(700, 315, 136, 109, .43, rise=4)
    g.ring(700, 456, 252, 248, .33, decay=3)
    g.ring(700, 383, 258, 254, .17, decay=3)
    g.ring(700, 192, 659, 651, .16)
    g.ring(700, 104, 1104, 1096, .085)
    g.air(778, 412, 380, 1260, .061, crest=.35)
    for i in range(20):
        hz = g.roll(330, 870)
        g.ring(791 + 17*i + g.roll(0, 15), 58, hz, hz*1.6, .097 - .004*i, rise=3)
    return g.finish()
