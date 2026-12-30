"""Spoon Dip. Fade the entire voice if interrupted. The bill slaps water even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 52379, plank, grit)
    # The throat tightens in quickening pulses as the head pulls back.
    g.air(0, 500, 530, 1140, .068, crest=.58, q=3)
    for i, t in enumerate((0, 88, 169, 243, 310, 371, 426)):
        hz = 292 + 17*i + g.roll(-8, 8)
        g.ring(t, 94-4*i, hz*.89, hz, .155, rise=13, decay=2.3)
        g.air(t, 81-3*i, 1.8*hz, 2.2*hz, .106, q=8)
    # The wing fans down in three overlapping brushes.
    g.air(500, 200, 1560, 210, .22, crest=.70)
    for i in range(3):
        g.grain(500+50*i, 98, grit, .32, 1.21-.29*i, 8, 2400-530*i, 18)
    g.grain(700, 117, plank, .69, .84, 3, 2100)
    g.ring(700, 253, 158, 98, .51)
    g.ring(700, 171, 356, 217, .39)
    g.air(700, 142, 2700, 490, .21, crest=.055)
    # Air escapes the hollow bill in smaller bubbles as the scoop drains.
    g.air(746, 388, 324, 865, .115, crest=.29, q=3)
    for t, hz, gain in ((782, 272, .19), (837, 418, .12), (913, 517, .079), (1060, 793, .052)):
        g.ring(t, 97, hz, hz*1.72, gain, rise=4)
    return g.finish()
