"""Sucker Sweep. Fade the entire voice if interrupted while the arm uncurls."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83157, plank, grit)
    # Two stretches of suction, each sticking and slipping faster under tension.
    for start, pitch in ((0, 215), (255, 282)):
        g.grain(start, 238, grit, .36, -.56, 144, 980, 72)
        g.air(start, 240, pitch, pitch * 2, .095, .67, 5)
        for delay in (0, 59, 106, 144, 175, 201):
            hz = pitch + delay * .68
            g.ring(start + delay, 42, hz, hz * 1.45, .095, 3, 3)
    g.grain(500, 198, grit, .52, -.76, 158, 1400, 112)
    g.air(500, 220, 810, 240, .18, .72)
    # The arm slaps down at full extension even when the Traveller steps back.
    g.grain(700, 125, plank, .44, .78, 4, 1250)
    g.ring(700, 216, 186, 98, .36)
    g.ring(700, 142, 428, 205, .29)
    g.air(700, 61, 1710, 480, .19, .12)
    for start, hz, gain in ((839, 462, .24), (929, 611, .18), (1057, 524, .14)):
        g.ring(start, 49, hz * .43, hz, gain, .8, 4)
        g.air(start, 32, hz, 1890, gain * .48, .3, 2)
    return g.finish()
