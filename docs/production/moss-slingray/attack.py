"""Wash Hose. Fade the whole voice when interrupted. The jet plays on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 736021, plank, grit)
    # The brass reel spins up, brushing the guide once per turn.
    g.ring(0, 500, 94, 139, .115, rise=22, decay=.5)
    g.ring(0, 500, 193, 288, .095, rise=16, decay=.6)
    for ms in (0, 113, 207, 287, 357, 418, 472):
        g.grain(ms, 54, grit, .29, .75 + ms / 740, g.roll(4, 33))
        g.ring(ms, 72, 540 + ms, 505 + ms, .048)

    # The couplings meet and the collar seats under pressure.
    for ms, speed in ((500, 1.4), (535 + 3 * take, .94)):
        g.grain(ms, 80, plank, .44, speed, 3, 2800)
        g.ring(ms, 133, 345 * speed, 298 * speed, .19)
        g.ring(ms, 105, 957 * speed, 929 * speed, .084)
    g.air(542, 158, 250, 880, .09, crest=.81)

    # Hose recoil under a wide jet that breaks into droplets.
    g.ring(700, 218, 147, 93, .26)
    g.ring(700, 193, 335, 219, .215)
    g.air(700, 418, 410, 195, .23, crest=.09)
    g.air(700, 486, 2320, 620, .19, crest=.14, q=.68)
    for ms in (728, 809, 922, 1034):
        g.grain(ms, 152, grit, .24, g.roll(.76, 1.19), 9, 3350, 12)
    return g.finish()
