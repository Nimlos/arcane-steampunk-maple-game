"""Dustveil's Spur Flick. Fade the entire voice if the raised knee drops early."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 62093, plank, grit)

    # A clipped croak, then a longer answer with a ragged throat pulse.
    for start, count, pitch in ((0, 6, 418), (154, 9, 361)):
        g.air(start, count * 19, 1480, 630, .078, .34, 2.6)
        for i in range(count):
            hz = pitch - 15 * i
            onset = start + i * (17 + take) + i * .24 * i
            g.ring(onset, 39, hz * 1.17, hz, g.roll(.12, .21), 3, 2)
            g.ring(onset, 28, hz * 2.4, hz * 2, .09, 2, 2)

    # The planted toes scrape back and load up for the kick.
    g.grain(323, 164, grit, .56, .87, 5, 2450, 28)
    g.ring(500, 140, 157, 111, .21, 5)
    g.grain(500, 80, plank, .24, .81, 3, 960)
    g.air(500, 200, 320, 1210, .13, .78)

    # Full extension, even on a miss. Feathers fan out and settle.
    g.ring(700, 202, 166, 103, .32)
    g.ring(700, 151, 383, 242, .38)
    g.grain(700, 89, plank, .43, 1.34, 4, 1760)
    g.air(703, 164, 2130, 518, .14, .26)
    g.air(774, 183, 1620, 560, .053, .32)
    return g.finish()
