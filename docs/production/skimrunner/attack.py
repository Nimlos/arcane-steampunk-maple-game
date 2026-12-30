"""Runner Dash. Fade the entire voice if the sled is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 742903, plank, grit)
    # Opposite skate edges close in pairs as the flywheel picks up speed.
    for delay, edge in ((0, 1480), (17 + take, 1870)):
        g.air(delay, 226, edge, 690, .075, .32, 3)
        for t in (0, 91, 169, 236, 293, 341, 382, 417, 447, 473):
            g.grain(t + delay, 26, plank, .21, 1.65, g.roll(2, 11), 2400)
            g.ring(t + delay, 36, edge, edge * .94, .064)
    g.air(94, 406, 143, 556, .16, .79, 6)
    g.ring(130, 370, 97, 292, .105, 235, .3)

    # Motor engages, then the runners load the ice as the sled passes.
    g.ring(500, 198, 129, 188, .23, 5, 1.6)
    g.ring(500, 198, 265, 388, .17, 7, 1.8)
    g.air(500, 200, 320, 990, .18, .5)
    g.ring(700, 280, 141, 93, .26, 2)
    g.ring(700, 225, 344, 216, .22, 2)
    for t, speed in ((700, .96), (728, .69)):
        g.grain(t, 264, grit, .42, speed, 6, 1850)
    g.air(700, 490, 780, 158, .24, .16, 2.4)
    return g.finish()
