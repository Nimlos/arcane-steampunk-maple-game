"""Ribbon Slide. Fade the entire voice if the hood reopens early."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 521107, plank, grit)
    # Suction travels up the hood, then the stalks tuck away one by one.
    g.air(0, 360, 250, 960, .072, crest=.65, q=3)
    for ms in (0, 105, 181, 238):
        g.ring(ms, 88, 195, g.roll(380, 590), .115, rise=9, decay=3)
    for ms, hz in ((310, 910), (427, 725)):
        g.grain(ms, 34, plank, .22, speed=1.42, offset=4)
        g.ring(ms, 41, hz, hz * .54, .12)

    # The foot keeps sliding under the abrupt release of the seal.
    g.grain(500, 615, grit, .31, speed=.31, cutoff=970, rise=54)
    g.air(500, 686, 540, 155, .092, crest=.44)
    g.ring(500, 236, 148, 101, .14, rise=34, decay=2)
    g.ring(700, 310, 365, 204, .25, rise=4, decay=3)
    g.ring(700, 285, 139, 94, .19, rise=7, decay=3)
    g.air(700, 171, 410, 1560, .125, crest=.42, q=4)
    for ms, gain in ((752, .14), (817, .09), (936, .055)):
        g.ring(ms, 83, 242, g.roll(510, 790), gain, rise=6)
    return g.finish()
