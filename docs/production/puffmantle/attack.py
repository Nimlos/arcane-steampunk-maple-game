"""Spore Skirt. Fade the entire gesture if the cap lift is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 35281, plank, grit)
    # The gills unfurl in overlapping folds as the cap fills.
    g.air(0, 490, 198, 407, .072, .67, 3)
    for i, ms in enumerate((0, 151, 265, 348, 404)):
        g.grain(ms, 132-i*10, grit, .56, .79+i*.11, g.roll(4, 33), 3200, 8)
        g.air(ms, 112-i*9, 1080+i*180, 2380+i*240, .052, .38)
    # The skirt draws tight, leaving a short pause before release.
    g.grain(500, 151, grit, .59, -.85, 151, 2100, 41)
    g.air(500, 172, 570, 244, .11, .59, 2.4)
    # The cap compresses against its own cushion and vents a low cloud.
    g.grain(700, 161, plank, .45, .62, 3, 840, 6)
    g.ring(700, 262, 155, 94, .46, 5, 4.8)
    g.ring(700, 176, 338, 199, .37, 4, 4.2)
    g.air(700, 224, 391, 230, .16, .12, 2.9)
    g.air(715, 417, 898, 353, .15, .16)
    g.air(733, 352, 2940, 1150, .057, .33)
    return g.finish()
