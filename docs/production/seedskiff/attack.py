"""Seed Drill. The spring fires even when the seed passes under the Traveller."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 73591, plank, grit)
    # Three teeth tighten the folded canvas.
    for i, t in enumerate((0, 201, 358)):
        g.grain(t, 32, plank, .37, 1.6 + i*.12, 4, 2800, .4)
        g.ring(t, 29, 1640, 1230, .13, .3)
        g.ring(t, 71, 423, 288 + i*25, .17)
        g.grain(t+8, 126, grit, .41, .83, 12 + i*11, 1200, 24)
    g.air(500, 198, 340, 1080, .145, .77)
    g.ring(500, 124, 315, 198, .12, 5)
    # Spring recoil and the rasp of one spinning husk slowing in flight.
    g.grain(700, 117, plank, .6, .84, 3)
    g.ring(700, 225, 175, 103, .43)
    g.ring(700, 172, 398, 216, .34)
    g.ring(702, 129, 871, 397, .13)
    for i in range(14):
        t = 721 + 20*i + i*i
        g.air(t, 22 + 2*i, 1420 - 43*i, 799 - 25*i, .16*(1-i/14), .33, 3)
    return g.finish()
