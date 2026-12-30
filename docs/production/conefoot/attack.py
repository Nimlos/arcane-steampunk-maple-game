"""Cone Kick. Two heel drums, scales flexing, then the hollow core flies."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 467821, plank, grit)
    for ms, force in ((0, .8), (153, 1)):
        g.ring(ms, 146, 158, 109, .29 * force, rise=4)
        g.ring(ms, 97, 307, 218, .24 * force, rise=3)
        g.grain(ms, 91, grit, .44 * force, .83, 7, 870)

    for ms in (232, 276, 352, 375, 418, 461, 500, 518, 733, 766, 821):
        force = g.roll(.12, .26) if ms < 700 else .1
        g.grain(ms, 30, grit, force, 1.8, g.roll(4, 55), 3700)
        g.ring(ms, 23, g.roll(920, 1430), 760, force * .35)

    # Both feet lift together. The punt plays even on a miss.
    g.grain(500, 192, grit, .43, -.8, 166, 1600, rise=72)
    g.air(500, 220, 310, 1270, .11, crest=.76)
    g.grain(700, 82, plank, .53, 1.39, 2, 2850)
    g.ring(700, 165, 157, 121, .26)
    g.ring(700, 112, 398, 302, .34)
    g.ring(700, 61, 866, 782, .15)
    g.air(720, 335, 1070, 360, .064)
    return g.finish()
