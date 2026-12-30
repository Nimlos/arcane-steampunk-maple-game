"""Spout Test. The valve seats at commit and snaps back when the jet stops."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 687943, plank, grit)
    # The telescoping bill binds twice as the brass valve turns.
    g.grain(0, 248, grit, .40, .71, cutoff=2100)
    for start, span, pitch in ((0, 212, 840), (258, 242, 1130)):
        g.air(start, span, pitch, pitch * 1.65, .072, .6, 12)
        g.ring(start, span, pitch * .86, pitch * 1.26, .10, 26, 1.6)
    g.grain(500, 103, plank, .43, .76)
    g.ring(500, 194, 146, 98, .30)
    g.ring(500, 146, 326, 239, .23)
    # Piston cough followed by overlapping surges through the nozzle.
    g.grain(700, 81, plank, .37, 1.15)
    g.ring(700, 185, 164, 112, .35)
    g.air(700, 114, 455, 205, .23, .13)
    g.air(700, 300, 1270, 2740, .087, .13, .7)
    g.air(719, 281, 340, 596, .134, .61)
    g.air(781, 219, 2200, 1380, .086, .82, .8)
    g.grain(1000, 66, plank, .22, 1.55)
    g.ring(1000, 184, 387, 292, .12)
    return g.finish()
