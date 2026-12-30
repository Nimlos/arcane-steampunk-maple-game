"""Briar Bite. Fade the whole warning if interrupted. Teeth meet even on a miss."""
from math import sin, tau

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 39817, plank, grit)

    # Dry ridges spring upright, then buckle one by one as the tail folds.
    for ms in (0, 27, 79, 212, 280, 318, 339, 388):
        g.grain(ms, 61, grit, .31, g.roll(1.35, 2.1), g.roll(3, 27), 4900)
        g.air(ms, 26, 2450, 1170, .057, crest=.12)

    # A tight, uneven throat trill opens into a nasal snarl before takeoff.
    ms = 65
    while ms < 500:
        u = (ms - 65) / 435
        force = sin(tau * u / 2)**.6 * g.roll(.63, 1.14) * (1 + .3*sin(ms*.15))
        throat = 255 + 111*u
        g.ring(ms, 23, throat, throat*.82, .22*force, rise=.6)
        g.ring(ms, 13, 690 + 470*u, 586 + 340*u, .11*force, rise=.35)
        ms += g.roll(9, 12) - 4*u*u
    g.air(59, 440, 363, 711, .062, crest=.73, q=3)

    # The hind legs kick loose. Cut the rush just before the incisors close.
    g.ring(500, 177, 174, 105, .31)
    g.ring(500, 132, 329, 226, .21)
    g.grain(500, 124, grit, .43, .85, 6, 1850)
    g.air(500, 194, 303, 1360, .14, crest=.69)

    g.grain(700, 58, plank, .67, 1.84, 11, 4600, .3)
    g.air(700, 26, 3900, 1480, .18, crest=.1)
    g.ring(700, 40, 2110, 1630, .21, rise=.35)
    g.ring(700, 134, 385, 252, .37)
    g.ring(703, 181, 178, 126, .26)
    # The leaf flutters back open.
    for ms, gain in ((776, .27), (821, .22), (904, .13), (988, .07)):
        g.grain(ms, 105, grit, gain, g.roll(.83, 1.4), 9, 3100)
    return g.finish()
