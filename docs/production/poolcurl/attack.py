"""Frond Whip. The wet tip slaps back against the frond even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 38291, plank, grit)
    # Water squeezes up the stalk as successive fibres pull tight.
    g.ring(0, 173, 174, 324, .12, rise=4)
    for i, ms in enumerate((0, 147, 254, 330, 382, 417)):
        f = 305 + 79*i
        g.grain(ms, 102-11*i, grit, .31, .62+.15*i, g.roll(4, 36), 1900)
        g.air(ms, 118-10*i, f, f*1.7, .125, q=4)
    g.ring(500, 140, 324, 122, .16)
    g.air(500, 211, 255, 1640, .20, crest=.82)
    # Broad leaf slap, then the bulb wobbles under the recoil.
    g.air(700, 71, 2550, 480, .31, crest=.055)
    g.grain(700, 106, plank, .44, .91, 4, 1040)
    g.ring(700, 128, 392, 211, .27)
    g.ring(700, 194, 146, 104, .19)
    for ms, gain in ((762, .13), (803, .09), (887, .11), (1020, .067), (1093, .04)):
        t, hz = ms + g.roll(-9, 9), g.roll(510, 1100)
        g.air(t, 22, 1850, 660, gain*.65, crest=.12)
        g.ring(t, 56, hz, hz*1.75, gain, decay=5)
    return g.finish()
