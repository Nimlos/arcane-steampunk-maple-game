"""Podskip's Seed Flick. Fade the entire voice if interrupted before release."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 52379, plank, grit)
    # A mouthful of air rounds out the cheeks. Two seeds tap together.
    g.air(0, 352, 1650, 520, .075, crest=.42)
    g.air(32, 340, 545, 315, .12, crest=.66, q=3)
    for start, speed in ((358, 1.65), (500, 2.03)):
        g.grain(start, 33, plank, .43, speed, 3, 3400, .45)
        g.ring(start, 24, 938*speed, 780*speed, .15, rise=.3)
    g.air(500, 167, 370, 835, .072, crest=.54, q=4)

    # One chesty pop releases the seed, even on a miss.
    g.ring(700, 121, 186, 111, .32, rise=3)
    g.ring(700, 93, 435, 215, .56, rise=1.6)
    g.air(700, 124, 810, 390, .19, crest=.12, q=2)
    g.air(713, 149, 2460, 1270, .062, crest=.24, q=5)

    # The empty husk skips and settles.
    for start, gain in ((874, .28), (978, .19), (1040, .13), (1073, .08)):
        g.grain(start, 43, grit, gain, 1.8, g.roll(4, 56), 2900, .6)
        g.ring(start, 22, 1170, 942, gain*.32, rise=.5)
    return g.finish()
