"""Star Hop. Fade the entire voice if interrupted while gathering."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 531952, plank, grit)
    # Five suction cups peel loose in shorter and shorter intervals.
    for i, ms in enumerate((0, 157, 276, 367, 433)):
        hz = g.roll(260, 340) + 32*i
        g.ring(ms, 69, hz, hz*2.7, .23 + .02*i, rise=2)
        g.air(ms, 46, 580, 1880, .084, crest=.2)
        g.grain(ms, 48, grit, .16, 1.65, g.roll(5, 28), cutoff=2150)

    g.ring(500, 198, 208, 103, .43, rise=5)
    g.ring(500, 164, 435, 215, .28, rise=4)
    g.air(512, 188, 340, 930, .11, crest=.43)

    # The dome flattens first, then the wet tips fan out against the reef.
    g.ring(700, 274, 157, 108, .39)
    g.ring(700, 195, 361, 202, .32)
    g.grain(700, 101, plank, .32, .91, 4, cutoff=1250)
    for lag in (0, 9, 17, 26, 38):
        g.air(700 + lag, 39, 2320, 640, .145, crest=.11)
        g.grain(700 + lag, 72, grit, .26, g.roll(.9, 1.6), g.roll(6, 43), cutoff=2750)
    g.air(742, 351, 1170, 360, .081, crest=.14)
    return g.finish()
