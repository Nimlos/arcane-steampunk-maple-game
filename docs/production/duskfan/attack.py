"""Duskfan spreads its membranes. Fade on interruption, keep the fold on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 67543, plank, grit)
    # A low, breathy call under scallops pulling taut in quick succession.
    g.air(0, 445, 330, 196, .12, .32, 4)
    for partial, gain in ((1, .21), (2, .15), (3, .08)):
        g.ring(0, 448, 157*partial, 108*partial, gain, 68, 1.5)
    for i, start in enumerate((48, 177, 270, 335, 379)):
        g.grain(start, 94, grit, .28, .54 + .08*i, 17, 2140, 9)
        g.air(start, 96, 453 + 70*i, 590 + 90*i, .082, .32, 12)

    # The fold forces air out along the span, then the tips flutter loose.
    g.grain(500, 207, grit, .48, -.51, 112, 1750, 143)
    g.air(500, 471, 471, 157, .34, .43, 1.8)
    g.air(500, 532, 173, 81, .39, .38, 2.4)
    g.ring(700, 319, 147, 87, .64, 4, 4)
    g.ring(700, 168, 341, 194, .36, 3, 4)
    g.air(700, 141, 1460, 390, .14, .08)
    g.air(902, 298, 307, 116, .14, .29)
    g.grain(950, 202, grit, .19, .45, 28, 1350, 45)
    return g.finish()
